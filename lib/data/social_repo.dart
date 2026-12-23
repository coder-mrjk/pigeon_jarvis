import 'package:cloud_firestore/cloud_firestore.dart';

import 'models.dart';

/// Follows, blocks, notifications and reports.
class SocialRepo {
  SocialRepo(this._db, this._uid);
  final FirebaseFirestore _db;
  final String _uid;

  CollectionReference<Json> get _follows => _db.collection('follows');
  CollectionReference<Json> get _blocks => _db.collection('blocks');
  CollectionReference<Json> _notifications(String uid) =>
      _db.collection('users').doc(uid).collection('notifications');

  Stream<Follow?> watchFollow(String target) =>
      _follows.doc('${_uid}_$target').snapshots().map(Follow.fromDoc);

  /// Everyone I follow or have asked to follow.
  Stream<List<Follow>> watchFollowing() => _follows
      .where('follower', isEqualTo: _uid)
      .snapshots()
      .map((s) => s.docs.map(Follow.fromDoc).nonNulls.toList());

  Stream<List<Follow>> watchRequests() => _follows
      .where('target', isEqualTo: _uid)
      .where('status', isEqualTo: 'pending')
      .snapshots()
      .map((s) => s.docs.map(Follow.fromDoc).nonNulls.toList());

  Query<Json> _accepted(String field, String uid) => _follows
      .where(field, isEqualTo: uid)
      .where('status', isEqualTo: 'accepted');

  Future<int> followerCount(String uid) async =>
      (await _accepted('target', uid).count().get()).count ?? 0;

  Future<int> followingCount(String uid) async =>
      (await _accepted('follower', uid).count().get()).count ?? 0;

  Future<List<String>> followers(String uid) async => (await _accepted(
    'target',
    uid,
  ).limit(200).get()).docs.map((d) => d.data()['follower'] as String).toList();

  Future<List<String>> following(String uid) async => (await _accepted(
    'follower',
    uid,
  ).limit(200).get()).docs.map((d) => d.data()['target'] as String).toList();

  Future<void> follow(Profile target) async {
    await _follows.doc('${_uid}_${target.id}').set({
      'follower': _uid,
      'target': target.id,
      'status': target.isPrivate ? 'pending' : 'accepted',
      'createdAt': FieldValue.serverTimestamp(),
    });
    await notify(target.id, target.isPrivate ? 'follow_request' : 'follow');
  }

  Future<void> unfollow(String target) =>
      _follows.doc('${_uid}_$target').delete();

  Future<void> accept(String follower) async {
    await _follows.doc('${follower}_$_uid').update({'status': 'accepted'});
    await notify(follower, 'follow_accept');
  }

  Future<void> removeFollower(String follower) =>
      _follows.doc('${follower}_$_uid').delete();

  // ─── Blocks ───────────────────────────────────────────────

  Stream<Set<String>> watchBlocked() => _blocks
      .where('blocker', isEqualTo: _uid)
      .snapshots()
      .map((s) => {for (final d in s.docs) d.data()['blocked'] as String});

  Future<void> block(String other) async {
    await _blocks.doc('${_uid}_$other').set({
      'blocker': _uid,
      'blocked': other,
      'createdAt': FieldValue.serverTimestamp(),
    });
    for (final id in ['${_uid}_$other', '${other}_$_uid']) {
      final ref = _follows.doc(id);
      if ((await ref.get()).exists) await ref.delete();
    }
  }

  Future<void> unblock(String other) => _blocks.doc('${_uid}_$other').delete();

  Future<void> report(String kind, String targetId, String reason) =>
      _db.collection('reports').add({
        'reporterId': _uid,
        'kind': kind,
        'targetId': targetId,
        'reason': reason,
        'createdAt': FieldValue.serverTimestamp(),
      });

  // ─── Notifications ────────────────────────────────────────

  /// The id is derived from the event, so repeating an action does not spam.
  Future<void> notify(String to, String type, {String? targetId}) async {
    if (to == _uid) return;
    try {
      await _notifications(to).doc('${type}_${_uid}_${targetId ?? ''}').set({
        'type': type,
        'fromId': _uid,
        'targetId': ?targetId,
        'createdAt': FieldValue.serverTimestamp(),
        'read': false,
      });
    } on FirebaseException {
      // Already sent (updates are owner-only) or the recipient blocked us.
    }
  }

  Stream<List<AppNotification>> watchNotifications() => _notifications(_uid)
      .orderBy('createdAt', descending: true)
      .limit(60)
      .snapshots()
      .map(
        (s) => [
          for (final d in s.docs)
            AppNotification(
              id: d.id,
              type: d.data()['type'] as String? ?? '',
              fromId: d.data()['fromId'] as String? ?? '',
              targetId: d.data()['targetId'] as String?,
              createdAt: timeOf(d.data()['createdAt']),
              read: d.data()['read'] == true,
            ),
        ],
      );

  Future<void> markAllRead(List<AppNotification> items) async {
    final unread = items.where((n) => !n.read).toList();
    if (unread.isEmpty) return;
    final batch = _db.batch();
    for (final n in unread) {
      batch.update(_notifications(_uid).doc(n.id), {'read': true});
    }
    await batch.commit();
  }
}
