// PIGEON™ — Chat & Message Data Models

enum MessageType { text, ai, system }
enum DeliveryStatus { sending, sent, delivered, read }
enum MessagePriority { normal, urgent }

class Chat {
  final String id;
  final String type; // "direct" | "group" | "community_group"
  final List<String> members;
  final DateTime createdAt;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final String? lastMessageSenderId;
  final List<String> pinnedMessages;
  final Map<String, int> unreadCounts; // map of userId -> unread count
  final Map<String, bool> typing; // map of userId -> typing status
  final bool isMuted;
  final bool isArchived;
  
  // WhatsApp-style Community / Role logic
  final String? parentCommunityId;
  final bool isAnnouncement;
  final Map<String, String> memberRoles; // userId -> 'creator' | 'admin' | 'member'

  // Group display metadata (for group/community chats)
  final String? groupName;
  final String? groupAvatarValue;
  final String? groupDescription;
  final String? groupId; // References groups collection

  const Chat({
    required this.id,
    this.type = 'direct',
    required this.members,
    required this.createdAt,
    this.lastMessage,
    this.lastMessageAt,
    this.lastMessageSenderId,
    this.pinnedMessages = const [],
    this.unreadCounts = const {},
    this.typing = const {},
    this.isMuted = false,
    this.isArchived = false,
    this.parentCommunityId,
    this.isAnnouncement = false,
    this.memberRoles = const {},
    this.groupName,
    this.groupAvatarValue,
    this.groupDescription,
    this.groupId,
  });

  factory Chat.fromJson(Map<String, dynamic> json) {
    return Chat(
      id: json['id'] as String? ?? '',
      type: json['type'] as String? ?? 'direct',
      members: (json['members'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      createdAt: json['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch((json['createdAt'] as num).toInt())
          : DateTime.now(),
      lastMessage: json['lastMessage'] as String?,
      lastMessageAt: json['lastMessageAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch((json['lastMessageAt'] as num).toInt())
          : null,
      lastMessageSenderId: json['lastMessageSenderId'] as String?,
      pinnedMessages: (json['pinnedMessages'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      unreadCounts: (json['unreadCounts'] as Map<dynamic, dynamic>?)?.map((k, v) => MapEntry(k.toString(), v as int)) ?? {},
      typing: (json['typing'] as Map<dynamic, dynamic>?)?.map((k, v) => MapEntry(k.toString(), v == true)) ?? {},
      isMuted: json['isMuted'] as bool? ?? false,
      isArchived: json['isArchived'] as bool? ?? false,
      parentCommunityId: json['parentCommunityId'] as String?,
      isAnnouncement: json['isAnnouncement'] as bool? ?? false,
      memberRoles: (json['memberRoles'] as Map<dynamic, dynamic>?)?.map((k, v) => MapEntry(k.toString(), v.toString())) ?? {},
      groupName: json['groupName'] as String?,
      groupAvatarValue: json['groupAvatarValue'] as String?,
      groupDescription: json['groupDescription'] as String?,
      groupId: json['groupId'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'members': members,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'lastMessage': lastMessage,
      'lastMessageAt': lastMessageAt?.millisecondsSinceEpoch,
      'lastMessageSenderId': lastMessageSenderId,
      'pinnedMessages': pinnedMessages,
      'unreadCounts': unreadCounts,
      'typing': typing,
      'isMuted': isMuted,
      'isArchived': isArchived,
      'parentCommunityId': parentCommunityId,
      'isAnnouncement': isAnnouncement,
      'memberRoles': memberRoles,
      'groupName': groupName,
      'groupAvatarValue': groupAvatarValue,
      'groupDescription': groupDescription,
      'groupId': groupId,
    };
  }
}

class Message {
  final String id;
  final String chatId;
  final String senderId;
  final MessageType messageType;
  final String content;
  final DateTime timestamp;
  final DateTime? editedAt;
  final bool isDeleted;
  final String? replyToMessageId;
  final String? replyToContent;
  final String? replyToSenderName;
  final Map<String, List<String>> reactions; // emoji → [userIds]
  final DeliveryStatus deliveryStatus;
  final bool isPinned;
  final List<String> starredBy;
  final bool isAIMessage;
  final String? aiProvider;
  final MessagePriority priority;
  final String? linkPreviewUrl;
  final String? linkPreviewTitle;

  bool get isEncrypted => content.startsWith('E2E::');

  const Message({
    required this.id,
    required this.chatId,
    required this.senderId,
    this.messageType = MessageType.text,
    required this.content,
    required this.timestamp,
    this.editedAt,
    this.isDeleted = false,
    this.replyToMessageId,
    this.replyToContent,
    this.replyToSenderName,
    this.reactions = const {},
    this.deliveryStatus = DeliveryStatus.sent,
    this.isPinned = false,
    this.starredBy = const [],
    this.isAIMessage = false,
    this.aiProvider,
    this.priority = MessagePriority.normal,
    this.linkPreviewUrl,
    this.linkPreviewTitle,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    Map<String, List<String>> parsedReactions = {};
    if (json['reactions'] != null) {
      final map = json['reactions'] as Map<dynamic, dynamic>;
      map.forEach((key, value) {
        if (value is List) {
          parsedReactions[key.toString()] = value.map((e) => e.toString()).toList();
        }
      });
    }

    return Message(
      id: json['id'] as String? ?? '',
      chatId: json['chatId'] as String? ?? '',
      senderId: json['senderId'] as String? ?? '',
      messageType: MessageType.values.firstWhere(
        (e) => e.name == (json['messageType'] as String?),
        orElse: () => MessageType.text,
      ),
      content: json['content'] as String? ?? '',
      timestamp: json['timestamp'] != null
          ? DateTime.fromMillisecondsSinceEpoch((json['timestamp'] as num).toInt())
          : DateTime.now(),
      editedAt: json['editedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch((json['editedAt'] as num).toInt())
          : null,
      isDeleted: json['isDeleted'] as bool? ?? false,
      replyToMessageId: json['replyToMessageId'] as String?,
      replyToContent: json['replyToContent'] as String?,
      replyToSenderName: json['replyToSenderName'] as String?,
      reactions: parsedReactions,
      deliveryStatus: DeliveryStatus.values.firstWhere(
        (e) => e.name == (json['deliveryStatus'] as String?),
        orElse: () => DeliveryStatus.sent,
      ),
      isPinned: json['isPinned'] as bool? ?? false,
      starredBy: (json['starredBy'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      isAIMessage: json['isAIMessage'] as bool? ?? false,
      aiProvider: json['aiProvider'] as String?,
      priority: MessagePriority.values.firstWhere(
        (e) => e.name == (json['priority'] as String?),
        orElse: () => MessagePriority.normal,
      ),
      linkPreviewUrl: json['linkPreviewUrl'] as String?,
      linkPreviewTitle: json['linkPreviewTitle'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'chatId': chatId,
      'senderId': senderId,
      'messageType': messageType.name,
      'content': content,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'editedAt': editedAt?.millisecondsSinceEpoch,
      'isDeleted': isDeleted,
      'replyToMessageId': replyToMessageId,
      'replyToContent': replyToContent,
      'replyToSenderName': replyToSenderName,
      'reactions': reactions,
      'deliveryStatus': deliveryStatus.name,
      'isPinned': isPinned,
      'starredBy': starredBy,
      'isAIMessage': isAIMessage,
      'aiProvider': aiProvider,
      'priority': priority.name,
      'linkPreviewUrl': linkPreviewUrl,
      'linkPreviewTitle': linkPreviewTitle,
    };
  }
}
