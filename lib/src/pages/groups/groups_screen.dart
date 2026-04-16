import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/group_model.dart';
import '../../models/community_model.dart';
import '../../theme/pigeon_colors.dart';
import '../../theme/pigeon_spacing.dart';
import '../../state/chat_providers.dart';
import '../../widgets/development_dialog.dart';

/// PIGEON™ — Groups Screen (Theme-Aware, Real Firestore Data)
class GroupsScreen extends ConsumerWidget {
  const GroupsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupsAsync = ref.watch(userGroupsStreamProvider);
    final communitiesAsync = ref.watch(userCommunitiesStreamProvider);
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
          child: Stack(
            children: [
              // PIGEON Background Watermark
              Positioned.fill(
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildAppBar(context),
                  Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  children: [
                    // Groups Section
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
                      child: Text('GROUPS', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w700, color: PigeonColors.textTertiary(context), letterSpacing: 1.5)),
                    ),
                    groupsAsync.when(
                      loading: () => const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator())),
                      error: (e, _) => _buildEmptyState(context, '👥', 'No groups yet', 'Create a group to start chatting with your friends!', '/groups/create'),
                      data: (groups) => groups.isEmpty
                          ? _buildEmptyState(context, '👥', 'No groups yet', 'Create your first group and invite your friends!', '/groups/create')
                          : Column(children: groups.map((g) => _buildGroupItem(context, ref, g).animate().fadeIn().slideY(begin: 0.04, end: 0)).toList()),
                    ),

                    const Gap(24),

                    // Communities Section
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                      child: Row(children: [
                        Text('COMMUNITIES', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w700, color: PigeonColors.textTertiary(context), letterSpacing: 1.5)),
                        const Spacer(),
                        TextButton(
                          onPressed: () => DevelopmentDialog.show(context, 'Communities', icon: Icons.groups_rounded, color: PigeonColors.violet(context)),
                          child: ShaderMask(
                            shaderCallback: (b) => PigeonColors.primaryGradient(context).createShader(b),
                            child: Text('Explore All', style: GoogleFonts.dmSans(fontWeight: FontWeight.w600, color: Colors.white)),
                          ),
                        ),
                      ]),
                    ),
                    communitiesAsync.when(
                      loading: () => const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator())),
                      error: (e, _) => _buildEmptyState(context, '🏘️', 'No communities yet', 'Create a community or explore public ones.', '/communities/create'),
                      data: (communities) => communities.isEmpty
                          ? _buildEmptyState(context, '🏘️', 'No communities yet', 'Create a community or explore public ones.', '/communities/create')
                          : Column(children: communities.map((c) => _buildCommunityItem(context, c).animate().fadeIn().slideY(begin: 0.04, end: 0)).toList()),
                    ),
                    const Gap(100),
                  ],
                ),
              ),
            ],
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
              Text('GROUPS', style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.w700, color: PigeonColors.textPrimary(context), letterSpacing: 2)).animate().fadeIn(duration: 300.ms),
              const Spacer(),
              _buildIconButton(context, Icons.search_rounded),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIconButton(BuildContext context, IconData icon) {
    return Container(
      width: 40, height: 40,
      decoration: BoxDecoration(color: PigeonColors.glassFill(context), shape: BoxShape.circle, border: Border.all(color: PigeonColors.glassBorder(context), width: 0.5)),
      child: Icon(icon, color: PigeonColors.textSecondary(context), size: 22),
    );
  }

  Widget _buildGroupItem(BuildContext context, WidgetRef ref, Group group) {
    final chatId = group.chatId;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: chatId != null ? () => context.push('/chat/$chatId') : null,
          borderRadius: BorderRadius.circular(PigeonSpacing.radiusLg),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: PigeonColors.glassFill(context),
              borderRadius: BorderRadius.circular(PigeonSpacing.radiusLg),
              border: Border.all(color: PigeonColors.glassBorder(context)),
            ),
            child: Row(children: [
              Container(
                width: 50, height: 50,
                decoration: BoxDecoration(
                  gradient: PigeonColors.primaryGradient(context),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: PigeonColors.primaryBlue(context).withValues(alpha: 0.25), blurRadius: 8)],
                ),
                child: Center(child: Text(group.avatarValue, style: const TextStyle(fontSize: 26))),
              ),
              const Gap(14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(group.groupName, style: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.w600, color: PigeonColors.textPrimary(context))),
                  const Gap(3),
                  Row(children: [
                    Text('${group.members.length} member${group.members.length == 1 ? '' : 's'}',
                      style: GoogleFonts.dmSans(fontSize: 12, color: PigeonColors.textTertiary(context))),
                    if (group.communityId != null) ...[
                      const Gap(6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: PigeonColors.violet(context).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)),
                        child: Text('In Community', style: GoogleFonts.dmSans(fontSize: 10, color: PigeonColors.violet(context), fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ]),
                ]),
              ),
              Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
                if (group.lastMessage != null)
                  Text(group.lastMessage!, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.dmSans(fontSize: 12, color: PigeonColors.textTertiary(context))),
                const Gap(4),
                Icon(Icons.chevron_right_rounded, color: PigeonColors.textTertiary(context), size: 18),
              ]),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _buildCommunityItem(BuildContext context, Community community) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => DevelopmentDialog.show(context, '${community.communityName} Community', icon: Icons.groups_rounded, color: PigeonColors.violet(context)),
          borderRadius: BorderRadius.circular(PigeonSpacing.radiusLg),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: PigeonColors.glassFill(context),
              borderRadius: BorderRadius.circular(PigeonSpacing.radiusLg),
              border: Border.all(color: PigeonColors.glassBorder(context)),
            ),
            child: Row(children: [
              Container(
                width: 50, height: 50,
                decoration: BoxDecoration(
                  color: PigeonColors.violet(context).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: PigeonColors.violet(context).withValues(alpha: 0.2)),
                ),
                child: Center(child: Text(community.avatarEmoji, style: const TextStyle(fontSize: 26))),
              ),
              const Gap(14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Flexible(child: Text(community.communityName,
                      style: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.w600, color: PigeonColors.textPrimary(context)))),
                    const Gap(6),
                    Icon(community.isPublic ? Icons.public_rounded : Icons.lock_rounded,
                      size: 14, color: community.isPublic ? PigeonColors.green(context) : PigeonColors.amber(context)),
                  ]),
                  const Gap(3),
                  Text('${community.memberCount} member${community.memberCount == 1 ? '' : 's'} · ${community.nestedGroupIds.length} group${community.nestedGroupIds.length == 1 ? '' : 's'}',
                    style: GoogleFonts.dmSans(fontSize: 12, color: PigeonColors.textTertiary(context))),
                ]),
              ),
              Icon(Icons.chevron_right_rounded, color: PigeonColors.textTertiary(context)),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, String emoji, String title, String subtitle, String route) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(emoji, style: const TextStyle(fontSize: 40)),
        const Gap(12),
        Text(title, style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600, color: PigeonColors.textPrimary(context))),
        const Gap(4),
        Text(subtitle, textAlign: TextAlign.center, style: GoogleFonts.dmSans(fontSize: 13, color: PigeonColors.textSecondary(context))),
      ]),
    );
  }

  void _showCreateMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: PigeonColors.bgSurface(context),
              border: Border(top: BorderSide(color: PigeonColors.glassBorder(context))),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Create', style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w700, color: PigeonColors.textPrimary(context))),
                const Gap(6),
                Text('What would you like to create?', style: GoogleFonts.dmSans(fontSize: 14, color: PigeonColors.textSecondary(context))),
                const Gap(20),
                _buildCreateOption(ctx, icon: '🗨️', title: 'Group Chat', subtitle: 'Chat with up to 10 of your friends (5 groups max per account)',
                  onTap: () { Navigator.pop(ctx); ctx.push('/groups/create'); }),
                const Gap(12),
                _buildCreateOption(ctx, icon: '🏘️', title: 'Community', subtitle: 'Build a community with nested groups (2 communities max per account)',
                  onTap: () { Navigator.pop(ctx); DevelopmentDialog.show(context, 'Communities', icon: Icons.groups_rounded, color: PigeonColors.violet(context)); }),
                const Gap(20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCreateOption(BuildContext context, {required String icon, required String title, required String subtitle, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: PigeonColors.glassFill(context),
          borderRadius: BorderRadius.circular(PigeonSpacing.radiusLg),
          border: Border.all(color: PigeonColors.glassBorder(context)),
        ),
        child: Row(children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(gradient: PigeonColors.primaryGradient(context), borderRadius: BorderRadius.circular(16)),
            child: Center(child: Text(icon, style: const TextStyle(fontSize: 24))),
          ),
          const Gap(16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600, color: PigeonColors.textPrimary(context))),
            Text(subtitle, style: GoogleFonts.dmSans(fontSize: 12, color: PigeonColors.textSecondary(context))),
          ])),
          Icon(Icons.arrow_forward_ios_rounded, size: 14, color: PigeonColors.textTertiary(context)),
        ]),
      ),
    );
  }

  Widget _buildFAB(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: PigeonColors.primaryGradient(context),
        boxShadow: [
          BoxShadow(color: PigeonColors.primaryBlue(context).withValues(alpha: 0.4), blurRadius: 20, offset: const Offset(0, 4)),
        ],
      ),
      child: FloatingActionButton(
        onPressed: () => _showCreateMenu(context),
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: const Icon(Icons.edit_rounded, color: Colors.white, size: 22),
      ),
    );
  }
}
