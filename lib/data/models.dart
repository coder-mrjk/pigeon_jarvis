import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

typedef Json = Map<String, dynamic>;

/// Server timestamps are null in the local snapshot until the write lands.
DateTime timeOf(Object? value) =>
    value is Timestamp ? value.toDate() : DateTime.now();

List<String> stringList(Object? value) =>
    value is List ? value.whereType<String>().toList() : const [];

Map<String, String> stringMap(Object? value) => value is Map
    ? {
        for (final e in value.entries)
          if (e.value is String) e.key as String: e.value as String,
      }
    : const {};

@immutable
class Profile {
  const Profile({
    required this.id,
    required this.displayName,
    required this.username,
    this.bio = '',
    this.avatarId,
    this.publicKey,
    this.isPrivate = false,
    this.note = '',
    this.noteAt,
    this.lastSeen,
  });

  final String id;
  final String displayName;
  final String username;
  final String bio;
  final String? avatarId;
  final String? publicKey;
  final bool isPrivate;
  final String note;
  final DateTime? noteAt;
  final DateTime? lastSeen;

  bool get isOnline =>
      lastSeen != null &&
      DateTime.now().difference(lastSeen!) < const Duration(minutes: 3);

  String get activeNote =>
      noteAt != null &&
          DateTime.now().difference(noteAt!) < const Duration(hours: 24)
      ? note
      : '';

  static Profile? fromDoc(DocumentSnapshot<Json> doc) {
    final d = doc.data();
    if (d == null) return null;
    return Profile(
      id: doc.id,
      displayName: d['displayName'] as String? ?? 'Pigeon user',
      username: d['username'] as String? ?? '',
      bio: d['bio'] as String? ?? '',
      avatarId: d['avatarId'] as String?,
      publicKey: d['publicKey'] as String?,
      isPrivate: d['isPrivate'] == true,
      note: d['note'] as String? ?? '',
      noteAt: (d['noteAt'] as Timestamp?)?.toDate(),
      lastSeen: (d['lastSeen'] as Timestamp?)?.toDate(),
    );
  }
}

@immutable
class Chat {
  const Chat({
    required this.id,
    required this.isGroup,
    required this.members,
    required this.admins,
    required this.ownerId,
    required this.epoch,
    required this.keys,
    required this.lastAt,
    this.name = '',
    this.avatarId,
    this.lastMessage,
    this.reads = const {},
    this.typing = const {},
    this.muted = const {},
    this.pinned,
    this.disappearSeconds,
  });

  final String id;
  final bool isGroup;
  final List<String> members;
  final List<String> admins;
  final String ownerId;
  final int epoch;

  /// epoch → member id → wrapped key map.
  final Map<String, dynamic> keys;
  final DateTime lastAt;
  final String name;
  final String? avatarId;
  final Json? lastMessage;
  final Map<String, DateTime> reads;
  final Map<String, DateTime> typing;
  final Map<String, bool> muted;
  final String? pinned;
  final int? disappearSeconds;

  String partnerOf(String uid) =>
      members.firstWhere((m) => m != uid, orElse: () => uid);

  bool isUnread(String uid) {
    final sender = lastMessage?['senderId'];
    if (sender == null || sender == uid) return false;
    final read = reads[uid];
    return read == null || read.isBefore(lastAt);
  }

  static Map<String, DateTime> _times(Object? value) => value is Map
      ? {
          for (final e in value.entries)
            if (e.value is Timestamp)
              e.key as String: (e.value as Timestamp).toDate(),
        }
      : const {};

  static Chat? fromDoc(DocumentSnapshot<Json> doc) {
    final d = doc.data();
    if (d == null) return null;
    return Chat(
      id: doc.id,
      isGroup: d['type'] == 'group',
      members: stringList(d['members']),
      admins: stringList(d['admins']),
      ownerId: d['ownerId'] as String? ?? '',
      epoch: d['epoch'] as int? ?? 1,
      keys: Map<String, dynamic>.from(d['keys'] as Map? ?? {}),
      lastAt: timeOf(d['lastAt']),
      name: d['name'] as String? ?? '',
      avatarId: d['avatarId'] as String?,
      lastMessage: d['lastMessage'] == null
          ? null
          : Map<String, dynamic>.from(d['lastMessage'] as Map),
      reads: _times(d['reads']),
      typing: _times(d['typing']),
      muted: d['muted'] is Map
          ? Map<String, bool>.from(d['muted'] as Map)
          : const {},
      pinned: d['pinned'] as String?,
      disappearSeconds: d['disappearSeconds'] as int?,
    );
  }
}

enum MessageKind { text, image, voice, file, poll }

/// The part of a message that only chat members can read.
@immutable
class MessageBody {
  const MessageBody({
    this.text = '',
    this.media,
    this.pollOptions = const [],
    this.replyPreview,
    this.replySender,
  });

  final String text;
  final MediaRef? media;
  final List<String> pollOptions;
  final String? replyPreview;
  final String? replySender;

  Json toJson() => {
    'text': text,
    if (media != null) 'media': media!.toJson(),
    if (pollOptions.isNotEmpty) 'poll': pollOptions,
    if (replyPreview != null) 'replyPreview': replyPreview,
    if (replySender != null) 'replySender': replySender,
  };

  factory MessageBody.fromJson(Json json) => MessageBody(
    text: json['text'] as String? ?? '',
    media: json['media'] == null
        ? null
        : MediaRef.fromJson(Map<String, dynamic>.from(json['media'] as Map)),
    pollOptions: stringList(json['poll']),
    replyPreview: json['replyPreview'] as String?,
    replySender: json['replySender'] as String?,
  );
}

/// Pointer to an attachment. [key] is set for encrypted chat attachments.
@immutable
class MediaRef {
  const MediaRef({
    required this.id,
    required this.contentType,
    this.name = '',
    this.size = 0,
    this.key,
    this.nonce,
    this.durationMs,
  });

  final String id;
  final String contentType;
  final String name;
  final int size;
  final String? key;
  final String? nonce;
  final int? durationMs;

  Json toJson() => {
    'id': id,
    'contentType': contentType,
    'name': name,
    'size': size,
    if (key != null) 'key': key,
    if (nonce != null) 'nonce': nonce,
    if (durationMs != null) 'durationMs': durationMs,
  };

  factory MediaRef.fromJson(Json json) => MediaRef(
    id: json['id'] as String,
    contentType: json['contentType'] as String? ?? '',
    name: json['name'] as String? ?? '',
    size: json['size'] as int? ?? 0,
    key: json['key'] as String?,
    nonce: json['nonce'] as String?,
    durationMs: json['durationMs'] as int?,
  );
}

@immutable
class Message {
  const Message({
    required this.id,
    required this.senderId,
    required this.createdAt,
    required this.kind,
    this.body,
    this.replyTo,
    this.reactions = const {},
    this.votes = const {},
    this.deleted = false,
    this.edited = false,
    this.forwarded = false,
    this.isAI = false,
    this.pending = false,
    this.expiresAt,
  });

  final String id;
  final String senderId;
  final DateTime createdAt;
  final MessageKind kind;

  /// Null when this device has no key for the message.
  final MessageBody? body;
  final String? replyTo;
  final Map<String, String> reactions;
  final Map<String, int> votes;
  final bool deleted;
  final bool edited;
  final bool forwarded;
  final bool isAI;
  final bool pending;
  final DateTime? expiresAt;

  bool get expired => expiresAt != null && expiresAt!.isBefore(DateTime.now());

  /// One-line description used in chat lists, replies and pinned bars.
  String get preview {
    if (deleted) return 'Message deleted';
    final b = body;
    if (b == null) return 'Encrypted message';
    return switch (kind) {
      MessageKind.image => b.text.isEmpty ? 'Photo' : 'Photo · ${b.text}',
      MessageKind.voice => 'Voice message',
      MessageKind.file => 'File · ${b.media?.name ?? ''}',
      MessageKind.poll => 'Poll · ${b.text}',
      MessageKind.text => b.text,
    };
  }
}

@immutable
class Post {
  const Post({
    required this.id,
    required this.authorId,
    required this.text,
    required this.visibility,
    required this.likeCount,
    required this.createdAt,
    this.mediaId,
  });

  final String id;
  final String authorId;
  final String text;
  final String visibility;
  final int likeCount;
  final DateTime createdAt;
  final String? mediaId;

  static Post fromDoc(DocumentSnapshot<Json> doc) {
    final d = doc.data() ?? {};
    return Post(
      id: doc.id,
      authorId: d['authorId'] as String? ?? '',
      text: d['text'] as String? ?? '',
      visibility: d['visibility'] as String? ?? 'public',
      likeCount: d['likeCount'] as int? ?? 0,
      createdAt: timeOf(d['createdAt']),
      mediaId: d['mediaId'] as String?,
    );
  }
}

@immutable
class Comment {
  const Comment(this.id, this.authorId, this.text, this.createdAt);
  final String id;
  final String authorId;
  final String text;
  final DateTime createdAt;
}

@immutable
class Story {
  const Story({
    required this.id,
    required this.authorId,
    required this.text,
    required this.createdAt,
    required this.expiresAt,
    this.mediaId,
    this.style = 0,
  });

  final String id;
  final String authorId;
  final String text;
  final DateTime createdAt;
  final DateTime expiresAt;
  final String? mediaId;
  final int style;

  static Story fromDoc(DocumentSnapshot<Json> doc) {
    final d = doc.data() ?? {};
    return Story(
      id: doc.id,
      authorId: d['authorId'] as String? ?? '',
      text: d['text'] as String? ?? '',
      createdAt: timeOf(d['createdAt']),
      expiresAt: timeOf(d['expiresAt']),
      mediaId: d['mediaId'] as String?,
      style: d['style'] as int? ?? 0,
    );
  }
}

@immutable
class Follow {
  const Follow(this.follower, this.target, this.accepted);
  final String follower;
  final String target;
  final bool accepted;

  static Follow? fromDoc(DocumentSnapshot<Json> doc) {
    final d = doc.data();
    if (d == null) return null;
    return Follow(
      d['follower'] as String,
      d['target'] as String,
      d['status'] == 'accepted',
    );
  }
}

@immutable
class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.fromId,
    required this.createdAt,
    required this.read,
    this.targetId,
  });

  final String id;
  final String type;
  final String fromId;
  final DateTime createdAt;
  final bool read;
  final String? targetId;
}

@immutable
class Space {
  const Space({
    required this.id,
    required this.name,
    required this.description,
    required this.ownerId,
    required this.admins,
    required this.members,
    required this.isPublic,
  });

  final String id;
  final String name;
  final String description;
  final String ownerId;
  final List<String> admins;
  final List<String> members;
  final bool isPublic;

  static Space? fromDoc(DocumentSnapshot<Json> doc) {
    final d = doc.data();
    if (d == null) return null;
    return Space(
      id: doc.id,
      name: d['name'] as String? ?? '',
      description: d['description'] as String? ?? '',
      ownerId: d['ownerId'] as String? ?? '',
      admins: stringList(d['admins']),
      members: stringList(d['members']),
      isPublic: d['isPublic'] == true,
    );
  }
}

@immutable
class Channel {
  const Channel(this.id, this.name, this.announcement);
  final String id;
  final String name;
  final bool announcement;
}

@immutable
class ChannelMessage {
  const ChannelMessage({
    required this.id,
    required this.senderId,
    required this.text,
    required this.createdAt,
    this.mediaId,
    this.reactions = const {},
  });

  final String id;
  final String senderId;
  final String text;
  final DateTime createdAt;
  final String? mediaId;
  final Map<String, String> reactions;
}
