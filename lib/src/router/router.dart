import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import '../pages/auth/splash_screen.dart';
import '../pages/auth/login_screen.dart';
import '../pages/auth/register_screen.dart';
import '../pages/auth/kx_register_screen.dart';
import '../pages/auth/forgot_password_screen.dart';
import '../pages/auth/onboarding_screen.dart';
import '../pages/auth/welcome_booklet_screen.dart';
import '../pages/auth/loading_screen.dart';
import '../pages/home/home_screen.dart';
import '../pages/chat/chat_screen.dart';
import '../pages/groups/groups_screen.dart';
import '../pages/groups/communities_screen.dart';
import '../pages/groups/community_detail_screen.dart';
import '../pages/groups/create_group_wizard.dart';
import '../pages/groups/create_community_wizard.dart';
import '../pages/groups/group_info_screen.dart';
import '../pages/ai/ai_home_screen.dart';
import '../pages/ai/ai_settings_screen.dart';
import '../pages/search/search_screen.dart';
import '../pages/profile/profile_screen.dart';
import '../pages/profile/edit_profile_screen.dart';
import '../pages/profile/linked_devices_screen.dart';
import '../pages/profile/notifications_screen.dart';
import '../pages/profile/user_profile_screen.dart';
import '../pages/profile/about_screen.dart';
import '../pages/profile/help_screen.dart';
import '../pages/profile/feedback_screen.dart';
import '../pages/profile/guide_screen.dart';
import '../pages/profile/friends_screen.dart';
import '../pages/profile/inbox_screen.dart';
import '../pages/profile/download_app_screen.dart';
import '../pages/legal/privacy_policy_screen.dart';
import '../pages/legal/terms_of_service_screen.dart';
import '../widgets/glass/glass_navigation_bar.dart';
import '../widgets/ai/multiverse_portal_transition.dart';
import '../widgets/ai/multiverse_warp_portal_screen.dart';

/// PIGEON Router — GoRouter configuration
final pigeonRouter = GoRouter(
  initialLocation: '/',
  observers: [
    FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance),
  ],
  routes: [
    // ─── Auth Routes ──────────────────────────────
    GoRoute(
      path: '/',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/welcome',
      builder: (context, state) => const WelcomeBookletScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/kx-register',
      builder: (context, state) => const KXRegisterScreen(),
    ),
    GoRoute(
      path: '/forgot-password',
      builder: (context, state) => const ForgotPasswordScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      path: '/loading',
      builder: (context, state) => const LoadingScreen(),
    ),

    // ─── Legal Routes ──────────────────────────────
    GoRoute(
      path: '/privacy-policy',
      builder: (context, state) => const PrivacyPolicyScreen(),
    ),
    GoRoute(
      path: '/terms-of-service',
      builder: (context, state) => const TermsOfServiceScreen(),
    ),

    // ─── Chat Route (outside shell — no bottom nav) ──
    GoRoute(
      path: '/chat/:chatId',
      builder: (context, state) {
        final chatId = state.pathParameters['chatId'] ?? 'chat_1';
        return ChatScreen(chatId: chatId);
      },
    ),

    // ─── Multiverse Warp Portal (10s cinematic experience outside shell) ──
    GoRoute(
      path: '/multiverse-warp',
      builder: (context, state) => const MultiverseWarpPortalScreen(),
    ),

    // ─── Main App Shell (with bottom nav) ──────────
    ShellRoute(
      builder: (context, state, child) =>
          _MainShell(child: child),
      routes: [
        GoRoute(
          path: '/home',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: HomeScreen(),
          ),
        ),
        GoRoute(
          path: '/groups',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: GroupsScreen(),
          ),
        ),
        GoRoute(
          path: '/communities',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: CommunitiesScreen(),
          ),
        ),
        GoRoute(
          path: '/ai',
          redirect: (context, state) {
            if (!MultiverseWarpPortalScreen.hasWarpedThisSession) {
              return '/multiverse-warp';
            }
            return null;
          },
          pageBuilder: (context, state) => buildQuantumSingularityPage(
            key: state.pageKey,
            child: const AIHomeScreen(),
          ),
        ),
        GoRoute(
          path: '/search',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: SearchScreen(),
          ),
        ),
        GoRoute(
          path: '/profile',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: ProfileScreen(),
          ),
        ),
      ],
    ),
    
    // ─── Profile Sub-Routes (outside shell) ─────────
    GoRoute(
      path: '/profile/edit',
      builder: (context, state) => const EditProfileScreen(),
    ),
    GoRoute(
      path: '/profile/linked-devices',
      builder: (context, state) => const LinkedDevicesScreen(),
    ),
    GoRoute(
      path: '/profile/notifications',
      builder: (context, state) => const NotificationsScreen(),
    ),
    GoRoute(
      path: '/profile/about',
      builder: (context, state) => const AboutScreen(),
    ),
    GoRoute(
      path: '/profile/help',
      builder: (context, state) => const HelpScreen(),
    ),
    GoRoute(
      path: '/profile/feedback',
      builder: (context, state) => const FeedbackScreen(),
    ),
    GoRoute(
      path: '/profile/guide',
      builder: (context, state) => const GuideScreen(),
    ),
    GoRoute(
      path: '/profile/friends',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        final tab = extra?['tab'] as int? ?? 0;
        return FollowersScreen(initialTab: tab);
      },
    ),
    GoRoute(
      path: '/profile/followers',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        final tab = extra?['tab'] as int? ?? 0;
        return FollowersScreen(initialTab: tab);
      },
    ),
    GoRoute(
      path: '/profile/inbox',
      builder: (context, state) => const InboxScreen(),
    ),
    GoRoute(
      path: '/profile/download-app',
      builder: (context, state) => const DownloadAppScreen(),
    ),
    GoRoute(
      path: '/user/:userId',
      builder: (context, state) {
        final userId = state.pathParameters['userId'] ?? '';
        return UserProfileScreen(userId: userId);
      },
    ),
    GoRoute(
      path: '/community/:communityId',
      builder: (context, state) {
        final communityId = state.pathParameters['communityId'] ?? '';
        return CommunityDetailScreen(communityId: communityId);
      },
    ),
    GoRoute(
      path: '/ai/settings',
      builder: (context, state) => const AISettingsScreen(),
    ),
    // ─── Group / Community Creation Routes ──────────
    GoRoute(
      path: '/groups/create',
      builder: (context, state) => const CreateGroupWizard(),
    ),
    GoRoute(
      path: '/communities/create',
      builder: (context, state) => const CreateCommunityWizard(),
    ),
    GoRoute(
      path: '/groups/:groupId/info',
      builder: (context, state) {
        final groupId = state.pathParameters['groupId'] ?? '';
        return GroupInfoScreen(groupId: groupId);
      },
    ),
    GoRoute(
      path: '/community/:communityId/create-group',
      builder: (context, state) {
        final communityId = state.pathParameters['communityId'] ?? '';
        return CreateGroupWizard(communityId: communityId);
      },
    ),
  ],
);

/// Main app shell with glass bottom navigation bar
class _MainShell extends StatelessWidget {
  final Widget child;
  const _MainShell({required this.child});

  static const _paths = ['/home', '/groups', '/ai', '/profile', '/search'];

  int _getCurrentIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final index = _paths.indexWhere((path) => location.startsWith(path));
    return index >= 0 ? index : 0;
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = _getCurrentIndex(context);

    return Scaffold(
      extendBody: true, // Required for floating pill nav bar
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: child,
      bottomNavigationBar: GlassNavigationBar(
        currentIndex: currentIndex,
        onTap: (index) {
          if (index == 2 && !MultiverseWarpPortalScreen.hasWarpedThisSession) {
            context.push('/multiverse-warp');
          } else {
            context.go(_paths[index]);
          }
        },
      ),
    );
  }
}
