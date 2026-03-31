import 'dart:ui';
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
import '../../widgets/avatar_widget.dart';
import '../../widgets/glass/glass_card.dart';
import '../../models/user_model.dart';

/// PIGEON™ — Followers & Following Screen (Instagram-style)
class FollowersScreen extends ConsumerStatefulWidget {
  final int initialTab;
  const FollowersScreen({super.key, this.initialTab = 0});

  @override
  ConsumerState<FollowersScreen> createState() => _FollowersScreenState();
}

class _FollowersScreenState extends ConsumerState<FollowersScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this, initialIndex: widget.initialTab);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = PigeonColors.isDark(context);
    final currentUser = ref.watch(firebaseAuthProvider).currentUser;
    if (currentUser == null) return const SizedBox.shrink();

    final userStream = ref.watch(userServiceProvider).streamUser(currentUser.uid);

    return Scaffold(
      backgroundColor: PigeonColors.bgBase(context),
      body: StreamBuilder<PigeonUser?>(
        stream: userStream,
        builder: (context, snapshot) {
          final user = snapshot.data;
          final followerIds = user?.followers ?? [];
          final followingIds = user?.following ?? [];

          return Container(
            decoration: BoxDecoration(
              color: PigeonColors.bgBase(context),
              gradient: RadialGradient(
                center: const Alignment(0, -0.5),
                radius: 1.4,
                colors: [
                  PigeonColors.primaryBlue(context).withValues(alpha: dark ? 0.05 : 0.08),
                  PigeonColors.bgBase(context),
                ],
              ),
            ),
            child: NestedScrollView(
              headerSliverBuilder: (context, innerBoxIsScrolled) => [
                SliverAppBar(
                  floating: true,
                  snap: true,
                  backgroundColor: Colors.transparent,
                  surfaceTintColor: Colors.transparent,
                  leading: IconButton(
                    icon: Icon(Icons.arrow_back_ios_new_rounded,
                        color: PigeonColors.textPrimary(context), size: 20),
                    onPressed: () => context.pop(),
                  ),
                  title: Text(
                    user?.username != null ? '@${user!.username}' : 'Profile',
                    style: GoogleFonts.outfit(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: PigeonColors.textPrimary(context),
                    ),
                  ),
                  centerTitle: true,
                  bottom: PreferredSize(
                    preferredSize: const Size.fromHeight(48),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: PigeonColors.glassFill(context),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: PigeonColors.glassBorder(context)),
                      ),
                      child: TabBar(
                        controller: _tabController,
                        indicator: BoxDecoration(
                          gradient: PigeonColors.primaryGradient(context),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        indicatorSize: TabBarIndicatorSize.tab,
                        indicatorPadding: const EdgeInsets.all(3),
                        dividerHeight: 0,
                        labelColor: Colors.white,
                        unselectedLabelColor: PigeonColors.textSecondary(context),
                        labelStyle: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w600),
                        unselectedLabelStyle: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w500),
                        tabs: [
                          Tab(text: 'Followers (${followerIds.length})'),
                          Tab(text: 'Following (${followingIds.length})'),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
              body: TabBarView(
                controller: _tabController,
                children: [
                  // Followers tab
                  _buildUserList(context, followerIds, isFollowersList: true),
                  // Following tab
                  _buildUserList(context, followingIds, isFollowersList: false),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildUserList(BuildContext context, List<String> userIds, {required bool isFollowersList}) {
    if (userIds.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: PigeonColors.primaryBlue(context).withValues(alpha: 0.08),
              ),
              child: Icon(
                isFollowersList ? Icons.people_outline_rounded : Icons.person_add_outlined,
                color: PigeonColors.primaryBlue(context).withValues(alpha: 0.5),
                size: 36,
              ),
            ),
            const Gap(16),
            Text(
              isFollowersList ? 'No followers yet' : 'Not following anyone yet',
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: PigeonColors.textPrimary(context),
              ),
            ),
            const Gap(6),
            Text(
              isFollowersList ? 'When people follow you, they\'ll appear here.' : 'When you follow people, they\'ll appear here.',
              style: GoogleFonts.dmSans(
                fontSize: 14,
                color: PigeonColors.textSecondary(context),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
      itemCount: userIds.length,
      itemBuilder: (context, index) {
        return FutureBuilder<PigeonUser?>(
          future: ref.read(userServiceProvider).getUser(userIds[index]),
          builder: (context, snapshot) {
            final targetUser = snapshot.data;
            if (targetUser == null) {
              return const SizedBox(height: 68);
            }
            return _buildUserTile(context, targetUser, isFollowersList: isFollowersList)
                .animate(delay: Duration(milliseconds: index * 50))
                .fadeIn(duration: 200.ms)
                .slideX(begin: 0.02);
          },
        );
      },
    );
  }

  Widget _buildUserTile(BuildContext context, PigeonUser targetUser, {required bool isFollowersList}) {
    final currentUser = ref.watch(firebaseAuthProvider).currentUser;
    if (currentUser == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            GestureDetector(
              onTap: () => context.push('/user/${targetUser.id}'),
              child: AvatarWidget(
                displayName: targetUser.displayName,
                userId: targetUser.id,
                avatarValue: targetUser.avatarValue,
                size: 44,
                showOnlineIndicator: true,
                isOnline: targetUser.isCurrentlyOnline,
              ),
            ),
            const Gap(12),
            Expanded(
              child: GestureDetector(
                onTap: () => context.push('/user/${targetUser.id}'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      targetUser.displayName,
                      style: GoogleFonts.dmSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: PigeonColors.textPrimary(context),
                      ),
                    ),
                    Text(
                      '@${targetUser.username}',
                      style: GoogleFonts.dmSans(
                        fontSize: 13,
                        color: PigeonColors.textSecondary(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Action button
            if (isFollowersList)
              _buildRemoveButton(context, currentUser.uid, targetUser.id)
            else
              _buildUnfollowButton(context, currentUser.uid, targetUser.id),
          ],
        ),
      ),
    );
  }

  Widget _buildRemoveButton(BuildContext context, String currentUserId, String targetUserId) {
    return GestureDetector(
      onTap: () => _showRemoveFollowerDialog(context, currentUserId, targetUserId),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: PigeonColors.glassFill(context),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: PigeonColors.glassBorder(context)),
        ),
        child: Text(
          'Remove',
          style: GoogleFonts.dmSans(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: PigeonColors.textSecondary(context),
          ),
        ),
      ),
    );
  }

  Widget _buildUnfollowButton(BuildContext context, String currentUserId, String targetUserId) {
    return GestureDetector(
      onTap: () => _showUnfollowDialog(context, currentUserId, targetUserId),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: PigeonColors.glassFill(context),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: PigeonColors.glassBorder(context)),
        ),
        child: Text(
          'Following',
          style: GoogleFonts.dmSans(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: PigeonColors.textSecondary(context),
          ),
        ),
      ),
    );
  }

  void _showRemoveFollowerDialog(BuildContext context, String currentUserId, String targetUserId) {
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
                  Text(
                    'Remove Follower?',
                    style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w700, color: PigeonColors.textPrimary(context)),
                  ),
                  const Gap(8),
                  Text(
                    'They won\'t be notified that you removed them.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.dmSans(fontSize: 14, color: PigeonColors.textSecondary(context)),
                  ),
                  const Gap(20),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => Navigator.pop(ctx),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: PigeonColors.glassFill(context),
                              borderRadius: BorderRadius.circular(PigeonSpacing.radiusMd),
                              border: Border.all(color: PigeonColors.glassBorder(context)),
                            ),
                            child: Center(child: Text('Cancel', style: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w600, color: PigeonColors.textSecondary(context)))),
                          ),
                        ),
                      ),
                      const Gap(12),
                      Expanded(
                        child: GestureDetector(
                          onTap: () async {
                            Navigator.pop(ctx);
                            await ref.read(userServiceProvider).removeFollower(currentUserId, targetUserId);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: PigeonColors.red(context),
                              borderRadius: BorderRadius.circular(PigeonSpacing.radiusMd),
                            ),
                            child: Center(child: Text('Remove', style: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white))),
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

  void _showUnfollowDialog(BuildContext context, String currentUserId, String targetUserId) {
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
                  Text(
                    'Unfollow?',
                    style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w700, color: PigeonColors.textPrimary(context)),
                  ),
                  const Gap(8),
                  Text(
                    'You can always follow them again later.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.dmSans(fontSize: 14, color: PigeonColors.textSecondary(context)),
                  ),
                  const Gap(20),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => Navigator.pop(ctx),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: PigeonColors.glassFill(context),
                              borderRadius: BorderRadius.circular(PigeonSpacing.radiusMd),
                              border: Border.all(color: PigeonColors.glassBorder(context)),
                            ),
                            child: Center(child: Text('Cancel', style: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w600, color: PigeonColors.textSecondary(context)))),
                          ),
                        ),
                      ),
                      const Gap(12),
                      Expanded(
                        child: GestureDetector(
                          onTap: () async {
                            Navigator.pop(ctx);
                            await ref.read(userServiceProvider).unfollowUser(currentUserId, targetUserId);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: PigeonColors.red(context),
                              borderRadius: BorderRadius.circular(PigeonSpacing.radiusMd),
                            ),
                            child: Center(child: Text('Unfollow', style: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white))),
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
}
