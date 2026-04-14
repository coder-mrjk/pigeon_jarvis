import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import '../../theme/pigeon_colors.dart';
import '../../theme/pigeon_spacing.dart';
import '../../services/firebase_auth_service.dart';
import '../../state/chat_providers.dart';

/// PIGEON™ — Create Group Chat Wizard (3 Steps)
class CreateGroupWizard extends ConsumerStatefulWidget {
  final String? communityId; // If set, creates a nested community group
  const CreateGroupWizard({super.key, this.communityId});

  @override
  ConsumerState<CreateGroupWizard> createState() => _CreateGroupWizardState();
}

class _CreateGroupWizardState extends ConsumerState<CreateGroupWizard> {
  final PageController _pageController = PageController();
  int _currentStep = 0;

  // Step 1 state
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  String _selectedAvatar = '👥';
  int _wordCount = 0;

  // Step 2 state
  List<Map<String, dynamic>> _mutualFollowers = [];
  final List<String> _selectedMemberIds = [];
  bool _loadingMembers = false;

  // Step 3 state
  bool _creating = false;
  String? _errorMessage;
  bool _success = false;

  // For nested community groups, max = community member count; for standalone = 10
  int _maxMembers = 10;
  static const _avatarOptions = [
    '👥', '🛠️', '🎯', '💬', '🏋️', '🎵', '🎮', '📚',
    '🚀', '🌟', '🍕', '☕', '🎨', '💡', '🌍', '🤝',
    '⚡', '🔥', '💎', '🕊️',
  ];

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _loadMutualFollowers() async {
    setState(() => _loadingMembers = true);
    final currentUser = ref.read(firebaseAuthProvider).currentUser;
    if (currentUser == null) return;

    if (widget.communityId != null) {
      // Nested group: only show community members (no mutual-follow requirement between members)
      final communityMembers = await ref.read(firestoreServiceProvider)
          .getCommunityMembersProfiles(widget.communityId!);
      // Exclude current user (creator)
      final filtered = communityMembers.where((m) => m['id'] != currentUser.uid).toList();
      if (mounted) {
        setState(() {
          _mutualFollowers = filtered;
          _maxMembers = filtered.length; // can add all of them
          _loadingMembers = false;
        });
      }
    } else {
      // Standalone group: only show mutual followers (creator ↔ member requirement)
      final mutuals = await ref.read(firestoreServiceProvider).getMutualFollowers(currentUser.uid);
      if (mounted) {
        setState(() {
          _mutualFollowers = mutuals;
          _maxMembers = 10;
          _loadingMembers = false;
        });
      }
    }
  }

  void _goToStep(int step) {
    _pageController.animateToPage(step, duration: const Duration(milliseconds: 350), curve: Curves.easeInOut);
    setState(() => _currentStep = step);
  }

  bool get _step1Valid => _nameController.text.trim().isNotEmpty;

  int _countWords(String text) => text.trim().isEmpty ? 0 : text.trim().split(RegExp(r'\s+')).length;

  Future<void> _createGroup() async {
    setState(() { _creating = true; _errorMessage = null; });
    final currentUser = ref.read(firebaseAuthProvider).currentUser;
    if (currentUser == null) return;

    final error = await ref.read(firestoreServiceProvider).createGroup(
      creatorId: currentUser.uid,
      groupName: _nameController.text.trim(),
      description: _descController.text.trim(),
      avatarValue: _selectedAvatar,
      invitedUserIds: _selectedMemberIds,
      communityId: widget.communityId,
    );

    if (mounted) {
      if (error != null) {
        setState(() { _creating = false; _errorMessage = error; });
      } else {
        setState(() { _creating = false; _success = true; });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = PigeonColors.isDark(context);
    return Scaffold(
      backgroundColor: PigeonColors.bgBase(context),
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(-0.5, -0.8),
            radius: 1.5,
            colors: [
              PigeonColors.violet(context).withValues(alpha: dark ? 0.05 : 0.08),
              PigeonColors.bgBase(context),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(context),
              _buildStepIndicator(context),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _buildStep1(context),
                    _buildStep2(context),
                    _buildStep3(context),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 12, 20, 12),
          child: Row(
            children: [
              IconButton(
                onPressed: () => context.pop(),
                icon: Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: PigeonColors.textPrimary(context)),
              ),
              Text(
                widget.communityId != null ? 'New Community Group' : 'New Group Chat',
                style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w700, color: PigeonColors.textPrimary(context)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepIndicator(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Row(
        children: List.generate(3, (index) {
          final isActive = index <= _currentStep;
          final isCurrent = index == _currentStep;
          return Expanded(
            child: Container(
              margin: EdgeInsets.only(right: index < 2 ? 8 : 0),
              height: 4,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                gradient: isActive ? PigeonColors.primaryGradient(context) : null,
                color: isActive ? null : PigeonColors.glassBorder(context),
                boxShadow: isCurrent ? [
                  BoxShadow(color: PigeonColors.primaryBlue(context).withValues(alpha: 0.4), blurRadius: 8),
                ] : null,
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildStep1(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Group Details', style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.w700, color: PigeonColors.textPrimary(context))),
          const Gap(4),
          Text('Give your group a name and personality.', style: GoogleFonts.dmSans(fontSize: 14, color: PigeonColors.textSecondary(context))),
          const Gap(32),

          // Avatar selector
          Center(
            child: Column(
              children: [
                Container(
                  width: 80, height: 80,
                  decoration: BoxDecoration(
                    gradient: PigeonColors.primaryGradient(context),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [BoxShadow(color: PigeonColors.primaryBlue(context).withValues(alpha: 0.3), blurRadius: 16, offset: const Offset(0, 4))],
                  ),
                  child: Center(child: Text(_selectedAvatar, style: const TextStyle(fontSize: 40))),
                ),
                const Gap(12),
                Text('Choose an Emoji', style: GoogleFonts.dmSans(fontSize: 13, color: PigeonColors.textSecondary(context))),
              ],
            ),
          ),
          const Gap(16),
          Wrap(
            spacing: 8, runSpacing: 8,
            children: _avatarOptions.map((emoji) {
              final isSelected = _selectedAvatar == emoji;
              return GestureDetector(
                onTap: () => setState(() => _selectedAvatar = emoji),
                child: Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected ? PigeonColors.primaryBlue(context).withValues(alpha: 0.15) : PigeonColors.glassFill(context),
                    border: Border.all(color: isSelected ? PigeonColors.primaryBlue(context) : PigeonColors.glassBorder(context), width: isSelected ? 2 : 1),
                  ),
                  child: Center(child: Text(emoji, style: const TextStyle(fontSize: 20))),
                ),
              );
            }).toList(),
          ),
          const Gap(24),

          // Group Name
          Text('Group Name *', style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w600, color: PigeonColors.textSecondary(context), letterSpacing: 0.5)),
          const Gap(8),
          _buildTextField(context, controller: _nameController, hint: 'e.g. Flutter Dev Team', maxLength: 50, onChanged: (_) => setState(() {})),
          const Gap(20),

          // Description
          Text('Short Description', style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w600, color: PigeonColors.textSecondary(context), letterSpacing: 0.5)),
          const Gap(8),
          _buildTextField(context, controller: _descController, hint: 'What is this group about? (max 25 words)', maxLines: 3,
            onChanged: (v) => setState(() => _wordCount = _countWords(v)),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Text('$_wordCount / 25 words',
              style: GoogleFonts.dmSans(fontSize: 12, color: _wordCount > 25 ? PigeonColors.red(context) : PigeonColors.textTertiary(context)),
            ),
          ),
          const Gap(32),

          _buildPrimaryButton(context, 'Next: Add Members', _step1Valid && _wordCount <= 25, () {
            _loadMutualFollowers();
            _goToStep(1);
          }),
        ],
      ),
    );
  }

  Widget _buildStep2(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Add Members', style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.w700, color: PigeonColors.textPrimary(context))),
              const Gap(4),
              Text(
                widget.communityId != null
                    ? 'Select from community members to add to this group.'
                    : 'Select up to $_maxMembers members from your mutual follows.',
                style: GoogleFonts.dmSans(fontSize: 13, color: PigeonColors.textSecondary(context)),
              ),
              const Gap(4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: PigeonColors.amber(context).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: PigeonColors.amber(context).withValues(alpha: 0.3)),
                ),
                child: Text(
                  widget.communityId != null
                      ? '📌 Only community members can be added to nested groups!'
                      : '📌 5 groups max per account — limit increasing in upcoming updates!',
                  style: GoogleFonts.dmSans(fontSize: 12, color: PigeonColors.amber(context))),
              ),
              const Gap(12),
              Text('${_selectedMemberIds.length}/$_maxMembers selected',
                style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w600,
                  color: _selectedMemberIds.length >= _maxMembers ? PigeonColors.accentPink(context) : PigeonColors.primaryBlue(context))),
            ],
          ),
        ),
        const Gap(8),
        Expanded(
          child: _loadingMembers
              ? const Center(child: CircularProgressIndicator())
              : _mutualFollowers.isEmpty
                  ? Center(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Text('🤝', style: const TextStyle(fontSize: 48)),
                        const Gap(12),
                        Text('No mutual followers yet', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600, color: PigeonColors.textPrimary(context))),
                        const Gap(4),
                        Text('Follow people and have them follow you back to add them to a group.',
                          textAlign: TextAlign.center, style: GoogleFonts.dmSans(fontSize: 13, color: PigeonColors.textSecondary(context))),
                      ]),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _mutualFollowers.length,
                      itemBuilder: (context, index) {
                        final user = _mutualFollowers[index];
                        final userId = user['id'] as String;
                        final isSelected = _selectedMemberIds.contains(userId);
                        final canSelect = _selectedMemberIds.length < _maxMembers || isSelected;
                        return GestureDetector(
                          onTap: canSelect ? () => setState(() {
                            if (isSelected) {
                              _selectedMemberIds.remove(userId);
                            } else {
                              _selectedMemberIds.add(userId);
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
                              Expanded(
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(user['displayName'] as String? ?? '', style: GoogleFonts.dmSans(fontSize: 15, fontWeight: FontWeight.w600, color: PigeonColors.textPrimary(context))),
                                  Text('@${user['username'] as String? ?? ''}', style: GoogleFonts.dmSans(fontSize: 12, color: PigeonColors.textTertiary(context))),
                                ]),
                              ),
                              if (isSelected)
                                Container(
                                  width: 24, height: 24,
                                  decoration: BoxDecoration(gradient: PigeonColors.primaryGradient(context), shape: BoxShape.circle),
                                  child: const Icon(Icons.check_rounded, color: Colors.white, size: 14),
                                )
                              else
                                Container(
                                  width: 24, height: 24,
                                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: PigeonColors.glassBorder(context))),
                                ),
                            ]),
                          ),
                        );
                      },
                    ),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Row(children: [
            Expanded(child: _buildSecondaryButton(context, 'Back', () => _goToStep(0))),
            const Gap(12),
            Expanded(child: _buildPrimaryButton(context, 'Create Group', true, () {
              _goToStep(2);
              _createGroup();
            })),
          ]),
        ),
      ],
    );
  }

  Widget _buildStep3(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (_creating) ...[
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                gradient: PigeonColors.primaryGradient(context),
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: PigeonColors.primaryBlue(context).withValues(alpha: 0.4), blurRadius: 24)],
              ),
              child: const Center(child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3)),
            ),
            const Gap(24),
            Text('Creating your group...', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w700, color: PigeonColors.textPrimary(context))),
            const Gap(8),
            Text('Sending invitations to ${_selectedMemberIds.length} member${_selectedMemberIds.length == 1 ? '' : 's'}.',
              style: GoogleFonts.dmSans(fontSize: 14, color: PigeonColors.textSecondary(context))),
          ] else if (_errorMessage != null) ...[
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(color: PigeonColors.red(context).withValues(alpha: 0.1), shape: BoxShape.circle),
              child: Icon(Icons.error_outline_rounded, color: PigeonColors.red(context), size: 40),
            ),
            const Gap(24),
            Text('Oops!', style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.w700, color: PigeonColors.textPrimary(context))),
            const Gap(8),
            Text(_errorMessage!, textAlign: TextAlign.center, style: GoogleFonts.dmSans(fontSize: 14, color: PigeonColors.textSecondary(context))),
            const Gap(24),
            _buildPrimaryButton(context, 'Go Back', true, () => _goToStep(0)),
          ] else if (_success) ...[
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [PigeonColors.green(context), PigeonColors.primaryBlue(context)]),
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: PigeonColors.green(context).withValues(alpha: 0.4), blurRadius: 24)],
              ),
              child: const Icon(Icons.check_rounded, color: Colors.white, size: 40),
            ),
            const Gap(24),
            Text('Group Created! 🎉', style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.w700, color: PigeonColors.textPrimary(context))),
            const Gap(8),
            Text('Invitations sent to ${_selectedMemberIds.length} member${_selectedMemberIds.length == 1 ? '' : 's'}. They\'ll appear after they accept.',
              textAlign: TextAlign.center, style: GoogleFonts.dmSans(fontSize: 14, color: PigeonColors.textSecondary(context))),
            const Gap(32),
            _buildPrimaryButton(context, 'Done', true, () => context.go('/groups')),
          ],
        ],
      ),
    );
  }

  Widget _buildTextField(BuildContext context, {
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    int? maxLength,
    ValueChanged<String>? onChanged,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(PigeonSpacing.radiusXl),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: TextFormField(
          controller: controller,
          maxLines: maxLines,
          maxLength: maxLength,
          onChanged: onChanged,
          style: TextStyle(color: PigeonColors.textPrimary(context), fontSize: 15),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: PigeonColors.textTertiary(context), fontSize: 14),
            filled: true,
            fillColor: PigeonColors.glassFill(context),
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(PigeonSpacing.radiusXl), borderSide: BorderSide(color: PigeonColors.glassBorder(context))),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(PigeonSpacing.radiusXl), borderSide: BorderSide(color: PigeonColors.glassBorder(context))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(PigeonSpacing.radiusXl), borderSide: BorderSide(color: PigeonColors.primaryBlue(context), width: 1.5)),
          ),
        ),
      ),
    );
  }

  Widget _buildPrimaryButton(BuildContext context, String label, bool enabled, VoidCallback? onTap) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: enabled ? PigeonColors.primaryGradient(context) : null,
          color: enabled ? null : PigeonColors.glassFill(context),
          borderRadius: BorderRadius.circular(PigeonSpacing.radiusLg),
          boxShadow: enabled ? [BoxShadow(color: PigeonColors.primaryBlue(context).withValues(alpha: 0.25), blurRadius: 12)] : null,
        ),
        child: Center(child: Text(label, style: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.w600, color: enabled ? Colors.white : PigeonColors.textTertiary(context)))),
      ),
    );
  }

  Widget _buildSecondaryButton(BuildContext context, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: PigeonColors.glassFill(context),
          borderRadius: BorderRadius.circular(PigeonSpacing.radiusLg),
          border: Border.all(color: PigeonColors.glassBorder(context)),
        ),
        child: Center(child: Text(label, style: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.w600, color: PigeonColors.textSecondary(context)))),
      ),
    );
  }
}
