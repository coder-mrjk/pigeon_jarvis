import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import '../../models/group_model.dart';
import '../../models/user_model.dart';
import '../../theme/pigeon_colors.dart';
import '../../theme/pigeon_spacing.dart';
import '../../services/firebase_auth_service.dart';
import '../../services/user_service.dart';
import '../../state/chat_providers.dart';

/// PIGEON™ — Group Info Screen
/// Shows group details, members with role badges, and management actions.
class GroupInfoScreen extends ConsumerStatefulWidget {
  final String groupId;
  const GroupInfoScreen({super.key, required this.groupId});

  @override
  ConsumerState<GroupInfoScreen> createState() => _GroupInfoScreenState();
}

class _GroupInfoScreenState extends ConsumerState<GroupInfoScreen> {
  Group? _group;
  List<PigeonUser?> _members = [];
  bool _loading = true;
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  int _nameWordCount = 0;

  @override
  void initState() {
    super.initState();
    _loadGroupData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _loadGroupData() async {
    setState(() => _loading = true);
    final db = ref.read(firestoreServiceProvider);
    final groupStream = db.streamUserGroups(ref.read(firebaseAuthProvider).currentUser?.uid ?? '');
    groupStream.first.then((groups) async {
      final group = groups.where((g) => g.id == widget.groupId).firstOrNull;
      if (group != null && mounted) {
        final memberFutures = group.members.map((id) => ref.read(userServiceProvider).getUser(id));
        final members = await Future.wait<PigeonUser?>(memberFutures);
        if (mounted) setState(() { _group = group; _members = members; _loading = false; });
      } else if (mounted) {
        setState(() => _loading = false);
      }
    });
  }

  int _countWords(String text) => text.trim().isEmpty ? 0 : text.trim().split(RegExp(r'\s+')).length;

  Future<void> _leaveGroup() async {
    final confirmed = await _showConfirmDialog(
      'Leave Group',
      'Are you sure you want to leave "${_group?.groupName}"? You will need a new invitation to rejoin.',
      isDanger: true,
      confirmLabel: 'Leave',
    );
    if (!confirmed || !mounted) return;

    final currentUser = ref.read(firebaseAuthProvider).currentUser;
    if (currentUser == null) return;
    await ref.read(firestoreServiceProvider).leaveGroup(widget.groupId, currentUser.uid);
    if (mounted) context.go('/groups');
  }

  Future<void> _deleteGroupPermanently() async {
    final confirmed = await _showConfirmDialog(
      'Delete Group Permanently',
      'This will permanently delete "${_group?.groupName}", all messages, and remove all members. This CANNOT be undone.',
      isDanger: true,
      confirmLabel: 'Delete Forever',
    );
    if (!confirmed || !mounted) return;

    final currentUser = ref.read(firebaseAuthProvider).currentUser;
    if (currentUser == null) return;

    final error = await ref.read(firestoreServiceProvider).deleteGroupPermanently(widget.groupId, currentUser.uid);
    if (mounted) {
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error), backgroundColor: PigeonColors.red(context)));
      } else {
        context.go('/groups');
      }
    }
  }

  Future<void> _showAddMembersSheet() async {
    final currentUser = ref.read(firebaseAuthProvider).currentUser;
    if (currentUser == null || _group == null) return;

    final mutuals = await ref.read(firestoreServiceProvider).getMutualFollowers(currentUser.uid);
    final existingMemberIds = _group!.members.toSet();
    final eligible = mutuals.where((u) => !existingMemberIds.contains(u['id'] as String)).toList();
    final selectedIds = <String>[];

    if (!mounted) return;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.9,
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
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Add Members', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w700, color: PigeonColors.textPrimary(context))),
                          const Gap(4),
                          Text('${selectedIds.length}/${10 - (_group?.members.length ?? 0)} can be added', style: GoogleFonts.dmSans(fontSize: 13, color: PigeonColors.primaryBlue(context), fontWeight: FontWeight.w600)),
                          const Gap(4),
                          Text('📌 Member limit will increase in upcoming updates!', style: GoogleFonts.dmSans(fontSize: 12, color: PigeonColors.amber(context))),
                        ],
                      ),
                    ),
                    Expanded(
                      child: eligible.isEmpty
                          ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                              const Text('🤝', style: TextStyle(fontSize: 40)),
                              const Gap(8),
                              Text('No eligible friends to add', style: GoogleFonts.dmSans(color: PigeonColors.textSecondary(context))),
                            ]))
                          : ListView.builder(
                              controller: scrollController,
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              itemCount: eligible.length,
                              itemBuilder: (_, index) {
                                final user = eligible[index];
                                final userId = user['id'] as String;
                                final isSelected = selectedIds.contains(userId);
                                final currentCount = _group?.members.length ?? 0;
                                final canSelect = selectedIds.length + currentCount < 10 || isSelected;
                                return GestureDetector(
                                  onTap: canSelect ? () => setSheetState(() {
                                    if (isSelected) {
                                      selectedIds.remove(userId);
                                    } else {
                                      selectedIds.add(userId);
                                    }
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
                                          color: isSelected ? null : Colors.transparent,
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
                            final currentUser2 = ref.read(firebaseAuthProvider).currentUser;
                            if (currentUser2 == null) return;
                            final err = await ref.read(firestoreServiceProvider).inviteUsersToGroup(
                              widget.groupId, selectedIds, currentUser2.uid,
                            );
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
                              style: GoogleFonts.dmSans(fontSize: 15, fontWeight: FontWeight.w600, color: selectedIds.isNotEmpty ? Colors.white : PigeonColors.textTertiary(context)),
                            )),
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
      ),
    );
  }

  Future<void> _showEditGroupSheet() async {
    if (_group == null) return;
    _nameController.text = _group!.groupName;
    _descController.text = _group!.description;
    _nameWordCount = _countWords(_group!.groupName);

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: ClipRRect(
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
                    Text('Edit Group', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w700, color: PigeonColors.textPrimary(context))),
                    const Gap(20),
                    _buildInputField(ctx, 'Group Name (max 15 words)', _nameController, onChanged: (v) {
                      setSheetState(() => _nameWordCount = _countWords(v));
                    }),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text('$_nameWordCount / 15 words',
                        style: GoogleFonts.dmSans(fontSize: 12, color: _nameWordCount > 15 ? PigeonColors.red(context) : PigeonColors.textTertiary(context))),
                    ),
                    const Gap(12),
                    _buildInputField(ctx, 'Description', _descController, maxLines: 3),
                    const Gap(20),
                    SizedBox(
                      width: double.infinity,
                      child: GestureDetector(
                        onTap: _nameWordCount > 0 && _nameWordCount <= 15 ? () async {
                          Navigator.pop(ctx);
                          await ref.read(firestoreServiceProvider).updateGroupInfo(widget.groupId, {
                            'groupName': _nameController.text.trim(),
                            'description': _descController.text.trim(),
                          });
                          _loadGroupData();
                        } : null,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            gradient: _nameWordCount > 0 && _nameWordCount <= 15 ? PigeonColors.primaryGradient(context) : null,
                            color: _nameWordCount > 15 ? PigeonColors.glassFill(context) : null,
                            borderRadius: BorderRadius.circular(PigeonSpacing.radiusMd),
                          ),
                          child: Center(child: Text('Save Changes', style: GoogleFonts.dmSans(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white))),
                        ),
                      ),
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

  Widget _buildInputField(BuildContext context, String label, TextEditingController ctrl, {int maxLines = 1, ValueChanged<String>? onChanged}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w600, color: PigeonColors.textSecondary(context))),
        const Gap(6),
        TextField(
          controller: ctrl, maxLines: maxLines,
          onChanged: onChanged,
          style: TextStyle(color: PigeonColors.textPrimary(context), fontSize: 15),
          decoration: InputDecoration(
            filled: true, fillColor: PigeonColors.glassFill(context),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: PigeonColors.glassBorder(context))),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: PigeonColors.glassBorder(context))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: PigeonColors.primaryBlue(context), width: 1.5)),
          ),
        ),
      ],
    );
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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 56, height: 56,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: (isDanger ? PigeonColors.red(context) : PigeonColors.primaryBlue(context)).withValues(alpha: 0.12)),
                    child: Icon(isDanger ? Icons.warning_rounded : Icons.info_outline_rounded, color: isDanger ? PigeonColors.red(context) : PigeonColors.primaryBlue(context), size: 26),
                  ),
                  const Gap(16),
                  Text(title, style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w700, color: PigeonColors.textPrimary(context))),
                  const Gap(8),
                  Text(message, textAlign: TextAlign.center, style: GoogleFonts.dmSans(fontSize: 14, color: PigeonColors.textSecondary(context))),
                  const Gap(24),
                  Row(children: [
                    Expanded(child: GestureDetector(
                      onTap: () => Navigator.pop(ctx, false),
                      child: Container(padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(color: PigeonColors.glassFill(context), borderRadius: BorderRadius.circular(10), border: Border.all(color: PigeonColors.glassBorder(context))),
                        child: Center(child: Text('Cancel', style: GoogleFonts.dmSans(fontWeight: FontWeight.w600, color: PigeonColors.textSecondary(context))))),
                    )),
                    const Gap(12),
                    Expanded(child: GestureDetector(
                      onTap: () => Navigator.pop(ctx, true),
                      child: Container(padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(color: isDanger ? PigeonColors.red(context) : null, gradient: isDanger ? null : PigeonColors.primaryGradient(context), borderRadius: BorderRadius.circular(10)),
                        child: Center(child: Text(confirmLabel, style: GoogleFonts.dmSans(fontWeight: FontWeight.w600, color: Colors.white)))),
                    )),
                  ]),
                ],
              ),
            ),
          ),
        ),
      ),
    ) ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final dark = PigeonColors.isDark(context);
    final currentUser = ref.read(firebaseAuthProvider).currentUser;
    final isCreator = _group?.ownerId == currentUser?.uid;
    final isAdmin = isCreator || (_group?.admins.contains(currentUser?.uid) ?? false);
    final isGeneralGroup = _group?.isGeneralGroup ?? false;

    return Scaffold(
      backgroundColor: PigeonColors.bgBase(context),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _group == null
              ? Center(child: Text('Group not found', style: GoogleFonts.dmSans(color: PigeonColors.textSecondary(context))))
              : CustomScrollView(
                  slivers: [
                    SliverAppBar(
                      expandedHeight: 180,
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
                            tooltip: 'Add Members',
                            onPressed: _showAddMembersSheet,
                          ),
                        if (isAdmin)
                          IconButton(
                            icon: Icon(Icons.edit_rounded, color: PigeonColors.textPrimary(context)),
                            onPressed: _showEditGroupSheet,
                          ),
                      ],
                      flexibleSpace: FlexibleSpaceBar(
                        title: Text(_group!.groupName, style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w700, color: PigeonColors.textPrimary(context))),
                        background: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [PigeonColors.violet(context).withValues(alpha: 0.2), PigeonColors.bgBase(context)],
                              begin: Alignment.topCenter, end: Alignment.bottomCenter,
                            ),
                          ),
                          child: Center(
                            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                              const Gap(20),
                              Container(
                                width: 72, height: 72,
                                decoration: BoxDecoration(
                                  gradient: PigeonColors.primaryGradient(context),
                                  borderRadius: BorderRadius.circular(22),
                                  boxShadow: [BoxShadow(color: PigeonColors.primaryBlue(context).withValues(alpha: 0.35), blurRadius: 20)],
                                ),
                                child: Center(child: Text(_group!.avatarValue, style: const TextStyle(fontSize: 36))),
                              ),
                            ]),
                          ),
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (_group!.description.isNotEmpty) ...[
                              Text(_group!.description, style: GoogleFonts.dmSans(fontSize: 14, color: PigeonColors.textSecondary(context))),
                              const Gap(8),
                            ],
                            if (isGeneralGroup)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                margin: const EdgeInsets.only(bottom: 12),
                                decoration: BoxDecoration(
                                  color: PigeonColors.primaryBlue(context).withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text('📌 This is the General group — leave the community to exit.', style: GoogleFonts.dmSans(fontSize: 12, color: PigeonColors.primaryBlue(context))),
                              ),
                            Text('${_group!.members.length} member${_group!.members.length == 1 ? '' : 's'}',
                              style: GoogleFonts.dmSans(fontSize: 13, color: PigeonColors.primaryBlue(context), fontWeight: FontWeight.w600)),
                            const Gap(20),
                            Text('MEMBERS', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w700, color: PigeonColors.textTertiary(context), letterSpacing: 1.5)),
                            const Gap(12),
                          ],
                        ),
                      ),
                    ),
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final user = _members[index];
                          if (user == null) return const SizedBox.shrink();
                          final userId = user.id;
                          final isUserCreator = userId == _group!.ownerId;
                          final isUserAdmin = _group!.admins.contains(userId);

                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                            child: GestureDetector(
                              onTap: () => context.push('/user/$userId'),
                              child: Container(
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
                                  child: Center(child: Text(user.avatarValue.isNotEmpty ? user.avatarValue : '👤', style: const TextStyle(fontSize: 22))),
                                ),
                                const Gap(12),
                                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(user.displayName, overflow: TextOverflow.ellipsis, maxLines: 1, style: GoogleFonts.dmSans(fontSize: 15, fontWeight: FontWeight.w600, color: PigeonColors.textPrimary(context))),
                                  Text('@${user.username}', overflow: TextOverflow.ellipsis, maxLines: 1, style: GoogleFonts.dmSans(fontSize: 12, color: PigeonColors.textTertiary(context))),
                                ])),
                                if (isUserCreator)
                                  _buildRoleBadge(context, '👑 Creator', PigeonColors.amber(context))
                                else if (isUserAdmin)
                                  _buildRoleBadge(context, '⚡ Admin', PigeonColors.primaryBlue(context)),
                                if (isAdmin && !isUserCreator && userId != currentUser?.uid)
                                  PopupMenuButton<String>(
                                    icon: Icon(Icons.more_vert_rounded, size: 18, color: PigeonColors.textTertiary(context)),
                                    color: PigeonColors.bgSurface(context),
                                    onSelected: (action) async {
                                      final messenger = ScaffoldMessenger.of(context);
                                      final redColor = PigeonColors.red(context);
                                      if (action == 'grant') {
                                        final err = await ref.read(firestoreServiceProvider).grantAdminRole(widget.groupId, userId, currentUser!.uid);
                                        if (err != null) {
                                          messenger.showSnackBar(SnackBar(content: Text(err), backgroundColor: redColor));
                                        } else { _loadGroupData(); }
                                      } else if (action == 'revoke') {
                                        final err = await ref.read(firestoreServiceProvider).revokeAdminRole(widget.groupId, userId, currentUser!.uid);
                                        if (err != null) {
                                          messenger.showSnackBar(SnackBar(content: Text(err), backgroundColor: redColor));
                                        } else { _loadGroupData(); }
                                      } else if (action == 'remove') {
                                        final confirmed = await _showConfirmDialog('Remove Member', 'Remove ${user.displayName} from this group?', isDanger: true, confirmLabel: 'Remove');
                                        if (confirmed) {
                                          await ref.read(firestoreServiceProvider).removeMemberFromGroup(widget.groupId, userId, currentUser!.uid);
                                          _loadGroupData();
                                        }
                                      }
                                    },
                                    itemBuilder: (ctx) => [
                                      if (isCreator && !isUserAdmin)
                                        const PopupMenuItem(value: 'grant', child: Text('Make Admin')),
                                      if (isCreator && isUserAdmin)
                                        const PopupMenuItem(value: 'revoke', child: Text('Remove Admin')),
                                      PopupMenuItem(value: 'remove', child: Text('Remove from Group', style: TextStyle(color: Colors.red))),
                                    ],
                                  ),
                              ]),
                            ),
                            ),
                          );
                        },
                        childCount: _members.length,
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(children: [
                          const Gap(20),
                          // Creator gets Delete Group (not Leave)
                          if (isCreator)
                            GestureDetector(
                              onTap: _deleteGroupPermanently,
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
                                  Text('Delete Group Permanently',
                                    style: GoogleFonts.dmSans(fontSize: 15, fontWeight: FontWeight.w600, color: PigeonColors.red(context))),
                                ])),
                              ),
                            )
                          // Non-creator members can leave (unless this is General Group)
                          else if (!isGeneralGroup && !(_members.length == 1))
                            GestureDetector(
                              onTap: _leaveGroup,
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                decoration: BoxDecoration(
                                  color: PigeonColors.red(context).withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(PigeonSpacing.radiusMd),
                                  border: Border.all(color: PigeonColors.red(context).withValues(alpha: 0.3)),
                                ),
                                child: Center(child: Text('Leave Group',
                                  style: GoogleFonts.dmSans(fontSize: 15, fontWeight: FontWeight.w600, color: PigeonColors.red(context)))),
                              ),
                            ),
                          const Gap(40),
                        ]),
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildRoleBadge(BuildContext context, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8), border: Border.all(color: color.withValues(alpha: 0.3))),
      child: Text(label, style: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w700, color: color)),
    );
  }
}
