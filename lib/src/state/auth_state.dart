import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/firebase_auth_service.dart';
import '../services/session_service.dart';
import '../services/user_service.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

enum AuthStatus {
  initial,
  unauthenticated,
  needsOnboarding,
  authenticated,
}

class AuthNotifier extends StateNotifier<AuthStatus> {
  final Ref _ref;
  Timer? _heartbeatTimer;

  AuthNotifier(this._ref) : super(AuthStatus.initial) {
    _init();
  }

  void _init() {
    final authService = _ref.read(firebaseAuthProvider);
    authService.authStateChanges.listen((user) async {
      if (user == null) {
        _stopHeartbeat();
        FirebaseAnalytics.instance.setUserId(id: null);
        state = AuthStatus.unauthenticated;
      } else {
        // User is authenticated in Firebase Auth — check if they have a profile
        final userService = _ref.read(userServiceProvider);
        final pigeonUser = await userService.getUser(user.uid);

        if (pigeonUser == null) {
          // No profile found, user needs to onboard
          state = AuthStatus.needsOnboarding;
        } else {
          // Profile exists — fully onboarded user
          state = AuthStatus.authenticated;

          // Set user as online
          try {
            await userService.setOnlineStatus(user.uid);
            await FirebaseAnalytics.instance.setUserId(id: user.uid);
            await FirebaseAnalytics.instance.logLogin(loginMethod: 'email_or_google');
          } catch (e) {
            debugPrint('Failed to set online status: $e');
          }

          // Register device session for this login
          await _registerSession(user.uid, pigeonUser.email);

          // Start heartbeat to keep online status fresh
          _startHeartbeat(user.uid);
        }
      }
    });
  }

  // ─── Session Management ──────────────────────────────────

  /// Registers a device session after successful authentication.
  /// Handles the stale-session-ID case: if the locally stored session ID
  /// no longer exists in Firestore (e.g., kicked), clears it and creates fresh.
  Future<void> _registerSession(String userId, String email) async {
    try {
      final sessionService = _ref.read(sessionServiceProvider);
      final existingId = await sessionService.getCurrentSessionId();

      if (existingId != null) {
        // Try to update lastActive — returns false if the session doc is missing
        final isAlive = await sessionService.updateLastActive(userId, existingId);
        if (isAlive) {
          // Session is valid and refreshed — nothing more to do
          return;
        }
        // Stale session ID: clear local storage and fall through to create a new one
        await sessionService.clearLocalSessionId();
        debugPrint('[Session] Stale session ID cleared, creating new session.');
      }

      // Determine login method from Firebase provider data
      final authService = _ref.read(firebaseAuthProvider);
      final user = authService.currentUser;
      String loginMethod = 'email';
      if (user != null) {
        final providers = user.providerData.map((p) => p.providerId).toList();
        if (providers.contains('google.com')) {
          loginMethod = 'google';
        }
      }

      await sessionService.createSession(
        userId: userId,
        email: email,
        loginMethod: loginMethod,
      );
      debugPrint('[Session] New session created.');
    } catch (e) {
      debugPrint('Session registration error: $e');
    }
  }

  // ─── Heartbeat (Online Presence) ─────────────────────────

  /// Starts a periodic heartbeat that keeps the user's online status fresh.
  /// Every 3 minutes, updates `isOnline: true` + `lastSeen: now` in Firestore.
  void _startHeartbeat(String userId) {
    _stopHeartbeat(); // Clear any existing timer
    _heartbeatTimer = Timer.periodic(const Duration(minutes: 3), (_) async {
      try {
        await _ref.read(userServiceProvider).updateHeartbeat(userId);
      } catch (e) {
        debugPrint('Heartbeat error: $e');
      }
    });
  }

  void _stopHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
  }

  // ─── Public Methods ──────────────────────────────────────

  void refreshState() {
    final user = _ref.read(firebaseAuthProvider).currentUser;
    if (user != null) {
      _ref.read(userServiceProvider).getUser(user.uid).then((pigeonUser) {
        if (pigeonUser == null) {
          state = AuthStatus.needsOnboarding;
        } else {
          state = AuthStatus.authenticated;
        }
      });
    } else {
      state = AuthStatus.unauthenticated;
    }
  }

  void logout() async {
    _stopHeartbeat();

    // Set user offline before signing out
    try {
      final authService = _ref.read(firebaseAuthProvider);
      final user = authService.currentUser;
      if (user != null) {
        final userService = _ref.read(userServiceProvider);
        await userService.setOfflineStatus(user.uid);

        final sessionService = _ref.read(sessionServiceProvider);
        await sessionService.removeCurrentSession(user.uid);
      }
    } catch (e) {
      debugPrint('Logout cleanup error: $e');
    }

    await _ref.read(firebaseAuthProvider).signOut();
  }

  @override
  void dispose() {
    _stopHeartbeat();
    super.dispose();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthStatus>((ref) {
  return AuthNotifier(ref);
});
