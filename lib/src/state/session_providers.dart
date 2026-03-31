// PIGEON™ — Session Riverpod Providers
// Provides real-time session streams and current session ID

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/device_session_model.dart';
import '../services/firebase_auth_service.dart';
import '../services/session_service.dart';

final authStateChangesProvider = StreamProvider<User?>((ref) {
  return ref.watch(firebaseAuthProvider).authStateChanges;
});

/// Streams all active sessions for the currently authenticated user.
final userSessionsStreamProvider = StreamProvider<List<DeviceSession>>((ref) {
  final user = ref.watch(authStateChangesProvider).value;

  if (user == null) {
    return Stream.value([]);
  }

  // To ensure the provider rebuilds properly if auth states change 
  // (though the screen is typically recreated), we use streamSessions
  final sessionService = ref.watch(sessionServiceProvider);
  return sessionService.streamSessions(user.uid);
});

/// Provides the current device's session ID from SharedPreferences.
final currentSessionIdProvider = FutureProvider<String?>((ref) async {
  final sessionService = ref.watch(sessionServiceProvider);
  return sessionService.getCurrentSessionId();
});
