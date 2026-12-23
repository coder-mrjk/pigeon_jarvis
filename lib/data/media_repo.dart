import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'crypto.dart';
import 'models.dart';

/// Attachments are stored as Firestore documents, so the app runs entirely on
/// the free tier with no storage bucket. One document holds at most ~880 KB.
class MediaRepo {
  MediaRepo(this._db, this._uid);
  final FirebaseFirestore _db;
  final String _uid;

  static const maxBytes = 880 * 1000;
  final _cache = <String, Uint8List>{};
  int _cacheSize = 0;

  Future<String> _put(Uint8List bytes, String contentType) async {
    if (bytes.length > maxBytes) {
      throw const MediaTooLarge();
    }
    final doc = _db.collection('media').doc();
    await doc.set({
      'ownerId': _uid,
      'data': Blob(bytes),
      'contentType': contentType,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  /// Uploads public media (posts, stories, avatars).
  Future<String> uploadPublic(Uint8List bytes, String contentType) =>
      _put(bytes, contentType);

  /// Encrypts before uploading. The key travels inside the encrypted message.
  Future<MediaRef> uploadEncrypted(
    Uint8List bytes, {
    required String contentType,
    String name = '',
    int? durationMs,
  }) async {
    final key = PigeonCrypto.randomBytes(32);
    final sealed = await PigeonCrypto.seal(bytes, key);
    final id = await _put(sealed.cipher, 'application/octet-stream');
    _remember(id, bytes);
    return MediaRef(
      id: id,
      contentType: contentType,
      name: name,
      size: bytes.length,
      key: base64Encode(key),
      nonce: base64Encode(sealed.nonce),
      durationMs: durationMs,
    );
  }

  Uint8List? cached(String id) => _cache[id];

  Future<Uint8List> load(String id) async {
    final hit = _cache[id];
    if (hit != null) return hit;
    final doc = await _db.collection('media').doc(id).get();
    final blob = doc.data()?['data'] as Blob?;
    if (blob == null) throw StateError('Attachment is no longer available');
    _remember(id, blob.bytes);
    return blob.bytes;
  }

  Future<Uint8List> loadRef(MediaRef ref) async {
    if (ref.key == null) return load(ref.id);
    final hit = _cache[ref.id];
    if (hit != null) return hit;
    final doc = await _db.collection('media').doc(ref.id).get();
    final blob = doc.data()?['data'] as Blob?;
    if (blob == null) throw StateError('Attachment is no longer available');
    final clear = await PigeonCrypto.open(
      Sealed(base64Decode(ref.nonce!), blob.bytes),
      base64Decode(ref.key!),
    );
    _remember(ref.id, clear);
    return clear;
  }

  Future<void> delete(String id) => _db.collection('media').doc(id).delete();

  void _remember(String id, Uint8List bytes) {
    if (_cache.containsKey(id)) return;
    _cache[id] = bytes;
    _cacheSize += bytes.length;
    while (_cacheSize > 30 * 1000 * 1000 && _cache.length > 1) {
      _cacheSize -= _cache.remove(_cache.keys.first)!.length;
    }
  }
}

class MediaTooLarge implements Exception {
  const MediaTooLarge();
  @override
  String toString() => 'That file is too large. The limit is 880 KB.';
}
