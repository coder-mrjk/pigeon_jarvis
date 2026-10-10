import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'ai_byok_service.dart';
import 'e2e_encryption_service.dart';

/// 🏛️ PIGEON™ — Karthix Labs (KX Labs) Universal Auth Architecture
/// Branded: KX Auth™ 2.0
/// Owner: Jaikarthick T. S. / Karthix Labs
/// Cost Guarantee: $0.00 Forever.
///
/// Features:
/// 1. Unified KX ID identity for all current and future Karthix Labs applications.
/// 2. Encrypted Cross-Device BYOK Key Synchronization via Firestore.
/// 3. Offline-safe local credential caching.
class KXAuthService {
  static const String _keyKxId = 'kx_auth_user_id';
  static const String _collectionUsers = 'users';

  static KXAuthService? _instance;
  static KXAuthService get instance => _instance ??= KXAuthService._();
  KXAuthService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Generates or retrieves a formatted KX ID for a given user UID
  /// Format: KX-ABCD-1234
  Future<String> getOrCreateKxId(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString(_keyKxId);
    if (cached != null && cached.isNotEmpty) return cached;

    // Generate deterministic KX ID
    final prefix = uid.length >= 4
        ? uid.substring(0, 4).toUpperCase()
        : 'USER';
    final suffix = (uid.hashCode.abs() % 9000 + 1000).toString();
    final kxId = 'KX-$prefix-$suffix';

    await prefs.setString(_keyKxId, kxId);

    // Persist to Firestore user document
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
