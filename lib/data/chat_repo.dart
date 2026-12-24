import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'crypto.dart';
import 'models.dart';

class NoPublicKey implements Exception {
  const NoPublicKey(this.name);
  final String name;
  @override
  String toString() => '$name has not finished setting up encrypted chat yet.';
}

/// Encrypted direct and group chats.
class ChatRepo {
  ChatRepo(this._db, this._uid, this._keys);
  final FirebaseFirestore _db;
  final String _uid;
  final IdentityKeys _keys;

  final _chatKeys = <String, Uint8List>{};
  final _clear = <String, MessageBody>{};

  CollectionReference<Json> get _chats => _db.collection('chats');
  CollectionReference<Json> _messages(String chatId) =>
      _chats.doc(chatId).collection('messages');

  static String directId(String a, String b) => ([a, b]..sort()).join('_');

  static String _wrapContext(String chatId, int epoch) => '$chatId|$epoch';

  static String _messageContext(String chatId, String senderId, int epoch) =>
      '$chatId|$senderId|$epoch';

  Stream<List<Chat>> watchChats() => _chats
      .where('members', arrayContains: _uid)
      .orderBy('lastAt', descending: true)
      .limit(100)
      .snapshots()
      .map((s) => s.docs.map(Chat.fromDoc).nonNulls.toList());

  Stream<Chat?> watchChat(String id) => _chats
      .doc(id)
      .snapshots()
      .map(Chat.fromDoc)
      .transform(
        StreamTransformer.fromHandlers(
          // Removed from the group while it was open: same as not existing.
          handleError: (e, stack, sink) =>
              e is FirebaseException && e.code == 'permission-denied'
              ? sink.add(null)
              : sink.addError(e, stack),
        ),
      );

  // ─── Keys ─────────────────────────────────────────────────

  Future<Uint8List?> _chatKey(Chat chat, int epoch) async {
    final cacheKey = '${chat.id}/$epoch';
    final hit = _chatKeys[cacheKey];
    if (hit != null) return hit;
    final entry = (chat.keys['$epoch'] as Map?)?[_uid];
    if (entry == null) return null;
    try {
      return _chatKeys[cacheKey] = await PigeonCrypto.unwrapKey(
        wrapped: WrappedKey.fromMap(Map<String, dynamic>.from(entry as Map)),
        mine: _keys,
        context: _wrapContext(chat.id, epoch),
      );
    } catch (e) {
      debugPrint('Cannot unwrap key for ${chat.id}: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>> _wrapFor(
    String chatId,
    int epoch,
    Uint8List key,
    Iterable<Profile> members,
  ) async {
    final result = <String, dynamic>{};
    for (final member in members) {
      final publicKey = member.publicKey;
      if (publicKey == null || publicKey.isEmpty) {
        throw NoPublicKey(member.displayName);
      }
      final wrapped = await PigeonCrypto.wrapKey(
        chatKey: key,
        mine: _keys,
        recipientPublicKey: publicKey,
        context: _wrapContext(chatId, epoch),
      );
      result[member.id] = wrapped.toMap();
    }
    return result;
  }

  /// True when the current key is missing a member, includes someone who left,
  /// or was wrapped for a key a member has since replaced.
  static bool needsNewKey(Chat chat, List<Profile> members) {
    final current = chat.keys['${chat.epoch}'] as Map?;
    if (current == null || current.length != chat.members.length) return true;
    for (final member in members) {
      final entry = current[member.id] as Map?;
      if (entry == null) return true;
      if (member.publicKey != null && entry['to'] != member.publicKey) {
        return true;
      }
    }
    return false;
  }

  /// Returns the key to encrypt with, starting a new epoch first if needed.
  Future<(int, Uint8List)> _sendingKey(Chat chat, List<Profile> members) async {
    if (!needsNewKey(chat, members)) {
      final key = await _chatKey(chat, chat.epoch);
      if (key != null) return (chat.epoch, key);
    }
    final epoch = chat.epoch + 1;
    final key = PigeonCrypto.randomBytes(32);
    await _chats.doc(chat.id).update({
      'keys.$epoch': await _wrapFor(chat.id, epoch, key, members),
      'epoch': epoch,
    });
    _chatKeys['${chat.id}/$epoch'] = key;
    return (epoch, key);
  }

  // ─── Creating chats ───────────────────────────────────────

  Future<String> openDirect(Profile me, Profile other) async {
    final id = directId(me.id, other.id);
    final ref = _chats.doc(id);
    if ((await ref.get()).exists) return id;
    final key = PigeonCrypto.randomBytes(32);
    await ref.set({
      'type': 'direct',
      'members': [me.id, other.id]..sort(),
      'admins': <String>[],
      'ownerId': _uid,
      'epoch': 1,
      'keys': {
        '1': await _wrapFor(id, 1, key, {me.id: me, other.id: other}.values),
      },
      'createdAt': FieldValue.serverTimestamp(),
      'lastAt': FieldValue.serverTimestamp(),
    });
    _chatKeys['$id/1'] = key;
    return id;
  }

  Future<String> createGroup(String name, List<Profile> members) async {
    final ref = _chats.doc();
    final key = PigeonCrypto.randomBytes(32);
    await ref.set({
      'type': 'group',
      'name': name.trim(),
      'members': [for (final m in members) m.id],
      'admins': [_uid],
      'ownerId': _uid,
      'epoch': 1,
      'keys': {'1': await _wrapFor(ref.id, 1, key, members)},
      'createdAt': FieldValue.serverTimestamp(),
      'lastAt': FieldValue.serverTimestamp(),
    });
    _chatKeys['${ref.id}/1'] = key;
    return ref.id;
  }

  /// Adds or removes people and moves to a fresh key in the same write.
  Future<void> setMembers(Chat chat, List<Profile> members) async {
    final epoch = chat.epoch + 1;
    final key = PigeonCrypto.randomBytes(32);
    final ids = [for (final m in members) m.id];
    await _chats.doc(chat.id).update({
      'members': ids,
      'admins': chat.admins.where(ids.contains).toList(),
      'keys.$epoch': await _wrapFor(chat.id, epoch, key, members),
      'epoch': epoch,
    });
    _chatKeys['${chat.id}/$epoch'] = key;
  }

  Future<void> setAdmin(Chat chat, String id, bool admin) =>
      _chats.doc(chat.id).update({
        'admins': admin
            ? FieldValue.arrayUnion([id])
            : FieldValue.arrayRemove([id]),
      });

  Future<void> rename(String chatId, String name) =>
      _chats.doc(chatId).update({'name': name.trim()});

  Future<void> setAvatar(String chatId, String mediaId) =>
      _chats.doc(chatId).update({'avatarId': mediaId});

  Future<void> leave(Chat chat) => _chats.doc(chat.id).update({
    'members': FieldValue.arrayRemove([_uid]),
    'admins': FieldValue.arrayRemove([_uid]),
  });

  Future<void> deleteChat(String chatId) async {
    await clear(chatId);
    await _chats.doc(chatId).delete();
  }

  Future<void> clear(String chatId) async {
    while (true) {
      final snap = await _messages(chatId).limit(200).get();
      if (snap.docs.isEmpty) break;
      final batch = _db.batch();
      for (final doc in snap.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    }
    await _chats.doc(chatId).update({'lastMessage': null, 'pinned': null});
  }

  // ─── Reading ──────────────────────────────────────────────

  Future<MessageBody?> _open(Chat chat, Json data) async {
    final cipher = data['cipher'] as String?;
    if (cipher == null || cipher.isEmpty) return null;
    final cached = _clear[cipher];
    if (cached != null) return cached;
    final epoch = data['epoch'] as int? ?? 1;
    final key = await _chatKey(chat, epoch);
    if (key == null) return null;
    try {
      final clear = await PigeonCrypto.open(
        Sealed.fromMap(data),
        key,
        context: _messageContext(chat.id, data['senderId'] as String, epoch),
      );
      return _clear[cipher] = MessageBody.fromJson(
        jsonDecode(utf8.decode(clear)) as Json,
      );
    } catch (e) {
      debugPrint('Cannot open message: $e');
      return null;
    }
  }

  Future<Message> _parse(Chat chat, String id, Json d, bool pending) async {
    final deleted = d['deleted'] == true;
    return Message(
      id: id,
      senderId: d['senderId'] as String? ?? '',
      createdAt: timeOf(d['createdAt']),
      kind: MessageKind.values.asNameMap()[d['kind']] ?? MessageKind.text,
      body: deleted ? null : await _open(chat, d),
      replyTo: d['replyTo'] as String?,
      reactions: stringMap(d['reactions']),
      votes: d['votes'] is Map
          ? Map<String, int>.from(d['votes'] as Map)
          : const {},
      deleted: deleted,
      edited: d['editedAt'] != null,
      forwarded: d['forwarded'] == true,
      isAI: d['isAI'] == true,
      pending: pending,
      expiresAt: (d['expiresAt'] as Timestamp?)?.toDate(),
    );
  }

  /// Newest first. Raise [limit] to page further back.
  Stream<List<Message>> watchMessages(Chat chat, {int limit = 40}) =>
      _messages(chat.id)
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .snapshots(includeMetadataChanges: true)
          .asyncMap((snap) async {
            final all = await Future.wait([
              for (final doc in snap.docs)
                _parse(chat, doc.id, doc.data(), doc.metadata.hasPendingWrites),
            ]);
            final expired = {
              for (final m in all)
                if (m.expired) m.id,
            };
            if (expired.isNotEmpty) {
              _purge(chat.id, expired, newestGone: all.first.expired).ignore();
            }
            return all.where((m) => !m.expired).toList();
          });

  Future<void> _purge(
    String chatId,
    Set<String> ids, {
    required bool newestGone,
  }) async {
    for (final id in ids) {
      await _messages(chatId).doc(id).delete();
    }
    if (newestGone) await _chats.doc(chatId).update({'lastMessage': null});
  }

  /// The chat list keeps its own copy of the latest message, which has to
  /// change along with the original.
  Future<void> _updatePreview(
    String chatId,
    String messageId,
    Json? preview,
  ) async {
    final latest = await _messages(
      chatId,
    ).orderBy('createdAt', descending: true).limit(1).get();
    if (latest.docs.isEmpty || latest.docs.first.id != messageId) return;
    final expiresAt = latest.docs.first.data()['expiresAt'];
    await _chats.doc(chatId).update({
      'lastMessage': preview == null
          ? null
          : {...preview, 'expiresAt': ?expiresAt},
    });
  }

  /// Decrypted summary for the chat list.
  Future<String> preview(Chat chat) async {
    final last = chat.lastMessage;
    if (last == null) return 'No messages yet';
    final expiresAt = (last['expiresAt'] as Timestamp?)?.toDate();
    if (expiresAt != null && expiresAt.isBefore(DateTime.now())) {
      return 'No messages yet';
    }
    final message = await _parse(chat, '', last, false);
    return message.preview;
  }

  // ─── Writing ──────────────────────────────────────────────

  Future<void> send(
    Chat chat,
    List<Profile> members,
    MessageBody body, {
    MessageKind kind = MessageKind.text,
    String? replyTo,
    bool forwarded = false,
    bool isAI = false,
  }) async {
    final (epoch, key) = await _sendingKey(chat, members);
    final sealed = await PigeonCrypto.seal(
      utf8.encode(jsonEncode(body.toJson())),
      key,
      context: _messageContext(chat.id, _uid, epoch),
    );
    final payload = {
      'senderId': _uid,
      'epoch': epoch,
      'kind': kind.name,
      ...sealed.toMap(),
    };
    final disappear = chat.disappearSeconds;
    final expiresAt = disappear != null && disappear > 0
        ? Timestamp.fromDate(DateTime.now().add(Duration(seconds: disappear)))
        : null;
    final batch = _db.batch()
      ..set(_messages(chat.id).doc(), {
        ...payload,
        'createdAt': FieldValue.serverTimestamp(),
        'replyTo': ?replyTo,
        if (forwarded) 'forwarded': true,
        if (isAI) 'isAI': true,
        'reactions': <String, String>{},
        'votes': <String, int>{},
        'expiresAt': ?expiresAt,
      })
      ..update(_chats.doc(chat.id), {
        'lastMessage': {...payload, 'expiresAt': ?expiresAt},
        'lastAt': FieldValue.serverTimestamp(),
        'reads.$_uid': FieldValue.serverTimestamp(),
        'typing.$_uid': FieldValue.delete(),
      });
    try {
      await batch.commit();
    } on FirebaseException catch (e) {
      // The rules refuse direct messages to someone who has blocked you.
      if (e.code == 'permission-denied' && !chat.isGroup) {
        throw Exception('You can\'t send messages to this person.');
      }
      rethrow;
    }
  }

  Future<void> edit(
    Chat chat,
    List<Profile> members,
    Message message,
    String text,
  ) async {
    final (epoch, key) = await _sendingKey(chat, members);
    final old = message.body!;
    final sealed = await PigeonCrypto.seal(
      utf8.encode(
        jsonEncode(
          MessageBody(
            text: text,
            media: old.media,
            pollOptions: old.pollOptions,
            replyPreview: old.replyPreview,
            replySender: old.replySender,
          ).toJson(),
        ),
      ),
      key,
      context: _messageContext(chat.id, _uid, epoch),
    );
    await _messages(chat.id).doc(message.id).update({
      'epoch': epoch,
      ...sealed.toMap(),
      'editedAt': FieldValue.serverTimestamp(),
    });
    await _updatePreview(chat.id, message.id, {
      'senderId': _uid,
      'epoch': epoch,
      'kind': message.kind.name,
      ...sealed.toMap(),
    });
  }

  /// Keeps a "message deleted" placeholder and destroys the content.
  Future<void> deleteForEveryone(Chat chat, Message message) async {
    final ref = _messages(chat.id).doc(message.id);
    if (message.senderId != _uid) {
      await _updatePreview(chat.id, message.id, null);
      await ref.delete();
      return;
    }
    await ref.update({'deleted': true, 'cipher': '', 'nonce': ''});
    await _updatePreview(chat.id, message.id, {
      'senderId': _uid,
      'kind': MessageKind.text.name,
      'deleted': true,
    });
    final media = message.body?.media;
    if (media != null) {
      try {
        await _db.collection('media').doc(media.id).delete();
      } on FirebaseException {
        // Forwarded attachments belong to the original sender.
      }
    }
  }

  Future<void> react(String chatId, Message message, String emoji) =>
      _messages(chatId).doc(message.id).update({
        'reactions.$_uid': message.reactions[_uid] == emoji
            ? FieldValue.delete()
            : emoji,
      });

  Future<void> vote(String chatId, String messageId, int option) =>
      _messages(chatId).doc(messageId).update({'votes.$_uid': option});

  Future<void> markRead(String chatId) =>
      _chats.doc(chatId).update({'reads.$_uid': FieldValue.serverTimestamp()});

  Future<void> setTyping(String chatId, bool typing) =>
      _chats.doc(chatId).update({
        'typing.$_uid': typing
            ? FieldValue.serverTimestamp()
            : FieldValue.delete(),
      });

  Future<void> setMuted(String chatId, bool muted) =>
      _chats.doc(chatId).update({'muted.$_uid': muted});

  Future<void> pin(String chatId, String? messageId) =>
      _chats.doc(chatId).update({'pinned': messageId});

  Future<void> setDisappearing(String chatId, int? seconds) =>
      _chats.doc(chatId).update({'disappearSeconds': seconds});
}
