// PIGEON™ — Session Service
// Manages device sessions in Firestore (subcollection under users)

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/device_session_model.dart';
import 'device_info_helper.dart';

const _kSessionIdKey = 'pigeon_current_session_id';

final sessionServiceProvider = Provider<SessionService>((ref) {
  return SessionService(FirebaseFirestore.instance);
});

class SessionService {
  final FirebaseFirestore _firestore;
  static const _uuid = Uuid();

  SessionService(this._firestore);

  /// Reference to a user's sessions subcollection
  CollectionReference _sessionsRef(String userId) =>
      _firestore.collection('users').doc(userId).collection('sessions');

  // ─── Create Session ──────────────────────────────────────

  /// Creates a new session for the current device and stores the session ID locally.
  /// Returns the created session ID.
  Future<String> createSession({
    required String userId,
    required String email,
    required String loginMethod,
  }) async {
    final sessionId = _uuid.v4();
    final deviceInfo = await DeviceInfoHelper.collectDeviceInfo();

    final session = DeviceSession(
      sessionId: sessionId,
      userId: userId,
      email: email,
      loginMethod: loginMethod,
      deviceModel: deviceInfo['deviceModel'] ?? 'Unknown',
      osName: deviceInfo['osName'] ?? 'Unknown',
      osVersion: deviceInfo['osVersion'] ?? '',
      platform: deviceInfo['platform'] ?? 'unknown',
      browser: deviceInfo['browser']?.isNotEmpty == true
          ? deviceInfo['browser']
          : null,
      loginTime: DateTime.now(),
      lastActive: DateTime.now(),
    );

    await _sessionsRef(userId).doc(sessionId).set(session.toJson());

    // Store session ID locally
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kSessionIdKey, sessionId);

    return sessionId;
  }

  // ─── Remove Session ──────────────────────────────────────

  /// Removes a specific session (kick device).
  Future<void> removeSession(String userId, String sessionId) async {
    await _sessionsRef(userId).doc(sessionId).delete();
  }

  /// Removes the current device's session (on logout).
  Future<void> removeCurrentSession(String userId) async {
    final sessionId = await getCurrentSessionId();
    if (sessionId != null) {
      await removeSession(userId, sessionId);
      await clearLocalSessionId();
    }
  }

  // ─── Update Last Active ──────────────────────────────────

  /// Updates the lastActive timestamp.
  /// Returns [true] if the update succeeded.
  /// Returns [false] if the session doc no longer exists in Firestore
  /// (i.e., it was kicked from another device or is otherwise stale).
  Future<bool> updateLastActive(String userId, String sessionId) async {
    try {
      final docRef = _sessionsRef(userId).doc(sessionId);
      final docSnap = await docRef.get();

      if (!docSnap.exists) {
        // Session was removed from Firestore — stale local ID
        return false;
      }

      await docRef.update({
        'lastActive': DateTime.now().millisecondsSinceEpoch,
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  // ─── Session Existence Check ─────────────────────────────

  /// Checks whether a given session ID still exists in Firestore.
  Future<bool> sessionExists(String userId, String sessionId) async {
    try {
      final doc = await _sessionsRef(userId).doc(sessionId).get();
      return doc.exists;
    } catch (_) {
      return false;
    }
  }

  // ─── Stream Sessions ─────────────────────────────────────

  /// Returns a real-time stream of all active sessions for a user.
  Stream<List<DeviceSession>> streamSessions(String userId) {
    return _sessionsRef(userId)
        .orderBy('loginTime', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                DeviceSession.fromJson(doc.data() as Map<String, dynamic>))
            .toList());
  }

  // ─── Local Session ID ────────────────────────────────────

  /// Gets the current device's session ID from local storage.
  Future<String?> getCurrentSessionId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kSessionIdKey);
  }

  /// Clears the locally stored session ID (used when session is stale/kicked).
  Future<void> clearLocalSessionId() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kSessionIdKey);
  }

  /// Checks if a session ID belongs to the current device.
  Future<bool> isCurrentDevice(String sessionId) async {
    final currentId = await getCurrentSessionId();
    return currentId == sessionId;
  }
}
