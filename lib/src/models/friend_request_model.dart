// PIGEON™ — Follow Request Model
// Tracks follow requests for private accounts (Instagram-style)

class FollowRequest {
  final String id;
  final String fromUserId;
  final String toUserId;
  final String status; // "pending" | "accepted" | "declined"
  final DateTime createdAt;

  const FollowRequest({
    required this.id,
    required this.fromUserId,
    required this.toUserId,
    required this.status,
    required this.createdAt,
  });

  bool get isPending => status == 'pending';
  bool get isAccepted => status == 'accepted';
  bool get isDeclined => status == 'declined';

  factory FollowRequest.fromJson(Map<String, dynamic> json, String id) {
    return FollowRequest(
      id: id,
      fromUserId: json['fromUserId'] as String? ?? '',
      toUserId: json['toUserId'] as String? ?? '',
      status: json['status'] as String? ?? 'pending',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'].toString())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fromUserId': fromUserId,
      'toUserId': toUserId,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
