import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import 'ai_byok_service.dart';
import 'e2e_encryption_service.dart';

/// 🏛️ PIGEON™ — Karthix Labs (KX Labs) Universal Auth Architecture
/// Branded: KX Auth™ 2.0
/// Founder & Creator: Jaikarthick T. S. / Karthix Labs
/// Cost Guarantee: $0.00 Forever.
///
/// Features:
/// 1. Unified KX ID identity (@kxlabs.id) for all Karthix Labs applications.
/// 2. Automated profile extraction (Name, Username, DOB, Bio, Avatar) on login.
/// 3. Zero-Cost Firebase Auth integration under the Spark plan.
/// 4. Encrypted Cross-Device BYOK Key Synchronization via Firestore private vault.
/// 5. Offline-safe local credential caching.
class KXAuthService {
  static const String _keyKxId = 'kx_auth_user_id';
  static const String _keyKxMail = 'kx_auth_user_mail';
  static const String _collectionUsers = 'users';
  static const String _collectionKxAccounts = 'kx_accounts';

  static KXAuthService? _instance;
  static KXAuthService get instance => _instance ??= KXAuthService._();
  KXAuthService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Check whether a desired KX username is available
  Future<bool> isUsernameAvailable(String rawUsername) async {
    final username = cleanUsername(rawUsername);
    if (username.length < 3) return false;
    final doc = await _db.collection(_collectionKxAccounts).doc(username).get();
    return !doc.exists;
  }

  /// Clean & format username string
  static String cleanUsername(String input) {
    return input.replaceAll('@', '').replaceAll('kxlabs.id', '').replaceAll('.', '').toLowerCase().trim();
  }

  /// Format as official KX Mail: username@kxlabs.id
  static String formatKxMail(String input) {
    final clean = cleanUsername(input);
    return '$clean@kxlabs.id';
  }

  /// Register a brand new Karthix Labs Universal Account
  Future<UserCredential> registerKxAccount({
    required String fullName,
    required String rawUsername,
    required String dob,
    required String bio,
    required String password,
    String? avatarValue,
  }) async {
    final username = cleanUsername(rawUsername);
    final kxMail = formatKxMail(username);

    // 1. Create account in Firebase Auth with @kxlabs.id identity
    final cred = await _auth.createUserWithEmailAndPassword(
      email: kxMail,
      password: password,
    );

    final uid = cred.user!.uid;
    final kxId = _generateKxId(uid, username);

    final avatarVal = (avatarValue != null && avatarValue.isNotEmpty)
        ? avatarValue
        : (fullName.isNotEmpty ? fullName[0].toUpperCase() : 'K');

    // 2. Build official PigeonUser record
    final pigeonUser = PigeonUser(
      id: uid,
      displayName: fullName.trim(),
      username: username,
      email: kxMail,
      bio: bio.trim(),
      aboutMe: 'Karthix Labs Universal Citizen // KX Auth Verified',
      avatarType: 'initials',
      avatarValue: avatarVal,
      joinedAt: DateTime.now(),
      lastSeen: DateTime.now(),
      isOnline: true,
      isVerified: true, // All native KX Auth accounts receive the verified badge
      badges: ['kx_verified', 'karthix_prime', 'pigeon_founder_network'],
    );

    // 3. Persist to Firestore: users/{uid}
    await _db.collection(_collectionUsers).doc(uid).set({
      ...pigeonUser.toJson(),
      'kxId': kxId,
      'kxMail': kxMail,
      'dob': dob,
      'kxTier': 'Karthix Prime',
      'kxVerified': true,
      'kxVersion': '2.0',
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    // 4. Persist to universal KX Accounts directory: kx_accounts/{username}
    await _db.collection(_collectionKxAccounts).doc(username).set({
      'uid': uid,
      'kxId': kxId,
      'kxMail': kxMail,
      'username': username,
      'displayName': fullName.trim(),
      'dob': dob,
      'bio': bio.trim(),
      'avatarValue': avatarVal,
      'isVerified': true,
      'tier': 'Karthix Prime',
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    // 5. Update Firebase Auth user profile display name
    await cred.user!.updateDisplayName(fullName.trim());

    // 6. Cache locally in SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyKxId, kxId);
    await prefs.setString(_keyKxMail, kxMail);

    debugPrint('[KXAuthService] ✓ Successfully registered KX Account: $kxMail ($kxId)');
    return cred;
  }

  /// Sign In with KX Auth (accepts username or username@kxlabs.id)
  Future<UserCredential> signInWithKxAuth({
    required String identifier,
    required String password,
  }) async {
    final kxMail = identifier.contains('@')
        ? identifier.trim().toLowerCase()
        : formatKxMail(identifier);

    final cred = await _auth.signInWithEmailAndPassword(
      email: kxMail,
      password: password,
    );

    final uid = cred.user!.uid;

    // Automatically extract/sync KX Profile into users/{uid} if missing
    await syncAndExtractProfile(uid, kxMail);

    // Restore BYOK keys if backed up
    await restoreKeysFromCloud(uid);

    return cred;
  }

  /// Automatically extract profile attributes from kx_accounts directory
  Future<void> syncAndExtractProfile(String uid, String kxMail) async {
    try {
      final userDoc = await _db.collection(_collectionUsers).doc(uid).get();
      final username = cleanUsername(kxMail);

      // Fetch from kx_accounts
      final kxDoc = await _db.collection(_collectionKxAccounts).doc(username).get();
      final kxData = kxDoc.data() ?? {};

      final displayName = (kxData['displayName'] as String?) ??
          credDisplayName() ??
          (username.isNotEmpty ? username[0].toUpperCase() + username.substring(1) : 'KX User');
      final bio = (kxData['bio'] as String?) ?? 'Karthix Labs Universal Citizen';
      final dob = (kxData['dob'] as String?) ?? '';
      final avatarVal = (kxData['avatarValue'] as String?) ??
          (displayName.isNotEmpty ? displayName[0].toUpperCase() : 'K');
      final kxId = (kxData['kxId'] as String?) ?? _generateKxId(uid, username);

      if (!userDoc.exists || userDoc.data() == null) {
        // Create full PigeonUser profile automatically
        final pigeonUser = PigeonUser(
          id: uid,
          displayName: displayName,
          username: username,
          email: kxMail,
          bio: bio,
          avatarType: 'initials',
          avatarValue: avatarVal,
          joinedAt: DateTime.now(),
          lastSeen: DateTime.now(),
          isOnline: true,
          isVerified: true,
          badges: ['kx_verified', 'karthix_prime'],
        );

        await _db.collection(_collectionUsers).doc(uid).set({
          ...pigeonUser.toJson(),
          'kxId': kxId,
          'kxMail': kxMail,
          'dob': dob,
          'kxTier': 'Karthix Prime',
          'kxVerified': true,
          'kxVersion': '2.0',
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      // Cache locally
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyKxId, kxId);
      await prefs.setString(_keyKxMail, kxMail);

      debugPrint('[KXAuthService] ✓ Auto-extracted & synchronized profile for $kxMail');
    } catch (e) {
      debugPrint('[KXAuthService] Profile auto-extraction notice: $e');
    }
  }

  String? credDisplayName() {
    return _auth.currentUser?.displayName;
  }

  String _generateKxId(String uid, String username) {
    final prefix = username.length >= 4
        ? username.substring(0, 4).toUpperCase()
        : (uid.length >= 4 ? uid.substring(0, 4).toUpperCase() : 'KXLB');
    final suffix = (uid.hashCode.abs() % 9000 + 1000).toString();
    return 'KX-$prefix-$suffix';
  }

  /// Generates or retrieves a formatted KX ID for a given user UID
  Future<String> getOrCreateKxId(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString(_keyKxId);
    if (cached != null && cached.isNotEmpty) return cached;

    final kxId = _generateKxId(uid, 'USER');
    await prefs.setString(_keyKxId, kxId);

    try {
      await _db.collection(_collectionUsers).doc(uid).set({
        'kxId': kxId,
        'kxTier': 'Karthix Prime',
        'kxVerified': true,
        'kxVersion': '2.0',
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('[KXAuthService] Failed to sync KX ID to cloud: $e');
    }

    return kxId;
  }

  /// Syncs local BYOK API Keys to Firestore (encrypted client-side)
  Future<void> syncKeysToCloud(String uid) async {
    try {
      final gemini = AIByokService.instance.geminiApiKey;
      final openai = AIByokService.instance.openAiApiKey;
      final openrouter = AIByokService.instance.openRouterApiKey;

      if (gemini == null && openai == null && openrouter == null) return;

      final payload = jsonEncode({
        'gemini': gemini,
        'openai': openai,
        'openrouter': openrouter,
        'syncedAt': DateTime.now().toIso8601String(),
      });

      // Encrypt payload using user's private key
      final userKey = PigeonE2EService.instance.deriveDirectChatKey(uid, 'kx_byok_vault');
      final encryptedPayload = PigeonE2EService.instance.encrypt(
        plainText: payload,
        key: userKey,
      );

      await _db.collection(_collectionUsers).doc(uid).collection('private').doc('byok_keys').set({
        'encryptedKeys': encryptedPayload,
        'version': '2.0',
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      debugPrint('[KXAuthService] ✓ Successfully synced encrypted BYOK keys to cloud vault.');
    } catch (e) {
      debugPrint('[KXAuthService] Cloud key sync failed: $e');
    }
  }

  /// Restores encrypted BYOK keys from cloud vault to local device
  Future<bool> restoreKeysFromCloud(String uid) async {
    try {
      final doc = await _db
          .collection(_collectionUsers)
          .doc(uid)
          .collection('private')
          .doc('byok_keys')
          .get();

      if (!doc.exists || doc.data() == null) return false;

      final encryptedPayload = doc.data()!['encryptedKeys'] as String?;
      if (encryptedPayload == null || !PigeonE2EService.instance.isEncrypted(encryptedPayload)) {
        return false;
      }

      final userKey = PigeonE2EService.instance.deriveDirectChatKey(uid, 'kx_byok_vault');
      final decryptedJson = PigeonE2EService.instance.decrypt(
        cipherText: encryptedPayload,
        key: userKey,
      );

      final map = jsonDecode(decryptedJson) as Map<String, dynamic>;
      final gemini = map['gemini'] as String?;
      final openai = map['openai'] as String?;
      final openrouter = map['openrouter'] as String?;

      if (gemini != null && gemini.isNotEmpty) {
        await AIByokService.instance.setGeminiKey(gemini);
      }
      if (openai != null && openai.isNotEmpty) {
        await AIByokService.instance.setOpenAiKey(openai);
      }
      if (openrouter != null && openrouter.isNotEmpty) {
        await AIByokService.instance.setOpenRouterKey(openrouter);
      }

      debugPrint('[KXAuthService] ✓ Restored BYOK keys from cloud vault across devices.');
      return true;
    } catch (e) {
      debugPrint('[KXAuthService] Cloud key restore failed: $e');
      return false;
    }
  }
}
