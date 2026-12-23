import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'crypto.dart';

/// Device-only secret storage (Android Keystore; encrypted storage on web).
/// Nothing written here is ever uploaded in readable form.
class KeyStore {
  KeyStore([this._storage = const FlutterSecureStorage()]);
  final FlutterSecureStorage _storage;

  Future<IdentityKeys?> readIdentity(String uid) async {
    final value = await _storage.read(key: 'identity_$uid');
    if (value == null) return null;
    return PigeonCrypto.identityFromPrivate(base64Decode(value));
  }

  Future<void> writeIdentity(String uid, IdentityKeys keys) => _storage.write(
    key: 'identity_$uid',
    value: base64Encode(keys.privateKey),
  );

  Future<String?> read(String key) => _storage.read(key: key);

  Future<void> write(String key, String? value) =>
      value == null || value.isEmpty
      ? _storage.delete(key: key)
      : _storage.write(key: key, value: value);

  Future<void> wipe() => _storage.deleteAll();
}
