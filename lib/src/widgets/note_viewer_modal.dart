import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import '../theme/pigeon_colors.dart';
import '../theme/pigeon_spacing.dart';
import '../models/user_model.dart';
import '../services/user_service.dart';
import '../services/firebase_auth_service.dart';
import '../state/chat_providers.dart';
import 'avatar_widget.dart';
import 'glass/glass_input_field.dart';
import 'pigeon_emoji_picker.dart';

class NoteViewerModal extends ConsumerStatefulWidget {
  final PigeonUser noteOwner;
  final bool isCurrentUser;

  const NoteViewerModal({
    super.key,
    required this.noteOwner,
    required this.isCurrentUser,
  });

  static void show(BuildContext context, PigeonUser noteOwner, bool isCurrentUser) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: NoteViewerModal(noteOwner: noteOwner, isCurrentUser: isCurrentUser),
      ),
    );
  }

  @override
  ConsumerState<NoteViewerModal> createState() => _NoteViewerModalState();
}

class _NoteViewerModalState extends ConsumerState<NoteViewerModal> {
  final _replyController = TextEditingController();
  final _replyFocusNode = FocusNode();
  bool _isLiking = false;
  bool _isSending = false;
  bool _showEmojiPicker = false;

  @override
  void initState() {
    super.initState();
    _replyFocusNode.addListener(() {
      if (_replyFocusNode.hasFocus && _showEmojiPicker) {
        setState(() => _showEmojiPicker = false);
      }
    });
  }

  @override
  void dispose() {
    _replyController.dispose();
    _replyFocusNode.dispose();
    super.dispose();
  }

  Future<void> _handleDeleteNote() async {
    final currentUserId = ref.read(firebaseAuthProvider).currentUser?.uid;
    if (currentUserId == null) return;

    await ref.read(userServiceProvider).updateNote(currentUserId, "");
    if (mounted) {
      Navigator.pop(context);
    }
  }

  Future<void> _handleLikeNote() async {
    final currentUser = ref.read(firebaseAuthProvider).currentUser;
    if (currentUser == null) return;
    
    // Prevent multiple likes implicitly since noteLikes is a Set inside Firestore arrayUnion
    if (widget.noteOwner.noteLikes.contains(currentUser.uid)) return;

    setState(() => _isLiking = true);
    try {
      final likerDoc = await ref.read(userServiceProvider).getUser(currentUser.uid);
      final likerName = likerDoc?.displayName ?? 'Someone';
      
      await ref.read(userServiceProvider).likeNote(
        widget.noteOwner.id,
        currentUser.uid,
        likerName,
      );
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Liked note!'),
            backgroundColor: PigeonColors.green(context),
            duration: const Duration(seconds: 1),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLiking = false);
    }
  }

  Future<void> _handleReply() async {
    final replyText = _replyController.text.trim();
    if (replyText.isEmpty) return;

    final currentUser = ref.read(firebaseAuthProvider).currentUser;
    if (currentUser == null) return;

    setState(() => _isSending = true);
    try {
      final chatId = await ref.read(firestoreServiceProvider).createNoteReplyChat(
        currentUserId: currentUser.uid,
        targetUserId: widget.noteOwner.id,
        targetUserDisplayName: widget.noteOwner.displayName,
        noteText: widget.noteOwner.currentNote ?? '',
        replyText: replyText,
      );
      
      if (mounted) {
        Navigator.pop(context);
        context.push('/chat/$chatId');
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = PigeonColors.isDark(context);
    final currentUserId = ref.read(firebaseAuthProvider).currentUser?.uid;
    final hasLiked = currentUserId != null && widget.noteOwner.noteLikes.contains(currentUserId);
    final likesCount = widget.noteOwner.noteLikes.length;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(PigeonSpacing.radiusXl)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          decoration: BoxDecoration(
            color: dark 
                ? PigeonColors.darkBgSurface.withValues(alpha: 0.85)
                : PigeonColors.lightGlassFillHeavy,
            border: Border(
              top: BorderSide(color: PigeonColors.glassBorder(context)),
            ),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
              // Drag Indicator
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  color: PigeonColors.textTertiary(context).withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Note Bubble
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: PigeonColors.glassFill(context),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: PigeonColors.glassBorder(context)),
                ),
                child: Text(
                  widget.noteOwner.currentNote ?? '',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.outfit(
                    fontSize: 22,
                    fontWeight: FontWeight.w500,
                    color: PigeonColors.textPrimary(context),
                  ),
                ),
              ),

              const Gap(16),

              // Note Owner Header
              AvatarWidget(
                displayName: widget.noteOwner.displayName,
                userId: widget.noteOwner.id,
                avatarValue: widget.noteOwner.avatarValue,
                size: 72,
              ),
              const Gap(12),
              Text(
                widget.noteOwner.displayName,
                style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: PigeonColors.textPrimary(context),
                ),
              ),
              Text(
                _mockedTimeAgo(widget.noteOwner.noteCreatedAt),
                style: GoogleFonts.dmSans(
                  fontSize: 12,
                  color: PigeonColors.textTertiary(context),
                ),
              ),

              const Gap(32),

              // Actions
              if (widget.isCurrentUser) ...[
                // Current User View: See who liked, and delete option
                if (likesCount > 0)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: Column(
                      children: [
                        Text(
                          '❤️ $likesCount like${likesCount == 1 ? '' : 's'}',
                          style: GoogleFonts.dmSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: PigeonColors.accentPink(context),
                          ),
                        ),
                        const Gap(12),
                        SizedBox(
                          height: 40,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            shrinkWrap: true,
                            itemCount: widget.noteOwner.noteLikes.length,
                            separatorBuilder: (ctx, i) => const Gap(8),
                            itemBuilder: (context, index) {
                              final likerId = widget.noteOwner.noteLikes[index];
                              return FutureBuilder<PigeonUser?>(
                                future: ref.read(userServiceProvider).getUser(likerId),
                                builder: (context, snap) {
                                  if (snap.connectionState == ConnectionState.waiting) {
                                    return Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(color: PigeonColors.glassFill(context), shape: BoxShape.circle),
                                    );
                                  }
                                  final likerUser = snap.data;
                                  if (likerUser == null) return const SizedBox.shrink();
                                  
                                  return GestureDetector(
                                    onTap: () {
                                      Navigator.pop(context);
                                      context.push('/user/${likerUser.id}');
                                    },
                                    child: AvatarWidget(
                                      displayName: likerUser.displayName,
                                      userId: likerUser.id,
                                      avatarValue: likerUser.avatarValue,
                                      size: 40,
                                      showOnlineIndicator: false,
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: _handleDeleteNote,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: BorderSide(color: PigeonColors.red(context).withValues(alpha: 0.5)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(PigeonSpacing.radiusLg)),
                    ),
                    child: Text(
                      'Delete Note',
                      style: GoogleFonts.dmSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: PigeonColors.red(context),
                      ),
                    ),
                  ),
                ),
              ] else ...[
                // Other User View: Reply TextField and Like Button
                Row(
                  children: [
                    Expanded(
                      child: GlassInputField(
                        controller: _replyController,
                        focusNode: _replyFocusNode,
                        hintText: 'Reply to note...',
                        prefixIcon: null,
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              _showEmojiPicker = !_showEmojiPicker;
                              if (_showEmojiPicker) {
                                _replyFocusNode.unfocus();
                              } else {
                                _replyFocusNode.requestFocus();
                              }
                            });
                          },
                          icon: Icon(
                            _showEmojiPicker ? Icons.keyboard_rounded : Icons.emoji_emotions_outlined,
                            color: PigeonColors.textTertiary(context),
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                    const Gap(12),
                    GestureDetector(
                      onTap: hasLiked ? null : _handleLikeNote,
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: hasLiked 
                              ? PigeonColors.accentPink(context).withValues(alpha: 0.15)
                              : PigeonColors.glassFill(context),
                          border: Border.all(
                            color: hasLiked 
                                ? PigeonColors.accentPink(context)
                                : PigeonColors.glassBorder(context),
                          ),
                        ),
                        child: _isLiking 
                            ? SizedBox(
                                width: 24, height: 24, 
                                child: CircularProgressIndicator(strokeWidth: 2, color: PigeonColors.accentPink(context)),
                              )
                            : Icon(
                                hasLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                color: hasLiked ? PigeonColors.accentPink(context) : PigeonColors.textSecondary(context),
                              ),
                      ),
                    ),
                  ],
                ),
                const Gap(16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isSending ? null : _handleReply,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(PigeonSpacing.radiusLg)),
                    ),
                    child: Ink(
                      decoration: BoxDecoration(
                        gradient: PigeonColors.primaryGradient(context),
                        borderRadius: BorderRadius.circular(PigeonSpacing.radiusLg),
                      ),
                      child: Container(
                        alignment: Alignment.center,
                        constraints: const BoxConstraints(minHeight: 52),
                        child: _isSending
                            ? const SizedBox(
                                width: 20, height: 20, 
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                              )
                            : Text(
                                'Send Message',
                                style: GoogleFonts.dmSans(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
              ],
              if (!widget.isCurrentUser && _showEmojiPicker) ...[
                const Gap(8),
                PigeonEmojiPicker(textEditingController: _replyController),
              ],
              const Gap(16),
            ],
          ),
        ),
      ),
    ),
  );
}

  // Small helper to format time
  String _mockedTimeAgo(DateTime? time) {
    if (time == null) return "Just now";
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 60) {
      if (diff.inMinutes == 0) return "Just now";
      return "${diff.inMinutes}m left"; // Notes last 24h, or maybe we just say 'Xm ago'
    }
    return "${diff.inHours}h ago";
  }
}
