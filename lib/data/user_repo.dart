import 'package:cloud_firestore/cloud_firestore.dart';

import 'models.dart';

final usernamePattern = RegExp(r'^[a-z0-9_]{3,20}$');

class UsernameTaken implements Exception {
  const UsernameTaken();
  @override
  String toString() => 'That username is taken.';
}

class UserRepo {
  UserRepo(this._db, this._uid);
  final FirebaseFirestore _db;
  final String _uid;

  CollectionReference<Json> get _users => _db.collection('users');
  DocumentReference<Json> get _me => _users.doc(_uid);
  DocumentReference<Json> _private(String id) =>
      _me.collection('private').doc(id);

  Stream<Profile?> watch(String id) =>
      _users.doc(id).snapshots().map(Profile.fromDoc);

  Future<Profile?> get(String id) async =>
      Profile.fromDoc(await _users.doc(id).get());

  Future<bool> usernameAvailable(String username) async {
    final doc = await _db.collection('usernames').doc(username).get();
    return !doc.exists || doc.data()?['uid'] == _uid;
  }

  Future<void> createProfile({
    required String displayName,
    required String username,
    required String publicKey,
  }) => _claiming((tx) async {
    final handle = _db.collection('usernames').doc(username);
    final existing = await tx.get(handle);
    if (existing.exists && existing.data()?['uid'] != _uid) {
      return false;
    }
    if (!existing.exists) tx.set(handle, {'uid': _uid});
    tx.set(_me, {
      'displayName': displayName,
      'username': username,
      'bio': '',
      'publicKey': publicKey,
      'isPrivate': false,
      'createdAt': FieldValue.serverTimestamp(),
      'lastSeen': FieldValue.serverTimestamp(),
    });
    return true;
  });

  /// Runs [claim], which returns false when someone else has the username.
  /// Thrown after the transaction: on web, an error thrown inside one reaches
  /// the caller without its message.
  Future<void> _claiming(Future<bool> Function(Transaction tx) claim) async {
    if (!await _db.runTransaction(claim)) throw const UsernameTaken();
  }

  Future<void> update({
    String? displayName,
    String? bio,
    String? avatarId,
    bool? isPrivate,
  }) => _me.update({
    'displayName': ?displayName,
    'bio': ?bio,
    'avatarId': ?avatarId,
    'isPrivate': ?isPrivate,
  });

  Future<void> changeUsername(String from, String to) => _claiming((tx) async {
    final next = _db.collection('usernames').doc(to);
    final existing = await tx.get(next);
    if (existing.exists && existing.data()?['uid'] != _uid) {
      return false;
    }
    if (!existing.exists) tx.set(next, {'uid': _uid});
    tx.delete(_db.collection('usernames').doc(from));
    tx.update(_me, {'username': to});
    return true;
  });

  /// Switching to private also hides the posts already published.
  Future<void> setPrivate(bool value) async {
    await _me.update({'isPrivate': value});
    if (!value) return;
    final posts = await _db
        .collection('posts')
        .where('authorId', isEqualTo: _uid)
        .where('visibility', isEqualTo: 'public')
        .get();
    for (var i = 0; i < posts.docs.length; i += 400) {
      final batch = _db.batch();
      for (final doc in posts.docs.skip(i).take(400)) {
        batch.update(doc.reference, {'visibility': 'followers'});
      }
      await batch.commit();
    }
  }

  Future<void> setNote(String note) =>
      _me.update({'note': note.trim(), 'noteAt': FieldValue.serverTimestamp()});

  Future<void> setPublicKey(String key) => _me.update({'publicKey': key});

  Future<void> heartbeat() =>
      _me.update({'lastSeen': FieldValue.serverTimestamp()});

  Future<List<Profile>> search(String query) async {
    final q = query.trim().toLowerCase().replaceAll('@', '');
    if (q.isEmpty) return const [];
    final snap = await _users
        .where('username', isGreaterThanOrEqualTo: q)
        .where('username', isLessThan: '$q\uf8ff')
        .limit(20)
        .get();
    return snap.docs.map(Profile.fromDoc).nonNulls.toList();
  }

  Future<List<Profile>> suggestions() async {
    final snap = await _users.limit(20).get();
    return snap.docs
        .map(Profile.fromDoc)
        .nonNulls
        .where((p) => p.id != _uid)
        .toList();
  }

  // ─── Key backup ───────────────────────────────────────────

  Future<Json?> keyBackup() async => (await _private('keybackup').get()).data();

  Future<void> saveKeyBackup(Json backup) => _private('keybackup').set(backup);
}
