import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import '../../models/community_model.dart';
import '../../models/group_model.dart';
import '../../theme/pigeon_colors.dart';
import '../../theme/pigeon_spacing.dart';
import '../../services/firebase_auth_service.dart';
import '../../state/chat_providers.dart';

/// PIGEON™ — Community Detail Screen
/// Full community hub: groups, members, roles, join requests, and management.
class CommunityDetailScreen extends ConsumerStatefulWidget {
  final String communityId;
  const CommunityDetailScreen({super.key, required this.communityId});

  @override
  ConsumerState<CommunityDetailScreen> createState() => _CommunityDetailScreenState();
}

class _CommunityDetailScreenState extends ConsumerState<CommunityDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Community? _community;
  List<Map<String, dynamic>> _members = [];
  List<Group> _nestedGroups = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    final db = ref.read(firestoreServiceProvider);

    // Load community directly by ID (works for all members, not just owned)
    final community = await db.getCommunityById(widget.communityId);

    if (community != null && mounted) {
      // Load member profiles
      final memberProfiles = await db.getCommunityMembersProfiles(community.id);
      // Load nested groups directly from Firestore (not limited to user's own groups)
      final nested = await db.getNestedGroupsForCommunity(community.id);

      if (mounted) {
        setState(() {
          _community = community;
          _members = memberProfiles;
          _nestedGroups = nested;
          _loading = false;
        });
      }
    } else if (mounted) {
      setState(() => _loading = false);
    }
  }

  // ─── Role helpers ────────────────────────────────────────────
  bool get _isAdmin {
    final uid = ref.read(firebaseAuthProvider).currentUser?.uid ?? '';
    return _community?.ownerId == uid || (_community?.admins.contains(uid) ?? false);
  }

  // ─── Actions ─────────────────────────────────────────────────
  Future<void> _leaveCommunity() async {
    final confirmed = await _showConfirmDialog(
      'Leave Community',
      'You will be removed from all groups in "${_community?.communityName}". You can re-join via invitation.',
      isDanger: true, confirmLabel: 'Leave',
    );
    if (!confirmed || !mounted) return;
    final uid = ref.read(firebaseAuthProvider).currentUser?.uid;
    if (uid == null) return;
    await ref.read(firestoreServiceProvider).leaveCommunity(widget.communityId, uid);
    if (mounted) context.go('/groups');
  }

  Future<void> _showAddMembersSheet() async {
    final currentUser = ref.read(firebaseAuthProvider).currentUser;
    if (currentUser == null || _community == null) return;

    final mutuals = await ref.read(firestoreServiceProvider).getMutualFollowers(_community!.ownerId);
    final existingMemberIds = _community!.members.toSet();
    final eligible = mutuals.where((u) => !existingMemberIds.contains(u['id'] as String)).toList();
    final selectedIds = <String>[];

    if (!mounted) return;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => DraggableScrollableSheet(
          initialChildSize: 0.65,
          maxChildSize: 0.92,
          expand: false,
          builder: (ctx, scrollController) => ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(
                decoration: BoxDecoration(
                  color: PigeonColors.bgSurface(context),
                  border: Border(top: BorderSide(color: PigeonColors.glassBorder(context))),
                ),
                child: Column(children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Invite Members', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w700, color: PigeonColors.textPrimary(context))),
                      const Gap(4),
                      Text('Only mutually followed users can be invited. (Max 15)', style: GoogleFonts.dmSans(fontSize: 13, color: PigeonColors.textSecondary(context))),
                      const Gap(4),
                      Text('📌 Limit increasing in upcoming updates!', style: GoogleFonts.dmSans(fontSize: 12, color: PigeonColors.amber(context))),
                      const Gap(8),
                      Text('${selectedIds.length} selected', style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w600, color: PigeonColors.primaryBlue(context))),
                    ]),
                  ),
                  Expanded(
                    child: eligible.isEmpty
                        ? Center(child: Text('No eligible mutual followers to add.', style: GoogleFonts.dmSans(color: PigeonColors.textSecondary(context))))
                        : ListView.builder(
                            controller: scrollController,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: eligible.length,
                            itemBuilder: (_, i) {
                              final user = eligible[i];
                              final userId = user['id'] as String;
                              final isSelected = selectedIds.contains(userId);
                              final canSelect = (_community!.members.length + selectedIds.length) < 15 || isSelected;
                              return GestureDetector(
                                onTap: canSelect ? () => setSheetState(() {
                                  if (isSelected) { selectedIds.remove(userId); } else { selectedIds.add(userId); }
                                }) : null,
                                child: Container(
                                  margin: const EdgeInsets.symmetric(vertical: 4),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: isSelected ? PigeonColors.primaryBlue(context).withValues(alpha: 0.08) : PigeonColors.glassFill(context),
                                    borderRadius: BorderRadius.circular(PigeonSpacing.radiusLg),
                                    border: Border.all(color: isSelected ? PigeonColors.primaryBlue(context) : PigeonColors.glassBorder(context)),
                                  ),
                                  child: Row(children: [
                                    Container(
                                      width: 40, height: 40,
                                      decoration: BoxDecoration(color: PigeonColors.primaryBlue(context).withValues(alpha: 0.1), shape: BoxShape.circle),
                                      child: Center(child: Text(user['avatarValue'] as String? ?? '👤', style: const TextStyle(fontSize: 20))),
                                    ),
                                    const Gap(12),
                                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                      Text(user['displayName'] as String? ?? '', overflow: TextOverflow.ellipsis, maxLines: 1, style: GoogleFonts.dmSans(fontSize: 15, fontWeight: FontWeight.w600, color: PigeonColors.textPrimary(context))),
                                      Text('@${user['username'] ?? ''}', overflow: TextOverflow.ellipsis, maxLines: 1, style: GoogleFonts.dmSans(fontSize: 12, color: PigeonColors.textTertiary(context))),
                                    ])),
                                    Container(
                                      width: 24, height: 24,
                                      decoration: BoxDecoration(
                                        gradient: isSelected ? PigeonColors.primaryGradient(context) : null,
                                        shape: BoxShape.circle,
                                        border: isSelected ? null : Border.all(color: PigeonColors.glassBorder(context)),
                                      ),
                                      child: isSelected ? const Icon(Icons.check_rounded, color: Colors.white, size: 14) : null,
                                    ),
                                  ]),
                                ),
                              );
                            },
                          ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: SizedBox(
                      width: double.infinity,
                      child: GestureDetector(
                        onTap: selectedIds.isEmpty ? null : () async {
                          Navigator.pop(ctx);
                          final err = await ref.read(firestoreServiceProvider)
                              .inviteUsersToCommunity(widget.communityId, selectedIds, currentUser.uid);
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                              content: Text(err ?? 'Invitations sent! ✉️'),
                              backgroundColor: err != null ? PigeonColors.red(context) : PigeonColors.green(context),
                            ));
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            gradient: selectedIds.isNotEmpty ? PigeonColors.primaryGradient(context) : null,
                            color: selectedIds.isEmpty ? PigeonColors.glassFill(context) : null,
                            borderRadius: BorderRadius.circular(PigeonSpacing.radiusMd),
                          ),
                          child: Center(child: Text(
                            selectedIds.isEmpty ? 'Select members' : 'Send ${selectedIds.length} Invitation${selectedIds.length > 1 ? 's' : ''}',
                            style: GoogleFonts.dmSans(fontSize: 15, fontWeight: FontWeight.w600,
                              color: selectedIds.isNotEmpty ? Colors.white : PigeonColors.textTertiary(context)),
                          )),
                        ),
                      ),
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleJoinRequest(String requesterId, bool approve) async {
    final db = ref.read(firestoreServiceProvider);
    final uid = ref.read(firebaseAuthProvider).currentUser?.uid ?? '';
    if (approve) {
      await db.approveJoinRequest(widget.communityId, requesterId, uid);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Member approved ✅'), backgroundColor: PigeonColors.green(context)),
        );
      }
    } else {
      await db.declineJoinRequest(widget.communityId, requesterId, uid);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Request declined ❌'), backgroundColor: PigeonColors.textSecondary(context)),
        );
      }
    }
    _loadData();
  }

  Future<bool> _showConfirmDialog(String title, String message, {bool isDanger = false, String confirmLabel = 'Confirm'}) async {
    return await showDialog<bool>(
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
                color: PigeonColors.bgSurface(context),
                borderRadius: BorderRadius.circular(PigeonSpacing.radiusLg),
                border: Border.all(color: PigeonColors.glassBorder(context)),
              ),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  width: 56, height: 56,
                  decoration: BoxDecoration(shape: BoxShape.circle,
                    color: (isDanger ? PigeonColors.red(context) : PigeonColors.primaryBlue(context)).withValues(alpha: 0.12)),
                  child: Icon(isDanger ? Icons.warning_rounded : Icons.info_outline_rounded,
                    color: isDanger ? PigeonColors.red(context) : PigeonColors.primaryBlue(context), size: 26),
                ),
                const Gap(16),
                Text(title, style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w700, color: PigeonColors.textPrimary(context))),
                const Gap(8),
                Text(message, textAlign: TextAlign.center, style: GoogleFonts.dmSans(fontSize: 14, color: PigeonColors.textSecondary(context))),
                const Gap(24),
                Row(children: [
                  Expanded(child: GestureDetector(
                    onTap: () => Navigator.pop(ctx, false),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(color: PigeonColors.glassFill(context), borderRadius: BorderRadius.circular(10), border: Border.all(color: PigeonColors.glassBorder(context))),
                      child: Center(child: Text('Cancel', style: GoogleFonts.dmSans(fontWeight: FontWeight.w600, color: PigeonColors.textSecondary(context)))),
                    ),
                  )),
                  const Gap(12),
                  Expanded(child: GestureDetector(
                    onTap: () => Navigator.pop(ctx, true),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: isDanger ? PigeonColors.red(context) : null,
                        gradient: isDanger ? null : PigeonColors.primaryGradient(context),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(child: Text(confirmLabel, style: GoogleFonts.dmSans(fontWeight: FontWeight.w600, color: Colors.white))),
                    ),
                  )),
                ]),
              ]),
            ),
          ),
        ),
      ),
    ) ?? false;
  }

  // ─── Build ───────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final dark = PigeonColors.isDark(context);
    final uid = ref.read(firebaseAuthProvider).currentUser?.uid ?? '';
    final pendingRequests = _community?.joinRequests ?? [];
    final isCreator = _community?.ownerId == uid;
    final isAdmin = isCreator || (_community?.admins.contains(uid) ?? false);

    return Scaffold(
      backgroundColor: PigeonColors.bgBase(context),
      floatingActionButton: _isAdmin && !_loading && _community != null
          ? _buildFAB(context, uid)
          : null,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _community == null
              ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Text('🚫', style: TextStyle(fontSize: 48)),
                  const Gap(12),
                  Text('Community not found', style: GoogleFonts.dmSans(color: PigeonColors.textSecondary(context))),
                  const Gap(16),
                  TextButton(onPressed: () => context.go('/groups'), child: const Text('Back to Groups')),
                ]))
              : NestedScrollView(
                  headerSliverBuilder: (context, _) => [
                    SliverAppBar(
                      expandedHeight: 200,
                      pinned: true,
                      backgroundColor: dark ? PigeonColors.darkBgSurface : PigeonColors.lightGlassFillHeavy,
                      leading: IconButton(
                        icon: Icon(Icons.arrow_back_ios_new_rounded, color: PigeonColors.textPrimary(context)),
                        onPressed: () => context.pop(),
                      ),
                      actions: [
                        if (isAdmin)
                          IconButton(
                            icon: Icon(Icons.person_add_rounded, color: PigeonColors.primaryBlue(context)),
                            tooltip: 'Invite Members',
                            onPressed: _showAddMembersSheet,
                          ),
                        if (isAdmin && pendingRequests.isNotEmpty)
                          Stack(children: [
                            IconButton(
                              icon: Icon(Icons.manage_accounts_rounded, color: PigeonColors.amber(context)),
                              tooltip: 'Join Requests',
                              onPressed: () => _tabController.animateTo(2),
                            ),
                            Positioned(
                              right: 8, top: 8,
                              child: Container(
                                width: 16, height: 16,
                                decoration: BoxDecoration(color: PigeonColors.red(context), shape: BoxShape.circle),
                                child: Center(child: Text('${pendingRequests.length}', style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold))),
                              ),
                            ),
                          ]),
                      ],
                      flexibleSpace: FlexibleSpaceBar(
                        title: Text(_community!.communityName, style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w700, color: PigeonColors.textPrimary(context))),
                        background: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [PigeonColors.green(context).withValues(alpha: 0.18), PigeonColors.bgBase(context)],
                              begin: Alignment.topCenter, end: Alignment.bottomCenter,
                            ),
                          ),
                          child: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                            const Gap(16),
                            Container(
                              width: 80, height: 80,
                              decoration: BoxDecoration(
                                gradient: PigeonColors.primaryGradient(context),
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [BoxShadow(color: PigeonColors.primaryBlue(context).withValues(alpha: 0.3), blurRadius: 20)],
                              ),
                              child: Center(child: Text(_community!.avatarEmoji, style: const TextStyle(fontSize: 40))),
                            ),
                            const Gap(8),
                            Row(mainAxisSize: MainAxisSize.min, children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: (_community!.isPublic ? PigeonColors.green(context) : PigeonColors.amber(context)).withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: (_community!.isPublic ? PigeonColors.green(context) : PigeonColors.amber(context)).withValues(alpha: 0.4)),
                                ),
                                child: Row(mainAxisSize: MainAxisSize.min, children: [
                                  Icon(
                                    _community!.isPublic ? Icons.public_rounded : Icons.lock_rounded,
                                    size: 12,
                                    color: _community!.isPublic ? PigeonColors.green(context) : PigeonColors.amber(context),
                                  ),
                                  const Gap(4),
                                  Text(
                                    _community!.isPublic ? 'Public' : 'Private',
                                    style: GoogleFonts.dmSans(
                                      fontSize: 11, fontWeight: FontWeight.w600,
                                      color: _community!.isPublic ? PigeonColors.green(context) : PigeonColors.amber(context),
                                    ),
                                  ),
                                ]),
                              ),
                            ]),
                          ])),
                        ),
                      ),
                      bottom: TabBar(
                        controller: _tabController,
                        labelColor: PigeonColors.primaryBlue(context),
                        unselectedLabelColor: PigeonColors.textTertiary(context),
                        indicatorColor: PigeonColors.primaryBlue(context),
                        labelStyle: GoogleFonts.dmSans(fontWeight: FontWeight.w600, fontSize: 13),
                        tabs: [
                          const Tab(text: 'Groups'),
                          const Tab(text: 'Members'),
                          Tab(text: isAdmin && pendingRequests.isNotEmpty ? 'Requests (${pendingRequests.length})' : 'About'),
                        ],
                      ),
                    ),
                  ],
                  body: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildGroupsTab(context, uid, isAdmin, isCreator),
                      _buildMembersTab(context, uid, isAdmin, isCreator),
                      isAdmin && pendingRequests.isNotEmpty
                          ? _buildRequestsTab(context)
                          : _buildAboutTab(context, uid, isCreator),
                    ],
                  ),
                ),
    );
  }

  Widget _buildFAB(BuildContext context, String uid) {
    final nestedCount = _community?.nestedGroupIds.length ?? 0;
    if (nestedCount >= 5) return const SizedBox.shrink();
    return FloatingActionButton.extended(
      onPressed: () => context.push('/community/${widget.communityId}/create-group'),
      backgroundColor: PigeonColors.primaryBlue(context),
      icon: const Icon(Icons.group_add_rounded, color: Colors.white),
      label: Text('New Group', style: GoogleFonts.dmSans(color: Colors.white, fontWeight: FontWeight.w600)),
    );
  }

  // ─── Groups Tab ──────────────────────────────────────────────
  Widget _buildGroupsTab(BuildContext context, String uid, bool isAdmin, bool isCreator) {
    final allGroupIds = _community?.nestedGroupIds ?? [];
    if (allGroupIds.isEmpty) {
      return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('💬', style: TextStyle(fontSize: 48)),
        const Gap(12),
        Text('No groups yet', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600, color: PigeonColors.textPrimary(context))),
        const Gap(4),
        Text('The General group will appear here after members accept invitations.', textAlign: TextAlign.center, style: GoogleFonts.dmSans(fontSize: 13, color: PigeonColors.textSecondary(context))),
        const Gap(8),
        Text('📌 Max 5 groups per community — limit increasing in upcoming updates!', textAlign: TextAlign.center, style: GoogleFonts.dmSans(fontSize: 12, color: PigeonColors.amber(context))),
      ]));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _nestedGroups.length + 1,
      itemBuilder: (context, index) {
        if (index == _nestedGroups.length) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text('📌 Max 5 groups per community — limit will increase in upcoming updates!',
              textAlign: TextAlign.center, style: GoogleFonts.dmSans(fontSize: 12, color: PigeonColors.amber(context))),
          );
        }
        final group = _nestedGroups[index];
        final isGeneral = group.isGeneralGroup;
        final isCreatorOfGroup = group.ownerId == uid;
        final isCreator = _community?.ownerId == uid;
        final hasAccess = isGeneral || group.members.contains(uid) || isCreator || isCreatorOfGroup;
        final hasRequested = group.joinRequests.contains(uid);

        return GestureDetector(
          onTap: hasAccess && group.chatId != null ? () => context.push('/chat/${group.chatId}') : null,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 6),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: PigeonColors.glassFill(context),
              borderRadius: BorderRadius.circular(PigeonSpacing.radiusLg),
              border: Border.all(color: isGeneral ? PigeonColors.primaryBlue(context).withValues(alpha: 0.4) : PigeonColors.glassBorder(context)),
            ),
            child: Row(children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  gradient: isGeneral ? PigeonColors.primaryGradient(context) : null,
                  color: isGeneral ? null : PigeonColors.glassFill(context),
                  borderRadius: BorderRadius.circular(14),
                  border: isGeneral ? null : Border.all(color: PigeonColors.glassBorder(context)),
                ),
                child: Center(child: Text(group.avatarValue, style: const TextStyle(fontSize: 24))),
              ),
              const Gap(14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Flexible(child: Text(group.groupName, overflow: TextOverflow.ellipsis, maxLines: 1, style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w700, color: PigeonColors.textPrimary(context)))),
                  if (isGeneral) ...[
                    const Gap(6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: PigeonColors.primaryBlue(context).withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6)),
                      child: Text('General', style: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.w700, color: PigeonColors.primaryBlue(context))),
                    ),
                  ],
                ]),
                const Gap(2),
                Text('${group.members.length} member${group.members.length == 1 ? '' : 's'}',
                  style: GoogleFonts.dmSans(fontSize: 12, color: PigeonColors.textTertiary(context))),
              ])),
              if (hasAccess) ...[
                if (isCreator && group.joinRequests.isNotEmpty && !isGeneral)
                  GestureDetector(
                    onTap: () => _showGroupRequestsSheet(group.id, group.joinRequests),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(color: PigeonColors.amber(context).withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)),
                      child: Text('${group.joinRequests.length} Request${group.joinRequests.length > 1 ? 's' : ''}', style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w700, color: PigeonColors.amber(context))),
                    ),
                  ),
                Icon(Icons.chevron_right_rounded, color: PigeonColors.textTertiary(context)),
              ] else if (hasRequested) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: PigeonColors.textSecondary(context).withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)),
                  child: Text('Request Sent ⏳', style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w700, color: PigeonColors.textSecondary(context))),
                ),
              ] else ...[
                GestureDetector(
                  onTap: () async {
                    await ref.read(firestoreServiceProvider).requestToJoinNestedGroup(group.id, uid);
                    _loadData();
                    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Request sent to creator ⏳'), backgroundColor: PigeonColors.green(context)));
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: PigeonColors.primaryBlue(context).withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)),
                    child: Text(isAdmin ? 'Join Group' : 'Request to Join', style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w700, color: PigeonColors.primaryBlue(context))),
                  ),
                ),
              ],
            ]),
          ),
        );
      },
    );
  }

  // ─── Members Tab ─────────────────────────────────────────────
  Widget _buildMembersTab(BuildContext context, String uid, bool isAdmin, bool isCreator) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: _members.length + 1,
      itemBuilder: (context, index) {
        if (index == _members.length) {
          return Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 24),
            child: Text('💡 Members can follow each other by visiting their profiles. No mutual-follow required between members!',
              textAlign: TextAlign.center, style: GoogleFonts.dmSans(fontSize: 12, color: PigeonColors.textTertiary(context))),
          );
        }
        final member = _members[index];
        final memberId = member['id'] as String;
        final isMemberCreator = memberId == _community?.ownerId;
        final isMemberAdmin = _community?.admins.contains(memberId) ?? false;
        return GestureDetector(
          // Tap profile to navigate to user profile (allows following)
          onTap: memberId != uid ? () => context.push('/user/$memberId') : null,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 4),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: PigeonColors.glassFill(context),
              borderRadius: BorderRadius.circular(PigeonSpacing.radiusLg),
              border: Border.all(color: PigeonColors.glassBorder(context)),
            ),
            child: Row(children: [
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(color: PigeonColors.primaryBlue(context).withValues(alpha: 0.08), shape: BoxShape.circle),
                child: Center(child: Text(member['avatarValue'] as String? ?? '👤', style: const TextStyle(fontSize: 22))),
              ),
              const Gap(12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(member['displayName'] as String? ?? '', overflow: TextOverflow.ellipsis, maxLines: 1, style: GoogleFonts.dmSans(fontSize: 15, fontWeight: FontWeight.w600, color: PigeonColors.textPrimary(context))),
                Text('@${member['username'] ?? ''}', overflow: TextOverflow.ellipsis, maxLines: 1, style: GoogleFonts.dmSans(fontSize: 12, color: PigeonColors.textTertiary(context))),
              ])),
              // Role badge
              if (isMemberCreator)
                _buildRoleBadge(context, '👑 Creator', PigeonColors.amber(context))
              else if (isMemberAdmin)
                _buildRoleBadge(context, '⚡ Admin', PigeonColors.primaryBlue(context)),
              // Admin popup for managing members
              if (isAdmin && !isMemberCreator && memberId != uid)
                PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert_rounded, size: 18, color: PigeonColors.textTertiary(context)),
                  color: PigeonColors.bgSurface(context),
                  onSelected: (action) async {
                    final messenger = ScaffoldMessenger.of(context);
                    if (action == 'grant' && isCreator) {
                      // Grant admin - max 5
                      final currentAdmins = _community?.admins.length ?? 0;
                      if (currentAdmins >= 5) {
                        messenger.showSnackBar(const SnackBar(content: Text('Max 5 admins allowed. 📌 Limit increasing in upcoming updates!')));
                        return;
                      }
                      await ref.read(firestoreServiceProvider).grantAdminRole(_community!.generalGroupId ?? '', memberId, uid);
                      _loadData();
                    } else if (action == 'profile') {
                      if (mounted) context.push('/user/$memberId');
                    } else if (action == 'remove') {
                      final confirmed = await _showConfirmDialog('Remove Member', 'Remove @${member['username']} from the community entirely?', isDanger: true, confirmLabel: 'Remove');
                      if (confirmed && mounted) {
                        await ref.read(firestoreServiceProvider).removeMemberFromCommunity(widget.communityId, memberId, uid);
                        _loadData();
                      }
                    }
                  },
                  itemBuilder: (ctx) => [
                    const PopupMenuItem(value: 'profile', child: Text('View Profile')),
                    if (isCreator && !isMemberAdmin)
                      const PopupMenuItem(value: 'grant', child: Text('Make Admin')),
                    PopupMenuItem(value: 'remove', child: Text('Remove from Community', style: TextStyle(color: Colors.red))),
                  ],
                ),
              if (memberId != uid)
                const Icon(Icons.chevron_right_rounded, size: 16, color: Colors.transparent),
            ]),
          ),
        );
      },
    );
  }

  // ─── Requests Tab (Admin only, private community) ────────────
  Widget _buildRequestsTab(BuildContext context) {
    final requests = _community?.joinRequests ?? [];
    return requests.isEmpty
        ? Center(child: Text('No pending join requests.', style: GoogleFonts.dmSans(color: PigeonColors.textSecondary(context))))
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final requesterId = requests[index];
              final requesterData = _members.where((m) => m['id'] == requesterId).firstOrNull;
              return Container(
                margin: const EdgeInsets.symmetric(vertical: 6),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: PigeonColors.glassFill(context),
                  borderRadius: BorderRadius.circular(PigeonSpacing.radiusLg),
                  border: Border.all(color: PigeonColors.amber(context).withValues(alpha: 0.3)),
                ),
                child: Row(children: [
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(color: PigeonColors.amber(context).withValues(alpha: 0.1), shape: BoxShape.circle),
                    child: Center(child: Text(requesterData?['avatarValue'] as String? ?? '👤', style: const TextStyle(fontSize: 22))),
                  ),
                  const Gap(12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(requesterData?['displayName'] as String? ?? 'Unknown User',
                      overflow: TextOverflow.ellipsis, maxLines: 1,
                      style: GoogleFonts.dmSans(fontSize: 15, fontWeight: FontWeight.w600, color: PigeonColors.textPrimary(context))),
                    Text('Wants to join', style: GoogleFonts.dmSans(fontSize: 12, color: PigeonColors.textTertiary(context))),
                  ])),
                  Row(children: [
                    GestureDetector(
                      onTap: () => _handleJoinRequest(requesterId, false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: PigeonColors.red(context).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: PigeonColors.red(context).withValues(alpha: 0.3)),
                        ),
                        child: Text('Decline', style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w600, color: PigeonColors.red(context))),
                      ),
                    ),
                    const Gap(8),
                    GestureDetector(
                      onTap: () => _handleJoinRequest(requesterId, true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          gradient: PigeonColors.primaryGradient(context),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text('Admit', style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
                      ),
                    ),
                  ]),
                ]),
              );
            },
          );
  }

  // ─── About Tab ───────────────────────────────────────────────
  Widget _buildAboutTab(BuildContext context, String uid, bool isCreator) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('About', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w700, color: PigeonColors.textPrimary(context))),
        const Gap(12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: PigeonColors.glassFill(context),
            borderRadius: BorderRadius.circular(PigeonSpacing.radiusLg),
            border: Border.all(color: PigeonColors.glassBorder(context)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_community!.description.isNotEmpty ? _community!.description : 'No description set.',
              style: GoogleFonts.dmSans(fontSize: 14, color: PigeonColors.textSecondary(context))),
            const Gap(16),
            _infoRow(context, Icons.people_rounded, '${_community!.members.length} / 15 members'),
            const Gap(8),
            _infoRow(context, Icons.group_rounded, '${_community!.nestedGroupIds.length} / 5 groups'),
            const Gap(8),
            _infoRow(context, _community!.isPublic ? Icons.public_rounded : Icons.lock_rounded,
              _community!.isPublic ? 'Public — anyone can join' : 'Private — requires approval'),
          ]),
        ),
        const Gap(20),
        Text('📌 Member and group limits will increase in upcoming updates!',
          style: GoogleFonts.dmSans(fontSize: 12, color: PigeonColors.amber(context))),
        const Gap(32),
        // Leave button (not shown to creator)
        if (!isCreator)
          GestureDetector(
            onTap: _leaveCommunity,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: PigeonColors.red(context).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(PigeonSpacing.radiusMd),
                border: Border.all(color: PigeonColors.red(context).withValues(alpha: 0.3)),
              ),
              child: Center(child: Text('Leave Community',
                style: GoogleFonts.dmSans(fontSize: 15, fontWeight: FontWeight.w600, color: PigeonColors.red(context)))),
            ),
          )
        else
          GestureDetector(
            onTap: () async {
              final confirmed = await _showConfirmDialog(
                'Delete Community',
                'This will permanently delete "${_community!.communityName}", all its nested groups, messages, and remove all members. This CANNOT be undone.',
                isDanger: true,
                confirmLabel: 'Delete Forever',
              );
              if (confirmed && mounted) {
                final err = await ref.read(firestoreServiceProvider).deleteCommunityPermanently(widget.communityId, uid);
                if (mounted) {
                  if (err != null) {
                     ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err), backgroundColor: PigeonColors.red(context)));
                  } else {
                     context.go('/groups');
                  }
                }
              }
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: PigeonColors.red(context).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(PigeonSpacing.radiusMd),
                border: Border.all(color: PigeonColors.red(context).withValues(alpha: 0.3)),
              ),
              child: Center(child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.delete_forever_rounded, color: PigeonColors.red(context), size: 18),
                const Gap(8),
                Text('Delete Community Permanently',
                  style: GoogleFonts.dmSans(fontSize: 15, fontWeight: FontWeight.w600, color: PigeonColors.red(context))),
              ])),
            ),
          ),
        const Gap(80),
      ]),
    );
  }

  Widget _infoRow(BuildContext context, IconData icon, String text) {
    return Row(children: [
      Icon(icon, size: 16, color: PigeonColors.primaryBlue(context)),
      const Gap(8),
      Text(text, style: GoogleFonts.dmSans(fontSize: 13, color: PigeonColors.textSecondary(context))),
    ]);
  }

  Widget _buildRoleBadge(BuildContext context, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      margin: const EdgeInsets.only(right: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8), border: Border.all(color: color.withValues(alpha: 0.3))),
      child: Text(label, style: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w700, color: color)),
    );
  }

  void _showGroupRequestsSheet(String groupId, List<String> requestUserIds) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.5,
        minChildSize: 0.3,
        maxChildSize: 0.8,
        builder: (ctx, scrollController) => ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              color: PigeonColors.bgSurface(context),
              child: Column(children: [
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text('Group Requests', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w700, color: PigeonColors.textPrimary(context))),
                ),
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: requestUserIds.length,
                    itemBuilder: (ctx, idx) {
                      final reqId = requestUserIds[idx];
                      final user = _members.firstWhere((m) => m['id'] == reqId, orElse: () => {'displayName': 'Unknown User', 'username': 'unknown'});
                      return Container(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: PigeonColors.glassFill(context), borderRadius: BorderRadius.circular(12), border: Border.all(color: PigeonColors.glassBorder(context))),
                        child: Row(children: [
                          Container(
                            width: 40, height: 40,
                            decoration: BoxDecoration(shape: BoxShape.circle, color: PigeonColors.primaryBlue(context).withValues(alpha: 0.1)),
                            child: Center(child: Text(user['avatarValue'] as String? ?? '👤', style: const TextStyle(fontSize: 20))),
                          ),
                          const Gap(12),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(user['displayName'] as String? ?? '', overflow: TextOverflow.ellipsis, maxLines: 1, style: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w600, color: PigeonColors.textPrimary(context))),
                            Text('@${user['username'] ?? ''}', overflow: TextOverflow.ellipsis, maxLines: 1, style: GoogleFonts.dmSans(fontSize: 12, color: PigeonColors.textTertiary(context))),
                          ])),
                          Row(children: [
                            GestureDetector(
                              onTap: () async {
                                final uid = ref.read(firebaseAuthProvider).currentUser?.uid ?? '';
                                await ref.read(firestoreServiceProvider).rejectNestedGroupRequest(groupId, reqId, uid);
                                if (ctx.mounted) Navigator.pop(ctx);
                                _loadData();
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(color: PigeonColors.red(context).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                                child: Text('Decline', style: GoogleFonts.dmSans(color: PigeonColors.red(context), fontSize: 12, fontWeight: FontWeight.w600)),
                              ),
                            ),
                            const Gap(8),
                            GestureDetector(
                              onTap: () async {
                                final uid = ref.read(firebaseAuthProvider).currentUser?.uid ?? '';
                                await ref.read(firestoreServiceProvider).approveNestedGroupRequest(groupId, reqId, uid);
                                if (ctx.mounted) Navigator.pop(ctx);
                                _loadData();
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(gradient: PigeonColors.primaryGradient(context), borderRadius: BorderRadius.circular(8)),
                                child: Text('Admit', style: GoogleFonts.dmSans(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                              ),
                            ),
                          ]),
                        ]),
                      );
                    },
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
