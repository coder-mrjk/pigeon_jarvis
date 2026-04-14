// PIGEON™ — Group & Community Invitation Model

enum InvitationType { group, community }
enum InvitationStatus { pending, accepted, declined }

class GroupInvitation {
  final String id;
  final String? groupId;       // Set for group invitations
  final String? communityId;   // Set for community invitations
  final InvitationType type;
  final String fromUserId;
  final String toUserId;
  final String groupName;
  final String groupAvatarValue;
  final InvitationStatus status;
  final DateTime createdAt;

  const GroupInvitation({
    required this.id,
    this.groupId,
    this.communityId,
    required this.type,
    required this.fromUserId,
    required this.toUserId,
    required this.groupName,
    this.groupAvatarValue = '👥',
    this.status = InvitationStatus.pending,
    required this.createdAt,
  });

  factory GroupInvitation.fromJson(Map<String, dynamic> json, String id) {
    return GroupInvitation(
      id: id,
      groupId: json['groupId'] as String?,
      communityId: json['communityId'] as String?,
      type: InvitationType.values.firstWhere(
        (e) => e.name == (json['type'] as String?),
        orElse: () => InvitationType.group,
      ),
      fromUserId: json['fromUserId'] as String? ?? '',
      toUserId: json['toUserId'] as String? ?? '',
      groupName: json['groupName'] as String? ?? '',
      groupAvatarValue: json['groupAvatarValue'] as String? ?? '👥',
      status: InvitationStatus.values.firstWhere(
        (e) => e.name == (json['status'] as String?),
        orElse: () => InvitationStatus.pending,
      ),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'].toString())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'groupId': groupId,
      'communityId': communityId,
      'type': type.name,
      'fromUserId': fromUserId,
      'toUserId': toUserId,
      'groupName': groupName,
      'groupAvatarValue': groupAvatarValue,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
