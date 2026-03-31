import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'src/router/router.dart';
import 'src/theme/pigeon_theme.dart';
import 'src/theme/theme_notifier.dart';
import 'src/state/session_providers.dart';
import 'src/models/device_session_model.dart';
import 'src/state/auth_state.dart';
import 'src/services/session_service.dart';

/// PIGEON™ — Root Application Widget
class PigeonApp extends ConsumerWidget {
  const PigeonApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeNotifierProvider);

    // Global listener: If our current session is removed from Firestore natively, log out automatically.
    ref.listen<AsyncValue<List<DeviceSession>>>(userSessionsStreamProvider, (prev, next) async {
      final sessions = next.valueOrNull;
      if (sessions != null && sessions.isNotEmpty) {
        final currentSessionId = await ref.read(sessionServiceProvider).getCurrentSessionId();
        if (currentSessionId != null) {
          final isStillValid = sessions.any((s) => s.sessionId == currentSessionId);
          if (!isStillValid) {
            // Wait to ensure we don't rapid-fire on transient empty reads.
            // Force logout and let router handle state.
            ref.read(authProvider.notifier).logout();
            pigeonRouter.go('/login');
          }
        }
      }
    });

    return MaterialApp.router(
      title: 'PIGEON',
      debugShowCheckedModeBanner: false,

      // Theme
      theme: PigeonTheme.light,
      darkTheme: PigeonTheme.dark,
      themeMode: themeMode,

      // Router
      routerConfig: pigeonRouter,
    );
  }
}
