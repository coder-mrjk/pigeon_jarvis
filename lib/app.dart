import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/router.dart';
import 'core/theme.dart';
import 'data/providers.dart';

class ThemeModeController extends Notifier<ThemeMode> {
  static const _key = 'pigeon_theme_mode';

  @override
  ThemeMode build() {
    SharedPreferences.getInstance().then((prefs) {
      state =
          ThemeMode.values.asNameMap()[prefs.getString(_key)] ??
          ThemeMode.system;
    });
    return ThemeMode.system;
  }

  Future<void> set(ThemeMode mode) async {
    state = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, mode.name);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);

final _messenger = GlobalKey<ScaffoldMessengerState>();

class PigeonApp extends ConsumerWidget {
  const PigeonApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(noticeProvider, (_, message) {
      if (message == null) return;
      _messenger.currentState
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            duration: const Duration(seconds: 7),
          ),
        );
      ref.read(noticeProvider.notifier).state = null;
    });
    return MaterialApp.router(
      scaffoldMessengerKey: _messenger,
      title: 'PIGEON',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: ref.watch(themeModeProvider),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
