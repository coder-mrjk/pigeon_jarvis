import 'dart:ui';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import '../../theme/pigeon_colors.dart';
import '../../theme/pigeon_spacing.dart';
import '../../widgets/avatar_widget.dart';
import '../../models/chat_model.dart';
import '../../models/user_model.dart';
import '../../services/mock_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/firebase_auth_service.dart';
import '../../services/user_service.dart';
import '../../state/chat_providers.dart';
import '../../services/notification_service.dart';
import '../../widgets/create_bottom_sheet.dart';
import '../../widgets/glass/glass_fab.dart';
import '../../widgets/note_viewer_modal.dart';
import '../../widgets/whats_new_dialog.dart';
import '../../widgets/tip_overlay_widget.dart';

enum ChatFilter { all, unread }

/// PIGEON Home Screen — Main Dashboard with Chat List (Theme-Aware)
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  ChatFilter _filter = ChatFilter.all;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => _initNotifications());
    // Show What's New dialog after a short delay so the UI renders first
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) WhatsNewDialog.showIfNeeded(context);
    });
    // Dynamically show a tip overlay (~33% chance, less intrusive)
    Future.delayed(const Duration(milliseconds: 2000), () {
      if (mounted) TipOverlayWidget.maybeShowTip(context);
    });
  }

  Future<void> _initNotifications() async {
    final service = ref.read(notificationServiceProvider);
    await service.init();
    
    if (await service.shouldShowInitialPrompt()) {
      _showNotificationPrompt(service);
    }
  }

  void _showNotificationPrompt(NotificationService service) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: PigeonColors.bgBase(context),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(PigeonSpacing.radiusLg)),
        title: Row(
          children: [
            Icon(Icons.notifications_active_rounded, color: PigeonColors.accentPink(context)),
            const Gap(8),
            Text('Enable Notifications', style: GoogleFonts.outfit(color: PigeonColors.textPrimary(context), fontSize: 20)),
          ],
        ),
        content: Text(
          'Pigeon works best with push notifications enabled. Get instant alerts for new messages from your friends.\n\n(Note: If you choose not to enable this now, you can always enable it later in Profile > Settings > Notifications.)\n\nWould you like to allow notifications?',
          style: GoogleFonts.dmSans(color: PigeonColors.textSecondary(context), fontSize: 15),
        ),
        actions: [
          TextButton(
            onPressed: () {
              service.markInitialPromptShown();
              Navigator.pop(ctx);
            },
            child: Text('Not Now', style: GoogleFonts.dmSans(color: PigeonColors.textSecondary(context))),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: PigeonColors.primaryGradient(context),
              borderRadius: BorderRadius.circular(PigeonSpacing.radiusMd),
            ),
            child: TextButton(
              onPressed: () async {
                await service.markInitialPromptShown();
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                await service.requestPermission();
              },
              child: Text('Allow', style: GoogleFonts.dmSans(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dark = PigeonColors.isDark(context);

    // Listen for new messages to trigger local notifications
    ref.listen<AsyncValue<List<Chat>>>(userChatsStreamProvider, (previous, next) {
      if (previous != null && previous.value != null && next.value != null) {
        final oldChats = {for (var c in previous.value!) c.id: c};
        final currentUser = ref.read(firebaseAuthProvider).currentUser;
        
        for (final newChat in next.value!) {
          final oldChat = oldChats[newChat.id];
          
          if (oldChat != null &&
              newChat.lastMessageAt != null &&
              newChat.lastMessageAt != oldChat.lastMessageAt &&
              newChat.lastMessageSenderId != currentUser?.uid) {
            
            // New message from someone else!
            final service = ref.read(notificationServiceProvider);
            service.showNotification(
              id: newChat.id.hashCode,
              title: 'New Message',
              body: newChat.lastMessage ?? 'You received a new message',
            );
          }
        }
      }
    });

    return Scaffold(
      backgroundColor: PigeonColors.bgBase(context),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          color: PigeonColors.bgBase(context),
          gradient: RadialGradient(
            center: const Alignment(-0.5, -0.8),
            radius: 1.5,
            colors: [
              PigeonColors.primaryBlue(context).withValues(alpha: dark ? 0.06 : 0.10),
              PigeonColors.violet(context).withValues(alpha: dark ? 0.03 : 0.05),
              PigeonColors.accentPink(context).withValues(alpha: dark ? 0.02 : 0.04),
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
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        _buildSearchBar(context),
                        const Gap(12),
                        _buildNotesList(context),
                        const Gap(12),
                        _buildFilterToggle(context),
                      ],
                    ),
                  ).animate(delay: 200.ms).fadeIn(duration: 300.ms),
                  const Gap(12),
                  Expanded(child: _buildChatList(context)),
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
    final authUser = ref.watch(firebaseAuthProvider).currentUser;
    final userAsync = authUser != null ? ref.watch(userServiceProvider).streamUser(authUser.uid) : const Stream.empty();
    
    return StreamBuilder(
      stream: userAsync,
      builder: (context, snapshot) {
        final user = snapshot.data;

    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Row(
            children: [
              // Gradient PIGEON title & Logo
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/images/pigeon_icon_hq.png',
                    height: 26,
                  ),
                  const Gap(8),
                  ShaderMask(
                    shaderCallback: (bounds) =>
                        PigeonColors.primaryGradient(context).createShader(bounds),
                    child: Text(
                      'PIGEON',
                      style: GoogleFonts.outfit(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                ],
              ).animate().fadeIn(duration: 300.ms),
              const Spacer(),
              StreamBuilder<int>(
                stream: ref.watch(userServiceProvider).streamFollowRequestCount(user?.id ?? ''),
                builder: (context, reqSnap) {
                  return StreamBuilder<List<Map<String, dynamic>>>(
                    stream: ref.watch(userServiceProvider).streamNotifications(user?.id ?? ''),
                    builder: (context, notifSnap) {
                      final reqCount = reqSnap.data ?? 0;
                      final notifs = notifSnap.data ?? [];
                      final unreadCount = notifs.where((n) => n['isRead'] == false).length;
                      final totalBadge = reqCount + unreadCount;
                      return GestureDetector(
                        onTap: () => context.push('/profile/inbox'),
                        child: _buildAppBarAction(context, Icons.notifications_none_rounded, badgeCount: totalBadge),
                      );
                    },
                  );
                },
              ),
              const Gap(12),
              GestureDetector(
                onTap: () => context.go('/profile'),
                child: AvatarWidget(
                  displayName: user?.displayName ?? 'User',
                  userId: user?.id ?? 'unknown',
                  avatarValue: user?.avatarValue,
                  size: 40,
                  showOnlineIndicator: false,
                ),
              ),
            ],
          ),
        ),
      ),
    );
      },
    );
  }

  Widget _buildAppBarAction(BuildContext context, IconData icon, {int badgeCount = 0}) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: PigeonColors.glassFill(context),
            shape: BoxShape.circle,
            border: Border.all(color: PigeonColors.glassBorder(context), width: 0.5),
          ),
          child: Icon(icon, color: PigeonColors.textSecondary(context), size: 22),
        ),
        if (badgeCount > 0)
          Positioned(
            top: -2,
            right: -2,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: PigeonColors.red(context),
                shape: BoxShape.circle,
                border: Border.all(color: PigeonColors.bgBase(context), width: 1.5),
              ),
              child: Text(
                badgeCount > 9 ? '9+' : badgeCount.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return GestureDetector(
      onTap: () => context.go('/search'),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(PigeonSpacing.radiusXl),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: PigeonColors.glassFill(context),
              borderRadius: BorderRadius.circular(PigeonSpacing.radiusXl),
              border: Border.all(color: PigeonColors.glassBorder(context), width: 0.5),
              boxShadow: [
                BoxShadow(
                  color: PigeonColors.primaryBlue(context).withValues(alpha: 0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(Icons.search_rounded,
                    color: PigeonColors.primaryBlue(context).withValues(alpha: 0.5), size: 20),
                const Gap(10),
                Expanded(
                  child: Text(
                    'Search chats, people, messages...',
                    style: GoogleFonts.dmSans(
                      fontSize: 14,
                      color: PigeonColors.textTertiary(context),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ).animate(onPlay: (controller) => controller.repeat())
                   .shimmer(duration: 2000.ms, color: PigeonColors.primaryBlue(context).withValues(alpha: 0.15)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNotesList(BuildContext context) {
    final authUser = ref.watch(firebaseAuthProvider).currentUser;
    if (authUser == null) return const SizedBox.shrink();

    return StreamBuilder(
      stream: ref.watch(userServiceProvider).streamUser(authUser.uid),
      builder: (context, snapshot) {
        final currentUser = snapshot.data;
        if (currentUser == null) return const SizedBox.shrink();

        return SizedBox(
          height: 104,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: 1 + currentUser.following.length, // +1 for current user
            itemBuilder: (context, index) {
              if (index == 0) {
                // Current user's note bubble
                return _buildNoteItem(context, currentUser, isCurrentUser: true);
              }

              final followedUserId = currentUser.following[index - 1];
              return StreamBuilder(
                stream: ref.watch(userServiceProvider).streamUser(followedUserId),
                builder: (context, userSnapshot) {
                  final followedUser = userSnapshot.data;
                  if (followedUser == null) return const SizedBox.shrink();
                  
                  // Mutual visibility logic
                  final isMutual = followedUser.isFollowing(authUser.uid);
                  if (followedUser.isPrivate && !isMutual) return const SizedBox.shrink();

                  // Only show users with an active note
                  if (!followedUser.hasActiveNote) return const SizedBox.shrink();

                  return _buildNoteItem(context, followedUser);
                },
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildNoteItem(BuildContext context, dynamic user, {bool isCurrentUser = false}) {
    final hasNote = user.hasActiveNote;
    final noteText = hasNote ? user.currentNote! : (isCurrentUser ? "Leave a note" : "");
    final displayName = isCurrentUser ? "Your Note" : (user.username.isNotEmpty ? user.username : user.displayName);

    if (!isCurrentUser && !hasNote) return const SizedBox.shrink();

    return GestureDetector(
      onTap: () {
        if (isCurrentUser && !hasNote) {
          CreateBottomSheet.show(context, ref);
        } else if (hasNote) {
          // Open Note Viewer Modal
          _showNoteViewerModal(context, user, isCurrentUser);
        }
      },
      child: Container(
        margin: const EdgeInsets.only(right: 16),
        width: 68,
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                AvatarWidget(
                  displayName: user.displayName,
                  userId: user.id,
                  avatarValue: user.avatarValue,
                  size: 64,
                  showOnlineIndicator: true,
                  isOnline: user.isCurrentlyOnline,
                  showGradientRing: hasNote,
                ),
                if (hasNote || isCurrentUser)
                  Positioned(
                    top: -8,
                    left: -4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: isCurrentUser && !hasNote 
                            ? PigeonColors.glassFill(context)
                            : (PigeonColors.isDark(context) 
                                ? PigeonColors.darkBgSurface 
                                : Colors.white),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: isCurrentUser && !hasNote 
                                ? PigeonColors.glassBorder(context) 
                                : PigeonColors.primaryBlue(context).withValues(alpha: 0.5), 
                            width: 0.5),
                        boxShadow: [
                          if (hasNote || (!isCurrentUser && hasNote))
                            BoxShadow(
                              color: PigeonColors.primaryBlue(context).withValues(alpha: 0.15),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                        ],
                      ),
                      constraints: const BoxConstraints(maxWidth: 80),
                      child: Text(
                        noteText,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        style: GoogleFonts.dmSans(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: isCurrentUser && !hasNote ? PigeonColors.textSecondary(context) : PigeonColors.textPrimary(context),
                        ),
                      ),
                    ),
                  ),
                if (isCurrentUser && !hasNote)
                  Positioned(
                    top: -4,
                    right: -4,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: PigeonColors.primaryBlue(context),
                        shape: BoxShape.circle,
                        border: Border.all(color: PigeonColors.bgBase(context), width: 2),
                      ),
                      child: const Icon(Icons.add_rounded, size: 14, color: Colors.white),
                    ),
                  )
              ],
            ),
            const Gap(6),
            Text(
              displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: GoogleFonts.dmSans(
                fontSize: 11,
                color: PigeonColors.textSecondary(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showNoteViewerModal(BuildContext context, dynamic user, bool isCurrentUser) {
    NoteViewerModal.show(context, user as PigeonUser, isCurrentUser);
  }

  Widget _buildFilterToggle(BuildContext context) {
    return Row(
      children: [
        _buildFilterChip(context, 'All', ChatFilter.all),
        const Gap(8),
        _buildFilterChip(context, 'Unread', ChatFilter.unread),
      ],
    );
  }

  Widget _buildFilterChip(BuildContext context, String label, ChatFilter filter) {
    final isSelected = _filter == filter;
    return GestureDetector(
      onTap: () => setState(() => _filter = filter),
      child: AnimatedContainer(
        duration: PigeonSpacing.durationNormal,
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          gradient: isSelected ? PigeonColors.primaryGradient(context) : null,
          color: isSelected ? null : PigeonColors.glassFill(context),
          borderRadius: BorderRadius.circular(PigeonSpacing.radiusFull),
          border: Border.all(
            color: isSelected ? Colors.transparent : PigeonColors.glassBorder(context),
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: PigeonColors.primaryBlue(context).withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: GoogleFonts.dmSans(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? Colors.white : PigeonColors.textSecondary(context),
          ),
        ),
      ),
    );
  }

  Widget _buildChatList(BuildContext context) {
    return ref.watch(userChatsStreamProvider).when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
      data: (chats) {
        final currentUser = ref.read(firebaseAuthProvider).currentUser;
        
        var filteredChats = chats;
        if (_filter == ChatFilter.unread && currentUser != null) {
          filteredChats = chats.where((chat) => (chat.unreadCounts[currentUser.uid] ?? 0) > 0).toList();
        }

        if (filteredChats.isEmpty) {
          if (_filter == ChatFilter.unread) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('✅', style: const TextStyle(fontSize: 48)),
                  const Gap(12),
                  Text('All caught up!', style: GoogleFonts.outfit(
                    fontSize: 20, fontWeight: FontWeight.w700,
                    color: PigeonColors.textPrimary(context),
                  )),
                  const Gap(4),
                  Text('No unread messages', style: GoogleFonts.dmSans(
                    color: PigeonColors.textTertiary(context),
                  )),
                ],
              ),
            );
          }
          return _buildEmptyState(context);
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          itemCount: filteredChats.length,
          itemBuilder: (context, index) {
            final chat = filteredChats[index];
            return _buildChatItem(context, chat, index);
          },
        );
      },
    );
  }

  Widget _buildChatItem(BuildContext context, Chat chat, int index) {
    final currentUser = ref.read(firebaseAuthProvider).currentUser;
    final partnerId = chat.members.firstWhere((id) => id != currentUser?.uid, orElse: () => 'Unknown');

    final partnerStream = ref.watch(userServiceProvider).streamUser(partnerId);

    return StreamBuilder(
      stream: partnerStream,
      builder: (context, snapshot) {
        final partner = snapshot.data;
        final partnerName = partner?.displayName ?? "User ${partnerId.substring(0, min(5, partnerId.length))}";
        // ignore: dead_code
        bool isAI = partner?.id == 'bot'; // Add real logic once Profiles/Bots are synced.
        final isOnline = partner?.isCurrentlyOnline ?? false;
        final myUnreadCount = chat.unreadCounts[currentUser?.uid] ?? 0;

        return Container(
          margin: const EdgeInsets.symmetric(vertical: 3, horizontal: 8),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => context.push('/chat/${chat.id}'),
              borderRadius: BorderRadius.circular(PigeonSpacing.radiusLg),
              splashColor: PigeonColors.primaryBlue(context).withValues(alpha: 0.08),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                child: Row(
                  children: [
                    AvatarWidget(
                      displayName: partnerName,
                      userId: partnerId,
                      avatarValue: partner?.avatarValue,
                      size: PigeonSpacing.avatarGroup,
                      showOnlineIndicator: true,
                      isOnline: isOnline,
                    ),
                const Gap(14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                // ignore: dead_code
                                if (isAI)
                                  Container(
                                    margin: const EdgeInsets.only(right: 6),
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                    decoration: BoxDecoration(
                                      color: PigeonColors.accentPink(context).withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(
                                          color: PigeonColors.accentPink(context).withValues(alpha: 0.3),
                                          width: 0.5),
                                    ),
                                    child: Text(
                                      'AI',
                                      style: GoogleFonts.dmSans(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w700,
                                        color: PigeonColors.accentPink(context),
                                      ),
                                    ),
                                  ),
                                Flexible(
                                  child: Text(
                                    partnerName,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.dmSans(
                                      fontSize: 16,
                                      fontWeight: myUnreadCount > 0
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: PigeonColors.textPrimary(context),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            chat.lastMessageAt != null
                                ? MockData.formatTimeAgo(chat.lastMessageAt!)
                                : '',
                            style: GoogleFonts.dmSans(
                              fontSize: 12,
                              color: myUnreadCount > 0
                                  ? PigeonColors.primaryBlue(context)
                                  : PigeonColors.textTertiary(context),
                            ),
                          ),
                        ],
                      ),
                      const Gap(4),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              chat.lastMessage ?? 'Draft...',
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                              style: GoogleFonts.dmSans(
                                fontSize: 14,
                                color: myUnreadCount > 0
                                    ? PigeonColors.textSecondary(context)
                                    : PigeonColors.textTertiary(context),
                              ),
                            ),
                          ),
                          if (myUnreadCount > 0) ...[
                            const Gap(8),
                            // Gradient unread badge
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                              decoration: BoxDecoration(
                                gradient: PigeonColors.primaryGradient(context),
                                borderRadius: BorderRadius.circular(PigeonSpacing.radiusFull),
                                boxShadow: [
                                  BoxShadow(
                                    color: PigeonColors.primaryBlue(context).withValues(alpha: 0.35),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Text(
                                myUnreadCount > 99 ? '99+' : myUnreadCount.toString(),
                                style: GoogleFonts.dmSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
      },
    );
  }

  Widget _buildFAB(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: PigeonColors.primaryBlue(context).withValues(alpha: 0.25),
                blurRadius: 16,
                spreadRadius: 2,
              ),
            ],
          ),
          child: FloatingActionButton(
            heroTag: 'compose_chat_fab',
            onPressed: () => _showComposeChatDialog(context),
            backgroundColor: Colors.transparent,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                gradient: PigeonColors.primaryGradient(context),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.edit_note_rounded,
                color: Colors.white,
                size: 24,
              ),
            ),
          ),
        ),
        const GlassFAB(),
      ],
    );
  }

  void _showComposeChatDialog(BuildContext context) {
    final emailController = TextEditingController();
    final dark = PigeonColors.isDark(context);
    bool isSearching = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Dialog(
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
                    Text(
                      'New Chat',
                      style: GoogleFonts.outfit(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: PigeonColors.textPrimary(context),
                      ),
                    ),
                    const Gap(8),
                    Text(
                      'Enter the user\'s email to start a direct message.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.dmSans(
                        fontSize: 14,
                        color: PigeonColors.textSecondary(context),
                      ),
                    ),
                    const Gap(24),
                    Container(
                      height: 48,
                      decoration: BoxDecoration(
                        color: PigeonColors.glassFill(context),
                        borderRadius: BorderRadius.circular(PigeonSpacing.radiusMd),
                        border: Border.all(color: PigeonColors.glassBorder(context)),
                      ),
                      child: TextField(
                        controller: emailController,
                        style: GoogleFonts.dmSans(color: PigeonColors.textPrimary(context)),
                        decoration: InputDecoration(
                          hintText: 'user@example.com',
                          hintStyle: GoogleFonts.dmSans(color: PigeonColors.textTertiary(context)),
                          prefixIcon: Icon(Icons.email_outlined, color: PigeonColors.textTertiary(context), size: 18),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        ),
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.search,
                        onSubmitted: (_) async {
                          // Allow submit via keyboard
                        },
                      ),
                    ),
                    const Gap(24),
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
                            onTap: isSearching ? null : () async {
                              final email = emailController.text.trim();
                              if (email.isEmpty) return;
                              setState(() => isSearching = true);
                              
                              try {
                                final currentUserId = ref.read(firebaseAuthProvider).currentUser?.uid;
                                if (currentUserId == null) return;
                                
                                final userService = ref.read(userServiceProvider);
                                final firestoreService = ref.read(firestoreServiceProvider);
                                
                                final targetUser = await userService.getUserByEmail(email);
                                if (!ctx.mounted) return;
                                if (targetUser == null) {
                                  ScaffoldMessenger.of(ctx).showSnackBar(
                                    SnackBar(
                                      content: const Text('User not found with that email'),
                                      backgroundColor: PigeonColors.red(ctx),
                                    ),
                                  );
                                  setState(() => isSearching = false);
                                  return;
                                }
                                
                                if (targetUser.id == currentUserId) {
                                  ScaffoldMessenger.of(ctx).showSnackBar(
                                    SnackBar(
                                      content: const Text('You cannot message yourself'),
                                      backgroundColor: PigeonColors.red(ctx),
                                    ),
                                  );
                                  setState(() => isSearching = false);
                                  return;
                                }

                                if (targetUser.isPrivate) {
                                  bool isMutualFollow = targetUser.isFollowedBy(currentUserId) && targetUser.isFollowing(currentUserId);
                                  if (!isMutualFollow) {
                                    ScaffoldMessenger.of(ctx).showSnackBar(
                                      SnackBar(
                                        content: const Text('This user has a private account. Mutual follow is required to message.'),
                                        backgroundColor: PigeonColors.amber(ctx),
                                      ),
                                    );
                                    setState(() => isSearching = false);
                                    return;
                                  }
                                }
                                
                                final chat = await firestoreService.createOrGetDirectChat(
                                  currentUserId, 
                                  targetUser.id, 
                                );
                                
                                if (ctx.mounted) {
                                  Navigator.pop(ctx);
                                  ctx.push('/chat/${chat.id}');
                                }
                              } catch (e) {
                                setState(() => isSearching = false);
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              decoration: BoxDecoration(
                                gradient: PigeonColors.primaryGradient(context),
                                borderRadius: BorderRadius.circular(PigeonSpacing.radiusMd),
                                boxShadow: isSearching ? null : [
                                  BoxShadow(
                                    color: PigeonColors.primaryBlue(context).withValues(alpha: 0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: isSearching 
                                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                    : Text(
                                        'Chat',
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

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: PigeonColors.primaryBlue(context).withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Text('🕊️', style: TextStyle(fontSize: 56)),
          ).animate().scale(duration: 500.ms, curve: Curves.easeOutBack),
          const Gap(24),
          ShaderMask(
            shaderCallback: (bounds) => PigeonColors.primaryGradient(context).createShader(bounds),
            child: Text(
              'Welcome to PIGEON™',
              style: GoogleFonts.outfit(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ).animate(delay: 200.ms).fadeIn(),
          const Gap(8),
          Text(
            'The world\'s most intelligent\nmessaging platform.',
            textAlign: TextAlign.center,
            style: GoogleFonts.dmSans(
              fontSize: 15,
              color: PigeonColors.textSecondary(context),
              height: 1.4,
            ),
          ).animate(delay: 300.ms).fadeIn(),
          const Gap(32),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Column(
              children: [
                _buildActionCard(
                  context, 
                  icon: Icons.chat_bubble_outline_rounded,
                  title: 'Start a Chat',
                  subtitle: 'Connect with a friend',
                  color: PigeonColors.primaryBlue(context),
                  onTap: () {
                    CreateBottomSheet.show(context, ref);
                  },
                ),
                const Gap(12),
                _buildActionCard(
                  context, 
                  icon: Icons.auto_awesome_rounded,
                  title: 'Talk to JARVIS',
                  subtitle: 'Your personal AI assistant',
                  color: PigeonColors.accentPink(context),
                  onTap: () {
                    context.go('/ai');
                  },
                ),
              ],
            ).animate(delay: 400.ms).fadeIn().slideY(begin: 0.1),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildActionCard(BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.2)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const Gap(16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: PigeonColors.textPrimary(context),
                      ),
                    ),
                    const Gap(2),
                    Text(
                      subtitle,
                      style: GoogleFonts.dmSans(
                        fontSize: 13,
                        color: PigeonColors.textSecondary(context),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded, color: color.withValues(alpha: 0.5), size: 14),
            ],
          ),
        ),
      ),
    );
  }
}
