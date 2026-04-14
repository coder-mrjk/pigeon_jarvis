import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import '../theme/pigeon_colors.dart';
import '../theme/pigeon_spacing.dart';
import '../widgets/glass/glass_sheet.dart';
import '../widgets/glass/glass_input_field.dart';
import '../widgets/development_dialog.dart';
import '../services/firebase_auth_service.dart';
import '../services/user_service.dart';
import 'pigeon_emoji_picker.dart';

class CreateBottomSheet {
  static void show(BuildContext context, WidgetRef ref) {
    GlassSheet.show(
      context: context,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            alignment: Alignment.centerLeft,
            child: Text(
              'Create',
              style: GoogleFonts.outfit(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: PigeonColors.textPrimary(context),
              ),
            ),
          ),
          GlassSheetAction(
            icon: Icons.grid_on_rounded,
            label: 'Create Post',
            iconColor: PigeonColors.primaryBlue(context),
            onTap: () {
              Navigator.pop(ctx);
              DevelopmentDialog.show(context, 'Create Post');
            },
          ),
          GlassSheetAction(
            icon: Icons.amp_stories_rounded,
            label: 'Create Story',
            iconColor: PigeonColors.accentPink(context),
            onTap: () {
              Navigator.pop(ctx);
              DevelopmentDialog.show(context, 'Create Story');
            },
          ),
          GlassSheetAction(
            icon: Icons.stars_rounded,
            label: 'Create Highlight',
            iconColor: PigeonColors.amber(context),
            onTap: () {
              Navigator.pop(ctx);
              _showAddHighlightDialog(context, ref);
            },
          ),
          GlassSheetAction(
            icon: Icons.edit_note_rounded,
            label: 'Add Note',
            iconColor: PigeonColors.green(context),
            onTap: () {
              Navigator.pop(ctx);
              _showAddNoteDialog(context, ref);
            },
          ),
          const Gap(8),
        ],
      ),
    );
  }

  static void _showAddHighlightDialog(BuildContext context, WidgetRef ref) {
    final dark = PigeonColors.isDark(context);
    final nameController = TextEditingController();
    int selectedIconIndex = 0;
    
    const highlightIcons = ['📸', '✈️', '🎵', '🏋️', '🍕', '📚', '🎯', '💼', '❤️', '🎬', '🎮', '🌍'];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => Dialog(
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
                      'New Highlight',
                      style: GoogleFonts.outfit(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: PigeonColors.textPrimary(context),
                      ),
                    ),
                    const Gap(16),
                    GlassInputField(
                      controller: nameController,
                      hintText: 'Highlight name',
                      prefixIcon: null,
                    ),
                    const Gap(16),
                    Text(
                      'Choose Icon',
                      style: GoogleFonts.dmSans(
                        fontSize: 13,
                        color: PigeonColors.textSecondary(context),
                      ),
                    ),
                    const Gap(10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: List.generate(highlightIcons.length, (index) {
                        final isSelected = selectedIconIndex == index;
                        return GestureDetector(
                          onTap: () => setDialogState(() => selectedIconIndex = index),
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected
                                  ? PigeonColors.primaryBlue(context).withValues(alpha: 0.2)
                                  : PigeonColors.glassFill(context),
                              border: Border.all(
                                color: isSelected
                                    ? PigeonColors.primaryBlue(context)
                                    : PigeonColors.glassBorder(context),
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                highlightIcons[index],
                                style: const TextStyle(fontSize: 20),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                    const Gap(20),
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
                              final name = nameController.text.trim();
                              if (name.isEmpty) return;
                              final currentUser = ref.read(firebaseAuthProvider).currentUser;
                              if (currentUser != null) {
                                await ref.read(userServiceProvider).addStoryHighlight(
                                  currentUser.uid, 
                                  name, 
                                  highlightIcons[selectedIconIndex],
                                );
                              }
                              if (ctx.mounted) {
                                Navigator.pop(ctx);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: const Text('Highlight added!'),
                                    backgroundColor: PigeonColors.green(context),
                                  ),
                                );
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              decoration: BoxDecoration(
                                gradient: PigeonColors.primaryGradient(context),
                                borderRadius: BorderRadius.circular(PigeonSpacing.radiusMd),
                              ),
                              child: Center(
                                child: Text(
                                  'Add',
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

  static void _showAddNoteDialog(BuildContext context, WidgetRef ref) {
    final dark = PigeonColors.isDark(context);
    final noteController = TextEditingController();
    final noteFocusNode = FocusNode();
    bool showEmojiPicker = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          noteFocusNode.addListener(() {
            if (noteFocusNode.hasFocus && showEmojiPicker) {
              setDialogState(() => showEmojiPicker = false);
            }
          });
          
          return Dialog(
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
                    'Share a Note',
                    style: GoogleFonts.outfit(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: PigeonColors.textPrimary(context),
                    ),
                  ),
                  const Gap(8),
                  Text(
                    'Notes are visible for people you follow.',
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      color: PigeonColors.textSecondary(context),
                    ),
                  ),
                  const Gap(16),
                  GlassInputField(
                    controller: noteController,
                    focusNode: noteFocusNode,
                    hintText: 'Share a thought...',
                    maxLines: 2,
                    maxLength: 60,
                    prefixIcon: null,
                    suffixIcon: IconButton(
                      onPressed: () {
                        setDialogState(() {
                          showEmojiPicker = !showEmojiPicker;
                          if (showEmojiPicker) {
                            noteFocusNode.unfocus();
                          } else {
                            noteFocusNode.requestFocus();
                          }
                        });
                      },
                      icon: Icon(
                        showEmojiPicker ? Icons.keyboard_rounded : Icons.emoji_emotions_outlined,
                        color: PigeonColors.textTertiary(context),
                        size: 20,
                      ),
                    ),
                  ),
                  if (showEmojiPicker) ...[
                    const Gap(8),
                    PigeonEmojiPicker(textEditingController: noteController),
                  ],
                  const Gap(20),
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
                            final note = noteController.text.trim();
                            if (note.isEmpty) return;
                            final currentUser = ref.read(firebaseAuthProvider).currentUser;
                            if (currentUser != null) {
                              await ref.read(userServiceProvider).updateNote(currentUser.uid, note);
                            }
                            if (ctx.mounted) {
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text('Note updated!'),
                                  backgroundColor: PigeonColors.green(context),
                                ),
                              );
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              gradient: PigeonColors.primaryGradient(context),
                              borderRadius: BorderRadius.circular(PigeonSpacing.radiusMd),
                            ),
                            child: Center(
                              child: Text(
                                'Share',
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
      );
        },
      ),
    );
  }
}
