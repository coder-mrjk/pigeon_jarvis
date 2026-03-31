// PIGEON™ — Linked Devices / Active Sessions Screen
// Glassmorphism UI showing all active login sessions

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import '../../models/device_session_model.dart';
import '../../services/firebase_auth_service.dart';
import '../../services/session_service.dart';
import '../../state/session_providers.dart';
import '../../theme/pigeon_colors.dart';
import '../../theme/pigeon_spacing.dart';
import '../../widgets/glass/glass_card.dart';

class LinkedDevicesScreen extends ConsumerStatefulWidget {
  const LinkedDevicesScreen({super.key});

  @override
  ConsumerState<LinkedDevicesScreen> createState() =>
      _LinkedDevicesScreenState();
}

class _LinkedDevicesScreenState extends ConsumerState<LinkedDevicesScreen> {
  bool _ensuredSession = false;

  @override
  void initState() {
    super.initState();
    _ensureCurrentDeviceSession();
  }

  /// If no session exists for the current device, create one now.
  /// Also handles the stale-session-ID case: if the locally stored session ID
  /// no longer exists in Firestore (kicked/deleted), recreate it.
  Future<void> _ensureCurrentDeviceSession() async {
    final sessionService = ref.read(sessionServiceProvider);
    final authService = ref.read(firebaseAuthProvider);
    final user = authService.currentUser;
    if (user == null) return;

    final providers = user.providerData.map((p) => p.providerId).toList();
    final loginMethod = providers.contains('google.com') ? 'google' : 'email';

    final existingId = await sessionService.getCurrentSessionId();
    if (existingId != null) {
      final isAlive =
          await sessionService.updateLastActive(user.uid, existingId);
      if (isAlive) {
        if (mounted) setState(() => _ensuredSession = true);
        return;
      }
      // Stale local session ID — clear it and create a fresh session
      await sessionService.clearLocalSessionId();
      ref.invalidate(currentSessionIdProvider);
    }

    // No valid session found — create one now
    await sessionService.createSession(
      userId: user.uid,
      email: user.email ?? '',
      loginMethod: loginMethod,
    );
    ref.invalidate(currentSessionIdProvider);
    if (mounted) setState(() => _ensuredSession = true);
  }

  @override
  Widget build(BuildContext context) {
    final dark = PigeonColors.isDark(context);
    final sessionsAsync = ref.watch(userSessionsStreamProvider);
    final currentSessionIdAsync = ref.watch(currentSessionIdProvider);

    return Scaffold(
      backgroundColor: PigeonColors.bgBase(context),
      body: Container(
        decoration: BoxDecoration(
          color: PigeonColors.bgBase(context),
          gradient: RadialGradient(
            center: const Alignment(0, -0.5),
            radius: 1.4,
            colors: [
              PigeonColors.violet(context)
                  .withValues(alpha: dark ? 0.06 : 0.10),
              PigeonColors.accentPink(context)
                  .withValues(alpha: dark ? 0.03 : 0.05),
              PigeonColors.bgBase(context),
            ],
          ),
        ),
        child: CustomScrollView(
          slivers: [
            // ─── Glass App Bar ───────────────
            SliverAppBar(
              floating: true,
              backgroundColor: Colors.transparent,
              surfaceTintColor: Colors.transparent,
              toolbarHeight: 56,
              leading: IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: PigeonColors.textPrimary(context),
                  size: 20,
                ),
              ),
              title: Text(
                'LINKED DEVICES',
                style: GoogleFonts.outfit(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: PigeonColors.textPrimary(context),
                ),
              ),
            ),

            // ─── Header Info ───────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: PigeonColors.primaryGradient(context),
                        boxShadow: [
                          BoxShadow(
                            color: PigeonColors.primaryBlue(context)
                                .withValues(alpha: 0.3),
                            blurRadius: 12,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.devices_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const Gap(14),
                    Expanded(
                      child: Text(
                        'Devices currently logged into your account',
                        style: GoogleFonts.dmSans(
                          fontSize: 14,
                          color: PigeonColors.textSecondary(context),
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 300.ms),
            ),

            // ─── Session List ───────────────
            sessionsAsync.when(
              loading: () => const SliverToBoxAdapter(
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.only(top: 80),
                    child: CircularProgressIndicator(),
                  ),
                ),
              ),
              error: (error, _) => SliverToBoxAdapter(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: PigeonColors.red(context).withValues(alpha: 0.12),
                          ),
                          child: Icon(Icons.sync_problem_rounded,
                              color: PigeonColors.red(context), size: 26),
                        ),
                        const Gap(16),
                        Text(
                          'Failed to sync sessions',
                          style: GoogleFonts.outfit(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: PigeonColors.textPrimary(context),
                          ),
                        ),
                        const Gap(8),
                        Text(
                          'Check your internet connection and try again.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.dmSans(
                            fontSize: 13,
                            color: PigeonColors.textSecondary(context),
                          ),
                        ),
                        const Gap(16),
                        GestureDetector(
                          onTap: () {
                            ref.invalidate(userSessionsStreamProvider);
                            _ensuredSession = false;
                            _ensureCurrentDeviceSession();
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            decoration: BoxDecoration(
                              gradient: PigeonColors.primaryGradient(context),
                              borderRadius: BorderRadius.circular(PigeonSpacing.radiusMd),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.refresh_rounded, color: Colors.white, size: 18),
                                const Gap(6),
                                Text('Retry',
                                    style: GoogleFonts.dmSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    )),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              data: (sessions) {
                if (sessions.isEmpty && !_ensuredSession) {
                  return const SliverToBoxAdapter(
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.only(top: 80),
                        child: CircularProgressIndicator(),
                      ),
                    ),
                  );
                }

                final currentSessionId = currentSessionIdAsync.valueOrNull;

                final currentSessionIndex = sessions.indexWhere((s) => s.sessionId == currentSessionId);
                final currentSession = currentSessionIndex != -1 ? sessions[currentSessionIndex] : null;

                final otherSessions = sessions.where((s) => s.sessionId != currentSessionId).toList();
                otherSessions.sort((a, b) => b.lastActive.compareTo(a.lastActive));

                return SliverList(
                  delegate: SliverChildListDelegate([
                    if (currentSession != null) ...[
                      Padding(
                        padding: const EdgeInsets.only(left: 20, right: 20, top: 8, bottom: 8),
                        child: Text(
                          'CURRENT DEVICE',
                          style: GoogleFonts.dmSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                            color: PigeonColors.textTertiary(context),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        child: _DeviceCard(
                          session: currentSession,
                          isCurrent: true,
                          onKick: null,
                        ),
                      ),
                      const Gap(16),
                    ],

                    if (currentSession != null || otherSessions.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(left: 20, right: 20, top: 8, bottom: 8),
                        child: Text(
                          'OTHER DEVICES',
                          style: GoogleFonts.dmSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                            color: PigeonColors.textTertiary(context),
                          ),
                        ),
                      ),

                    if (otherSessions.isEmpty)
                      _buildEmptyState(context)
                    else
                      ...otherSessions.map((session) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        child: _DeviceCard(
                          session: session,
                          isCurrent: false,
                          onKick: () => _showKickDialog(context, ref, session),
                        ),
                      )),
                  ]),
                );
              },
            ),

            // ─── Bottom padding ────────────
            const SliverToBoxAdapter(child: Gap(40)),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          const Gap(40),
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color:
                  PigeonColors.violet(context).withValues(alpha: 0.12),
            ),
            child: Icon(
              Icons.devices_rounded,
              size: 32,
              color: PigeonColors.violet(context),
            ),
          ),
          const Gap(20),
          Text(
            'No Active Sessions',
            style: GoogleFonts.outfit(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: PigeonColors.textPrimary(context),
            ),
          ),
          const Gap(8),
          Text(
            'You have no other active sessions.\nOnly this device is logged in.',
            textAlign: TextAlign.center,
            style: GoogleFonts.dmSans(
              fontSize: 14,
              color: PigeonColors.textSecondary(context),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  void _showKickDialog(
      BuildContext context, WidgetRef ref, DeviceSession session) {
    final dark = PigeonColors.isDark(context);
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(PigeonSpacing.radiusLg),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: dark
                    ? PigeonColors.darkBgSurface
                        .withValues(alpha: 0.85)
                    : PigeonColors.lightGlassFillHeavy,
                borderRadius:
                    BorderRadius.circular(PigeonSpacing.radiusLg),
                border: Border.all(
                    color: PigeonColors.glassBorder(context)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: PigeonColors.red(context)
                          .withValues(alpha: 0.12),
                    ),
                    child: Icon(
                      Icons.logout_rounded,
                      color: PigeonColors.red(context),
                      size: 26,
                    ),
                  ),
                  const Gap(16),
                  Text(
                    'Remove this device?',
                    style: GoogleFonts.outfit(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: PigeonColors.textPrimary(context),
                    ),
                  ),
                  const Gap(8),
                  Text(
                    'This will log the device out of your account immediately.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.dmSans(
                      fontSize: 14,
                      color: PigeonColors.textSecondary(context),
                    ),
                  ),
                  const Gap(8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: PigeonColors.glassFill(context),
                      borderRadius: BorderRadius.circular(
                          PigeonSpacing.radiusSm),
                      border: Border.all(
                          color: PigeonColors.glassBorder(context)),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _platformIcon(session.platform),
                          size: 18,
                          color:
                              PigeonColors.textSecondary(context),
                        ),
                        const Gap(10),
                        Expanded(
                          child: Text(
                            session.deviceDisplayName,
                            style: GoogleFonts.dmSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color:
                                  PigeonColors.textPrimary(context),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Gap(24),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => Navigator.pop(ctx),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                vertical: 14),
                            decoration: BoxDecoration(
                              color:
                                  PigeonColors.glassFill(context),
                              borderRadius: BorderRadius.circular(
                                  PigeonSpacing.radiusMd),
                              border: Border.all(
                                  color: PigeonColors.glassBorder(
                                      context)),
                            ),
                            child: Center(
                              child: Text(
                                'Cancel',
                                style: GoogleFonts.dmSans(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color:
                                      PigeonColors.textSecondary(
                                          context),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const Gap(12),
                      Expanded(
                        child: GestureDetector(
                          onTap: () async {
                            Navigator.pop(ctx);
                            final authUser = ref
                                .read(firebaseAuthProvider)
                                .currentUser;
                            if (authUser != null) {
                              await ref
                                  .read(sessionServiceProvider)
                                  .removeSession(authUser.uid,
                                      session.sessionId);
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                vertical: 14),
                            decoration: BoxDecoration(
                              color: PigeonColors.red(context),
                              borderRadius: BorderRadius.circular(
                                  PigeonSpacing.radiusMd),
                            ),
                            child: Center(
                              child: Text(
                                'Remove',
                                style: GoogleFonts.dmSans(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static IconData _platformIcon(String platform) {
    switch (platform) {
      case 'android':
        return Icons.phone_android_rounded;
      case 'ios':
        return Icons.phone_iphone_rounded;
      case 'macos':
        return Icons.laptop_mac_rounded;
      case 'windows':
        return Icons.desktop_windows_rounded;
      case 'linux':
        return Icons.computer_rounded;
      case 'web':
        return Icons.language_rounded;
      default:
        return Icons.devices_rounded;
    }
  }
}

// ═══════════════════════════════════════════════════════════
// Device Card Widget
// ═══════════════════════════════════════════════════════════

class _DeviceCard extends StatelessWidget {
  final DeviceSession session;
  final bool isCurrent;
  final VoidCallback? onKick;

  const _DeviceCard({
    required this.session,
    required this.isCurrent,
    this.onKick,
  });

  @override
  Widget build(BuildContext context) {

    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─── Platform Icon ───────────
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: isCurrent
                      ? PigeonColors.green(context)
                          .withValues(alpha: 0.12)
                      : PigeonColors.violet(context)
                          .withValues(alpha: 0.12),
                  border: Border.all(
                    color: isCurrent
                        ? PigeonColors.green(context)
                            .withValues(alpha: 0.3)
                        : PigeonColors.violet(context)
                            .withValues(alpha: 0.25),
                  ),
                ),
                child: Icon(
                  _LinkedDevicesScreenState._platformIcon(
                      session.platform),
                  size: 22,
                  color: isCurrent
                      ? PigeonColors.green(context)
                      : PigeonColors.violet(context),
                ),
              ),
              const Gap(14),

              // ─── Device Info ─────────────
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.deviceDisplayName,
                      style: GoogleFonts.dmSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: PigeonColors.textPrimary(context),
                      ),
                    ),
                    const Gap(4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            color: session.loginMethod == 'google'
                                ? PigeonColors.primaryBlue(context)
                                    .withValues(alpha: 0.12)
                                : PigeonColors.accentPink(context)
                                    .withValues(alpha: 0.12),
                          ),
                          child: Text(
                            session.loginMethod == 'google'
                                ? 'Google'
                                : 'Email',
                            style: GoogleFonts.dmSans(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: session.loginMethod == 'google'
                                  ? PigeonColors.primaryBlue(context)
                                  : PigeonColors.accentPink(context),
                            ),
                          ),
                        ),
                        const Gap(8),
                        if (isCurrent || DateTime.now().difference(session.lastActive).inMinutes < 5) ...[
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: PigeonColors.green(context),
                            ),
                          ),
                          const Gap(6),
                          Text(
                            'Active now',
                            style: GoogleFonts.dmSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: PigeonColors.green(context),
                            ),
                          ),
                        ] else ...[
                          Icon(
                            Icons.access_time_rounded,
                            size: 12,
                            color: PigeonColors.textTertiary(context),
                          ),
                          const Gap(4),
                          Flexible(
                            child: Text(
                              _relativeTime(session.lastActive),
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.dmSans(
                                fontSize: 12,
                                color: PigeonColors.textTertiary(context),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          // ─── Current Device Badge OR Kick Button ─────
          const Gap(12),
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(
                      Icons.login_rounded,
                      size: 13,
                      color: PigeonColors.textTertiary(context),
                    ),
                    const Gap(4),
                    Flexible(
                      child: Text(
                        'Logged in ${_formatDateTime(session.loginTime)}',
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.dmSans(
                          fontSize: 11,
                          color: PigeonColors.textTertiary(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (isCurrent) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: PigeonColors.green(context)
                        .withValues(alpha: 0.12),
                    border: Border.all(
                      color: PigeonColors.green(context)
                          .withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        size: 14,
                        color: PigeonColors.green(context),
                      ),
                      const Gap(4),
                      Text(
                        'This Device',
                        style: GoogleFonts.dmSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: PigeonColors.green(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else if (onKick != null) ...[
                GestureDetector(
                  onTap: onKick,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: PigeonColors.red(context)
                          .withValues(alpha: 0.10),
                      border: Border.all(
                        color: PigeonColors.red(context)
                            .withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.close_rounded,
                          size: 14,
                          color: PigeonColors.red(context),
                        ),
                        const Gap(4),
                        Text(
                          'Remove',
                          style: GoogleFonts.dmSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: PigeonColors.red(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  String _relativeTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  String _formatDateTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inDays == 0) {
      return 'today at ${_pad(dt.hour)}:${_pad(dt.minute)}';
    }
    if (diff.inDays == 1) {
      return 'yesterday at ${_pad(dt.hour)}:${_pad(dt.minute)}';
    }
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  String _pad(int n) => n.toString().padLeft(2, '0');
}
