import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/chat_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // --- Chats ---
  
  Stream<List<Chat>> getUserChatsStream(String userId) {
    return _db
        .collection('chats')
        .where('members', arrayContains: userId)
        .snapshots()
        .map((snapshot) {
            final chats = snapshot.docs
                .map((doc) => Chat.fromJson({'id': doc.id, ...doc.data()}))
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
    final snapshot = await _db
        .collection('chats')
        .where('type', isEqualTo: 'direct')
        .where('members', arrayContains: currentUserId)
        .get();

    for (var doc in snapshot.docs) {
      final members = List<String>.from(doc.data()['members'] ?? []);
      if (members.contains(partnerId)) {
        return Chat.fromJson({'id': doc.id, ...doc.data()});
      }
    }

    final newChatRef = _db.collection('chats').doc();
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

  /// Stream of a single chat's metadata
  Stream<Chat?> getChatStream(String chatId) {
    return _db.collection('chats').doc(chatId).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return Chat.fromJson({'id': doc.id, ...doc.data()!});
    });
  }

  /// Creates a chat (if it doesn't exist) and sends a reply to a Note
  Future<String> createNoteReplyChat({
    required String currentUserId,
    required String targetUserId,
    required String targetUserDisplayName,
    required String noteText,
    required String replyText,
  }) async {
    final chat = await createOrGetDirectChat(currentUserId, targetUserId);
    
    // Construct the context-aware reply message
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

  // --- Messages ---

  /// Stream of messages for a specific chat
  Stream<List<Message>> getChatMessagesStream(String chatId) {
    return _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Message.fromJson({'id': doc.id, ...doc.data()}))
            .toList());
  }

  /// Send a new message
  Future<void> sendMessage(Message message) async {
    final chatRef = _db.collection('chats').doc(message.chatId);
    
    final chatDoc = await chatRef.get();
    if (!chatDoc.exists || chatDoc.data() == null) return;
    
    final chat = Chat.fromJson({'id': chatDoc.id, ...chatDoc.data()!});

    final messageRef = chatRef.collection('messages').doc(message.id.isEmpty ? null : message.id);
    
    final batch = _db.batch();

    final msgData = message.toJson();
    if (message.id.isEmpty) {
        msgData['id'] = messageRef.id;
    }
    batch.set(messageRef, msgData);

    final Map<String, dynamic> unreadUpdates = {};
    for (final memberId in chat.members) {
      if (memberId != message.senderId) {
        unreadUpdates['unreadCounts.$memberId'] = FieldValue.increment(1);
      }
    }

    batch.update(chatRef, {
      'lastMessage': message.content,
      'lastMessageAt': message.timestamp.millisecondsSinceEpoch,
      'lastMessageSenderId': message.senderId,
      ...unreadUpdates,
    });

    await batch.commit();
  }

  // ─── Read Receipts ──────────────────────────────────────

  /// Mark all messages in a chat as read by the current user.
  /// Updates unread count AND marks individual message delivery status.
  Future<void> markChatAsRead(String chatId, String userId) async {
    // Reset unread count
    await _db.collection('chats').doc(chatId).update({
      'unreadCounts.$userId': 0,
    });

    // Mark all unread messages from OTHER users as "read"
    final messagesSnapshot = await _db
        .collection('chats')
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
      // Firestore batch limit is 500
      if (batchCount >= 499) break;
    }
    if (batchCount > 0) {
      await batch.commit();
    }
  }

  // ─── Typing Indicators ──────────────────────────────────

  /// Set the current user as typing in a chat
  Future<void> setTyping(String chatId, String userId) async {
    await _db.collection('chats').doc(chatId).update({
      'typing.$userId': true,
    });
  }

  /// Clear typing status for the current user
  Future<void> clearTyping(String chatId, String userId) async {
    await _db.collection('chats').doc(chatId).update({
      'typing.$userId': false,
    });
  }

  // ─── Emoji Reactions ────────────────────────────────────

  /// Toggle a reaction emoji on a message.
  /// If the user already reacted with this emoji, it removes it.
  /// Otherwise, adds the reaction.
  Future<void> toggleReaction(
      String chatId, String messageId, String emoji, String userId) async {
    final msgRef = _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .doc(messageId);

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

  // ─── Delete Chat ────────────────────────────────────────

  /// Deletes a single message from a chat
  Future<void> deleteMessage(String chatId, String messageId) async {
    await _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .doc(messageId)
        .delete();
  }

  /// Deletes an entire chat and all its messages
  Future<void> deleteChat(String chatId) async {
    final chatRef = _db.collection('chats').doc(chatId);
    
    // Delete all messages in the subcollection
    final messagesSnapshot = await chatRef.collection('messages').get();
    final batch = _db.batch();
    int count = 0;
    for (final doc in messagesSnapshot.docs) {
      batch.delete(doc.reference);
      count++;
      if (count >= 499) {
        await batch.commit();
        count = 0;
      }
    }
    if (count > 0) {
      await batch.commit();
    }

    // Delete the chat document itself
    await chatRef.delete();
  }

  /// Clears all messages in a chat without deleting the chat itself
  Future<void> clearChatMessages(String chatId) async {
    final chatRef = _db.collection('chats').doc(chatId);
    final messagesSnapshot = await chatRef.collection('messages').get();
    
    final batch = _db.batch();
    int count = 0;
    for (final doc in messagesSnapshot.docs) {
      batch.delete(doc.reference);
      count++;
      if (count >= 499) {
        await batch.commit();
        count = 0;
      }
    }
    if (count > 0) {
      await batch.commit();
    }

    // Reset chat metadata
    await chatRef.update({
      'lastMessage': null,
      'lastMessageAt': null,
      'lastMessageSenderId': null,
    });
  }
}
