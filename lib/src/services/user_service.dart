import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';

final userServiceProvider = Provider<UserService>((ref) {
  return UserService(FirebaseFirestore.instance);
});

class UserService {
  final FirebaseFirestore _firestore;

  UserService(this._firestore);

  CollectionReference get _users => _firestore.collection('users');
  CollectionReference get _followRequests => _firestore.collection('follow_requests');

  Future<PigeonUser?> getUser(String uid) async {
    final doc = await _users.doc(uid).get();
    if (doc.exists && doc.data() != null) {
      return PigeonUser.fromJson(doc.data() as Map<String, dynamic>, doc.id);
    }
    return null;
  }

  Future<String?> getUserIdByEmail(String email) async {
    final query = await _users.where('email', isEqualTo: email.toLowerCase().trim()).limit(1).get();
    if (query.docs.isNotEmpty) {
      return query.docs.first.id;
    }
    return null;
  }

  /// Search user by exact email
  Future<PigeonUser?> getUserByEmail(String email) async {
    final cleanEmail = email.toLowerCase().trim();
    if (cleanEmail.isEmpty) return null;
    final query = await _users.where('email', isEqualTo: cleanEmail).limit(1).get();
    if (query.docs.isNotEmpty) {
      final doc = query.docs.first;
      return PigeonUser.fromJson(doc.data() as Map<String, dynamic>, doc.id);
    }
    return null;
  }

  /// Search user by username (case-insensitive)
  Future<PigeonUser?> getUserByUsername(String username) async {
    final cleanUsername = username.replaceAll('@', '').toLowerCase().trim();
    if (cleanUsername.isEmpty) return null;
    final query = await _users.where('username', isEqualTo: cleanUsername).limit(1).get();
    if (query.docs.isNotEmpty) {
      final doc = query.docs.first;
      return PigeonUser.fromJson(doc.data() as Map<String, dynamic>, doc.id);
    }
    return null;
  }

  /// Search users by username prefix (for live search)
  Future<List<PigeonUser>> searchUsersByUsername(String query) async {
    final cleanQuery = query.replaceAll('@', '').toLowerCase().trim();
    if (cleanQuery.isEmpty) return [];
    // Firestore range query for prefix matching
    final end = cleanQuery.substring(0, cleanQuery.length - 1) +
        String.fromCharCode(cleanQuery.codeUnitAt(cleanQuery.length - 1) + 1);
    final snapshot = await _users
        .where('username', isGreaterThanOrEqualTo: cleanQuery)
        .where('username', isLessThan: end)
        .limit(20)
        .get();
    return snapshot.docs
        .map((doc) => PigeonUser.fromJson(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  /// Search users by email prefix (for live search)
  Future<List<PigeonUser>> searchUsersByEmail(String query) async {
    final cleanQuery = query.toLowerCase().trim();
    if (cleanQuery.isEmpty) return [];
    final end = cleanQuery.substring(0, cleanQuery.length - 1) +
        String.fromCharCode(cleanQuery.codeUnitAt(cleanQuery.length - 1) + 1);
    final snapshot = await _users
        .where('email', isGreaterThanOrEqualTo: cleanQuery)
        .where('email', isLessThan: end)
        .limit(20)
        .get();
    return snapshot.docs
        .map((doc) => PigeonUser.fromJson(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  Future<void> createUser(PigeonUser user) async {
    await _users.doc(user.id).set(user.toJson());
  }

  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    await _users.doc(uid).update(data);
  }

  Future<void> updateNote(String uid, String note) async {
    await _users.doc(uid).update({
      'currentNote': note,
      'noteCreatedAt': DateTime.now().toUtc().toIso8601String(),
      'noteLikes': [], // reset likes on new note
    });
  }

  // ─── Notifications & Activity ───────────────────────────────
  CollectionReference get _notifications => _firestore.collection('notifications');

  Future<void> sendNotification({
    required String toUserId,
    required String fromUserId,
    required String type,
    required String content,
  }) async {
    await _notifications.add({
      'toUserId': toUserId,
      'fromUserId': fromUserId,
      'type': type,
      'content': content,
      'isRead': false,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
    });
  }

  Stream<List<Map<String, dynamic>>> streamNotifications(String userId) {
    return _notifications
        .where('toUserId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
          final docs = snapshot.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            data['id'] = doc.id;
            return data;
          }).toList();
          
          docs.sort((a, b) {
            final aTime = a['createdAt'] as String? ?? '';
            final bTime = b['createdAt'] as String? ?? '';
            return bTime.compareTo(aTime); // descending
          });
          
          return docs;
        });
  }

  Future<void> markNotificationRead(String notificationId) async {
    await _notifications.doc(notificationId).update({'isRead': true});
  }

  Future<void> likeNote(String targetUserId, String likerUserId, String likerName) async {
    // 1. Add to noteLikes array
    await _users.doc(targetUserId).update({
      'noteLikes': FieldValue.arrayUnion([likerUserId])
    });

    // 2. Send notification
    await sendNotification(
      toUserId: targetUserId,
      fromUserId: likerUserId,
      type: 'note_like',
      content: '$likerName liked your note',
    );
  }

  Future<void> addStoryHighlight(String uid, String name, String icon) async {
    await _users.doc(uid).update({
      'storyHighlights': FieldValue.arrayUnion([{
        'name': name,
        'icon': icon,
      }]),
    });
  }

  Stream<PigeonUser?> streamUser(String uid) {
    return _users.doc(uid).snapshots().map((doc) {
      if (doc.exists && doc.data() != null) {
        return PigeonUser.fromJson(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    });
  }

  Future<bool> isUsernameAvailable(String username) async {
    final cleanUsername = username.toLowerCase().trim();
    if (cleanUsername.isEmpty) return false;
    final query = await _users.where('username', isEqualTo: cleanUsername).limit(1).get();
    return query.docs.isEmpty;
  }

  Future<bool> isDisplayNameAvailable(String displayName) async {
    final cleanName = displayName.trim();
    if (cleanName.isEmpty) return false;
    final query = await _users.where('displayName', isEqualTo: cleanName).limit(1).get();
    return query.docs.isEmpty;
  }

  // ═══════════════════════════════════════════════════════════
  // FOLLOW SYSTEM (Instagram-style)
  // ═══════════════════════════════════════════════════════════

  /// Follow a user directly (for public accounts)
  Future<void> followUser(String currentUserId, String targetUserId) async {
    final batch = _firestore.batch();
    batch.update(_users.doc(currentUserId), {
      'following': FieldValue.arrayUnion([targetUserId]),
    });
    batch.update(_users.doc(targetUserId), {
      'followers': FieldValue.arrayUnion([currentUserId]),
    });
    await batch.commit();

    // Send a notification to the followed user (works for ALL account types)
    final senderDoc = await _users.doc(currentUserId).get();
    final senderData = senderDoc.data() as Map<String, dynamic>?;
    final senderName = senderData?['displayName'] as String? ?? 'Someone';
    await sendNotification(
      toUserId: targetUserId,
      fromUserId: currentUserId,
      type: 'follow',
      content: '$senderName started following you',
    );
  }


  /// Unfollow a user
  Future<void> unfollowUser(String currentUserId, String targetUserId) async {
    final batch = _firestore.batch();
    batch.update(_users.doc(currentUserId), {
      'following': FieldValue.arrayRemove([targetUserId]),
    });
    batch.update(_users.doc(targetUserId), {
      'followers': FieldValue.arrayRemove([currentUserId]),
    });
    await batch.commit();
  }

  /// Remove a follower (someone who follows you)
  Future<void> removeFollower(String currentUserId, String followerUserId) async {
    final batch = _firestore.batch();
    batch.update(_users.doc(currentUserId), {
      'followers': FieldValue.arrayRemove([followerUserId]),
    });
    batch.update(_users.doc(followerUserId), {
      'following': FieldValue.arrayRemove([currentUserId]),
    });
    await batch.commit();
  }

  // ─── Follow Requests (for private accounts) ───────────────

  /// Send a follow request (for private accounts)
  Future<void> sendFollowRequest(String fromUserId, String toUserId) async {
    // Check if request already exists
    final existing = await _followRequests
        .where('fromUserId', isEqualTo: fromUserId)
        .where('toUserId', isEqualTo: toUserId)
        .where('status', isEqualTo: 'pending')
        .limit(1)
        .get();
    if (existing.docs.isNotEmpty) return; // Already sent

    await _followRequests.add({
      'fromUserId': fromUserId,
      'toUserId': toUserId,
      'status': 'pending',
      'createdAt': DateTime.now().toUtc().toIso8601String(),
    });
  }

  /// Accept a follow request — adds the requester as a follower
  Future<void> acceptFollowRequest(String requestId, String fromUserId, String toUserId) async {
    final batch = _firestore.batch();
    
    // Remove request
    batch.delete(_followRequests.doc(requestId));
    
    // fromUser follows toUser
    batch.update(_users.doc(toUserId), {'followers': FieldValue.arrayUnion([fromUserId])});
    batch.update(_users.doc(fromUserId), {'following': FieldValue.arrayUnion([toUserId])});

    // Mutual follow based on user requirement: toUser ALSO follows fromUser
    batch.update(_users.doc(fromUserId), {'followers': FieldValue.arrayUnion([toUserId])});
    batch.update(_users.doc(toUserId), {'following': FieldValue.arrayUnion([fromUserId])});
    
    await batch.commit();
  }

  /// Decline a follow request
  Future<void> declineFollowRequest(String requestId) async {
    await _followRequests.doc(requestId).delete();
  }

  /// Stream pending follow requests received by a user
  Stream<List<Map<String, dynamic>>> streamFollowRequests(String userId) {
    return _followRequests
        .where('toUserId', isEqualTo: userId)
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              data['id'] = doc.id;
              return data;
            }).toList());
  }

  /// Count pending follow requests for a user
  Stream<int> streamFollowRequestCount(String userId) {
    return _followRequests
        .where('toUserId', isEqualTo: userId)
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  /// Check if a pending follow request exists from one user to another
  Future<bool> hasPendingFollowRequest(String fromUserId, String toUserId) async {
    final query = await _followRequests
        .where('fromUserId', isEqualTo: fromUserId)
        .where('toUserId', isEqualTo: toUserId)
        .where('status', isEqualTo: 'pending')
        .limit(1)
        .get();
    return query.docs.isNotEmpty;
  }

  /// Cancel a sent follow request
  Future<void> cancelFollowRequest(String fromUserId, String toUserId) async {
    final query = await _followRequests
        .where('fromUserId', isEqualTo: fromUserId)
        .where('toUserId', isEqualTo: toUserId)
        .where('status', isEqualTo: 'pending')
        .get();
    for (final doc in query.docs) {
      await doc.reference.delete();
    }
  }



  // ─── Online Presence ───────────────────────────────────────

  /// Sets user as online with current timestamp
  Future<void> setOnlineStatus(String uid) async {
    try {
      await _users.doc(uid).set({
        'isOnline': true,
        'lastSeen': DateTime.now().toUtc().toIso8601String(),
      }, SetOptions(merge: true));
    } catch (e) {
      // Silently handle — user doc might not exist yet
    }
  }

  /// Refreshes the online heartbeat
  Future<void> updateHeartbeat(String uid) async {
    try {
      await _users.doc(uid).set({
        'isOnline': true,
        'lastSeen': DateTime.now().toUtc().toIso8601String(),
      }, SetOptions(merge: true));
    } catch (_) {
      // Silently handle
    }
  }

  /// Sets user as offline with current timestamp
  Future<void> setOfflineStatus(String uid) async {
    try {
      await _users.doc(uid).set({
        'isOnline': false,
        'lastSeen': DateTime.now().toUtc().toIso8601String(),
      }, SetOptions(merge: true));
    } catch (e) {
      // Silently handle
    }
  }

  // ─── Account Deletion ───────────────────────────────────────
  
  /// Deletes the user's Firestore document
  Future<void> deleteUserAccount(String uid) async {
    await _users.doc(uid).delete();
  }
}
