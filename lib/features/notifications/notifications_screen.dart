import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';
import '../../data/providers.dart';

/// Follow requests and activity.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  static const _copy = {
    'follow': (Icons.person_add_alt_rounded, 'started following you'),
    'follow_request': (Icons.lock_person_outlined, 'asked to follow you'),
    'follow_accept': (Icons.how_to_reg_rounded, 'accepted your follow request'),
    'like': (Icons.favorite_rounded, 'liked your post'),
    'comment': (Icons.mode_comment_rounded, 'commented on your post'),
    'group_add': (Icons.group_add_rounded, 'added you to a group'),
    'space_add': (Icons.hub_rounded, 'added you to a space'),
  };

  void _open(AppNotification n) {
    switch (n.type) {
      case 'group_add' when n.targetId != null:
        context.push('/chat/${n.targetId}');
      case 'space_add' when n.targetId != null:
        context.push('/space/${n.targetId}');
      default:
        context.push('/u/${n.fromId}');
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(notificationsProvider, (_, next) {
      final items = next.valueOrNull;
      if (items != null) {
        ref.read(socialRepoProvider).markAllRead(items).ignore();
      }
    });
    final requests =
        ref.watch(requestsProvider).valueOrNull ?? const <Follow>[];
    final social = ref.read(socialRepoProvider);

    return Scaffold(
      appBar: AppBar(
        leading: const BackOrHome(),
        title: const Text('Activity'),
      ),
      body: AsyncView(
        value: ref.watch(notificationsProvider),
        builder: (items) {
          if (items.isNotEmpty) social.markAllRead(items).ignore();
          if (items.isEmpty && requests.isEmpty) {
            return const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'No activity yet',
              message: 'Likes, comments and follows appear here.',
            );
          }
          return Centered(
            child: ListView(
              children: [
                if (requests.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.all(Space4.l),
                    child: Text(
                      'Follow requests',
                      style: context.type.titleMedium,
                    ),
                  ),
                  for (final r in requests)
                    WithProfile(
                      id: r.follower,
                      builder: (context, p) => ListTile(
                        leading: Avatar(
                          name: p?.displayName ?? '',
                          mediaId: p?.avatarId,
                        ),
                        title: Text(p?.displayName ?? '…'),
                        subtitle: Text('@${p?.username ?? ''}'),
                        onTap: () => context.push('/u/${r.follower}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton.filled(
                              tooltip: 'Accept',
                              icon: Icon(
                                Icons.check_rounded,
                                color: Theme.of(context).colorScheme.onPrimary,
                              ),
                              onPressed: () => guard(
                                context,
                                () => social.accept(r.follower),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Decline',
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () => guard(
                                context,
                                () => social.removeFollower(r.follower),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  const Divider(),
                ],
                for (final n in items)
                  WithProfile(
                    id: n.fromId,
                    builder: (context, p) {
                      final (icon, text) =
                          _copy[n.type] ??
                          (Icons.notifications_rounded, 'sent an update');
                      return ListTile(
                        leading: Avatar(
                          name: p?.displayName ?? '',
                          mediaId: p?.avatarId,
                        ),
                        title: Text('${p?.displayName ?? 'Someone'} $text'),
                        subtitle: Text(timeAgo(n.createdAt)),
                        trailing: Icon(icon, color: context.tokens.pink),
                        onTap: () => _open(n),
                      );
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
