import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import '../../theme/pigeon_colors.dart';
import '../../services/firebase_auth_service.dart';
import '../../services/user_service.dart';
import '../../widgets/avatar_widget.dart';
import '../../widgets/glass/glass_card.dart';
import '../../models/user_model.dart';
import '../../models/group_invitation_model.dart';
import '../../state/chat_providers.dart';

/// PIGEON™ — Inbox Screen (Follow Requests for private accounts)
class InboxScreen extends ConsumerWidget {
  const InboxScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dark = PigeonColors.isDark(context);
    final currentUser = ref.watch(firebaseAuthProvider).currentUser;
    if (currentUser == null) return const SizedBox.shrink();

    final requestsStream = ref.watch(userServiceProvider).streamFollowRequests(currentUser.uid);
    final notificationsStream = ref.watch(userServiceProvider).streamNotifications(currentUser.uid);
    final invitationsAsync = ref.watch(groupInvitationsStreamProvider);

    return Scaffold(
      backgroundColor: PigeonColors.bgBase(context),
      body: Container(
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
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              floating: true,
              backgroundColor: Colors.transparent,
              surfaceTintColor: Colors.transparent,
              leading: IconButton(
                icon: Icon(Icons.arrow_back_ios_new_rounded,
                    color: PigeonColors.textPrimary(context), size: 20),
                onPressed: () => context.pop(),
              ),
              title: Text(
                'Notifications',
                style: GoogleFonts.outfit(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: PigeonColors.textPrimary(context),
                ),
              ),
              centerTitle: true,
            ),

            // ─── Group / Community Invitations Section ──────────
            invitationsAsync.when(
              loading: () => const SliverToBoxAdapter(child: SizedBox.shrink()),
              error: (_, _) => const SliverToBoxAdapter(child: SizedBox.shrink()),
              data: (invitations) {
                if (invitations.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());
                return SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                        child: Row(
                          children: [
                            Container(
                              width: 36, height: 36,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                color: PigeonColors.violet(context).withValues(alpha: 0.12),
                              ),
                              child: Icon(Icons.group_add_rounded, size: 18, color: PigeonColors.violet(context)),
                            ),
                            const Gap(12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Group & Community Invitations',
                                    style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600, color: PigeonColors.textPrimary(context))),
                                  Text('${invitations.length} pending invitation${invitations.length == 1 ? '' : 's'}',
                                    style: GoogleFonts.dmSans(fontSize: 12, color: PigeonColors.textSecondary(context))),
                                ],
                              ),
                            ),
                          ],
                        ).animate().fadeIn(duration: 200.ms),
                      ),
                      ...invitations.map((inv) => _buildInvitationTile(context, ref, inv, currentUser.uid)),
                      const Gap(16),
                    ],
                  ),
                );
              },
            ),

            // Follow Requests header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: PigeonColors.accentPink(context).withValues(alpha: 0.12),
                      ),
                      child: Icon(Icons.person_add_rounded, size: 18, color: PigeonColors.accentPink(context)),
                    ),
                    const Gap(12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Follow Requests & Activity',
                            style: GoogleFonts.outfit(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: PigeonColors.textPrimary(context),
                            ),
                          ),
                          Text(
                            'People who want to connect with you',
                            style: GoogleFonts.dmSans(
                              fontSize: 12,
                              color: PigeonColors.textSecondary(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ).animate().fadeIn(duration: 200.ms),
              ),
            ),

            // Requests list
            StreamBuilder<List<Map<String, dynamic>>>(
              stream: requestsStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SliverToBoxAdapter(
                    child: Center(child: Padding(
                      padding: EdgeInsets.all(40),
                      child: CircularProgressIndicator(),
                    )),
                  );
                }

                final requests = snapshot.data ?? [];

                if (requests.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(40),
                      child: Column(
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: PigeonColors.primaryBlue(context).withValues(alpha: 0.08),
                            ),
                            child: Icon(
                              Icons.inbox_rounded,
                              color: PigeonColors.primaryBlue(context).withValues(alpha: 0.4),
                              size: 36,
                            ),
                          ),
                          const Gap(16),
                          Text(
                            'No notifications',
                            style: GoogleFonts.outfit(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: PigeonColors.textPrimary(context),
                            ),
                          ),
                          const Gap(6),
                          Text(
                            'When someone interacts with you or requests to follow, it\'ll show up here.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.dmSans(
                              fontSize: 14,
                              color: PigeonColors.textSecondary(context),
                            ),
                          ),
                        ],
                      ).animate().fadeIn(duration: 300.ms),
                    ),
                  );
                }

                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final request = requests[index];
                      final fromUserId = request['fromUserId'] as String;
                      final requestId = request['id'] as String;

                      return FutureBuilder<PigeonUser?>(
                        future: ref.read(userServiceProvider).getUser(fromUserId),
                        builder: (context, userSnap) {
                          final fromUser = userSnap.data;
                          if (fromUser == null) {
                            return const SizedBox.shrink();
                          }
                          return _buildRequestTile(context, ref, fromUser, requestId, currentUser.uid);
                        },
                      );
                    },
                    childCount: requests.length,
                  ),
                );
              },
            ),

            // Notifications header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: PigeonColors.primaryBlue(context).withValues(alpha: 0.12),
                      ),
                      child: Icon(Icons.notifications_active_rounded, size: 18, color: PigeonColors.primaryBlue(context)),
                    ),
                    const Gap(12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Notifications',
                            style: GoogleFonts.outfit(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: PigeonColors.textPrimary(context),
                            ),
                          ),
                          Text(
                            'Interactions, note likes, and updates',
                            style: GoogleFonts.dmSans(
                              fontSize: 12,
                              color: PigeonColors.textSecondary(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ).animate().fadeIn(duration: 200.ms),
              ),
            ),

            // Notifications list
            StreamBuilder<List<Map<String, dynamic>>>(
              stream: notificationsStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SliverToBoxAdapter(
                    child: Center(child: Padding(
                      padding: EdgeInsets.all(40),
                      child: CircularProgressIndicator(),
                    )),
                  );
                }

                final notifications = snapshot.data ?? [];

                if (notifications.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(40),
                      child: Column(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: PigeonColors.green(context).withValues(alpha: 0.08),
                            ),
                            child: Icon(
                              Icons.notifications_off_rounded,
                              color: PigeonColors.green(context).withValues(alpha: 0.4),
                              size: 28,
                            ),
                          ),
                          const Gap(16),
                          Text(
                            'You\'re all caught up!',
                            style: GoogleFonts.outfit(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: PigeonColors.textPrimary(context),
                            ),
                          ),
                        ],
                      ).animate().fadeIn(duration: 300.ms),
                    ),
                  );
                }

                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final notification = notifications[index];
                      final fromUserId = notification['fromUserId'] as String;

                      return FutureBuilder<PigeonUser?>(
                        future: ref.read(userServiceProvider).getUser(fromUserId),
                        builder: (context, userSnap) {
                          final fromUser = userSnap.data;
                          if (fromUser == null) {
                            return const SizedBox.shrink();
                          }
                          return _buildNotificationTile(context, ref, fromUser, notification);
                        },
                      );
                    },
                    childCount: notifications.length,
                  ),
                );
              },
            ),

            const SliverToBoxAdapter(child: Gap(80)),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestTile(BuildContext context, WidgetRef ref, PigeonUser fromUser, String requestId, String currentUserId) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: GlassCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            GestureDetector(
              onTap: () => context.push('/user/${fromUser.id}'),
              child: AvatarWidget(
                displayName: fromUser.displayName,
                userId: fromUser.id,
                avatarValue: fromUser.avatarValue,
                size: 48,
                showOnlineIndicator: true,
                isOnline: fromUser.isCurrentlyOnline,
              ),
            ),
            const Gap(12),
            Expanded(
              child: GestureDetector(
                onTap: () => context.push('/user/${fromUser.id}'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fromUser.displayName,
                      style: GoogleFonts.dmSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: PigeonColors.textPrimary(context),
                      ),
                    ),
                    Text(
                      '@${fromUser.username}',
                      style: GoogleFonts.dmSans(
                        fontSize: 13,
                        color: PigeonColors.textSecondary(context),
                      ),
                    ),
                    if (fromUser.bio.isNotEmpty) ...[
                      const Gap(2),
                      Text(
                        fromUser.bio,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.dmSans(
                          fontSize: 12,
                          color: PigeonColors.textTertiary(context),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const Gap(8),
            // Accept button
            GestureDetector(
              onTap: () async {
                await ref.read(userServiceProvider).acceptFollowRequest(requestId, fromUser.id, currentUserId);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${fromUser.displayName} now follows you'),
                      backgroundColor: PigeonColors.green(context),
                    ),
                  );
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  gradient: PigeonColors.primaryGradient(context),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Accept',
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const Gap(8),
            // Decline button
            GestureDetector(
              onTap: () async {
                await ref.read(userServiceProvider).declineFollowRequest(requestId);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: PigeonColors.glassFill(context),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: PigeonColors.glassBorder(context)),
                ),
                child: Text(
                  'Decline',
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: PigeonColors.textSecondary(context),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationTile(BuildContext context, WidgetRef ref, PigeonUser fromUser, Map<String, dynamic> notification) {
    bool isRead = notification['isRead'] ?? false;
    String type = notification['type'] ?? 'unknown';
    String content = notification['content'] ?? 'New notification';
    
    IconData iconData = Icons.notifications_rounded;
    Color iconColor = PigeonColors.primaryBlue(context);
    
    if (type == 'note_like') {
      iconData = Icons.favorite_rounded;
      iconColor = PigeonColors.accentPink(context);
    }
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: GlassCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            GestureDetector(
              onTap: () {
                ref.read(userServiceProvider).markNotificationRead(notification['id']);
                context.push('/user/${fromUser.id}');
              },
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  AvatarWidget(
                    displayName: fromUser.displayName,
                    userId: fromUser.id,
                    avatarValue: fromUser.avatarValue,
                    size: 48,
                    showOnlineIndicator: false,
                  ),
                  Positioned(
                    bottom: -2,
                    right: -2,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: iconColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: PigeonColors.glassFill(context), width: 2),
                      ),
                      child: Icon(iconData, color: Colors.white, size: 10),
                    ),
                  ),
                ],
              ),
            ),
            const Gap(12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    content,
                    style: GoogleFonts.dmSans(
                      fontSize: 14,
                      fontWeight: isRead ? FontWeight.w400 : FontWeight.w600,
                      color: PigeonColors.textPrimary(context),
                    ),
                  ),
                  const Gap(2),
                  Text(
                    'Tap to view profile',
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      color: PigeonColors.textSecondary(context),
                    ),
                  ),
                ],
              ),
            ),
            if (!isRead)
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: PigeonColors.primaryBlue(context),
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInvitationTile(BuildContext context, WidgetRef ref, GroupInvitation invitation, String currentUserId) {
    final isGroup = invitation.type == InvitationType.group;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: GlassCard(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(color: PigeonColors.violet(context).withValues(alpha: 0.12), shape: BoxShape.circle),
              child: Center(child: Text(invitation.groupAvatarValue, style: const TextStyle(fontSize: 22))),
            ),
            const Gap(12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(invitation.groupName, style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w700, color: PigeonColors.textPrimary(context))),
              Text(isGroup ? 'Group invitation' : 'Community invitation',
                style: GoogleFonts.dmSans(fontSize: 12, color: PigeonColors.textTertiary(context))),
            ])),
          ]),
          const Gap(12),
          Row(children: [
            Expanded(child: GestureDetector(
              onTap: () async {
                final err = await ref.read(firestoreServiceProvider).acceptGroupInvitation(invitation.id, currentUserId);
                if (context.mounted && err != null) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err), backgroundColor: PigeonColors.red(context)));
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(gradient: PigeonColors.primaryGradient(context), borderRadius: BorderRadius.circular(10)),
                child: Center(child: Text('Accept', style: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white))),
              ),
            )),
            const Gap(10),
            Expanded(child: GestureDetector(
              onTap: () => ref.read(firestoreServiceProvider).declineGroupInvitation(invitation.id),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(color: PigeonColors.glassFill(context), borderRadius: BorderRadius.circular(10), border: Border.all(color: PigeonColors.glassBorder(context))),
                child: Center(child: Text('Decline', style: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w600, color: PigeonColors.textSecondary(context)))),
              ),
            )),
          ]),
        ]),
      ),
    );
  }
}

