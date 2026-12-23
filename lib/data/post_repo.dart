import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'models.dart';

/// Posts, likes, comments and stories.
class PostRepo {
  PostRepo(this._db, this._uid);
  final FirebaseFirestore _db;
  final String _uid;

  CollectionReference<Json> get _posts => _db.collection('posts');
  CollectionReference<Json> get _stories => _db.collection('stories');

  /// Security rules look up one follow document per author, and Firestore
  /// allows ten lookups per query, so authors are queried in small groups.
  static const authorsPerQuery = 8;

  static List<List<String>> chunk(List<String> ids) => [
    for (var i = 0; i < ids.length; i += authorsPerQuery)
      ids.sublist(i, min(i + authorsPerQuery, ids.length)),
  ];

  Future<List<Post>> feed(List<String> followedIds, {int limit = 30}) async {
    final authors = {_uid, ...followedIds}.toList();
    final results = await Future.wait([
      for (final group in chunk(authors))
        _posts
            .where('authorId', whereIn: group)
            .where('visibility', whereIn: ['public', 'followers'])
            .orderBy('createdAt', descending: true)
            .limit(limit)
            .get(),
    ]);
    final posts = [for (final snap in results) ...snap.docs.map(Post.fromDoc)]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return posts.take(limit).toList();
  }

  Future<List<Post>> explore({int limit = 30}) async {
    final snap = await _posts
        .where('visibility', isEqualTo: 'public')
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .get();
    return snap.docs.map(Post.fromDoc).toList();
  }

  Future<List<Post>> byAuthor(
    String authorId, {
    required bool isFollower,
  }) async {
    final snap = await _posts
        .where('authorId', isEqualTo: authorId)
        .where(
          'visibility',
          whereIn: authorId == _uid || isFollower
              ? ['public', 'followers']
              : ['public'],
        )
        .orderBy('createdAt', descending: true)
        .limit(60)
        .get();
    return snap.docs.map(Post.fromDoc).toList();
  }

  Future<void> create({
    required String text,
    required bool followersOnly,
    String? mediaId,
  }) => _posts.add({
    'authorId': _uid,
    'text': text.trim(),
    'mediaId': ?mediaId,
    'visibility': followersOnly ? 'followers' : 'public',
    'likeCount': 0,
    'createdAt': FieldValue.serverTimestamp(),
  });

  Future<void> delete(Post post) async {
    await _posts.doc(post.id).delete();
    if (post.mediaId != null) {
      await _db.collection('media').doc(post.mediaId).delete();
    }
  }

  Stream<Post?> watch(String id) =>
      _posts.doc(id).snapshots().map((d) => d.exists ? Post.fromDoc(d) : null);

  Stream<bool> watchLiked(String postId) => _posts
      .doc(postId)
      .collection('likes')
      .doc(_uid)
      .snapshots()
      .map((d) => d.exists);

  Future<void> setLiked(String postId, bool liked) {
    final post = _posts.doc(postId);
    final like = post.collection('likes').doc(_uid);
    final batch = _db.batch();
    if (liked) {
      batch.set(like, {'createdAt': FieldValue.serverTimestamp()});
    } else {
      batch.delete(like);
    }
    batch.update(post, {'likeCount': FieldValue.increment(liked ? 1 : -1)});
    return batch.commit();
  }

  CollectionReference<Json> _comments(String postId) =>
      _posts.doc(postId).collection('comments');

  Future<int> commentCount(String postId) async =>
      (await _comments(postId).count().get()).count ?? 0;

  Stream<List<Comment>> watchComments(String postId) => _comments(postId)
      .orderBy('createdAt')
      .limit(200)
      .snapshots()
      .map(
        (s) => [
          for (final d in s.docs)
            Comment(
              d.id,
              d.data()['authorId'] as String? ?? '',
              d.data()['text'] as String? ?? '',
              timeOf(d.data()['createdAt']),
            ),
        ],
      );

  Future<void> comment(String postId, String text) => _comments(postId).add({
    'authorId': _uid,
    'text': text.trim(),
    'createdAt': FieldValue.serverTimestamp(),
  });

  Future<void> deleteComment(String postId, String commentId) =>
      _comments(postId).doc(commentId).delete();

  // ─── Stories ──────────────────────────────────────────────

  Future<List<Story>> stories(List<String> followedIds) async {
    final authors = {_uid, ...followedIds}.toList();
    final results = await Future.wait([
      for (final group in chunk(authors))
        _stories
            .where('authorId', whereIn: group)
            .where('visibility', whereIn: ['public', 'followers'])
            .where('expiresAt', isGreaterThan: Timestamp.now())
            .get(),
    ]);
    return [for (final snap in results) ...snap.docs.map(Story.fromDoc)]
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  Future<void> addStory({
    required String text,
    required bool followersOnly,
    String? mediaId,
    int style = 0,
  }) => _stories.add({
    'authorId': _uid,
    'text': text.trim(),
    'mediaId': ?mediaId,
    'style': style,
    'visibility': followersOnly ? 'followers' : 'public',
    'createdAt': FieldValue.serverTimestamp(),
    // Slightly under 24h so a fast device clock cannot exceed the rule limit.
    'expiresAt': Timestamp.fromDate(
      DateTime.now().add(const Duration(hours: 24)),
    ),
  });

  Future<void> deleteStory(Story story) async {
    await _stories.doc(story.id).delete();
    if (story.mediaId != null) {
      await _db.collection('media').doc(story.mediaId).delete();
    }
  }
}
