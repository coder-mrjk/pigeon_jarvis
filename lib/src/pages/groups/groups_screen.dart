import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import '../../models/chat_model.dart';
import '../../services/mock_data.dart';
import '../../theme/pigeon_colors.dart';
import '../../theme/pigeon_spacing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/firebase_auth_service.dart';

/// PIGEON™ — Groups Screen (Theme-Aware)
class GroupsScreen extends ConsumerWidget {
  const GroupsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupChats = MockData.chats.where((c) => c.type == 'group').toList();
    final communities = MockData.communities;
    final dark = PigeonColors.isDark(context);

    return Scaffold(
      backgroundColor: PigeonColors.bgBase(context),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(-0.5, -0.8),
            radius: 1.5,
            colors: [
              PigeonColors.violet(context).withValues(alpha: dark ? 0.04 : 0.07),
              PigeonColors.primaryBlue(context).withValues(alpha: dark ? 0.03 : 0.05),
              PigeonColors.bgBase(context),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              _buildAppBar(context),

              // Categories Row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    _buildCategoryChip(context, 'All Groups', isSelected: true),
                    const Gap(8),
                    _buildCategoryChip(context, 'Work'),
                    const Gap(8),
                    _buildCategoryChip(context, 'Friends'),
                  ],
                ),
              ).animate(delay: 200.ms).fadeIn(),

              const Gap(16),

              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  children: [
                    // Groups Section
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
                      child: Text(
                        'GROUPS',
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: PigeonColors.textTertiary(context),
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                    ...groupChats
                        .map((chat) => _buildGroupItem(context, ref, chat)),

                    const Gap(24),

                    // Communities Section
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
                      child: Row(
                        children: [
                          Text(
                            'COMMUNITIES',
                            style: GoogleFonts.outfit(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: PigeonColors.textTertiary(context),
                              letterSpacing: 1.5,
                            ),
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: () {
                              context.push('/communities');
                            },
                            child: ShaderMask(
                              shaderCallback: (bounds) =>
                                  PigeonColors.primaryGradient(context)
                                      .createShader(bounds),
                              child: Text(
                                'See All',
                                style: GoogleFonts.dmSans(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    ...communities
                        .map((c) => _buildCommunityItem(context, c)),
                    const Gap(80),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: _buildFAB(context),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Row(
            children: [
              Text(
                'GROUPS',
                style: GoogleFonts.outfit(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: PigeonColors.textPrimary(context),
                  letterSpacing: 2,
                ),
              ).animate().fadeIn(duration: 300.ms),
              const Spacer(),
              _buildAppBarAction(context, Icons.search_rounded),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBarAction(BuildContext context, IconData icon) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: PigeonColors.glassFill(context),
        shape: BoxShape.circle,
        border:
            Border.all(color: PigeonColors.glassBorder(context), width: 0.5),
      ),
      child: Icon(icon, color: PigeonColors.textSecondary(context), size: 22),
    );
  }

  Widget _buildCategoryChip(BuildContext context, String label,
      {bool isSelected = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        gradient: isSelected ? PigeonColors.primaryGradient(context) : null,
        color: isSelected ? null : PigeonColors.glassFill(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isSelected
              ? Colors.transparent
              : PigeonColors.glassBorder(context),
        ),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: PigeonColors.primaryBlue(context)
                      .withValues(alpha: 0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                )
              ]
            : null,
      ),
      child: Text(
        label,
        style: GoogleFonts.dmSans(
          fontSize: 13,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          color:
              isSelected ? Colors.white : PigeonColors.textSecondary(context),
        ),
      ),
    );
  }

  Widget _buildGroupItem(BuildContext context, WidgetRef ref, Chat chat) {
    final groupData = MockData.groups.firstWhere(
      (g) => g.id == chat.id,
      orElse: () => MockData.groups.first,
    );
    final currentUser = ref.read(firebaseAuthProvider).currentUser;
    final myUnreadCount = chat.unreadCounts[currentUser?.uid] ?? 0;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.push('/chat/${chat.id}'),
          borderRadius: BorderRadius.circular(PigeonSpacing.radiusLg),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: PigeonColors.glassFill(context),
              borderRadius: BorderRadius.circular(PigeonSpacing.radiusLg),
              border: Border.all(color: PigeonColors.glassBorder(context)),
            ),
            child: Row(
              children: [
                // Group Avatar
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: PigeonColors.primaryBlue(context)
                        .withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text(
                      groupData.avatarValue,
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                ),
                const Gap(16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        groupData.groupName,
                        style: GoogleFonts.dmSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: PigeonColors.textPrimary(context),
                        ),
                      ),
                      const Gap(4),
                      Text(
                        '${groupData.members.length} members',
                        style: GoogleFonts.dmSans(
                          fontSize: 13,
                          color: PigeonColors.textTertiary(context),
                        ),
                      ),
                    ],
                  ),
                ),
                if (myUnreadCount > 0)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      gradient: PigeonColors.primaryGradient(context),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$myUnreadCount',
                      style: GoogleFonts.dmSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCommunityItem(BuildContext context, dynamic community) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {},
          borderRadius: BorderRadius.circular(PigeonSpacing.radiusLg),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: PigeonColors.glassFill(context),
              borderRadius: BorderRadius.circular(PigeonSpacing.radiusLg),
              border: Border.all(color: PigeonColors.glassBorder(context)),
            ),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: PigeonColors.violet(context)
                        .withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text(
                      community.avatarEmoji,
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                ),
                const Gap(16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        community.communityName,
                        style: GoogleFonts.dmSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: PigeonColors.textPrimary(context),
                        ),
                      ),
                      const Gap(4),
                      Text(
                        '${community.memberCount} members',
                        style: GoogleFonts.dmSans(
                          fontSize: 13,
                          color: PigeonColors.textTertiary(context),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.verified_rounded,
                  color: PigeonColors.accentPink(context),
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFAB(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: PigeonColors.primaryGradient(context),
        boxShadow: [
          BoxShadow(
            color: PigeonColors.primaryBlue(context).withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: FloatingActionButton(
        onPressed: () {},
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: const Icon(Icons.group_add_rounded, color: Colors.white),
      ),
    );
  }
}
