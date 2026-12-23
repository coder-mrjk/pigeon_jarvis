import 'package:cloud_firestore/cloud_firestore.dart';

import 'models.dart';

/// Spaces (communities) with channels.
class SpaceRepo {
  SpaceRepo(this._db, this._uid);
  final FirebaseFirestore _db;
  final String _uid;

  CollectionReference<Json> get _spaces => _db.collection('spaces');
  CollectionReference<Json> _channels(String spaceId) =>
      _spaces.doc(spaceId).collection('channels');
  CollectionReference<Json> _messages(String spaceId, String channelId) =>
      _channels(spaceId).doc(channelId).collection('messages');

  Stream<List<Space>> watchMine() => _spaces
      .where('members', arrayContains: _uid)
      .snapshots()
      .map((s) => s.docs.map(Space.fromDoc).nonNulls.toList());

  Future<List<Space>> discover() async {
    final snap = await _spaces
        .where('isPublic', isEqualTo: true)
        .limit(40)
        .get();
    return snap.docs.map(Space.fromDoc).nonNulls.toList();
  }

  Stream<Space?> watch(String id) =>
      _spaces.doc(id).snapshots().map(Space.fromDoc);

  Future<String> create({
    required String name,
    required String description,
    required bool isPublic,
  }) async {
    final ref = _spaces.doc();
    final batch = _db.batch()
      ..set(ref, {
        'name': name.trim(),
        'description': description.trim(),
        'ownerId': _uid,
        'admins': [_uid],
        'members': [_uid],
        'isPublic': isPublic,
        'createdAt': FieldValue.serverTimestamp(),
      })
      ..set(ref.collection('channels').doc(), {
        'name': 'announcements',
        'announcement': true,
        'createdAt': FieldValue.serverTimestamp(),
      })
      ..set(ref.collection('channels').doc(), {
        'name': 'general',
        'announcement': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    await batch.commit();
    return ref.id;
  }

  Future<void> join(Space space) => _spaces.doc(space.id).update({
    'members': [...space.members, _uid],
  });

  Future<void> leave(Space space) => _spaces.doc(space.id).update({
    'members': FieldValue.arrayRemove([_uid]),
    'admins': FieldValue.arrayRemove([_uid]),
  });

  Future<void> addMember(String spaceId, String userId) =>
      _spaces.doc(spaceId).update({
        'members': FieldValue.arrayUnion([userId]),
      });

  Future<void> delete(String spaceId) async {
    final channels = await _channels(spaceId).get();
    for (final channel in channels.docs) {
      await deleteChannel(spaceId, channel.id);
    }
    await _spaces.doc(spaceId).delete();
  }

  Stream<List<Channel>> watchChannels(String spaceId) => _channels(spaceId)
      .orderBy('createdAt')
      .snapshots()
      .map(
        (s) => [
          for (final d in s.docs)
            Channel(
              d.id,
              d.data()['name'] as String? ?? '',
              d.data()['announcement'] == true,
            ),
        ],
      );

  Future<void> createChannel(
    String spaceId,
    String name, {
    required bool announcement,
  }) => _channels(spaceId).add({
    'name': name.trim().toLowerCase().replaceAll(' ', '-'),
    'announcement': announcement,
    'createdAt': FieldValue.serverTimestamp(),
  });

  Future<void> deleteChannel(String spaceId, String channelId) async {
    while (true) {
      final snap = await _messages(spaceId, channelId).limit(200).get();
      if (snap.docs.isEmpty) break;
      final batch = _db.batch();
      for (final doc in snap.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    }
    await _channels(spaceId).doc(channelId).delete();
  }

  Stream<List<ChannelMessage>> watchMessages(
    String spaceId,
    String channelId, {
    int limit = 50,
  }) => _messages(spaceId, channelId)
      .orderBy('createdAt', descending: true)
      .limit(limit)
      .snapshots()
      .map(
        (s) => [
          for (final d in s.docs)
            ChannelMessage(
              id: d.id,
              senderId: d.data()['senderId'] as String? ?? '',
              text: d.data()['text'] as String? ?? '',
              createdAt: timeOf(d.data()['createdAt']),
              mediaId: d.data()['mediaId'] as String?,
              reactions: stringMap(d.data()['reactions']),
            ),
        ],
      );

  Future<void> send(
    String spaceId,
    String channelId,
    String text, {
    String? mediaId,
  }) => _messages(spaceId, channelId).add({
    'senderId': _uid,
    'text': text.trim(),
    'mediaId': ?mediaId,
    'reactions': <String, String>{},
    'createdAt': FieldValue.serverTimestamp(),
  });

  Future<void> react(
    String spaceId,
    String channelId,
    ChannelMessage message,
    String emoji,
  ) => _messages(spaceId, channelId).doc(message.id).update({
    'reactions.$_uid': message.reactions[_uid] == emoji
        ? FieldValue.delete()
        : emoji,
  });

  Future<void> deleteMessage(String spaceId, String channelId, String id) =>
      _messages(spaceId, channelId).doc(id).delete();
}
