// PIGEON™ — Group Data Model

class Group {
  final String id;
  final String groupName;
  final String description;
  final String avatarType; // "emoji" | "initials" | "color"
  final String avatarValue;
  final String ownerId;       // Creator (has permanent full access + 👑 badge)
  final List<String> admins;  // Up to 5 admins (⚡ badge)
  final List<String> members; // All members including creator & admins
  final List<String> invitedMembers; // Pending invite user IDs
  final List<String> bannedMembers;
  final DateTime createdAt;
  final String? inviteLink;
  final bool inviteLinkActive;
  final int maxMembers;       // Default 10 for groups
  final int maxAdmins;        // Hard limit: 5
  final List<String> tags;
  final bool joinRequestsEnabled;
  final List<String> joinRequests;
  final int slowModeSeconds;
  final bool isLocked;
  final GroupPermissions permissions;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final int memberCount;
  final String? communityId;  // If set, this is a nested group inside a community
  final String? chatId;       // Associated chat document ID
  final bool isGeneralGroup;  // True for the auto-created General group in communities

  const Group({
    required this.id,
    required this.groupName,
    this.description = '',
    this.avatarType = 'emoji',
    this.avatarValue = '👥',
    required this.ownerId,
    this.admins = const [],
    this.members = const [],
    this.invitedMembers = const [],
    this.bannedMembers = const [],
    required this.createdAt,
    this.inviteLink,
    this.inviteLinkActive = false,
    this.maxMembers = 10,
    this.maxAdmins = 5,
    this.tags = const [],
    this.joinRequestsEnabled = false,
    this.joinRequests = const [],
    this.slowModeSeconds = 0,
    this.isLocked = false,
    this.permissions = const GroupPermissions(),
    this.lastMessage,
    this.lastMessageAt,
    this.memberCount = 0,
    this.communityId,
    this.chatId,
    this.isGeneralGroup = false,
  });

  bool get isCreator => true; // Check via ownerId
  bool isAdmin(String userId) => admins.contains(userId) || userId == ownerId;
  bool isMember(String userId) => members.contains(userId);
  bool hasInvited(String userId) => invitedMembers.contains(userId);

  factory Group.fromJson(Map<String, dynamic> json, String id) {
    return Group(
      id: id,
      groupName: json['groupName'] as String? ?? '',
      description: json['description'] as String? ?? '',
      avatarType: json['avatarType'] as String? ?? 'emoji',
      avatarValue: json['avatarValue'] as String? ?? '👥',
      ownerId: json['ownerId'] as String? ?? '',
      admins: (json['admins'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      members: (json['members'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      invitedMembers: (json['invitedMembers'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      bannedMembers: (json['bannedMembers'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'].toString())
          : DateTime.now(),
      inviteLink: json['inviteLink'] as String?,
      inviteLinkActive: json['inviteLinkActive'] as bool? ?? false,
      maxMembers: json['maxMembers'] as int? ?? 10,
      maxAdmins: json['maxAdmins'] as int? ?? 5,
      tags: (json['tags'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      joinRequestsEnabled: json['joinRequestsEnabled'] as bool? ?? false,
      joinRequests: (json['joinRequests'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      slowModeSeconds: json['slowModeSeconds'] as int? ?? 0,
      isLocked: json['isLocked'] as bool? ?? false,
      permissions: json['permissions'] != null
          ? GroupPermissions.fromJson(json['permissions'] as Map<String, dynamic>)
          : const GroupPermissions(),
      lastMessage: json['lastMessage'] as String?,
      lastMessageAt: json['lastMessageAt'] != null
          ? DateTime.parse(json['lastMessageAt'].toString())
          : null,
      memberCount: json['memberCount'] as int? ?? 0,
      communityId: json['communityId'] as String?,
      chatId: json['chatId'] as String?,
      isGeneralGroup: json['isGeneralGroup'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'groupName': groupName,
      'description': description,
      'avatarType': avatarType,
      'avatarValue': avatarValue,
      'ownerId': ownerId,
      'admins': admins,
      'members': members,
      'invitedMembers': invitedMembers,
      'bannedMembers': bannedMembers,
      'createdAt': createdAt.toIso8601String(),
      'inviteLink': inviteLink,
      'inviteLinkActive': inviteLinkActive,
      'maxMembers': maxMembers,
      'maxAdmins': maxAdmins,
      'tags': tags,
      'joinRequestsEnabled': joinRequestsEnabled,
      'joinRequests': joinRequests,
      'slowModeSeconds': slowModeSeconds,
      'isLocked': isLocked,
      'permissions': permissions.toJson(),
      'lastMessage': lastMessage,
      if (lastMessageAt != null) 'lastMessageAt': lastMessageAt!.toIso8601String(),
      'memberCount': memberCount,
      'communityId': communityId,
      'chatId': chatId,
      'isGeneralGroup': isGeneralGroup,
    };
  }

  Group copyWith({
    String? groupName,
    String? description,
    String? avatarValue,
    List<String>? admins,
    List<String>? members,
    List<String>? invitedMembers,
    String? lastMessage,
    DateTime? lastMessageAt,
    int? memberCount,
  }) {
    return Group(
      id: id,
      groupName: groupName ?? this.groupName,
      description: description ?? this.description,
      avatarType: avatarType,
      avatarValue: avatarValue ?? this.avatarValue,
      ownerId: ownerId,
      admins: admins ?? this.admins,
      members: members ?? this.members,
      invitedMembers: invitedMembers ?? this.invitedMembers,
      bannedMembers: bannedMembers,
      createdAt: createdAt,
      inviteLink: inviteLink,
      inviteLinkActive: inviteLinkActive,
      maxMembers: maxMembers,
      maxAdmins: maxAdmins,
      tags: tags,
      joinRequestsEnabled: joinRequestsEnabled,
      joinRequests: joinRequests,
      slowModeSeconds: slowModeSeconds,
      isLocked: isLocked,
      permissions: permissions,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      memberCount: memberCount ?? this.memberCount,
      communityId: communityId,
      chatId: chatId,
      isGeneralGroup: isGeneralGroup,
    );
  }
}

class GroupPermissions {
  final String whoCanSend;
  final String whoCanAddMembers;
  final String whoCanEditInfo;
  final String whoCanPin;
  final String whoCanDelete;

  const GroupPermissions({
    this.whoCanSend = 'everyone',
    this.whoCanAddMembers = 'admins',
    this.whoCanEditInfo = 'admins',
    this.whoCanPin = 'admins',
    this.whoCanDelete = 'admins',
  });

  factory GroupPermissions.fromJson(Map<String, dynamic> json) {
    return GroupPermissions(
      whoCanSend: json['whoCanSend'] as String? ?? 'everyone',
      whoCanAddMembers: json['whoCanAddMembers'] as String? ?? 'admins',
      whoCanEditInfo: json['whoCanEditInfo'] as String? ?? 'admins',
      whoCanPin: json['whoCanPin'] as String? ?? 'admins',
      whoCanDelete: json['whoCanDelete'] as String? ?? 'admins',
    );
  }

  Map<String, dynamic> toJson() => {
    'whoCanSend': whoCanSend,
    'whoCanAddMembers': whoCanAddMembers,
    'whoCanEditInfo': whoCanEditInfo,
    'whoCanPin': whoCanPin,
    'whoCanDelete': whoCanDelete,
  };
}
