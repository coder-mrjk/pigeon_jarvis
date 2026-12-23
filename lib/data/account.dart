import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Deletes everything an account owns, then the account itself.
class AccountDeletion {
  AccountDeletion(this._db, this._user);
  final FirebaseFirestore _db;
  final User _user;

  /// Firebase only deletes accounts that signed in recently. Checking first
  /// avoids wiping the data and then failing to remove the login.
  Future<bool> signedInRecently() async {
    final token = await _user.getIdTokenResult();
    final at = token.authTime;
    return at != null &&
        DateTime.now().difference(at) < const Duration(minutes: 4);
  }

  Future<void> run(String username) async {
    final uid = _user.uid;
    final me = _db.collection('users').doc(uid);

    Future<void> deleteAll(Query<Map<String, dynamic>> query) async {
      while (true) {
        final snap = await query.limit(200).get();
        if (snap.docs.isEmpty) return;
        final batch = _db.batch();
        for (final doc in snap.docs) {
          batch.delete(doc.reference);
        }
        await batch.commit();
      }
    }

    // Posts and stories, with their pictures.
    for (final name in ['posts', 'stories']) {
      final mine = await _db
          .collection(name)
          .where('authorId', isEqualTo: uid)
          .get();
      for (final doc in mine.docs) {
        final media = doc.data()['mediaId'] as String?;
        await doc.reference.delete();
        if (media != null) await _db.collection('media').doc(media).delete();
      }
    }

    // Chats: delete direct chats, hand over or delete owned groups, leave others.
    final chats = await _db
        .collection('chats')
        .where('members', arrayContains: uid)
        .get();
    for (final chat in chats.docs) {
      final data = chat.data();
      if (data['type'] == 'direct' || data['ownerId'] == uid) {
        await deleteAll(chat.reference.collection('messages'));
        await chat.reference.delete();
      } else {
        await chat.reference.update({
          'members': FieldValue.arrayRemove([uid]),
          'admins': FieldValue.arrayRemove([uid]),
        });
      }
    }

    final spaces = await _db
        .collection('spaces')
        .where('members', arrayContains: uid)
        .get();
    for (final space in spaces.docs) {
      if (space.data()['ownerId'] == uid) {
        final channels = await space.reference.collection('channels').get();
        for (final channel in channels.docs) {
          await deleteAll(channel.reference.collection('messages'));
          await channel.reference.delete();
        }
        await space.reference.delete();
      } else {
        await space.reference.update({
          'members': FieldValue.arrayRemove([uid]),
          'admins': FieldValue.arrayRemove([uid]),
        });
      }
    }

    await deleteAll(
      _db.collection('follows').where('follower', isEqualTo: uid),
    );
    await deleteAll(_db.collection('follows').where('target', isEqualTo: uid));
    await deleteAll(_db.collection('blocks').where('blocker', isEqualTo: uid));

    final threads = await me.collection('aiThreads').get();
    for (final thread in threads.docs) {
      await deleteAll(thread.reference.collection('messages'));
      await thread.reference.delete();
    }
    for (final name in ['notifications', 'sessions', 'private']) {
      await deleteAll(me.collection(name));
    }

    await (_db.batch()
          ..delete(_db.collection('usernames').doc(username))
          ..delete(me))
        .commit();
    await _user.delete();
  }
}
