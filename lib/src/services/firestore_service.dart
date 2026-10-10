import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/chat_model.dart';
import '../models/group_model.dart';
import '../models/community_model.dart';
import '../models/group_invitation_model.dart';
import 'e2e_encryption_service.dart';

/// PIGEON™ — Firestore Service
/// Handles all Firestore operations: chats, messages, groups, communities, invitations.
class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ─── Collection References ──────────────────────────────────
  CollectionReference get _chats => _db.collection('chats');
  CollectionReference get _groups => _db.collection('groups');
  CollectionReference get _communities => _db.collection('communities');
  CollectionReference get _invitations => _db.collection('group_invitations');
  CollectionReference get _users => _db.collection('users');
  CollectionReference get _notifications => _db.collection('notifications');

  // ═══════════════════════════════════════════════════════════
  // CHATS
  // ═══════════════════════════════════════════════════════════

  Stream<List<Chat>> getUserChatsStream(String userId) {
    return _chats
        .where('type', isEqualTo: 'direct')
        .where('members', arrayContains: userId)
        .snapshots()
        .map((snapshot) {
          final chats = snapshot.docs
              .map((doc) {
                final data = doc.data() as Map<String, dynamic>;
                var lastMsg = data['lastMessage'] as String?;
                if (lastMsg != null && PigeonE2EService.instance.isEncrypted(lastMsg)) {
                  final key = PigeonE2EService.instance.deriveGroupChatKey(doc.id);
                  lastMsg = PigeonE2EService.instance.decrypt(cipherText: lastMsg, key: key);
                  data['lastMessage'] = lastMsg;
                }
                return Chat.fromJson({'id': doc.id, ...data});
              })
              .toList();
          chats.sort((a, b) {
            final aTime = a.lastMessageAt?.millisecondsSinceEpoch ?? 0;
            final bTime = b.lastMessageAt?.millisecondsSinceEpoch ?? 0;
            return bTime.compareTo(aTime);
          });
          return chats;
        });
  }

  /// Create a new 1:1 chat or return existing
  Future<Chat> createOrGetDirectChat(String currentUserId, String partnerId) async {
    final snapshot = await _chats
        .where('type', isEqualTo: 'direct')
        .where('members', arrayContains: currentUserId)
        .get();

    for (var doc in snapshot.docs) {
      final data = doc.data() as Map<String, dynamic>?;
      if (data == null) continue;
      final members = List<String>.from(data['members'] ?? []);
      if (members.contains(partnerId)) {
        return Chat.fromJson({'id': doc.id, ...data});
      }
    }

    final newChatRef = _chats.doc();
    final newChat = Chat(
      id: newChatRef.id,
      type: 'direct',
      members: [currentUserId, partnerId],
      createdAt: DateTime.now(),
      unreadCounts: const {},
      isMuted: false,
      isArchived: false,
    );

    await newChatRef.set(newChat.toJson());
    return newChat;
  }

  Stream<Chat?> getChatStream(String chatId) {
    return _chats.doc(chatId).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return Chat.fromJson({'id': doc.id, ...(doc.data() as Map<String, dynamic>)});
    });
  }

  Future<String> createNoteReplyChat({
    required String currentUserId,
    required String targetUserId,
    required String targetUserDisplayName,
    required String noteText,
    required String replyText,
  }) async {
    final chat = await createOrGetDirectChat(currentUserId, targetUserId);
    final content = 'Replying to your note: "$noteText"\n\n$replyText';
    final newMessage = Message(
      id: '',
      chatId: chat.id,
      senderId: currentUserId,
      content: content,
      timestamp: DateTime.now(),
      deliveryStatus: DeliveryStatus.sent,
    );
    await sendMessage(newMessage);
    return chat.id;
  }

  // ═══════════════════════════════════════════════════════════
  // MESSAGES
  // ═══════════════════════════════════════════════════════════

  Stream<List<Message>> getChatMessagesStream(String chatId) {
    return _chats
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) {
              final data = doc.data();
              var content = data['content'] as String? ?? '';
              if (PigeonE2EService.instance.isEncrypted(content)) {
                final key = PigeonE2EService.instance.deriveGroupChatKey(chatId);
                content = PigeonE2EService.instance.decrypt(cipherText: content, key: key);
              }
              return Message.fromJson({'id': doc.id, ...data, 'content': content});
            })
            .toList());
  }

  Future<void> sendMessage(Message message) async {
    final chatRef = _chats.doc(message.chatId);
    final chatDoc = await chatRef.get();
    if (!chatDoc.exists || chatDoc.data() == null) return;

    final chat = Chat.fromJson({'id': chatDoc.id, ...(chatDoc.data() as Map<String, dynamic>)});
    final messageRef = chatRef.collection('messages').doc(message.id.isEmpty ? null : message.id);
    final batch = _db.batch();

    // 🔒 Encrypt outgoing message content with AES-256-CBC
    final roomKey = PigeonE2EService.instance.deriveGroupChatKey(message.chatId);
    final encryptedContent = PigeonE2EService.instance.encrypt(
      plainText: message.content,
      key: roomKey,
    );

    final msgData = message.toJson();
    if (message.id.isEmpty) msgData['id'] = messageRef.id;
    msgData['content'] = encryptedContent;
    batch.set(messageRef, msgData);

    final Map<String, dynamic> unreadUpdates = {};
    for (final memberId in chat.members) {
      if (memberId != message.senderId) {
        unreadUpdates['unreadCounts.$memberId'] = FieldValue.increment(1);
      }
    }

    batch.update(chatRef, {
      'lastMessage': encryptedContent,
      'lastMessageAt': message.timestamp.millisecondsSinceEpoch,
      'lastMessageSenderId': message.senderId,
      ...unreadUpdates,
    });

    await batch.commit();
  }

  /// Send a system message (join/leave events — centered muted text in UI)
  Future<void> sendSystemMessage(String chatId, String text) async {
    final chatRef = _chats.doc(chatId);
    final messageRef = chatRef.collection('messages').doc();
    final now = DateTime.now();

    await messageRef.set({
      'id': messageRef.id,
      'chatId': chatId,
      'senderId': 'system',
      'content': text,
      'timestamp': now.millisecondsSinceEpoch,
      'messageType': 'system',
      'isDeleted': false,
      'reactions': {},
      'deliveryStatus': 'sent',
      'isPinned': false,
      'starredBy': [],
      'isAIMessage': false,
      'priority': 'normal',
    });

    await chatRef.update({
      'lastMessageAt': now.millisecondsSinceEpoch,
    });
  }

  Future<void> markChatAsRead(String chatId, String userId) async {
    await _chats.doc(chatId).update({'unreadCounts.$userId': 0});

    final messagesSnapshot = await _chats
        .doc(chatId)
        .collection('messages')
        .where('senderId', isNotEqualTo: userId)
        .get();

    final batch = _db.batch();
    int batchCount = 0;
    for (final doc in messagesSnapshot.docs) {
      final data = doc.data();
      final status = data['deliveryStatus'] as String?;
      if (status != 'read') {
        batch.update(doc.reference, {'deliveryStatus': 'read'});
        batchCount++;
      }
      if (batchCount >= 499) break;
    }
    if (batchCount > 0) await batch.commit();
  }

  Future<void> setTyping(String chatId, String userId) async {
    await _chats.doc(chatId).update({'typing.$userId': true});
  }

  Future<void> clearTyping(String chatId, String userId) async {
    await _chats.doc(chatId).update({'typing.$userId': false});
  }

  Future<void> toggleReaction(String chatId, String messageId, String emoji, String userId) async {
    final msgRef = _chats.doc(chatId).collection('messages').doc(messageId);
    final doc = await msgRef.get();
    if (!doc.exists || doc.data() == null) return;

    final data = doc.data()!;
    final reactions = Map<String, dynamic>.from(data['reactions'] ?? {});
    final users = List<String>.from(reactions[emoji] ?? []);

    if (users.contains(userId)) {
      users.remove(userId);
      if (users.isEmpty) {
        reactions.remove(emoji);
      } else {
        reactions[emoji] = users;
      }
    } else {
      users.add(userId);
      reactions[emoji] = users;
    }

    await msgRef.update({'reactions': reactions});
  }

  Future<void> deleteMessage(String chatId, String messageId) async {
    await _chats.doc(chatId).collection('messages').doc(messageId).delete();
  }

  Future<void> deleteChat(String chatId) async {
    final chatRef = _chats.doc(chatId);
    final messagesSnapshot = await chatRef.collection('messages').get();
    final batch = _db.batch();
    int count = 0;
    for (final doc in messagesSnapshot.docs) {
      batch.delete(doc.reference);
      count++;
      if (count >= 499) { await batch.commit(); count = 0; }
    }
    if (count > 0) await batch.commit();
    await chatRef.delete();
  }

  Future<void> clearChatMessages(String chatId) async {
    final chatRef = _chats.doc(chatId);
    final messagesSnapshot = await chatRef.collection('messages').get();
    final batch = _db.batch();
    int count = 0;
    for (final doc in messagesSnapshot.docs) {
      batch.delete(doc.reference);
      count++;
      if (count >= 499) { await batch.commit(); count = 0; }
    }
    if (count > 0) await batch.commit();
    await chatRef.update({'lastMessage': null, 'lastMessageAt': null, 'lastMessageSenderId': null});
  }

  // ═══════════════════════════════════════════════════════════
  // GROUPS
  // ═══════════════════════════════════════════════════════════

  /// Create a new group chat. Validates 5-group limit per user.
  /// Returns error message string or null on success.
  Future<String?> createGroup({
    required String creatorId,
    required String groupName,
    required String description,
    required String avatarValue,
    required List<String> invitedUserIds,
    String? communityId, // Set if this is a nested community group
    bool isGeneralGroup = false, // True for the auto-created General group
  }) async {
    // Validate group name word count (max 15 words)
    final wordCount = groupName.trim().isEmpty ? 0 : groupName.trim().split(RegExp(r'\s+')).length;
    if (wordCount > 15) return 'Group name must be 15 words or fewer.';
    // Check creator's group limit
    final creatorDoc = await _users.doc(creatorId).get();
    if (creatorDoc.exists) {
      final data = creatorDoc.data() as Map<String, dynamic>;
      final existingGroups = List<String>.from(data['groupIds'] ?? []);
      if (existingGroups.length >= 5) {
        return 'You have reached the maximum of 5 groups. This limit will increase in upcoming updates!';
      }
    }

    // Create group doc
    final groupRef = _groups.doc();
    final chatRef = _chats.doc();
    final now = DateTime.now();
    final allMembers = [creatorId]; // Members start with just creator; invited users join upon acceptance

    final group = Group(
      id: groupRef.id,
      groupName: groupName,
      description: description,
      avatarValue: avatarValue,
      ownerId: creatorId,
      admins: const [],
      members: allMembers,
      invitedMembers: invitedUserIds,
      createdAt: now,
      memberCount: 1,
      communityId: communityId,
      chatId: chatRef.id,
      isGeneralGroup: isGeneralGroup,
    );

    final chat = Chat(
      id: chatRef.id,
      type: communityId != null ? 'community_group' : 'group',
      members: allMembers,
      createdAt: now,
      parentCommunityId: communityId,
      groupName: groupName,
      groupAvatarValue: avatarValue,
      groupDescription: description,
      groupId: groupRef.id,
      memberRoles: {creatorId: 'creator'},
    );

    final batch = _db.batch();
    batch.set(groupRef, group.toJson());
    batch.set(chatRef, chat.toJson());

    // Update creator's groupIds
    batch.update(_users.doc(creatorId), {
      'groupIds': FieldValue.arrayUnion([groupRef.id])
    });

    await batch.commit();

    // Send invitations to each invited user
    final creatorData = (await _users.doc(creatorId).get()).data() as Map<String, dynamic>?;
    final creatorName = creatorData?['displayName'] as String? ?? 'Someone';

    for (final userId in invitedUserIds) {
      await _sendGroupInvitation(
        groupId: groupRef.id,
        communityId: communityId,
        type: InvitationType.group,
        fromUserId: creatorId,
        fromUserName: creatorName,
        toUserId: userId,
        groupName: groupName,
        groupAvatarValue: avatarValue,
      );
    }

    return null; // Success
  }

  /// Create a new community. Validates 2-community limit per user.
  Future<String?> createCommunity({
    required String creatorId,
    required String communityName,
    required String description,
    required String avatarEmoji,
    required bool isPublic,
    required List<String> invitedUserIds,
  }) async {
    // Check creator's community limit
    final creatorDoc = await _users.doc(creatorId).get();
    if (creatorDoc.exists) {
      final data = creatorDoc.data() as Map<String, dynamic>;
      final existingCommunities = List<String>.from(data['communityIds'] ?? []);
      if (existingCommunities.length >= 2) {
        return 'You have reached the maximum of 2 communities. This limit will increase in upcoming updates!';
      }
    }

    final communityRef = _communities.doc();
    final now = DateTime.now();

    // First create the community doc
    final community = Community(
      id: communityRef.id,
      communityName: communityName,
      description: description,
      ownerId: creatorId,
      admins: const [],
      members: [creatorId],
      invitedMembers: invitedUserIds,
      isPublic: isPublic,
      createdAt: now,
      memberCount: 1,
      avatarEmoji: avatarEmoji,
    );

    await communityRef.set(community.toJson());

    // Update creator's communityIds
    await _users.doc(creatorId).update({
      'communityIds': FieldValue.arrayUnion([communityRef.id])
    });

    // Auto-create General group inside the community
    final generalGroupResult = await createGroup(
      creatorId: creatorId,
      groupName: '$communityName General',
      description: 'General discussion for all community members.',
      avatarValue: '💬',
      invitedUserIds: invitedUserIds,
      communityId: communityRef.id,
      isGeneralGroup: true,
    );

    if (generalGroupResult == null) {
      // Find the general group ID we just created and link it
      final generalGroupQuery = await _groups
          .where('communityId', isEqualTo: communityRef.id)
          .limit(1)
          .get();
      if (generalGroupQuery.docs.isNotEmpty) {
        final generalGroupId = generalGroupQuery.docs.first.id;
        await communityRef.update({
          'generalGroupId': generalGroupId,
          'nestedGroupIds': FieldValue.arrayUnion([generalGroupId]),
        });
      }
    }

    // Send community invitations
    final creatorData = (await _users.doc(creatorId).get()).data() as Map<String, dynamic>?;
    final creatorName = creatorData?['displayName'] as String? ?? 'Someone';

    for (final userId in invitedUserIds) {
      await _sendGroupInvitation(
        communityId: communityRef.id,
        type: InvitationType.community,
        fromUserId: creatorId,
        fromUserName: creatorName,
        toUserId: userId,
        groupName: communityName,
        groupAvatarValue: avatarEmoji,
      );
    }

    return null; // Success
  }

  /// Create a nested sub-group inside a community
  Future<String?> createNestedGroup({
    required String communityId,
    required String creatorId,
    required String groupName,
    required String avatarValue,
    required List<String> memberIds,
  }) async {
    // Check nested group limit
    final communityDoc = await _communities.doc(communityId).get();
    if (!communityDoc.exists) return 'Community not found.';
    final commData = communityDoc.data() as Map<String, dynamic>;
    final nestedIds = List<String>.from(commData['nestedGroupIds'] ?? []);
    if (nestedIds.length >= 5) {
      return 'Maximum of 5 nested groups per community reached. This limit will increase in upcoming updates!';
    }

    final result = await createGroup(
      creatorId: creatorId,
      groupName: groupName,
      description: '',
      avatarValue: avatarValue,
      invitedUserIds: memberIds,
      communityId: communityId,
    );

    if (result == null) {
      // Link to community
      final newGroupQuery = await _groups
          .where('communityId', isEqualTo: communityId)
          .where('groupName', isEqualTo: groupName)
          .limit(1)
          .get();
      if (newGroupQuery.docs.isNotEmpty) {
        await _communities.doc(communityId).update({
          'nestedGroupIds': FieldValue.arrayUnion([newGroupQuery.docs.first.id]),
        });
      }
    }

    return result;
  }

  Stream<List<Group>> streamUserGroups(String userId) {
    return _groups
        .where('members', arrayContains: userId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Group.fromJson(doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  Stream<List<Community>> streamUserCommunities(String userId) {
    return _communities
        .where('members', arrayContains: userId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Community.fromJson(doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  /// Get a single community by ID (for direct navigation).
  Future<Community?> getCommunityById(String communityId) async {
    final doc = await _communities.doc(communityId).get();
    if (!doc.exists) return null;
    return Community.fromJson(doc.data() as Map<String, dynamic>, doc.id);
  }

  /// Get all nested groups for a community (by their IDs stored in nestedGroupIds).
  Future<List<Group>> getNestedGroupsForCommunity(String communityId) async {
    final snapshot = await _groups.where('communityId', isEqualTo: communityId).get();
    return snapshot.docs
        .map((doc) => Group.fromJson(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  Future<List<Community>> searchPublicCommunities(String query) async {
    if (query.isEmpty) return [];
    final cleanQuery = query.toLowerCase().trim();
    final end = cleanQuery.substring(0, cleanQuery.length - 1) +
        String.fromCharCode(cleanQuery.codeUnitAt(cleanQuery.length - 1) + 1);
    final snapshot = await _communities
        .where('isPublic', isEqualTo: true)
        .where('communityName', isGreaterThanOrEqualTo: query)
        .where('communityName', isLessThan: end)
        .limit(20)
        .get();
    return snapshot.docs
        .map((doc) => Community.fromJson(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  /// Search all communities by name for discovery (both public and private are searchable).
  /// Public → instant join; Private → request approval required.
  Future<List<Community>> searchAllCommunities(String query) async {
    if (query.trim().isEmpty) return [];
    final snapshot = await _communities.get();
    final lowerQuery = query.toLowerCase().trim();
    return snapshot.docs
        .map((doc) => Community.fromJson(doc.data() as Map<String, dynamic>, doc.id))
        .where((c) => c.communityName.toLowerCase().contains(lowerQuery))
        .toList();
  }

  Future<void> updateGroupInfo(String groupId, Map<String, dynamic> data) async {
    final batch = _db.batch();
    batch.update(_groups.doc(groupId), data);
    // Also update the associated chat doc
    final groupDoc = await _groups.doc(groupId).get();
    if (groupDoc.exists) {
      final groupData = groupDoc.data() as Map<String, dynamic>;
      final chatId = groupData['chatId'] as String?;
      if (chatId != null) {
        final chatUpdates = <String, dynamic>{};
        if (data.containsKey('groupName')) chatUpdates['groupName'] = data['groupName'];
        if (data.containsKey('avatarValue')) chatUpdates['groupAvatarValue'] = data['avatarValue'];
        if (data.containsKey('description')) chatUpdates['groupDescription'] = data['description'];
        if (chatUpdates.isNotEmpty) batch.update(_chats.doc(chatId), chatUpdates);
      }
    }
    await batch.commit();
  }

  Future<String?> grantAdminRole(String groupId, String userId, String requestingUserId) async {
    final groupDoc = await _groups.doc(groupId).get();
    if (!groupDoc.exists) return 'Group not found.';
    final data = groupDoc.data() as Map<String, dynamic>;
    final ownerId = data['ownerId'] as String?;
    if (requestingUserId != ownerId) return 'Only the creator can grant admin access.';
    final admins = List<String>.from(data['admins'] ?? []);
    if (admins.length >= 5) return 'Maximum of 5 admins reached.';
    if (admins.contains(userId)) return 'User is already an admin.';

    final batch = _db.batch();
    batch.update(_groups.doc(groupId), {'admins': FieldValue.arrayUnion([userId])});
    // Update chat memberRoles
    final chatId = data['chatId'] as String?;
    if (chatId != null) {
      batch.update(_chats.doc(chatId), {'memberRoles.$userId': 'admin'});
    }
    await batch.commit();
    return null;
  }

  Future<String?> revokeAdminRole(String groupId, String userId, String requestingUserId) async {
    final groupDoc = await _groups.doc(groupId).get();
    if (!groupDoc.exists) return 'Group not found.';
    final data = groupDoc.data() as Map<String, dynamic>;
    final ownerId = data['ownerId'] as String?;
    if (requestingUserId != ownerId) return 'Only the creator can revoke admin access.';

    final batch = _db.batch();
    batch.update(_groups.doc(groupId), {'admins': FieldValue.arrayRemove([userId])});
    final chatId = data['chatId'] as String?;
    if (chatId != null) {
      batch.update(_chats.doc(chatId), {'memberRoles.$userId': 'member'});
    }
    await batch.commit();
    return null;
  }

  /// Creator-only: permanently delete a group, its chat, messages and member references
  Future<String?> deleteGroupPermanently(String groupId, String requestingUserId) async {
    final groupDoc = await _groups.doc(groupId).get();
    if (!groupDoc.exists) return 'Group not found.';
    final data = groupDoc.data() as Map<String, dynamic>;
    final ownerId = data['ownerId'] as String?;
    if (ownerId != requestingUserId) return 'Only the creator can delete this group.';

    final chatId = data['chatId'] as String?;
    final members = List<String>.from(data['members'] ?? []);
    final communityId = data['communityId'] as String?;

    final batch = _db.batch();

    // Remove groupId from each member's groupIds list
    for (final memberId in members) {
      batch.update(_users.doc(memberId), {
        'groupIds': FieldValue.arrayRemove([groupId]),
      });
    }

    // Delete all messages in the chat
    if (chatId != null) {
      final messages = await _chats.doc(chatId).collection('messages').get();
      for (final msg in messages.docs) {
        batch.delete(msg.reference);
      }
      batch.delete(_chats.doc(chatId));
    }

    // Remove from community's nestedGroupIds if it's a nested group
    if (communityId != null) {
      batch.update(_communities.doc(communityId), {
        'nestedGroupIds': FieldValue.arrayRemove([groupId]),
      });
    }

    // Delete group doc
    batch.delete(_groups.doc(groupId));

    await batch.commit();
    return null;
  }

  /// Admin/Creator: invite additional users to an existing group
  Future<String?> inviteUsersToGroup(
    String groupId,
    List<String> invitedUserIds,
    String inviterUserId,
  ) async {
    final groupDoc = await _groups.doc(groupId).get();
    if (!groupDoc.exists) return 'Group not found.';
    final data = groupDoc.data() as Map<String, dynamic>;
    final ownerId = data['ownerId'] as String?;
    final admins = List<String>.from(data['admins'] ?? []);
    if (inviterUserId != ownerId && !admins.contains(inviterUserId)) {
      return 'Only admins and the creator can add members.';
    }
    final currentMembers = List<String>.from(data['members'] ?? []);
    if (currentMembers.length + invitedUserIds.length > 10) {
      return 'Adding these members would exceed the 10-member limit. 📌 Limits increasing in upcoming updates!';
    }
    final groupName = data['groupName'] as String? ?? 'the group';
    final avatarValue = data['avatarValue'] as String? ?? '👥';
    final communityId = data['communityId'] as String?;
    final chatId = data['chatId'] as String?;
    
    List<String> communityMembers = [];
    if (communityId != null) {
      final commDoc = await _communities.doc(communityId).get();
      if (commDoc.exists) {
        final cData = commDoc.data() as Map<String, dynamic>?;
        communityMembers = List<String>.from(cData?['members'] ?? []);
      }
    }

    final inviterDoc = await _users.doc(inviterUserId).get();
    final inviterData = inviterDoc.data() as Map<String, dynamic>?;
    final inviterName = inviterData?['displayName'] as String? ?? 'Someone';

    for (final userId in invitedUserIds) {
      if (currentMembers.contains(userId)) continue;
      
      // If part of community, skip invitation and auto-join
      if (communityId != null && communityMembers.contains(userId)) {
        final batch = _db.batch();
        batch.update(_groups.doc(groupId), {
          'members': FieldValue.arrayUnion([userId]),
          'memberCount': FieldValue.increment(1),
        });
        if (chatId != null) {
          batch.update(_chats.doc(chatId), {
            'members': FieldValue.arrayUnion([userId]),
            'memberRoles.$userId': 'member',
          });
        }
        batch.update(_users.doc(userId), {
          'groupIds': FieldValue.arrayUnion([groupId])
        });
        await batch.commit();
        
        if (chatId != null) {
          final uDoc = await _users.doc(userId).get();
          final uData = uDoc.data() as Map<String, dynamic>?;
          final name = uData?['displayName'] as String? ?? 'Someone';
          await sendSystemMessage(chatId, '$name was added to the group');
        }
        continue;
      }

      await _sendGroupInvitation(
        groupId: groupId,
        type: InvitationType.group,
        fromUserId: inviterUserId,
        fromUserName: inviterName,
        toUserId: userId,
        groupName: groupName,
        groupAvatarValue: avatarValue,
      );
    }
    return null;
  }

  /// Admin/Creator: invite additional users to a community
  Future<String?> inviteUsersToCommunity(
    String communityId,
    List<String> invitedUserIds,
    String inviterUserId,
  ) async {
    final communityDoc = await _communities.doc(communityId).get();
    if (!communityDoc.exists) return 'Community not found.';
    final data = communityDoc.data() as Map<String, dynamic>;
    final ownerId = data['ownerId'] as String?;
    final admins = List<String>.from(data['admins'] ?? []);
    if (inviterUserId != ownerId && !admins.contains(inviterUserId)) {
      return 'Only admins and the creator can add members.';
    }
    final currentMembers = List<String>.from(data['members'] ?? []);
    if (currentMembers.length + invitedUserIds.length > 15) {
      return 'Adding these members would exceed the 15-member limit. 📌 Limits increasing in upcoming updates!';
    }
    final communityName = data['communityName'] as String? ?? 'the community';
    final avatarValue = data['avatarEmoji'] as String? ?? '🏘️';

    final inviterDoc = await _users.doc(inviterUserId).get();
    final inviterData = inviterDoc.data() as Map<String, dynamic>?;
    final inviterName = inviterData?['displayName'] as String? ?? 'Someone';

    for (final userId in invitedUserIds) {
      if (currentMembers.contains(userId)) continue;
      await _sendGroupInvitation(
        communityId: communityId,
        type: InvitationType.community,
        fromUserId: inviterUserId,
        fromUserName: inviterName,
        toUserId: userId,
        groupName: communityName,
        groupAvatarValue: avatarValue,
      );
    }
    return null;
  }

  Future<void> leaveGroup(String groupId, String userId) async {

    final groupDoc = await _groups.doc(groupId).get();
    if (!groupDoc.exists) return;
    final data = groupDoc.data() as Map<String, dynamic>;
    final chatId = data['chatId'] as String?;

    final batch = _db.batch();
    batch.update(_groups.doc(groupId), {
      'members': FieldValue.arrayRemove([userId]),
      'admins': FieldValue.arrayRemove([userId]),
      'memberCount': FieldValue.increment(-1),
    });
    if (chatId != null) {
      batch.update(_chats.doc(chatId), {
        'members': FieldValue.arrayRemove([userId]),
      });
    }
    batch.update(_users.doc(userId), {
      'groupIds': FieldValue.arrayRemove([groupId])
    });
    await batch.commit();

    // Send system message
    if (chatId != null) {
      final userDoc = await _users.doc(userId).get();
      final userData = userDoc.data() as Map<String, dynamic>?;
      final name = userData?['displayName'] as String? ?? 'Someone';
      await sendSystemMessage(chatId, '$name left the group');
    }
  }

  Future<void> leaveCommunity(String communityId, String userId) async {
    final communityDoc = await _communities.doc(communityId).get();
    if (!communityDoc.exists) return;
    final data = communityDoc.data() as Map<String, dynamic>;
    final nestedGroupIds = List<String>.from(data['nestedGroupIds'] ?? []);
    final generalGroupId = data['generalGroupId'] as String?;

    final batch = _db.batch();
    batch.update(_communities.doc(communityId), {
      'members': FieldValue.arrayRemove([userId]),
      'admins': FieldValue.arrayRemove([userId]),
      'memberCount': FieldValue.increment(-1),
    });
    batch.update(_users.doc(userId), {
      'communityIds': FieldValue.arrayRemove([communityId])
    });

    // Remove from all nested groups
    for (final groupId in nestedGroupIds) {
      batch.update(_groups.doc(groupId), {
        'members': FieldValue.arrayRemove([userId]),
        'admins': FieldValue.arrayRemove([userId]),
      });
      // Remove from chat
      final groupDoc = await _groups.doc(groupId).get();
      if (groupDoc.exists) {
        final gData = groupDoc.data() as Map<String, dynamic>;
        final chatId = gData['chatId'] as String?;
        if (chatId != null) {
          batch.update(_chats.doc(chatId), {'members': FieldValue.arrayRemove([userId])});
        }
        batch.update(_users.doc(userId), {'groupIds': FieldValue.arrayRemove([groupId])});
      }
    }

    await batch.commit();

    // Send system message in general group
    if (generalGroupId != null) {
      final genGroupDoc = await _groups.doc(generalGroupId).get();
      if (genGroupDoc.exists) {
        final gData = genGroupDoc.data() as Map<String, dynamic>;
        final chatId = gData['chatId'] as String?;
        if (chatId != null) {
          final userDoc = await _users.doc(userId).get();
          final userData = userDoc.data() as Map<String, dynamic>?;
          final name = userData?['displayName'] as String? ?? 'Someone';
          await sendSystemMessage(chatId, '$name left the community');
        }
      }
    }
  }

  Future<void> removeMemberFromCommunity(String communityId, String targetUserId, String requestingUserId) async {
    final communityDoc = await _communities.doc(communityId).get();
    if (!communityDoc.exists) return;
    final data = communityDoc.data() as Map<String, dynamic>;
    final admins = List<String>.from(data['admins'] ?? []);
    final ownerId = data['ownerId'] as String?;
    if (requestingUserId != ownerId && !admins.contains(requestingUserId)) return;

    await leaveCommunity(communityId, targetUserId);
  }

  Future<String?> deleteCommunityPermanently(String communityId, String requestingUserId) async {
    final communityDoc = await _communities.doc(communityId).get();
    if (!communityDoc.exists) return 'Community not found.';
    final data = communityDoc.data() as Map<String, dynamic>;
    final ownerId = data['ownerId'] as String?;
    if (ownerId != requestingUserId) return 'Only the creator can delete this community.';

    final nestedGroupIds = List<String>.from(data['nestedGroupIds'] ?? []);
    final members = List<String>.from(data['members'] ?? []);

    final batch = _db.batch();

    // Remove communityId from each member
    for (final memberId in members) {
      batch.update(_users.doc(memberId), {
        'communityIds': FieldValue.arrayRemove([communityId]),
      });
    }

    // Delete all nested groups explicitly
    for (final groupId in nestedGroupIds) {
      final gDoc = await _groups.doc(groupId).get();
      if (!gDoc.exists) continue;
      final gData = gDoc.data() as Map<String, dynamic>;
      final chatId = gData['chatId'] as String?;
      final groupMembers = List<String>.from(gData['members'] ?? []);
      
      // Remove groupId from members
      for (final mId in groupMembers) {
        batch.update(_users.doc(mId), {
          'groupIds': FieldValue.arrayRemove([groupId]),
        });
      }

      // Delete messages and chat
      if (chatId != null) {
        final messages = await _chats.doc(chatId).collection('messages').get();
        for (final msg in messages.docs) {
          batch.delete(msg.reference);
        }
        batch.delete(_chats.doc(chatId));
      }
      
      // Delete the group
      batch.delete(_groups.doc(groupId));
    }

    // Delete community doc
    batch.delete(_communities.doc(communityId));
    await batch.commit();

    return null;
  }

  Future<void> removeMemberFromGroup(String groupId, String targetUserId, String requestingUserId) async {
    final groupDoc = await _groups.doc(groupId).get();
    if (!groupDoc.exists) return;
    final data = groupDoc.data() as Map<String, dynamic>;
    final admins = List<String>.from(data['admins'] ?? []);
    final ownerId = data['ownerId'] as String?;
    if (requestingUserId != ownerId && !admins.contains(requestingUserId)) return;

    await leaveGroup(groupId, targetUserId);
  }

  // ═══════════════════════════════════════════════════════════
  // INVITATIONS
  // ═══════════════════════════════════════════════════════════

  Future<void> _sendGroupInvitation({
    String? groupId,
    String? communityId,
    required InvitationType type,
    required String fromUserId,
    required String fromUserName,
    required String toUserId,
    required String groupName,
    required String groupAvatarValue,
  }) async {
    // Check if already invited
    final existing = await _invitations
        .where('toUserId', isEqualTo: toUserId)
        .where('groupId', isEqualTo: groupId)
        .where('communityId', isEqualTo: communityId)
        .where('status', isEqualTo: 'pending')
        .limit(1)
        .get();
    if (existing.docs.isNotEmpty) return;

    final invitationRef = _invitations.doc();
    final invitation = GroupInvitation(
      id: invitationRef.id,
      groupId: groupId,
      communityId: communityId,
      type: type,
      fromUserId: fromUserId,
      toUserId: toUserId,
      groupName: groupName,
      groupAvatarValue: groupAvatarValue,
      status: InvitationStatus.pending,
      createdAt: DateTime.now(),
    );
    await invitationRef.set(invitation.toJson());

    // Also send a Firestore notification
    await _notifications.add({
      'toUserId': toUserId,
      'fromUserId': fromUserId,
      'type': type == InvitationType.community ? 'community_invite' : 'group_invite',
      'content': '$fromUserName invited you to join "$groupName"',
      'groupName': groupName,
      'invitationId': invitationRef.id,
      'isRead': false,
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  Stream<List<GroupInvitation>> streamGroupInvitations(String userId) {
    return _invitations
        .where('toUserId', isEqualTo: userId)
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => GroupInvitation.fromJson(doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  Future<String?> acceptGroupInvitation(String invitationId, String userId) async {
    final invitationDoc = await _invitations.doc(invitationId).get();
    if (!invitationDoc.exists) return 'Invitation not found.';
    final invData = invitationDoc.data() as Map<String, dynamic>;
    final groupId = invData['groupId'] as String?;
    final communityId = invData['communityId'] as String?;
    final type = invData['type'] as String?;
    // groupName available as invData['groupName'] if needed for notifications

    final batch = _db.batch();

    // Mark invitation as accepted
    batch.update(_invitations.doc(invitationId), {'status': 'accepted'});

    if (type == 'group') {
      if (groupId == null) return 'Invalid invitation.';

      // Check group limit
      final userDoc = await _users.doc(userId).get();
      if (userDoc.exists) {
        final userData = userDoc.data() as Map<String, dynamic>;
        final existingGroups = List<String>.from(userData['groupIds'] ?? []);
        if (existingGroups.length >= 5) {
          return 'You have reached the maximum of 5 groups. This limit will increase in upcoming updates!';
        }
      }

      final groupDoc = await _groups.doc(groupId).get();
      if (!groupDoc.exists) return 'Group not found.';
      final groupData = groupDoc.data() as Map<String, dynamic>;
      final chatId = groupData['chatId'] as String?;
      final members = List<String>.from(groupData['members'] ?? []);
      if (members.length >= 10 + 1) { // +1 for creator who is already in
        return 'This group has reached its maximum member limit.';
      }

      batch.update(_groups.doc(groupId), {
        'members': FieldValue.arrayUnion([userId]),
        'invitedMembers': FieldValue.arrayRemove([userId]),
        'memberCount': FieldValue.increment(1),
      });
      if (chatId != null) {
        batch.update(_chats.doc(chatId), {
          'members': FieldValue.arrayUnion([userId]),
          'memberRoles.$userId': 'member',
        });
      }
      batch.update(_users.doc(userId), {
        'groupIds': FieldValue.arrayUnion([groupId])
      });

      await batch.commit();

      // Send system message
      if (chatId != null) {
        final userDoc2 = await _users.doc(userId).get();
        final userData2 = userDoc2.data() as Map<String, dynamic>?;
        final name = userData2?['displayName'] as String? ?? 'Someone';
        await sendSystemMessage(chatId, '$name joined the group');
      }
    } else if (type == 'community') {
      if (communityId == null) return 'Invalid invitation.';

      final userDoc = await _users.doc(userId).get();
      if (userDoc.exists) {
        final userData = userDoc.data() as Map<String, dynamic>;
        final existingCommunities = List<String>.from(userData['communityIds'] ?? []);
        if (existingCommunities.length >= 2) {
          return 'You have reached the maximum of 2 communities. This limit will increase in upcoming updates!';
        }
      }

      batch.update(_communities.doc(communityId), {
        'members': FieldValue.arrayUnion([userId]),
        'invitedMembers': FieldValue.arrayRemove([userId]),
        'memberCount': FieldValue.increment(1),
      });
      batch.update(_users.doc(userId), {
        'communityIds': FieldValue.arrayUnion([communityId])
      });

      await batch.commit();

      // Add to general group automatically
      final commDoc = await _communities.doc(communityId).get();
      if (commDoc.exists) {
        final commData = commDoc.data() as Map<String, dynamic>;
        final generalGroupId = commData['generalGroupId'] as String?;
        if (generalGroupId != null) {
          final generalGroupDoc = await _groups.doc(generalGroupId).get();
          if (generalGroupDoc.exists) {
            final gData = generalGroupDoc.data() as Map<String, dynamic>;
            final chatId = gData['chatId'] as String?;
            await _groups.doc(generalGroupId).update({
              'members': FieldValue.arrayUnion([userId]),
              'memberCount': FieldValue.increment(1),
            });
            if (chatId != null) {
              await _chats.doc(chatId).update({
                'members': FieldValue.arrayUnion([userId]),
                'memberRoles.$userId': 'member',
              });
              final userDoc2 = await _users.doc(userId).get();
              final userData2 = userDoc2.data() as Map<String, dynamic>?;
              final name = userData2?['displayName'] as String? ?? 'Someone';
              await sendSystemMessage(chatId, '$name joined the community');
            }
          }
        }
      }
    }

    return null; // Success
  }

  Future<void> declineGroupInvitation(String invitationId) async {
    await _invitations.doc(invitationId).update({'status': 'declined'});
    // Clean up after a short time — or just mark declined
  }

  // ═══════════════════════════════════════════════════════════
  // COMMUNITY JOIN REQUESTS (Private Communities)
  // ═══════════════════════════════════════════════════════════

  Future<void> requestJoinCommunity(String communityId, String userId) async {
    final communityDoc = await _communities.doc(communityId).get();
    if (!communityDoc.exists) return;
    final data = communityDoc.data() as Map<String, dynamic>;

    // Check if already member
    final members = List<String>.from(data['members'] ?? []);
    if (members.contains(userId)) return;

    await _communities.doc(communityId).update({
      'joinRequests': FieldValue.arrayUnion([userId])
    });

    // Notify admins
    final ownerId = data['ownerId'] as String?;
    final admins = List<String>.from(data['admins'] ?? []);
    final commName = data['communityName'] as String? ?? 'the community';
    final toNotify = <String>{...admins, ...ownerId != null ? [ownerId] : <String>[]};

    final userDoc = await _users.doc(userId).get();
    final userData = userDoc.data() as Map<String, dynamic>?;
    final requesterName = userData?['displayName'] as String? ?? 'Someone';

    for (final adminId in toNotify) {
      await _notifications.add({
        'toUserId': adminId,
        'fromUserId': userId,
        'type': 'community_join_request',
        'content': '$requesterName wants to join "$commName"',
        'communityId': communityId,
        'requesterId': userId,
        'isRead': false,
        'createdAt': DateTime.now().toIso8601String(),
      });
    }
  }

  Future<void> approveJoinRequest(String communityId, String userId, String adminId) async {
    final communityDoc = await _communities.doc(communityId).get();
    if (!communityDoc.exists) return;
    final data = communityDoc.data() as Map<String, dynamic>;
    final commName = data['communityName'] as String? ?? 'the community';

    final batch = _db.batch();
    batch.update(_communities.doc(communityId), {
      'members': FieldValue.arrayUnion([userId]),
      'joinRequests': FieldValue.arrayRemove([userId]),
      'memberCount': FieldValue.increment(1),
    });
    batch.update(_users.doc(userId), {
      'communityIds': FieldValue.arrayUnion([communityId])
    });
    await batch.commit();

    // Add to general group
    final generalGroupId = data['generalGroupId'] as String?;
    if (generalGroupId != null) {
      final genGroupDoc = await _groups.doc(generalGroupId).get();
      if (genGroupDoc.exists) {
        final gData = genGroupDoc.data() as Map<String, dynamic>;
        final chatId = gData['chatId'] as String?;
        await _groups.doc(generalGroupId).update({
          'members': FieldValue.arrayUnion([userId]),
          'memberCount': FieldValue.increment(1),
        });
        if (chatId != null) {
          await _chats.doc(chatId).update({
            'members': FieldValue.arrayUnion([userId]),
            'memberRoles.$userId': 'member',
          });
          final userDoc = await _users.doc(userId).get();
          final userData = userDoc.data() as Map<String, dynamic>?;
          final name = userData?['displayName'] as String? ?? 'Someone';
          await sendSystemMessage(chatId, '$name joined the community');
        }
      }
    }

    // Notify the requester
    await _notifications.add({
      'toUserId': userId,
      'fromUserId': adminId,
      'type': 'community_join_approved',
      'content': 'Your request to join "$commName" was approved!',
      'communityId': communityId,
      'isRead': false,
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  Future<void> declineJoinRequest(String communityId, String userId, String adminId) async {
    await _communities.doc(communityId).update({
      'joinRequests': FieldValue.arrayRemove([userId])
    });

    final communityDoc = await _communities.doc(communityId).get();
    final data = communityDoc.data() as Map<String, dynamic>?;
    final commName = data?['communityName'] as String? ?? 'the community';

    await _notifications.add({
      'toUserId': userId,
      'fromUserId': adminId,
      'type': 'community_join_declined',
      'content': 'Your request to join "$commName" was declined.',
      'communityId': communityId,
      'isRead': false,
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  // ═══════════════════════════════════════════════════════════
  // NESTED GROUP JOIN REQUESTS (Strict Creator Gatekeeper)
  // ═══════════════════════════════════════════════════════════

  Future<void> requestToJoinNestedGroup(String groupId, String userId) async {
    final groupDoc = await _groups.doc(groupId).get();
    if (!groupDoc.exists) return;
    final data = groupDoc.data() as Map<String, dynamic>;
    
    // Check if already a member or already requested
    final members = List<String>.from(data['members'] ?? []);
    final requests = List<String>.from(data['joinRequests'] ?? []);
    if (members.contains(userId) || requests.contains(userId)) return;

    await _groups.doc(groupId).update({
      'joinRequests': FieldValue.arrayUnion([userId])
    });

    // Notify the Creator
    final ownerId = data['ownerId'] as String?;
    final groupName = data['groupName'] as String? ?? 'the group';
    
    if (ownerId != null) {
      final userDoc = await _users.doc(userId).get();
      final userData = userDoc.data() as Map<String, dynamic>?;
      final requesterName = userData?['displayName'] as String? ?? 'Someone';

      await _notifications.add({
        'toUserId': ownerId,
        'fromUserId': userId,
        'type': 'group_join_request',
        'content': '$requesterName requested to join "$groupName"',
        'groupId': groupId,
        'requesterId': userId,
        'isRead': false,
        'createdAt': DateTime.now().toIso8601String(),
      });
    }
  }

  Future<String?> approveNestedGroupRequest(String groupId, String requesterId, String creatorId) async {
    final groupDoc = await _groups.doc(groupId).get();
    if (!groupDoc.exists) return 'Group not found.';
    final data = groupDoc.data() as Map<String, dynamic>;
    
    // ONLY Creator can approve
    final ownerId = data['ownerId'] as String?;
    if (creatorId != ownerId) return 'Only the creator can approve group join requests.';
    
    final groupName = data['groupName'] as String? ?? 'the group';
    final chatId = data['chatId'] as String?;

    final batch = _db.batch();
    batch.update(_groups.doc(groupId), {
      'members': FieldValue.arrayUnion([requesterId]),
      'joinRequests': FieldValue.arrayRemove([requesterId]),
      'memberCount': FieldValue.increment(1),
    });
    
    batch.update(_users.doc(requesterId), {
      'groupIds': FieldValue.arrayUnion([groupId])
    });
    
    if (chatId != null) {
      batch.update(_chats.doc(chatId), {
        'members': FieldValue.arrayUnion([requesterId]),
        'memberRoles.$requesterId': 'member',
      });
    }
    
    await batch.commit();

    if (chatId != null) {
      final userDoc = await _users.doc(requesterId).get();
      final userData = userDoc.data() as Map<String, dynamic>?;
      final name = userData?['displayName'] as String? ?? 'Someone';
      await sendSystemMessage(chatId, '$name was approved and joined the group');
    }

    // Notify requester
    await _notifications.add({
      'toUserId': requesterId,
      'fromUserId': creatorId,
      'type': 'group_join_approved',
      'content': 'You have been approved to join "$groupName"',
      'groupId': groupId,
      'isRead': false,
      'createdAt': DateTime.now().toIso8601String(),
    });

    return null;
  }

  Future<String?> rejectNestedGroupRequest(String groupId, String requesterId, String creatorId) async {
    final groupDoc = await _groups.doc(groupId).get();
    if (!groupDoc.exists) return 'Group not found.';
    final data = groupDoc.data() as Map<String, dynamic>;
    
    // ONLY Creator can reject
    final ownerId = data['ownerId'] as String?;
    if (creatorId != ownerId) return 'Only the creator can reject group join requests.';
    
    final groupName = data['groupName'] as String? ?? 'the group';

    await _groups.doc(groupId).update({
      'joinRequests': FieldValue.arrayRemove([requesterId])
    });

    // Notify requester
    await _notifications.add({
      'toUserId': requesterId,
      'fromUserId': creatorId,
      'type': 'group_join_declined',
      'content': 'Your request to join "$groupName" was declined.',
      'groupId': groupId,
      'isRead': false,
      'createdAt': DateTime.now().toIso8601String(),
    });

    return null;
  }


  /// Get mutual followers (users who follow each other) for member selection.
  /// Used to validate creator→member follow relationship when adding members.
  Future<List<Map<String, dynamic>>> getMutualFollowers(String userId) async {
    final userDoc = await _users.doc(userId).get();
    if (!userDoc.exists) return [];
    final data = userDoc.data() as Map<String, dynamic>;
    final followers = List<String>.from(data['followers'] ?? []);
    final following = List<String>.from(data['following'] ?? []);

    // Mutual = in both followers and following (creator ↔ member)
    // Members in a group do NOT need to mutually follow each other.
    final mutualIds = followers.toSet().intersection(following.toSet());
    final List<Map<String, dynamic>> mutuals = [];
    for (final id in mutualIds) {
      final doc = await _users.doc(id).get();
      if (doc.exists) {
        final userData = doc.data() as Map<String, dynamic>;
        userData['id'] = doc.id;
        mutuals.add(userData);
      }
    }
    return mutuals;
  }

  /// Get full profiles for all members of a group.
  /// Used for the member list view where members can navigate to profiles
  /// and optionally follow each other (no mutual-follow requirement between members).
  Future<List<Map<String, dynamic>>> getGroupMembersProfiles(String groupId) async {
    final groupDoc = await _groups.doc(groupId).get();
    if (!groupDoc.exists) return [];
    final data = groupDoc.data() as Map<String, dynamic>;
    final memberIds = List<String>.from(data['members'] ?? []);
    final List<Map<String, dynamic>> profiles = [];
    for (final id in memberIds) {
      final doc = await _users.doc(id).get();
      if (doc.exists) {
        final userData = doc.data() as Map<String, dynamic>;
        userData['id'] = doc.id;
        profiles.add(userData);
      }
    }
    return profiles;
  }

  /// Get full profiles for all members of a community.
  Future<List<Map<String, dynamic>>> getCommunityMembersProfiles(String communityId) async {
    final communityDoc = await _communities.doc(communityId).get();
    if (!communityDoc.exists) return [];
    final data = communityDoc.data() as Map<String, dynamic>;
    final memberIds = List<String>.from(data['members'] ?? []);
    final List<Map<String, dynamic>> profiles = [];
    for (final id in memberIds) {
      final doc = await _users.doc(id).get();
      if (doc.exists) {
        final userData = doc.data() as Map<String, dynamic>;
        userData['id'] = doc.id;
        profiles.add(userData);
      }
    }
    return profiles;
  }
}
