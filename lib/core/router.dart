import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/providers.dart';
import '../features/auth/auth_screens.dart';
import '../features/chat/chat_list.dart';
import '../features/chat/chat_screen.dart';
import '../features/chat/group_screens.dart';
import '../features/explore/explore_screen.dart';
import '../features/home/home_screen.dart';
import '../features/jarvis/jarvis_screen.dart';
import '../features/jarvis/jarvis_settings.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/profile/profile_screens.dart';
import '../features/settings/settings_screens.dart';
import '../features/settings/sign_in_methods.dart';
import '../features/shell/app_shell.dart';
import '../features/spaces/space_screens.dart';
import 'widgets.dart';

final _rootKey = GlobalKey<NavigatorState>();

/// Where each session state is allowed to be.
String? redirectFor(SessionStatus status, String path) {
  if (path.startsWith('/legal')) return null;
  const gates = {
    SessionStatus.loading: '/splash',
    SessionStatus.signedOut: '/sign-in',
    SessionStatus.needsProfile: '/setup',
    SessionStatus.needsUnlock: '/unlock',
  };
  final gate = gates[status];
  if (gate != null) return path == gate ? null : gate;
  return gates.containsValue(path) || path == '/' ? '/home' : null;
}

final routerProvider = Provider<GoRouter>((ref) {
  // Opened pages get their own address, so the browser's Back button and
  // refresh behave as people expect.
  GoRouter.optionURLReflectsImperativeAPIs = true;
  final refresh = ValueNotifier(0);
  ref.listen(
    sessionProvider.select((s) => s.status),
    (_, _) => refresh.value++,
  );
  ref.onDispose(refresh.dispose);

  GoRoute page(String path, Widget Function(GoRouterState state) build) =>
      GoRoute(
        path: path,
        parentNavigatorKey: _rootKey,
        builder: (_, state) =>
            Aurora(ai: path == '/settings/jarvis', child: build(state)),
      );

  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (_, state) =>
        redirectFor(ref.read(sessionProvider).status, state.uri.path),
    routes: [
      page('/splash', (_) => const SplashScreen()),
      page('/sign-in', (_) => const SignInScreen()),
      page('/setup', (_) => const SetupScreen()),
      page('/unlock', (_) => const UnlockScreen()),
      page('/legal/:doc', (s) => LegalScreen(doc: s.pathParameters['doc']!)),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/chats',
                builder: (_, _) => const ChatListScreen(),
              ),
              GoRoute(
                path: '/chats/:id',
                builder: (_, s) =>
                    ChatListScreen(openChatId: s.pathParameters['id']),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/jarvis', builder: (_, _) => const JarvisScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/spaces', builder: (_, _) => const SpacesScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/me', builder: (_, _) => const ProfileScreen()),
            ],
          ),
        ],
      ),
      page('/explore', (_) => const ExploreScreen()),
      page('/activity', (_) => const NotificationsScreen()),
      page('/u/:id', (s) => ProfileScreen(userId: s.pathParameters['id'])),
      page(
        '/u/:id/:list',
        (s) => PeopleScreen(
          userId: s.pathParameters['id']!,
          followers: s.pathParameters['list'] == 'followers',
        ),
      ),
      page('/edit-profile', (_) => const EditProfileScreen()),
      page('/new-chat', (_) => const NewChatScreen()),
      page(
        '/chat-info/:id',
        (s) => ChatInfoScreen(chatId: s.pathParameters['id']!),
      ),
      page('/chat/:id', (s) => ChatScreen(chatId: s.pathParameters['id']!)),
      page('/space/:id', (s) => SpaceScreen(spaceId: s.pathParameters['id']!)),
      page(
        '/space/:id/:channel',
        (s) => ChannelScreen(
          spaceId: s.pathParameters['id']!,
          channelId: s.pathParameters['channel']!,
        ),
      ),
      page('/settings', (_) => const SettingsScreen()),
      page('/settings/sign-in', (_) => const SignInMethodsScreen()),
      page('/settings/devices', (_) => const DevicesScreen()),
      page('/settings/blocked', (_) => const BlockedScreen()),
      page('/settings/jarvis', (_) => const JarvisSettingsScreen()),
    ],
    errorBuilder: (context, _) => Aurora(
      child: Scaffold(
        appBar: AppBar(),
        body: Center(
          child: TextButton(
            onPressed: () => context.go('/home'),
            child: const Text('This page does not exist. Go home.'),
          ),
        ),
      ),
    ),
  );
});
