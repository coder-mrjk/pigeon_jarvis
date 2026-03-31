// PIGEON™ — Community & Channel Data Models

class Community {
  final String id;
  final String communityName;
  final String description;
  final List<String> rules;
  final String ownerId;
  final List<String> admins;
  final List<String> moderators;
  final List<String> members;
  final bool isPublic;
  final String? inviteLink;
  final DateTime createdAt;
  final List<String> categories;
  final int memberCount;
  final DateTime? lastActivityAt;
  final String avatarEmoji;
  final String accentColor;

  const Community({
    required this.id,
    required this.communityName,
    this.description = '',
    this.rules = const [],
    required this.ownerId,
    this.admins = const [],
    this.moderators = const [],
    this.members = const [],
    this.isPublic = true,
    this.inviteLink,
    required this.createdAt,
    this.categories = const [],
    this.memberCount = 0,
    this.lastActivityAt,
    this.avatarEmoji = '🏘️',
    this.accentColor = '#7C5CFF',
  });
}

class Channel {
  final String id;
  final String communityId;
  final String channelName;
  final String description;
  final String category;
  final bool isAnnouncement;
  final DateTime createdAt;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final Map<String, int> unreadCounts;

  const Channel({
    required this.id,
    required this.communityId,
    required this.channelName,
    this.description = '',
    this.category = 'General',
    this.isAnnouncement = false,
    required this.createdAt,
    this.lastMessage,
    this.lastMessageAt,
    this.unreadCounts = const {},
  });
}
