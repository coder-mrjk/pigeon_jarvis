import 'dart:async';
import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import '../../models/chat_model.dart';
import '../../services/mock_data.dart';
import '../../theme/pigeon_colors.dart';
import '../../widgets/avatar_widget.dart';
import '../../widgets/glass/glass_message_bubble.dart';
import '../../widgets/glass/glass_sheet.dart';
import '../../state/chat_providers.dart';
import '../../services/user_service.dart';
import '../../services/firebase_auth_service.dart';
import '../../theme/pigeon_spacing.dart';
import 'message_compose_bar.dart';

/// PIGEON™ — 1:1 Chat Screen (Theme-Aware)
class ChatScreen extends ConsumerStatefulWidget {
  final String chatId;
  const ChatScreen({super.key, required this.chatId});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final ScrollController _scrollController = ScrollController();
  Timer? _typingTimer;
  bool _isTyping = false;
  String? _currentUserId;

  @override
  void initState() {
    super.initState();

    // Cache user ID for safe cleanup in dispose
    _currentUserId = ref.read(firebaseAuthProvider).currentUser?.uid;

    // Mark chat as read when entering
    Future.microtask(() {
      if (!mounted) return;
      if (_currentUserId != null) {
        ref.read(firestoreServiceProvider).markChatAsRead(widget.chatId, _currentUserId!);
      }
    });
  }

  @override
  void dispose() {
    _typingTimer?.cancel();
    // Clear typing using cached userId — safe even after dispose
    if (_isTyping && _currentUserId != null) {
      _isTyping = false;
      FirebaseFirestore.instance
          .collection('chats')
          .doc(widget.chatId)
          .update({'typing.$_currentUserId': false})
          .catchError((_) {});
    }
    _scrollController.dispose();
    super.dispose();
  }



  /// Tell Firestore the current user started typing
  void _onTypingChanged(String text) {
    final currentUser = ref.read(firebaseAuthProvider).currentUser;
    if (currentUser == null) return;

    _typingTimer?.cancel();

    if (text.isNotEmpty && !_isTyping) {
      _isTyping = true;
      ref.read(firestoreServiceProvider)
          .setTyping(widget.chatId, currentUser.uid);
    }

    // Clear typing after 3 seconds of no input
    _typingTimer = Timer(const Duration(seconds: 3), () {
      _clearTyping();
    });
  }

  void _clearTyping() {
    if (!_isTyping) return;
    _isTyping = false;
    if (!mounted) return;
    final currentUser = ref.read(firebaseAuthProvider).currentUser;
    if (currentUser != null) {
      ref.read(firestoreServiceProvider)
          .clearTyping(widget.chatId, currentUser.uid);
    }
  }

  void _onSendMessage(String text) {
    if (text.trim().isEmpty) return;
    
    final currentUser = ref.read(firebaseAuthProvider).currentUser;
    if (currentUser == null) return;

    // Clear typing on send
    _clearTyping();

    final newMessage = Message(
      id: '',
      chatId: widget.chatId,
      senderId: currentUser.uid,
      content: text.trim(),
      timestamp: DateTime.now(),
      deliveryStatus: DeliveryStatus.sent,
    );

    ref.read(firestoreServiceProvider).sendMessage(newMessage);

    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _showMessageActions(Message message) {
    final currentUser = ref.read(firebaseAuthProvider).currentUser;
    GlassSheet.show(
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GlassSheetAction(
            icon: Icons.reply_rounded,
            label: 'Reply',
            iconColor: PigeonColors.primaryBlue(context),
            onTap: () => Navigator.pop(context),
          ),
          GlassSheetAction(
            icon: Icons.emoji_emotions_outlined,
            label: 'React',
            iconColor: PigeonColors.amber(context),
            onTap: () {
              Navigator.pop(context);
              _showEmojiPicker(message);
            },
          ),
          GlassSheetAction(
            icon: Icons.forward_rounded,
            label: 'Forward',
            iconColor: PigeonColors.accentPink(context),
            onTap: () => Navigator.pop(context),
          ),
          GlassSheetAction(
            icon: Icons.star_outline_rounded,
            label: 'Star',
            iconColor: PigeonColors.amber(context),
            onTap: () => Navigator.pop(context),
          ),
          GlassSheetAction(
            icon: Icons.push_pin_outlined,
            label: 'Pin',
            iconColor: PigeonColors.green(context),
            onTap: () => Navigator.pop(context),
          ),
          GlassSheetAction(
            icon: Icons.copy_rounded,
            label: 'Copy',
            onTap: () => Navigator.pop(context),
          ),
          if (currentUser != null && message.senderId == currentUser.uid)
            GlassSheetAction(
              icon: Icons.delete_outline_rounded,
              label: 'Delete Message',
              isDanger: true,
              onTap: () {
                Navigator.pop(context);
                ref.read(firestoreServiceProvider)
                    .deleteMessage(widget.chatId, message.id);
              },
            ),
          const Gap(8),
        ],
      ),
    );
  }

  void _showEmojiPicker(Message message) {
    final currentUser = ref.read(firebaseAuthProvider).currentUser;
    if (currentUser == null) return;

    final emojis = ['❤️', '👍', '😂', '😮', '😢', '🔥', '👏', '🎉'];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: PigeonColors.bgSurface(context),
          borderRadius: const BorderRadius.vertical(
              top: Radius.circular(20)),
          border: Border(
            top: BorderSide(color: PigeonColors.glassBorder(context)),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'React with emoji',
              style: GoogleFonts.outfit(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: PigeonColors.textPrimary(context),
              ),
            ),
            const Gap(16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: emojis.map((emoji) {
                return GestureDetector(
                  onTap: () {
                    Navigator.pop(ctx);
                    ref.read(firestoreServiceProvider).toggleReaction(
                      widget.chatId,
                      message.id,
                      emoji,
                      currentUser.uid,
                    );
                  },
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: PigeonColors.glassFill(context),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: PigeonColors.glassBorder(context)),
                    ),
                    child: Center(
                      child: Text(emoji, style: const TextStyle(fontSize: 24)),
                    ),
                  ),
                );
              }).toList(),
            ),
            const Gap(16),
          ],
        ),
      ),
    );
  }

  void _showChatOptions() {
    GlassSheet.show(
      context: context,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GlassSheetAction(
            icon: Icons.delete_sweep_rounded,
            label: 'Clear All Messages',
            iconColor: PigeonColors.amber(ctx),
            onTap: () async {
              Navigator.pop(ctx);
              final confirmed = await _showConfirmDialog(
                'Clear Messages',
                'This will delete all messages in this chat for everyone.',
              );
              if (confirmed) {
                await ref.read(firestoreServiceProvider)
                    .clearChatMessages(widget.chatId);
              }
            },
          ),
          GlassSheetAction(
            icon: Icons.delete_forever_rounded,
            label: 'Delete This Chat',
            isDanger: true,
            onTap: () async {
              Navigator.pop(ctx);
              final confirmed = await _showConfirmDialog(
                'Delete Chat',
                'This will permanently delete this entire conversation.',
              );
              if (confirmed) {
                await ref.read(firestoreServiceProvider)
                    .deleteChat(widget.chatId);
                if (mounted) Navigator.of(context).pop();
              }
            },
          ),
          const Gap(8),
        ],
      ),
    );
  }

  Future<bool> _showConfirmDialog(String title, String message) async {
    final dark = PigeonColors.isDark(context);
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
                    child: Icon(Icons.warning_rounded,
                        color: PigeonColors.red(context), size: 26),
                  ),
                  const Gap(16),
                  Text(
                    title,
                    style: GoogleFonts.outfit(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: PigeonColors.textPrimary(context),
                    ),
                  ),
                  const Gap(8),
                  Text(
                    message,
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
                          onTap: () => Navigator.pop(ctx, false),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              color: PigeonColors.glassFill(context),
                              borderRadius:
                                  BorderRadius.circular(PigeonSpacing.radiusMd),
                              border: Border.all(
                                  color: PigeonColors.glassBorder(context)),
                            ),
                            child: Center(
                              child: Text('Cancel',
                                  style: GoogleFonts.dmSans(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: PigeonColors.textSecondary(context),
                                  )),
                            ),
                          ),
                        ),
                      ),
                      const Gap(12),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => Navigator.pop(ctx, true),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              color: PigeonColors.red(context),
                              borderRadius:
                                  BorderRadius.circular(PigeonSpacing.radiusMd),
                            ),
                            child: Center(
                              child: Text('Delete',
                                  style: GoogleFonts.dmSans(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  )),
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
    ) ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final dark = PigeonColors.isDark(context);
    final chatAsync = ref.watch(chatStreamProvider(widget.chatId));
    final currentUser = ref.watch(firebaseAuthProvider).currentUser;

    return Scaffold(
      backgroundColor: PigeonColors.bgBase(context),
      body: Container(
        decoration: BoxDecoration(
          color: PigeonColors.bgBase(context),
          gradient: RadialGradient(
            center: Alignment.topRight,
            radius: 1.5,
            colors: [
              PigeonColors.primaryBlue(context).withValues(alpha: dark ? 0.04 : 0.08),
              PigeonColors.bgBase(context),
            ],
          ),
        ),
        child: Column(
          children: [
            _buildAppBar(context, dark, chatAsync, currentUser),
            Expanded(
              child: ref.watch(chatMessagesStreamProvider(widget.chatId)).when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => Center(child: Text('Error: $error')),
                data: (messages) {
                  // Mark as read when messages arrive
                  if (currentUser != null && messages.isNotEmpty) {
                    // Check if there are unread messages from others
                    final hasUnread = messages.any((m) =>
                        m.senderId != currentUser.uid &&
                        m.deliveryStatus != DeliveryStatus.read);
                    if (hasUnread) {
                      Future.microtask(() {
                        ref.read(firestoreServiceProvider)
                            .markChatAsRead(widget.chatId, currentUser.uid);
                      });
                    }
                  }

                  // Check if partner is typing
                  final chatData = chatAsync.valueOrNull;
                  bool partnerIsTyping = false;
                  if (chatData != null && currentUser != null) {
                    final typingMap = chatData.typing;
                    final partnerId = chatData.members.firstWhere(
                        (id) => id != currentUser.uid,
                        orElse: () => '');
                    if (partnerId.isNotEmpty) {
                      partnerIsTyping = typingMap[partnerId] == true;
                    }
                  }

                  return ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    itemCount: messages.length + (partnerIsTyping ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (partnerIsTyping && index == messages.length) {
                        return _buildTypingIndicator(context);
                      }
                      final message = messages[index];
                      final isOutgoing = currentUser != null && message.senderId == currentUser.uid;
                      final isLastInGroup = index == messages.length - 1 ||
                          messages[index + 1].senderId != message.senderId;

                      return GlassMessageBubble(
                        message: message.content,
                        time: MockData.formatMessageTime(message.timestamp),
                        isOutgoing: isOutgoing,
                        isAI: message.isAIMessage,
                        showTail: isLastInGroup,
                        deliveryStatus: isOutgoing ? message.deliveryStatus : null,
                        reactions: message.reactions.map(
                          (key, value) => MapEntry(key, value.length),
                        ),
                        onLongPress: () => _showMessageActions(message),
                        onReactionTap: currentUser != null
                            ? (emoji) {
                                ref.read(firestoreServiceProvider).toggleReaction(
                                  widget.chatId,
                                  message.id,
                                  emoji,
                                  currentUser.uid,
                                );
                              }
                            : null,
                      ).animate().fadeIn(
                        duration: 200.ms,
                        delay: Duration(milliseconds: index * 30),
                      ).slideY(
                        begin: 0.05,
                        end: 0,
                        duration: 200.ms,
                        curve: Curves.easeOutCubic,
                      );
                    },
                  );
                },
              ),
            ),
            MessageComposeBar(
              onSend: _onSendMessage,
              onChanged: _onTypingChanged,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, bool dark,
      AsyncValue<Chat?> chatAsync, dynamic currentUser) {
    return chatAsync.when(
      loading: () => const SizedBox(height: 56),
      error: (_, _) => const SizedBox(height: 56),
      data: (chat) {
        if (chat == null || currentUser == null) return const SizedBox(height: 56);
        
        final partnerId = chat.members.firstWhere((id) => id != currentUser.uid, orElse: () => '');
        if (partnerId.isEmpty) return const SizedBox(height: 56);

        final partnerAsync = ref.watch(userServiceProvider).streamUser(partnerId);

        return StreamBuilder(
          stream: partnerAsync,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(height: 56);
            }
            if (snapshot.hasError) {
              return const SizedBox(height: 56);
            }
            
            final partner = snapshot.data;
            final displayName = partner?.displayName ?? 'User';
            final avatarValue = partner?.avatarValue;
            final isOnline = partner?.isCurrentlyOnline ?? false;

            return ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                child: Container(
                  decoration: BoxDecoration(
                    color: dark
                        ? PigeonColors.darkBgPage.withValues(alpha: 0.75)
                        : PigeonColors.lightBgBase.withValues(alpha: 0.70),
                    border: Border(
                      bottom: BorderSide(
                        color: PigeonColors.glassBorder(context),
                      ),
                    ),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: SizedBox(
                      height: 56,
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: Icon(
                              Icons.arrow_back_ios_new_rounded,
                              size: 20,
                              color: PigeonColors.textPrimary(context),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => context.push('/user/$partnerId'),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AvatarWidget(
                                  displayName: displayName,
                                  userId: partnerId,
                                  avatarValue: avatarValue,
                                  size: 36,
                                  showOnlineIndicator: true,
                                  isOnline: isOnline,
                                ),
                                const Gap(12),
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      displayName,
                                      style: GoogleFonts.outfit(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: PigeonColors.textPrimary(context),
                                      ),
                                    ),
                                    Text(
                                      isOnline ? 'Online' : 'Offline',
                                      style: GoogleFonts.dmSans(
                                        fontSize: 12,
                                        color: isOnline
                                            ? PigeonColors.green(context)
                                            : PigeonColors.textTertiary(context),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            onPressed: () {},
                            icon: Icon(Icons.videocam_rounded,
                                size: 22, color: PigeonColors.textSecondary(context)),
                          ),
                          IconButton(
                            onPressed: _showChatOptions,
                            icon: Icon(Icons.more_vert_rounded,
                                size: 22, color: PigeonColors.textSecondary(context)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildTypingIndicator(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(left: 12, bottom: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: PigeonColors.glassFill(context),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
            bottomLeft: Radius.circular(4),
            bottomRight: Radius.circular(20),
          ),
          border: Border.all(color: PigeonColors.glassBorder(context)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final colors = [
              PigeonColors.primaryBlue(context),
              PigeonColors.violet(context),
              PigeonColors.accentPink(context),
            ];
            return TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.3, end: 1.0),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeInOut,
              builder: (context, value, child) {
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors[i].withValues(alpha: value * 0.7),
                  ),
                );
              },
            );
          }),
        ),
      ),
    ).animate(onPlay: (c) => c.repeat()).shimmer(
      duration: 1200.ms,
      color: PigeonColors.primaryBlue(context).withValues(alpha: 0.1),
    );
  }
}
