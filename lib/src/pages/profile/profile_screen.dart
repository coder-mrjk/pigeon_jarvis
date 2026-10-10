
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import '../../theme/pigeon_colors.dart';
import '../../theme/pigeon_spacing.dart';
import '../../theme/theme_notifier.dart';
import '../../services/firebase_auth_service.dart';
import '../../state/auth_state.dart';
import '../../services/user_service.dart';
import '../../widgets/avatar_widget.dart';
import '../../widgets/glass/glass_card.dart';
import '../../widgets/glass/glass_fab.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/kx_auth_service.dart';
/// PIGEON™ — Profile Screen (Theme-Aware)
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dark = PigeonColors.isDark(context);
    final authUser = ref.watch(firebaseAuthProvider).currentUser;

    if (authUser == null) {
      return const SizedBox.shrink();
    }

    final userStream = ref.watch(userServiceProvider).streamUser(authUser.uid);

    return Scaffold(
      backgroundColor: PigeonColors.bgBase(context),
      floatingActionButton: const GlassFAB(),
      body: StreamBuilder(
        stream: userStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final user = snapshot.data;
          if (user == null) {
            return const Center(child: Text("Profile not found"));
          }
          
          return Container(
        decoration: BoxDecoration(
          color: PigeonColors.bgBase(context),
          gradient: RadialGradient(
            center: const Alignment(0, -0.5),
            radius: 1.4,
            colors: [
              PigeonColors.primaryBlue(context).withValues(alpha: dark ? 0.06 : 0.10),
              PigeonColors.accentPink(context).withValues(alpha: dark ? 0.03 : 0.05),
              PigeonColors.bgBase(context),
            ],
          ),
        ),
        child: Stack(
          children: [
            CustomScrollView(
              slivers: [
                // ─── Glass App Bar ───────────────
            SliverAppBar(
              floating: true,
              backgroundColor: Colors.transparent,
              surfaceTintColor: Colors.transparent,
              toolbarHeight: 56,
              title: Text(
                'PROFILE',
                style: GoogleFonts.outfit(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: PigeonColors.textPrimary(context),
                ),
              ),
              actions: [
                // Theme toggle
                _buildThemeToggle(context, ref, dark),
                const Gap(8),
              ],
            ),

            // ─── Aurora Gradient Banner ──────────────
            SliverToBoxAdapter(
              child: Container(
                height: 100,
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  gradient: PigeonColors.auroraGradient(context),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: PigeonColors.violet(context).withValues(alpha: 0.2),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 400.ms),
            ),

            // ─── Profile Card ──────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Transform.translate(
                  offset: const Offset(0, -40),
                  child: GlassCard(
                    padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
                    child: Column(
                      children: [
                        AvatarWidget(
                          displayName: user.displayName,
                          userId: user.id,
                          avatarValue: user.avatarValue,
                          size: PigeonSpacing.avatarFullProfile,
                          showOnlineIndicator: true,
                          isOnline: true,
                          showGradientRing: true,
                        ),
                      const Gap(16),
                      Text(
                        user.displayName,
                        style: GoogleFonts.outfit(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          color: PigeonColors.textPrimary(context),
                        ),
                      ),
                      const Gap(4),
                      Text(
                        '@${user.username}',
                        style: GoogleFonts.dmSans(
                          fontSize: 15,
                          color: PigeonColors.primaryBlue(context),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Gap(4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.fingerprint_rounded, size: 12, color: PigeonColors.textTertiary(context)),
                          const Gap(4),
                          SelectableText(
                            user.id,
                            style: GoogleFonts.dmMono(
                              fontSize: 11,
                              color: PigeonColors.textTertiary(context),
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                      if (user.bio.isNotEmpty) ...[
                        const Gap(10),
                        Text(
                          user.bio,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.dmSans(
                            fontSize: 14,
                            color: PigeonColors.textSecondary(context),
                          ),
                        ),
                      ],
                      const Gap(10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Privacy badge
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: (user.isPrivate ? PigeonColors.amber(context) : PigeonColors.green(context))
                                  .withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: (user.isPrivate ? PigeonColors.amber(context) : PigeonColors.green(context))
                                    .withValues(alpha: 0.3),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  user.isPrivate ? Icons.lock_rounded : Icons.public_rounded,
                                  size: 11,
                                  color: user.isPrivate ? PigeonColors.amber(context) : PigeonColors.green(context),
                                ),
                                const Gap(4),
                                Text(
                                  user.isPrivate ? 'Private' : 'Public',
                                  style: GoogleFonts.dmSans(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: user.isPrivate ? PigeonColors.amber(context) : PigeonColors.green(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Gap(8),
                          // KX Auth 2.0 Badge
                          FutureBuilder<String>(
                            future: KXAuthService.instance.getOrCreateKxId(user.id),
                            builder: (context, snapshot) {
                              final kxId = snapshot.data ?? 'KX-ID';
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      PigeonColors.aiCyan(context).withValues(alpha: 0.15),
                                      PigeonColors.violet(context).withValues(alpha: 0.15),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: PigeonColors.aiCyan(context).withValues(alpha: 0.35),
                                    width: 0.8,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.shield_rounded, size: 11, color: PigeonColors.aiCyan(context)),
                                    const Gap(4),
                                    Text(
                                      kxId,
                                      style: GoogleFonts.dmMono(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: PigeonColors.aiCyan(context),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                          const Gap(10),
                          Icon(Icons.calendar_today_rounded, size: 12, color: PigeonColors.textTertiary(context)),
                          const Gap(4),
                          Text(
                            'Joined ${_formatJoinDate(user.joinedAt)}',
                            style: GoogleFonts.dmSans(
                              fontSize: 12,
                              color: PigeonColors.textTertiary(context),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 300.ms).slideY(
                      begin: 0.05,
                      end: 0,
                      duration: 300.ms,
                      curve: Curves.easeOutCubic,
                    ),
                  ),
                ),
            ),

            const SliverToBoxAdapter(child: Gap(16)),

            // ─── Followers / Following Stats Row ────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GlassCard(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildStatTappable(
                        context,
                        '${user.followerCount}',
                        'Followers',
                        PigeonColors.accentPink(context),
                        onTap: () => context.push('/profile/followers', extra: {'tab': 0}),
                      ).animate(delay: 100.ms).fadeIn().scale(begin: const Offset(0.8, 0.8)),
                      Container(width: 1, height: 30, color: PigeonColors.glassBorder(context)),
                      _buildStatTappable(
                        context,
                        '${user.followingCount}',
                        'Following',
                        PigeonColors.primaryBlue(context),
                        onTap: () => context.push('/profile/followers', extra: {'tab': 1}),
                      ).animate(delay: 200.ms).fadeIn().scale(begin: const Offset(0.8, 0.8)),
                      Container(width: 1, height: 30, color: PigeonColors.glassBorder(context)),
                      _buildStatTappable(
                        context,
                        '—',
                        'Posts',
                        PigeonColors.violet(context),
                        subtitle: 'Coming Soon',
                        onTap: () => _showUnderDevelopmentDialog(context, 'Posts', Icons.grid_on_rounded, PigeonColors.violet(context)),
                      ).animate(delay: 300.ms).fadeIn().scale(begin: const Offset(0.8, 0.8)),
                      Container(width: 1, height: 30, color: PigeonColors.glassBorder(context)),
                      _buildStatTappable(
                        context,
                        '—',
                        'Stories',
                        PigeonColors.amber(context),
                        subtitle: 'Coming Soon',
                        onTap: () => _showUnderDevelopmentDialog(context, 'Stories', Icons.amp_stories_rounded, PigeonColors.amber(context)),
                      ).animate(delay: 400.ms).fadeIn().scale(begin: const Offset(0.8, 0.8)),
                    ],
                  ),
                ).animate(delay: 100.ms).fadeIn(duration: 300.ms),
              ),
            ),

            const SliverToBoxAdapter(child: Gap(16)),

            // ─── Story Highlights ──────────────
            if (user.storyHighlights.isNotEmpty)
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 96,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: user.storyHighlights.length,
                    itemBuilder: (context, index) {
                      final highlight = user.storyHighlights[index];
                      final name = highlight['name'] ?? 'Highlight';
                      
                      return Padding(
                        padding: const EdgeInsets.only(right: 16),
                        child: Column(
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: PigeonColors.glassBorder(context),
                                  width: 1.5,
                                ),
                              ),
                              child: Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: PigeonColors.glassFill(context),
                                  border: Border.all(color: PigeonColors.glassBorder(context), width: 0.5),
                                ),
                                child: Center(
                                  child: Text(
                                    highlight['icon'] ?? '✨',
                                    style: const TextStyle(fontSize: 24),
                                  ),
                                ),
                              ),
                            ),
                            const Gap(6),
                            Text(
                              name,
                              style: GoogleFonts.dmSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: PigeonColors.textPrimary(context),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ).animate(delay: Duration(milliseconds: 100 + (index * 50))).fadeIn().slideX(begin: 0.1, end: 0),
                      );
                    },
                  ),
                ),
              ),

            if (user.storyHighlights.isNotEmpty)
              const SliverToBoxAdapter(child: Gap(16)),

            // ─── Profile Share Card ──────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildShareCard(context, user, dark),
              ),
            ),

            const SliverToBoxAdapter(child: Gap(16)),

            // ─── Badges Section ───────────────
            if (user.badges.isNotEmpty) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Text(
                    'BADGES',
                    style: GoogleFonts.dmSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: PigeonColors.textTertiary(context),
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: SizedBox(
                  height: 80,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: user.badges.length,
                    itemBuilder: (context, index) {
                      final badge = user.badges[index];
                      final colors = [
                        PigeonColors.primaryBlue(context),
                        PigeonColors.accentPink(context),
                        PigeonColors.violet(context),
                        PigeonColors.amber(context),
                        PigeonColors.green(context),
                      ];
                      final color = colors[index % colors.length];
                      return Container(
                        width: 72,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        child: Column(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: color.withValues(alpha: 0.12),
                                border: Border.all(
                                  color: color.withValues(alpha: 0.35),
                                ),
                              ),
                              child: Icon(
                                Icons.verified_rounded,
                                color: color,
                                size: 22,
                              ),
                            ),
                            const Gap(6),
                            Text(
                              badge.replaceAll('_', '\n'),
                              textAlign: TextAlign.center,
                              style: GoogleFonts.dmSans(
                                fontSize: 9,
                                color: PigeonColors.textTertiary(context),
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ).animate(delay: 200.ms).fadeIn(duration: 300.ms),
              ),

              const SliverToBoxAdapter(child: Gap(16)),
            ],

            // ─── Settings Section ──────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(
                  'SETTINGS',
                  style: GoogleFonts.dmSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: PigeonColors.textTertiary(context),
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: GlassCard(
                  child: Column(
                    children: [
                      _buildActionTile(
                        context, 
                        Icons.person_outline_rounded, 
                        'Edit Profile', 
                        PigeonColors.primaryBlue(context),
                        onTap: () => context.push('/profile/edit'),
                      ),
                      _buildDivider(context),
                      _buildActionTile(
                        context, 
                        Icons.notifications_none_rounded, 
                        'Notifications', 
                        PigeonColors.amber(context),
                        onTap: () => context.push('/profile/notifications'),
                      ),
                      _buildDivider(context),
                      _buildActionTile(
                        context,
                        Icons.psychology_rounded,
                        'JARVIS AI & Neural Studio',
                        PigeonColors.aiCyan(context),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                PigeonColors.aiCyan(context).withValues(alpha: 0.15),
                                PigeonColors.violet(context).withValues(alpha: 0.15),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'BYOK',
                            style: GoogleFonts.dmMono(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: PigeonColors.aiCyan(context),
                            ),
                          ),
                        ),
                        onTap: () => context.push('/ai/settings'),
                      ),
                      _buildDivider(context),
                      _buildActionTile(
                        context,
                        user.isPrivate ? Icons.lock_rounded : Icons.lock_open_rounded,
                        'Account Privacy',
                        PigeonColors.green(context),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: (user.isPrivate ? PigeonColors.amber(context) : PigeonColors.green(context))
                                .withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            user.isPrivate ? 'Private' : 'Public',
                            style: GoogleFonts.dmSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: user.isPrivate ? PigeonColors.amber(context) : PigeonColors.green(context),
                            ),
                          ),
                        ),
                        onTap: () => _showPrivacyToggleDialog(context, ref, user.isPrivate, authUser.uid),
                      ),
                      _buildDivider(context),
                      // Followers & Following
                      _buildActionTile(context, Icons.people_outline_rounded, 'Followers & Following', PigeonColors.accentPink(context),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: PigeonColors.accentPink(context).withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${user.followerCount}',
                            style: GoogleFonts.dmSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: PigeonColors.accentPink(context),
                            ),
                          ),
                        ),
                        onTap: () => context.push('/profile/followers'),
                      ),
                      _buildDivider(context),
                      // Inbox — Follow Requests
                      _buildActionTile(context, Icons.inbox_rounded, 'Inbox', PigeonColors.primaryBlue(context),
                        trailing: StreamBuilder<int>(
                          stream: ref.read(userServiceProvider).streamFollowRequestCount(authUser.uid),
                          builder: (context, snap) {
                            final count = snap.data ?? 0;
                            if (count == 0) {
                              return Icon(Icons.arrow_forward_ios_rounded, size: 14, color: PigeonColors.textTertiary(context));
                            }
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                gradient: PigeonColors.primaryGradient(context),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '$count',
                                style: GoogleFonts.dmSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            );
                          },
                        ),
                        onTap: () => context.push('/profile/inbox'),
                      ),
                      _buildDivider(context),
                      _buildActionTile(context, Icons.devices_rounded, 'Linked Devices', PigeonColors.violet(context),
                        onTap: () => context.push('/profile/linked-devices'),
                      ),
                      _buildDivider(context),
                      _buildActionTile(context, Icons.storage_rounded, 'Storage', PigeonColors.aiCyan(context),
                        onTap: () => _showStorageOptionsDialog(context),
                      ),
                      _buildDivider(context),
                      _buildActionTile(context, Icons.menu_book_rounded, 'User Guide', PigeonColors.green(context),
                        onTap: () => context.push('/profile/guide'),
                      ),
                      _buildDivider(context),
                      _buildActionTile(context, Icons.download_rounded, 'Download App', PigeonColors.aiCyan(context),
                        onTap: () => context.push('/profile/download-app'),
                      ),
                      _buildDivider(context),
                      _buildActionTile(context, Icons.bug_report_rounded, 'Report Bug / Feedback', PigeonColors.amber(context),
                        onTap: () => context.push('/profile/feedback'),
                      ),
                      _buildDivider(context),
                      _buildActionTile(context, Icons.help_outline_rounded, 'Help Center', PigeonColors.primaryBlue(context),
                        onTap: () => context.push('/profile/help'),
                      ),
                      _buildDivider(context),
                      _buildActionTile(context, Icons.info_outline_rounded, 'About PIGEON', PigeonColors.textSecondary(context),
                        onTap: () => context.push('/profile/about'),
                      ),
                      _buildDivider(context),
                      _buildActionTile(context, Icons.privacy_tip_rounded, 'Privacy Policy', PigeonColors.green(context),
                        onTap: () => context.push('/privacy-policy'),
                      ),
                      _buildDivider(context),
                      _buildActionTile(context, Icons.description_rounded, 'Terms of Service', PigeonColors.violet(context),
                        onTap: () => context.push('/terms-of-service'),
                      ),
                    ],
                  ),
                ).animate(delay: 300.ms).fadeIn(duration: 300.ms),
              ),
            ),

            const SliverToBoxAdapter(child: Gap(24)),

            // ─── Logout ──────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GlassCard(
                  child: ListTile(
                    leading: Icon(Icons.logout_rounded,
                        color: PigeonColors.red(context), size: 22),
                    title: Text(
                      'Log Out',
                      style: GoogleFonts.dmSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: PigeonColors.red(context),
                      ),
                    ),
                    onTap: () => _showLogoutDialog(context, ref),
                  ),
                ),
              ),
            ),
            
            const SliverToBoxAdapter(child: Gap(12)),

            // ─── Delete Account ──────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GlassCard(
                  child: ListTile(
                    leading: Icon(Icons.person_remove_rounded,
                        color: PigeonColors.red(context).withValues(alpha: 0.7), size: 22),
                    title: Text(
                      'Delete Account',
                      style: GoogleFonts.dmSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: PigeonColors.red(context).withValues(alpha: 0.7),
                      ),
                    ),
                    onTap: () => _showDeleteAccountDialog(context, ref),
                  ),
                ),
              ),
            ),

            const SliverToBoxAdapter(child: Gap(80)),
          ],
        ),
            // PIGEON Overlay Watermark
            Positioned.fill(
              child: IgnorePointer(
                child: Center(
                  child: Opacity(
                    opacity: 0.08,
                    child: Image.asset(
                      'assets/images/pigeon_icon_hq.png',
                      width: 280,
                      height: 280,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
        },
      ),
    );
  }

  Widget _buildThemeToggle(BuildContext context, WidgetRef ref, bool dark) {
    return GestureDetector(
      onTap: () => ref.read(themeNotifierProvider.notifier).toggleTheme(),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: PigeonColors.primaryGradient(context),
          boxShadow: [
            BoxShadow(
              color: PigeonColors.primaryBlue(context).withValues(alpha: 0.35),
              blurRadius: 10,
            ),
          ],
        ),
        child: Icon(
          dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
          color: Colors.white,
          size: 20,
        ),
      ),
    );
  }

  Widget _buildStatTappable(BuildContext context, String value, String label, Color color, {String? subtitle, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          ShaderMask(
            shaderCallback: (bounds) => LinearGradient(
              colors: [color, color.withValues(alpha: 0.7)],
            ).createShader(bounds),
            child: Text(
              value,
              style: GoogleFonts.outfit(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          const Gap(4),
          Text(
            label,
            style: GoogleFonts.dmSans(
              fontSize: 12,
              color: PigeonColors.textTertiary(context),
              fontWeight: FontWeight.w500,
            ),
          ),
          if (subtitle != null) ...[
            const Gap(2),
            Text(
              subtitle,
              style: GoogleFonts.dmSans(
                fontSize: 9,
                color: PigeonColors.textTertiary(context),
              ),
            ),
          ]
        ],
      ),
    );
  }

  Widget _buildActionTile(BuildContext context, IconData icon, String label, Color color, {VoidCallback? onTap, Widget? trailing}) {
    return ListTile(
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: color.withValues(alpha: 0.12),
        ),
        child: Icon(icon, size: 18, color: color),
      ),
      title: Text(
        label,
        style: GoogleFonts.dmSans(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: PigeonColors.textPrimary(context),
        ),
      ),
      trailing: trailing ?? Icon(
        Icons.arrow_forward_ios_rounded,
        size: 14,
        color: PigeonColors.textTertiary(context),
      ),
      onTap: onTap ?? () {},
    );
  }

  Widget _buildDivider(BuildContext context) {
    return Divider(
      height: 1,
      indent: 56,
      endIndent: 16,
      color: PigeonColors.glassBorder(context),
    );
  }

  String _formatJoinDate(DateTime dt) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }

  // ─── Profile Share Card ────────────────────────────────
  Widget _buildShareCard(BuildContext context, dynamic user, bool dark) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            PigeonColors.primaryBlue(context).withValues(alpha: 0.15),
            PigeonColors.accentPink(context).withValues(alpha: 0.10),
            PigeonColors.violet(context).withValues(alpha: 0.08),
          ],
        ),
        border: Border.all(
          color: PigeonColors.primaryBlue(context).withValues(alpha: 0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: PigeonColors.primaryBlue(context).withValues(alpha: 0.1),
            blurRadius: 20,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // Mini brand
                ShaderMask(
                  shaderCallback: (bounds) => PigeonColors.primaryGradient(context).createShader(bounds),
                  child: Text(
                    'PIGEON™',
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 2.0,
                    ),
                  ),
                ),
                const Gap(16),
                AvatarWidget(
                  displayName: user.displayName,
                  userId: user.id,
                  avatarValue: user.avatarValue,
                  size: 60,
                  showOnlineIndicator: false,
                ),
                const Gap(12),
                Text(
                  user.displayName,
                  style: GoogleFonts.outfit(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: PigeonColors.textPrimary(context),
                  ),
                ),
                Text(
                  '@${user.username}',
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    color: PigeonColors.primaryBlue(context),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (user.bio.isNotEmpty) ...[
                  const Gap(8),
                  Text(
                    user.bio,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      color: PigeonColors.textSecondary(context),
                    ),
                  ),
                ],
                const Gap(12),
                // Follower/Following counts in share card
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${user.followerCount} followers',
                      style: GoogleFonts.dmSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: PigeonColors.textSecondary(context),
                      ),
                    ),
                    const Gap(12),
                    Container(
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: PigeonColors.textTertiary(context),
                      ),
                    ),
                    const Gap(12),
                    Text(
                      '${user.followingCount} following',
                      style: GoogleFonts.dmSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: PigeonColors.textSecondary(context),
                      ),
                    ),
                  ],
                ),
                const Gap(16),
                // Share button
                GestureDetector(
                  onTap: () {
                    final shareText = 'Connect with me on PIGEON™: @${user.username}\nhttps://ai-pigeon.web.app/user/${user.id}';
                    // ignore: deprecated_member_use
                    Share.share(shareText);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      gradient: PigeonColors.primaryGradient(context),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.share_rounded, color: Colors.white, size: 16),
                        const Gap(6),
                        Text(
                          'Share Profile',
                          style: GoogleFonts.dmSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate(delay: 200.ms).fadeIn(duration: 300.ms).slideY(begin: 0.05);
  }

  // ─── Storage Options Dialog ──────────────────────────────
  void _showStorageOptionsDialog(BuildContext context) {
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
                    ? PigeonColors.darkBgSurface.withValues(alpha: 0.90)
                    : PigeonColors.lightGlassFillHeavy,
                borderRadius: BorderRadius.circular(PigeonSpacing.radiusLg),
                border: Border.all(color: PigeonColors.glassBorder(context)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: PigeonColors.aiCyan(context).withValues(alpha: 0.12),
                    ),
                    child: Icon(
                      Icons.cloud_outlined,
                      color: PigeonColors.aiCyan(context),
                      size: 28,
                    ),
                  ),
                  const Gap(16),
                  Text(
                    'Cloud Storage',
                    style: GoogleFonts.outfit(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: PigeonColors.textPrimary(context),
                    ),
                  ),
                  const Gap(6),
                  Text(
                    'Connect your cloud storage to backup chats and media.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.dmSans(
                      fontSize: 13,
                      color: PigeonColors.textSecondary(context),
                    ),
                  ),
                  const Gap(24),
                  // Google Drive
                  _buildStorageOption(
                    context,
                    icon: Icons.drive_folder_upload_rounded,
                    title: 'Google Drive',
                    subtitle: 'Backup to your Google account',
                    color: const Color(0xFF4285F4),
                    onTap: () {
                      Navigator.pop(ctx);
                      _showUnderDevelopmentDialog(context, 'Google Drive Storage', Icons.drive_folder_upload_rounded, const Color(0xFF4285F4));
                    },
                  ),
                  const Gap(12),
                  // OneDrive
                  _buildStorageOption(
                    context,
                    icon: Icons.cloud_queue_rounded,
                    title: 'OneDrive',
                    subtitle: 'Backup to your Microsoft account',
                    color: const Color(0xFF0078D4),
                    onTap: () {
                      Navigator.pop(ctx);
                      _showUnderDevelopmentDialog(context, 'OneDrive Storage', Icons.cloud_queue_rounded, const Color(0xFF0078D4));
                    },
                  ),
                  const Gap(20),
                  SizedBox(
                    width: double.infinity,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(ctx),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: PigeonColors.glassFill(context),
                          borderRadius: BorderRadius.circular(PigeonSpacing.radiusMd),
                          border: Border.all(color: PigeonColors.glassBorder(context)),
                        ),
                        child: Center(
                          child: Text(
                            'Cancel',
                            style: GoogleFonts.dmSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: PigeonColors.textSecondary(context),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStorageOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const Gap(14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.dmSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: PigeonColors.textPrimary(context),
                    ),
                  ),
                  const Gap(2),
                  Text(
                    subtitle,
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      color: PigeonColors.textSecondary(context),
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, size: 14, color: PigeonColors.textTertiary(context)),
          ],
        ),
      ),
    );
  }

  // ─── Under Development Dialog ──────────────────────────────
  void _showUnderDevelopmentDialog(BuildContext context, String feature, IconData icon, Color color) {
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
                    ? PigeonColors.darkBgSurface.withValues(alpha: 0.90)
                    : PigeonColors.lightGlassFillHeavy,
                borderRadius: BorderRadius.circular(PigeonSpacing.radiusLg),
                border: Border.all(color: PigeonColors.glassBorder(context)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color.withValues(alpha: 0.12),
                      border: Border.all(color: color.withValues(alpha: 0.3)),
                    ),
                    child: Icon(icon, color: color, size: 30),
                  ),
                  const Gap(20),
                  Text(
                    feature,
                    style: GoogleFonts.outfit(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: PigeonColors.textPrimary(context),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const Gap(12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          PigeonColors.primaryBlue(context).withValues(alpha: 0.15),
                          PigeonColors.accentPink(context).withValues(alpha: 0.10),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: PigeonColors.primaryBlue(context).withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      '🚧  Under Development',
                      style: GoogleFonts.dmSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: PigeonColors.primaryBlue(context),
                      ),
                    ),
                  ),
                  const Gap(16),
                  Text(
                    'This feature is currently under active development and will be available in a future update. Stay tuned!',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.dmSans(
                      fontSize: 14,
                      color: PigeonColors.textSecondary(context),
                      height: 1.5,
                    ),
                  ),
                  const Gap(24),
                  SizedBox(
                    width: double.infinity,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(ctx),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          gradient: PigeonColors.primaryGradient(context),
                          borderRadius: BorderRadius.circular(PigeonSpacing.radiusMd),
                        ),
                        child: Center(
                          child: Text(
                            'Got it',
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
            ),
          ),
        ),
      ),
    );
  }

  // ─── Account Privacy Toggle Dialog ──────────────────────────
  void _showPrivacyToggleDialog(BuildContext context, WidgetRef ref, bool isCurrentlyPrivate, String userId) {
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
                    ? PigeonColors.darkBgSurface.withValues(alpha: 0.90)
                    : PigeonColors.lightGlassFillHeavy,
                borderRadius: BorderRadius.circular(PigeonSpacing.radiusLg),
                border: Border.all(color: PigeonColors.glassBorder(context)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: PigeonColors.green(context).withValues(alpha: 0.12),
                    ),
                    child: Icon(
                      isCurrentlyPrivate ? Icons.lock_open_rounded : Icons.lock_rounded,
                      color: PigeonColors.green(context),
                      size: 26,
                    ),
                  ),
                  const Gap(16),
                  Text(
                    isCurrentlyPrivate ? 'Switch to Public?' : 'Switch to Private?',
                    style: GoogleFonts.outfit(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: PigeonColors.textPrimary(context),
                    ),
                  ),
                  const Gap(8),
                  Text(
                    isCurrentlyPrivate
                        ? 'Anyone can follow you and view your profile. New followers won\'t need approval.'
                        : 'Only approved followers can see your posts and profile. You\'ll need to approve new follow requests.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.dmSans(
                      fontSize: 14,
                      color: PigeonColors.textSecondary(context),
                      height: 1.4,
                    ),
                  ),
                  const Gap(24),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => Navigator.pop(ctx),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              color: PigeonColors.glassFill(context),
                              borderRadius: BorderRadius.circular(PigeonSpacing.radiusMd),
                              border: Border.all(color: PigeonColors.glassBorder(context)),
                            ),
                            child: Center(
                              child: Text(
                                'Cancel',
                                style: GoogleFonts.dmSans(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: PigeonColors.textSecondary(context),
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
                            await ref.read(userServiceProvider).updateUser(userId, {
                              'isPrivate': !isCurrentlyPrivate,
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              gradient: PigeonColors.primaryGradient(context),
                              borderRadius: BorderRadius.circular(PigeonSpacing.radiusMd),
                            ),
                            child: Center(
                              child: Text(
                                'Confirm',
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

  // ─── Logout Dialog ──────────────────────────────────────
  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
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
                    ? PigeonColors.darkBgSurface.withValues(alpha: 0.85)
                    : PigeonColors.lightGlassFillHeavy,
                borderRadius: BorderRadius.circular(PigeonSpacing.radiusLg),
                border: Border.all(color: PigeonColors.glassBorder(context)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: PigeonColors.red(context).withValues(alpha: 0.12),
                    ),
                    child: Icon(
                      Icons.logout_rounded,
                      color: PigeonColors.red(context),
                      size: 26,
                    ),
                  ),
                  const Gap(16),
                  Text(
                    'Log Out?',
                    style: GoogleFonts.outfit(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: PigeonColors.textPrimary(context),
                    ),
                  ),
                  const Gap(8),
                  Text(
                    'You will be signed out of your account.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.dmSans(
                      fontSize: 14,
                      color: PigeonColors.textSecondary(context),
                    ),
                  ),
                  const Gap(24),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => Navigator.pop(ctx),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              color: PigeonColors.glassFill(context),
                              borderRadius: BorderRadius.circular(PigeonSpacing.radiusMd),
                              border: Border.all(color: PigeonColors.glassBorder(context)),
                            ),
                            child: Center(
                              child: Text(
                                'Cancel',
                                style: GoogleFonts.dmSans(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: PigeonColors.textSecondary(context),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const Gap(12),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            Navigator.pop(ctx);
                            ref.read(authProvider.notifier).logout();
                            context.go('/login');
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              color: PigeonColors.red(context),
                              borderRadius: BorderRadius.circular(PigeonSpacing.radiusMd),
                            ),
                            child: Center(
                              child: Text(
                                'Log Out',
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

  // ─── Delete Account Dialog ──────────────────────────────
  void _showDeleteAccountDialog(BuildContext context, WidgetRef ref) {
    final dark = PigeonColors.isDark(context);
    bool isDeleting = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Dialog(
          backgroundColor: Colors.transparent,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(PigeonSpacing.radiusLg),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: dark
                      ? PigeonColors.darkBgSurface.withValues(alpha: 0.85)
                      : PigeonColors.lightGlassFillHeavy,
                  borderRadius: BorderRadius.circular(PigeonSpacing.radiusLg),
                  border: Border.all(color: PigeonColors.glassBorder(context)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: PigeonColors.red(context).withValues(alpha: 0.12),
                      ),
                      child: Icon(
                        Icons.warning_amber_rounded,
                        color: PigeonColors.red(context),
                        size: 26,
                      ),
                    ),
                    const Gap(16),
                    Text(
                      'Delete Account?',
                      style: GoogleFonts.outfit(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: PigeonColors.textPrimary(context),
                      ),
                    ),
                    const Gap(8),
                    Text(
                      'This action is irreversible. All your data including profile, posts, and personal info will be permanently deleted.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.dmSans(
                        fontSize: 14,
                        color: PigeonColors.textSecondary(context),
                        height: 1.4,
                      ),
                    ),
                    const Gap(24),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: isDeleting ? null : () => Navigator.pop(ctx),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              decoration: BoxDecoration(
                                color: PigeonColors.glassFill(context),
                                borderRadius: BorderRadius.circular(PigeonSpacing.radiusMd),
                                border: Border.all(color: PigeonColors.glassBorder(context)),
                              ),
                              child: Center(
                                child: Text(
                                  'Cancel',
                                  style: GoogleFonts.dmSans(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: PigeonColors.textSecondary(context),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const Gap(12),
                        Expanded(
                          child: GestureDetector(
                            onTap: isDeleting ? null : () async {
                              setState(() => isDeleting = true);
                              
                              try {
                                final authUser = ref.read(firebaseAuthProvider).currentUser;
                                if (authUser == null) return;
                                  final userService = ref.read(userServiceProvider);
                                  // Backup user in case auth deletion fails
                                  final userDoc = await userService.getUser(authUser.uid);
                                  final userMap = userDoc != null ? {
                                    'id': userDoc.id,
                                    'displayName': userDoc.displayName,
                                    'username': userDoc.username,
                                    'email': userDoc.email,
                                    'bio': userDoc.bio,
                                    'avatarType': userDoc.avatarType,
                                    'avatarValue': userDoc.avatarValue,
                                    'bannerColor': userDoc.bannerColor,
                                    'joinedAt': userDoc.joinedAt.toIso8601String(),
                                    'lastSeen': userDoc.lastSeen.toIso8601String(),
                                    'isOnline': userDoc.isOnline,
                                    'isPrivate': userDoc.isPrivate,
                                  } : null;

                                  // 1. Delete Firestore User data
                                  await userService.deleteUserAccount(authUser.uid);
                                  
                                  try {
                                    // 2. Delete Authentication account
                                    await authUser.delete();
                                  } catch (authError) {
                                    // Restore if Auth deletion failed (e.g., requires-recent-login)
                                    if (userMap != null) {
                                      await FirebaseFirestore.instance.collection('users').doc(authUser.uid).set(userMap);
                                    }
                                    rethrow;
                                  }
                                
                                if (ctx.mounted) {
                                  Navigator.pop(ctx);
                                  ref.read(authProvider.notifier).logout();
                                  context.go('/login');
                                }
                              } catch (e) {
                                setState(() => isDeleting = false);
                                
                                if (ctx.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: const Text('Session expired. Please log in again to delete your account.'),
                                      backgroundColor: PigeonColors.red(context),
                                    ),
                                  );
                                  Navigator.pop(ctx);
                                  ref.read(authProvider.notifier).logout();
                                  context.go('/login');
                                }
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              decoration: BoxDecoration(
                                color: PigeonColors.red(context),
                                borderRadius: BorderRadius.circular(PigeonSpacing.radiusMd),
                              ),
                              child: Center(
                                child: isDeleting
                                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                  : Text(
                                    'Delete',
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
      ),
    );
  }
}
