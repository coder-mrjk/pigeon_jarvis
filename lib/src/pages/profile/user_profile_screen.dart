import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import '../../theme/pigeon_colors.dart';
import '../../theme/pigeon_spacing.dart';
import '../../services/firebase_auth_service.dart';
import '../../services/user_service.dart';
import '../../state/chat_providers.dart';
import '../../widgets/avatar_widget.dart';
import '../../widgets/glass/glass_card.dart';
import '../../models/user_model.dart';

/// PIGEON™ — User Profile Screen (Instagram-style Follow System)
class UserProfileScreen extends ConsumerStatefulWidget {
  final String userId;
  const UserProfileScreen({super.key, required this.userId});

  @override
  ConsumerState<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends ConsumerState<UserProfileScreen> {
  bool _isFollowLoading = false;
  bool _hasRequestPending = false;
  bool _checkedRequest = false;

  @override
  Widget build(BuildContext context) {
    final dark = PigeonColors.isDark(context);
    final currentUser = ref.watch(firebaseAuthProvider).currentUser;
    final userStream = ref.watch(userServiceProvider).streamUser(widget.userId);

    return Scaffold(
      backgroundColor: PigeonColors.bgBase(context),
      body: StreamBuilder<PigeonUser?>(
        stream: userStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final user = snapshot.data;
          if (user == null) {
            return Center(
              child: Text('User not found',
                  style: GoogleFonts.dmSans(color: PigeonColors.textSecondary(context))),
            );
          }

          final isOwnProfile = currentUser?.uid == widget.userId;
          final isFollowing = currentUser != null && user.isFollowedBy(currentUser.uid);
          final followsYou = currentUser != null && user.isFollowing(currentUser.uid);
          final showFullProfile = !user.isPrivate || isFollowing || isOwnProfile;

          // Check for pending follow request (only once)
          if (currentUser != null && !_checkedRequest && user.isPrivate && !isFollowing && !isOwnProfile) {
            _checkPendingRequest(currentUser.uid, widget.userId);
          }

          return Container(
            decoration: BoxDecoration(
              color: PigeonColors.bgBase(context),
              gradient: RadialGradient(
                center: const Alignment(0, -0.6),
                radius: 1.5,
                colors: [
                  PigeonColors.primaryBlue(context).withValues(alpha: dark ? 0.06 : 0.10),
                  PigeonColors.accentPink(context).withValues(alpha: dark ? 0.03 : 0.06),
                  PigeonColors.bgBase(context),
                ],
              ),
            ),
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  floating: true,
                  backgroundColor: Colors.transparent,
                  surfaceTintColor: Colors.transparent,
                  leading: IconButton(
                    icon: Icon(Icons.arrow_back_ios_new_rounded,
                        color: PigeonColors.textPrimary(context), size: 20),
                    onPressed: () => context.pop(),
                  ),
                  title: Text(
                    '@${user.username}',
                    style: GoogleFonts.outfit(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: PigeonColors.textPrimary(context),
                    ),
                  ),
                  centerTitle: true,
                ),

                // Profile Card
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: GlassCard(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          AvatarWidget(
                            displayName: user.displayName,
                            userId: user.id,
                            avatarValue: user.avatarValue,
                            size: PigeonSpacing.avatarFullProfile,
                            showOnlineIndicator: true,
                            isOnline: user.isCurrentlyOnline,
                          ),
                          const Gap(16),
                          Text(
                            user.displayName,
                            style: GoogleFonts.outfit(
                              fontSize: 22,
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
                          const Gap(6),
                          // Badges row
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
                              // "Follows You" badge
                              if (followsYou && !isOwnProfile) ...[
                                const Gap(8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: PigeonColors.primaryBlue(context).withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    'Follows you',
                                    style: GoogleFonts.dmSans(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: PigeonColors.primaryBlue(context),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          if (showFullProfile && user.bio.isNotEmpty) ...[
                            const Gap(12),
                            Text(
                              user.bio,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.dmSans(
                                fontSize: 14,
                                color: PigeonColors.textSecondary(context),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ).animate().fadeIn().slideY(begin: 0.05),
                  ),
                ),

                // ─── Stats Row: Followers | Following ─────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: GlassCard(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildStat(context, '${user.followerCount}', 'Followers', PigeonColors.accentPink(context)),
                          Container(width: 1, height: 28, color: PigeonColors.glassBorder(context)),
                          _buildStat(context, '${user.followingCount}', 'Following', PigeonColors.primaryBlue(context)),
                        ],
                      ),
                    ).animate(delay: 80.ms).fadeIn(),
                  ),
                ),

                // Action buttons
                if (!isOwnProfile && currentUser != null)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      child: Row(
                        children: [
                          // Follow / Unfollow / Requested
                          Expanded(
                            child: GestureDetector(
                              onTap: _isFollowLoading
                                  ? null
                                  : () => _handleFollow(currentUser.uid, user),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                decoration: BoxDecoration(
                                  gradient: isFollowing || _hasRequestPending
                                      ? null
                                      : PigeonColors.primaryGradient(context),
                                  color: isFollowing || _hasRequestPending
                                      ? PigeonColors.glassFill(context)
                                      : null,
                                  borderRadius: BorderRadius.circular(PigeonSpacing.radiusMd),
                                  border: isFollowing || _hasRequestPending
                                      ? Border.all(color: PigeonColors.glassBorder(context))
                                      : null,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    if (_isFollowLoading) ...[
                                      SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: isFollowing ? PigeonColors.textSecondary(context) : Colors.white,
                                        ),
                                      ),
                                    ] else ...[
                                      Icon(
                                        isFollowing
                                            ? Icons.check_rounded
                                            : _hasRequestPending
                                                ? Icons.schedule_rounded
                                                : Icons.person_add_rounded,
                                        color: isFollowing || _hasRequestPending
                                            ? PigeonColors.textSecondary(context)
                                            : Colors.white,
                                        size: 18,
                                      ),
                                      const Gap(6),
                                      Text(
                                        isFollowing
                                            ? 'Following'
                                            : _hasRequestPending
                                                ? 'Requested'
                                                : 'Follow',
                                        style: GoogleFonts.dmSans(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: isFollowing || _hasRequestPending
                                              ? PigeonColors.textSecondary(context)
                                              : Colors.white,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const Gap(12),
                          // Message
                          Expanded(
                            child: GestureDetector(
                              onTap: () => _startChat(context, currentUser.uid, user),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                decoration: BoxDecoration(
                                  color: PigeonColors.glassFill(context),
                                  borderRadius: BorderRadius.circular(PigeonSpacing.radiusMd),
                                  border: Border.all(color: PigeonColors.glassBorder(context)),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.chat_bubble_outline_rounded,
                                        color: PigeonColors.primaryBlue(context), size: 18),
                                    const Gap(6),
                                    Text(
                                      'Message',
                                      style: GoogleFonts.dmSans(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: PigeonColors.primaryBlue(context),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ).animate(delay: 100.ms).fadeIn(),
                    ),
                  ),

                // Private account — limited view
                if (!showFullProfile)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: GlassCard(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: PigeonColors.amber(context).withValues(alpha: 0.12),
                              ),
                              child: Icon(Icons.lock_rounded,
                                  color: PigeonColors.amber(context), size: 26),
                            ),
                            const Gap(16),
                            Text(
                              'This Account is Private',
                              style: GoogleFonts.outfit(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: PigeonColors.textPrimary(context),
                              ),
                            ),
                            const Gap(8),
                            Text(
                              'Follow this account to see their photos and other details.',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.dmSans(
                                fontSize: 14,
                                color: PigeonColors.textSecondary(context),
                              ),
                            ),
                          ],
                        ),
                      ).animate(delay: 200.ms).fadeIn(),
                    ),
                  ),

                // Full profile details
                if (showFullProfile) ...[
                  // Details Card
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      child: GlassCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            if (user.email.isNotEmpty)
                              _buildInfoTile(context, Icons.email_rounded, 'Email', user.email, PigeonColors.primaryBlue(context)),
                            if (user.pronouns != null && user.pronouns!.isNotEmpty)
                              _buildInfoTile(context, Icons.person_outline_rounded, 'Pronouns', user.pronouns!, PigeonColors.violet(context)),
                            if (user.location != null && user.location!.isNotEmpty)
                              _buildInfoTile(context, Icons.location_on_outlined, 'Location', user.location!, PigeonColors.green(context)),
                            if (user.website != null && user.website!.isNotEmpty)
                              _buildInfoTile(context, Icons.link_rounded, 'Website', user.website!, PigeonColors.aiCyan(context)),
                            _buildInfoTile(context, Icons.calendar_today_rounded, 'Joined', _formatDate(user.joinedAt), PigeonColors.amber(context)),
                          ],
                        ),
                      ).animate(delay: 200.ms).fadeIn(),
                    ),
                  ),

                  // Bio Links
                  if (user.bioLinks.isNotEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'LINKS',
                              style: GoogleFonts.dmSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: PigeonColors.textTertiary(context),
                                letterSpacing: 1.5,
                              ),
                            ),
                            const Gap(8),
                            ...user.bioLinks.map((link) => Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: GlassCard(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                child: Row(
                                  children: [
                                    Icon(Icons.link_rounded, size: 16, color: PigeonColors.primaryBlue(context)),
                                    const Gap(10),
                                    Text(
                                      link['title'] ?? link['url'] ?? 'Link',
                                      style: GoogleFonts.dmSans(
                                        fontSize: 14,
                                        color: PigeonColors.primaryBlue(context),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )),
                          ],
                        ).animate(delay: 300.ms).fadeIn(),
                      ),
                    ),

                  // Story Highlights
                  if (user.storyHighlights.isNotEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'HIGHLIGHTS',
                              style: GoogleFonts.dmSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: PigeonColors.textTertiary(context),
                                letterSpacing: 1.5,
                              ),
                            ),
                            const Gap(8),
                            SizedBox(
                              height: 90,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: user.storyHighlights.length,
                                itemBuilder: (context, index) {
                                  final h = user.storyHighlights[index];
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 14),
                                    child: Column(
                                      children: [
                                        Container(
                                          width: 64,
                                          height: 64,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            gradient: LinearGradient(
                                              colors: [
                                                PigeonColors.primaryBlue(context).withValues(alpha: 0.2),
                                                PigeonColors.accentPink(context).withValues(alpha: 0.2),
                                              ],
                                            ),
                                            border: Border.all(
                                              color: PigeonColors.primaryBlue(context).withValues(alpha: 0.4),
                                              width: 2,
                                            ),
                                          ),
                                          child: Center(
                                            child: Text(
                                              h['icon'] ?? '📸',
                                              style: const TextStyle(fontSize: 28),
                                            ),
                                          ),
                                        ),
                                        const Gap(4),
                                        Text(
                                          h['name'] ?? '',
                                          style: GoogleFonts.dmSans(
                                            fontSize: 11,
                                            color: PigeonColors.textSecondary(context),
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ).animate(delay: 350.ms).fadeIn(),
                      ),
                    ),

                  // Badges
                  if (user.badges.isNotEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'BADGES',
                              style: GoogleFonts.dmSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: PigeonColors.textTertiary(context),
                                letterSpacing: 1.5,
                              ),
                            ),
                            const Gap(8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: user.badges.map((badge) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: PigeonColors.violet(context).withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: PigeonColors.violet(context).withValues(alpha: 0.3),
                                    ),
                                  ),
                                  child: Text(
                                    badge,
                                    style: GoogleFonts.dmSans(
                                      fontSize: 12,
                                      color: PigeonColors.violet(context),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ).animate(delay: 400.ms).fadeIn(),
                      ),
                    ),
                ],

                const SliverToBoxAdapter(child: Gap(80)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStat(BuildContext context, String value, String label, Color color) {
    return Column(
      children: [
        ShaderMask(
          shaderCallback: (bounds) => LinearGradient(
            colors: [color, color.withValues(alpha: 0.7)],
          ).createShader(bounds),
          child: Text(
            value,
            style: GoogleFonts.outfit(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
        const Gap(2),
        Text(
          label,
          style: GoogleFonts.dmSans(
            fontSize: 12,
            color: PigeonColors.textTertiary(context),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoTile(BuildContext context, IconData icon, String label, String value, Color color) {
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
          fontSize: 12,
          color: PigeonColors.textTertiary(context),
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        value,
        style: GoogleFonts.dmSans(
          fontSize: 14,
          color: PigeonColors.textPrimary(context),
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }

  Future<void> _checkPendingRequest(String currentUserId, String targetUserId) async {
    _checkedRequest = true;
    final pending = await ref.read(userServiceProvider).hasPendingFollowRequest(currentUserId, targetUserId);
    if (mounted) {
      setState(() => _hasRequestPending = pending);
    }
  }

  Future<void> _handleFollow(String currentUserId, PigeonUser targetUser) async {
    setState(() => _isFollowLoading = true);
    try {
      final isFollowing = targetUser.isFollowedBy(currentUserId);

      if (isFollowing) {
        // Unfollow
        await ref.read(userServiceProvider).unfollowUser(currentUserId, targetUser.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Unfollowed ${targetUser.displayName}'),
              backgroundColor: PigeonColors.amber(context),
            ),
          );
        }
      } else if (_hasRequestPending) {
        // Cancel request
        await ref.read(userServiceProvider).cancelFollowRequest(currentUserId, targetUser.id);
        if (mounted) {
          setState(() => _hasRequestPending = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Follow request cancelled'),
              backgroundColor: PigeonColors.amber(context),
            ),
          );
        }
      } else if (targetUser.isPrivate) {
        // Send follow request for private account
        await ref.read(userServiceProvider).sendFollowRequest(currentUserId, targetUser.id);
        if (mounted) {
          setState(() => _hasRequestPending = true);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Follow request sent to ${targetUser.displayName}'),
              backgroundColor: PigeonColors.green(context),
            ),
          );
        }
      } else {
        // Direct follow for public account
        await ref.read(userServiceProvider).followUser(currentUserId, targetUser.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Now following ${targetUser.displayName}!'),
              backgroundColor: PigeonColors.green(context),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: PigeonColors.red(context)),
        );
      }
    } finally {
      if (mounted) setState(() => _isFollowLoading = false);
    }
  }

  Future<void> _startChat(BuildContext context, String currentUserId, PigeonUser targetUser) async {
    // If private account and not mutual following, block chat
    if (targetUser.isPrivate) {
      bool isMutualFollow = targetUser.isFollowedBy(currentUserId) && targetUser.isFollowing(currentUserId);
      if (!isMutualFollow) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('This user has a private account. Mutual follow is required to message.'),
            backgroundColor: PigeonColors.amber(context),
          ),
        );
        return;
      }
    }

    try {
      final chat = await ref.read(firestoreServiceProvider).createOrGetDirectChat(
        currentUserId,
        targetUser.id,
      );
      if (!context.mounted) return;
      context.push('/chat/${chat.id}');
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: PigeonColors.red(context)),
      );
    }
  }
}
