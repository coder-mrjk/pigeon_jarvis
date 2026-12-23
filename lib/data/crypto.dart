import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';

/// End-to-end encryption for chats.
///
/// - Every account has an X25519 identity key pair. The private half stays on
///   the device (and, optionally, in a passphrase-encrypted backup).
/// - Every chat has a random AES-256 key per "epoch". That key is wrapped once
///   per member with an X25519 shared secret, so the server only ever stores
///   wrapped keys and ciphertext.
/// - Messages and attachments are sealed with AES-256-GCM.
///
/// Limits, stated plainly: public keys are served by Firestore, so compare
/// safety numbers to rule out substitution, and there is no per-message
/// forward secrecy.
class PigeonCrypto {
  PigeonCrypto._();

  static final _x25519 = X25519();
  static final _aead = AesGcm.with256bits();
  static final _hkdf = Hkdf(hmac: Hmac.sha256(), outputLength: 32);
  static const backupIterations = 310000;

  static Uint8List randomBytes(int length) {
    final random = Random.secure();
    return Uint8List.fromList(
      List.generate(length, (_) => random.nextInt(256)),
    );
  }

  static Future<IdentityKeys> generateIdentity() async {
    final pair = await _x25519.newKeyPair();
    final private = await pair.extractPrivateKeyBytes();
    final public = await pair.extractPublicKey();
    return IdentityKeys(
      Uint8List.fromList(private),
      base64Encode(public.bytes),
    );
  }

  static Future<IdentityKeys> identityFromPrivate(Uint8List private) async {
    final pair = await _x25519.newKeyPairFromSeed(private);
    final public = await pair.extractPublicKey();
    return IdentityKeys(private, base64Encode(public.bytes));
  }

  // ─── Sealing ──────────────────────────────────────────────

  static Future<Sealed> seal(
    List<int> clear,
    List<int> key, {
    String context = '',
  }) async {
    final box = await _aead.encrypt(
      clear,
      secretKey: SecretKey(key),
      nonce: randomBytes(12),
      aad: utf8.encode(context),
    );
    return Sealed(
      Uint8List.fromList(box.nonce),
      Uint8List.fromList([...box.cipherText, ...box.mac.bytes]),
    );
  }

  /// Throws [SecretBoxAuthenticationError] if the key, data or context differ.
  static Future<Uint8List> open(
    Sealed sealed,
    List<int> key, {
    String context = '',
  }) async {
    final data = sealed.cipher;
    if (data.length < 16) throw const FormatException('Ciphertext too short');
    final clear = await _aead.decrypt(
      SecretBox(
        data.sublist(0, data.length - 16),
        nonce: sealed.nonce,
        mac: Mac(data.sublist(data.length - 16)),
      ),
      secretKey: SecretKey(key),
      aad: utf8.encode(context),
    );
    return Uint8List.fromList(clear);
  }

  // ─── Chat key wrapping ────────────────────────────────────

  static Future<List<int>> _wrappingKey(
    IdentityKeys mine,
    String theirPublicKey,
    String context,
  ) async {
    final pair = await _x25519.newKeyPairFromSeed(mine.privateKey);
    final shared = await _x25519.sharedSecretKey(
      keyPair: pair,
      remotePublicKey: SimplePublicKey(
        base64Decode(theirPublicKey),
        type: KeyPairType.x25519,
      ),
    );
    final derived = await _hkdf.deriveKey(
      secretKey: shared,
      info: utf8.encode('pigeon/wrap/v1|$context'),
      nonce: const [],
    );
    return derived.extractBytes();
  }

  /// Wraps [chatKey] so that only the owner of [recipientPublicKey] can read it.
  static Future<WrappedKey> wrapKey({
    required Uint8List chatKey,
    required IdentityKeys mine,
    required String recipientPublicKey,
    required String context,
  }) async {
    final kek = await _wrappingKey(mine, recipientPublicKey, context);
    return WrappedKey(
      from: mine.publicKey,
      to: recipientPublicKey,
      sealed: await seal(chatKey, kek, context: context),
    );
  }

  static Future<Uint8List> unwrapKey({
    required WrappedKey wrapped,
    required IdentityKeys mine,
    required String context,
  }) async {
    final kek = await _wrappingKey(mine, wrapped.from, context);
    return open(wrapped.sealed, kek, context: context);
  }

  // ─── Passphrase backup ────────────────────────────────────

  static Future<List<int>> _backupKey(
    String passphrase,
    List<int> salt,
    int iterations,
  ) async {
    final kdf = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: iterations,
      bits: 256,
    );
    final key = await kdf.deriveKey(
      secretKey: SecretKey(utf8.encode(passphrase)),
      nonce: salt,
    );
    return key.extractBytes();
  }

  static Future<Map<String, dynamic>> backupIdentity(
    IdentityKeys keys,
    String passphrase, {
    int iterations = backupIterations,
  }) async {
    final salt = randomBytes(16);
    final kek = await _backupKey(passphrase, salt, iterations);
    final sealed = await seal(
      keys.privateKey,
      kek,
      context: 'pigeon/backup/v1',
    );
    return {
      'salt': base64Encode(salt),
      'iterations': iterations,
      ...sealed.toMap(),
    };
  }

  /// Returns null when the passphrase is wrong.
  static Future<IdentityKeys?> restoreIdentity(
    Map<String, dynamic> backup,
    String passphrase,
  ) async {
    final kek = await _backupKey(
      passphrase,
      base64Decode(backup['salt'] as String),
      backup['iterations'] as int,
    );
    try {
      final private = await open(
        Sealed.fromMap(backup),
        kek,
        context: 'pigeon/backup/v1',
      );
      return await identityFromPrivate(private);
    } on SecretBoxAuthenticationError {
      return null;
    }
  }

  /// A number both people can compare to confirm nobody swapped a key.
  static Future<String> safetyNumber(String keyA, String keyB) async {
    final sorted = [keyA, keyB]..sort();
    final hash = await Sha256().hash(utf8.encode(sorted.join('|')));
    return List.generate(8, (i) {
      final chunk = (hash.bytes[i * 2] << 8) | hash.bytes[i * 2 + 1];
      return chunk.toString().padLeft(5, '0');
    }).join(' ');
  }
}

@immutable
class IdentityKeys {
  const IdentityKeys(this.privateKey, this.publicKey);
  final Uint8List privateKey;
  final String publicKey; // base64
}

@immutable
class Sealed {
  const Sealed(this.nonce, this.cipher);
  final Uint8List nonce;
  final Uint8List cipher; // ciphertext followed by the 16 byte tag

  Map<String, dynamic> toMap() => {
    'nonce': base64Encode(nonce),
    'cipher': base64Encode(cipher),
  };

  factory Sealed.fromMap(Map<String, dynamic> map) => Sealed(
    base64Decode(map['nonce'] as String),
    base64Decode(map['cipher'] as String),
  );
}

@immutable
class WrappedKey {
  const WrappedKey({
    required this.from,
    required this.to,
    required this.sealed,
  });
  final String from;
  final String to;
  final Sealed sealed;

  Map<String, dynamic> toMap() => {'from': from, 'to': to, ...sealed.toMap()};

  factory WrappedKey.fromMap(Map<String, dynamic> map) => WrappedKey(
    from: map['from'] as String,
    to: map['to'] as String,
    sealed: Sealed.fromMap(map),
  );
}
