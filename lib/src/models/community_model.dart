// PIGEON™ — Community & Channel Data Models

class Community {
  final String id;
  final String communityName;
  final String description;
  final List<String> rules;
  final String ownerId;          // Creator — 👑 badge, full access
  final List<String> admins;     // Up to 5 — ⚡ badge
  final List<String> moderators;
  final List<String> members;
  final List<String> invitedMembers;   // Pending invitations
  final List<String> joinRequests;     // Pending join requests (private only)
  final bool isPublic;                 // Public = searchable & instant join; Private = request required
  final String? inviteLink;
  final DateTime createdAt;
  final List<String> categories;
  final int memberCount;
  final int maxMembers;          // Default 15
  final int maxAdmins;           // Hard limit: 5
  final int maxNestedGroups;     // Hard limit: 5
  final DateTime? lastActivityAt;
  final String avatarEmoji;
  final String accentColor;
  final String? generalGroupId;        // Auto-created General group ID
  final List<String> nestedGroupIds;   // Sub-group IDs (max 5)

  const Community({
    required this.id,
    required this.communityName,
    this.description = '',
    this.rules = const [],
    required this.ownerId,
    this.admins = const [],
    this.moderators = const [],
    this.members = const [],
    this.invitedMembers = const [],
    this.joinRequests = const [],
    this.isPublic = true,
    this.inviteLink,
    required this.createdAt,
    this.categories = const [],
    this.memberCount = 0,
    this.maxMembers = 15,
    this.maxAdmins = 5,
    this.maxNestedGroups = 5,
    this.lastActivityAt,
    this.avatarEmoji = '🏘️',
    this.accentColor = '#7C5CFF',
    this.generalGroupId,
    this.nestedGroupIds = const [],
  });

  bool isAdmin(String userId) => admins.contains(userId) || userId == ownerId;
  bool isMember(String userId) => members.contains(userId);
  bool hasPendingRequest(String userId) => joinRequests.contains(userId);

  factory Community.fromJson(Map<String, dynamic> json, String id) {
    return Community(
      id: id,
      communityName: json['communityName'] as String? ?? '',
      description: json['description'] as String? ?? '',
      rules: (json['rules'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      ownerId: json['ownerId'] as String? ?? '',
      admins: (json['admins'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      moderators: (json['moderators'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      members: (json['members'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      invitedMembers: (json['invitedMembers'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      joinRequests: (json['joinRequests'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      isPublic: json['isPublic'] as bool? ?? true,
      inviteLink: json['inviteLink'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'].toString())
          : DateTime.now(),
      categories: (json['categories'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      memberCount: json['memberCount'] as int? ?? 0,
      maxMembers: json['maxMembers'] as int? ?? 15,
      maxAdmins: json['maxAdmins'] as int? ?? 5,
      maxNestedGroups: json['maxNestedGroups'] as int? ?? 5,
      lastActivityAt: json['lastActivityAt'] != null
          ? DateTime.parse(json['lastActivityAt'].toString())
          : null,
      avatarEmoji: json['avatarEmoji'] as String? ?? '🏘️',
      accentColor: json['accentColor'] as String? ?? '#7C5CFF',
      generalGroupId: json['generalGroupId'] as String?,
      nestedGroupIds: (json['nestedGroupIds'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'communityName': communityName,
      'description': description,
      'rules': rules,
      'ownerId': ownerId,
      'admins': admins,
      'moderators': moderators,
      'members': members,
      'invitedMembers': invitedMembers,
      'joinRequests': joinRequests,
      'isPublic': isPublic,
      'inviteLink': inviteLink,
      'createdAt': createdAt.toIso8601String(),
      'categories': categories,
      'memberCount': memberCount,
      'maxMembers': maxMembers,
      'maxAdmins': maxAdmins,
      'maxNestedGroups': maxNestedGroups,
      if (lastActivityAt != null) 'lastActivityAt': lastActivityAt!.toIso8601String(),
      'avatarEmoji': avatarEmoji,
      'accentColor': accentColor,
      'generalGroupId': generalGroupId,
      'nestedGroupIds': nestedGroupIds,
    };
  }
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
