// PIGEON™ — Group Data Model

class Group {
  final String id;
  final String groupName;
  final String description;
  final String avatarType; // "emoji" | "initials" | "color"
  final String avatarValue;
  final String ownerId;
  final List<String> admins;
  final List<String> members;
  final List<String> bannedMembers;
  final DateTime createdAt;
  final String? inviteLink;
  final bool inviteLinkActive;
  final int maxMembers;
  final List<String> tags;
  final bool joinRequestsEnabled;
  final List<String> joinRequests;
  final int slowModeSeconds;
  final bool isLocked;
  final GroupPermissions permissions;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final int memberCount;

  const Group({
    required this.id,
    required this.groupName,
    this.description = '',
    this.avatarType = 'emoji',
    this.avatarValue = '👥',
    required this.ownerId,
    this.admins = const [],
    this.members = const [],
    this.bannedMembers = const [],
    required this.createdAt,
    this.inviteLink,
    this.inviteLinkActive = false,
    this.maxMembers = 256,
    this.tags = const [],
    this.joinRequestsEnabled = false,
    this.joinRequests = const [],
    this.slowModeSeconds = 0,
    this.isLocked = false,
    this.permissions = const GroupPermissions(),
    this.lastMessage,
    this.lastMessageAt,
    this.memberCount = 0,
  });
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
}
