import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../shell/app_shell.dart';
import 'chat_screen.dart';

enum _Filter { all, unread, groups }

/// Direct and group chats in one list. On wide screens the open conversation
/// sits beside it.
class ChatListScreen extends ConsumerStatefulWidget {
  const ChatListScreen({super.key, this.openChatId});
  final String? openChatId;

  @override
  ConsumerState<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends ConsumerState<ChatListScreen> {
  _Filter _filter = _Filter.all;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= wideBreakpoint;
    final open = widget.openChatId;
    if (!wide) {
      return open == null ? _list(context, false) : ChatScreen(chatId: open);
    }
    return Row(
      children: [
        SizedBox(width: 360, child: _list(context, true)),
        const VerticalDivider(width: 1),
        Expanded(
          child: open == null
              ? const EmptyState(
                  icon: Icons.forum_outlined,
                  title: 'Your conversations',
                  message:
                      'Pick a chat on the left. Messages are end-to-end encrypted.',
                )
              : ChatScreen(key: ValueKey(open), chatId: open, embedded: true),
        ),
      ],
    );
  }

  Widget _list(BuildContext context, bool wide) {
    final uid = ref.watch(uidProvider);
    final chats = ref.watch(chatsProvider);
    final blocked = ref.watch(blockedProvider).valueOrNull ?? const {};

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Chats'),
        actions: [
          IconButton(
            tooltip: 'Search people',
            icon: const Icon(Icons.search_rounded),
            onPressed: () => context.push('/explore'),
          ),
          IconButton(
            tooltip: 'New chat',
            icon: const Icon(Icons.edit_square),
            onPressed: () => context.push('/new-chat'),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: Space4.l),
              children: [
                for (final f in _Filter.values)
                  Padding(
                    padding: const EdgeInsets.only(right: Space4.s),
                    child: ChoiceChip(
                      label: Text(switch (f) {
                        _Filter.all => 'All',
                        _Filter.unread => 'Unread',
                        _Filter.groups => 'Groups',
                      }),
                      selected: _filter == f,
                      onSelected: (_) => setState(() => _filter = f),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: AsyncView(
              value: chats,
              onRetry: () => ref.invalidate(chatsProvider),
              builder: (all) {
                final visible = all.where((c) {
                  if (!c.isGroup && blocked.contains(c.partnerOf(uid))) {
                    return false;
                  }
                  return switch (_filter) {
                    _Filter.all => true,
                    _Filter.unread => c.isUnread(uid),
                    _Filter.groups => c.isGroup,
                  };
                }).toList();
                if (visible.isEmpty) {
                  return EmptyState(
                    icon: Icons.chat_bubble_outline_rounded,
                    title: _filter == _Filter.all
                        ? 'No chats yet'
                        : 'Nothing here',
                    message: _filter == _Filter.all
                        ? 'Find someone and say hello.'
                        : 'Try another filter.',
                    actionLabel: _filter == _Filter.all ? 'Start a chat' : null,
                    onAction: () => context.push('/new-chat'),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 100),
                  itemCount: visible.length,
                  itemBuilder: (context, i) => _ChatTile(
                    key: ValueKey(visible[i].id),
                    chat: visible[i],
                    selected: visible[i].id == widget.openChatId,
                    onTap: () => wide
                        ? context.go('/chats/${visible[i].id}')
                        : context.push('/chat/${visible[i].id}'),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatTile extends ConsumerWidget {
  const _ChatTile({
    super.key,
    required this.chat,
    required this.selected,
    required this.onTap,
  });
  final Chat chat;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final uid = ref.watch(uidProvider);
    final partner = chat.isGroup
        ? null
        : ref.watch(profileProvider(chat.partnerOf(uid))).valueOrNull;
    final title = chat.isGroup ? chat.name : partner?.displayName ?? '…';
    final unread = chat.isUnread(uid);

    return ListTile(
      selected: selected,
      selectedTileColor: t.blue.withValues(alpha: 0.12),
      onTap: onTap,
      minVerticalPadding: Space4.m,
      leading: Avatar(
        name: title,
        mediaId: chat.isGroup ? chat.avatarId : partner?.avatarId,
        group: chat.isGroup,
        online: partner?.isOnline ?? false,
        size: 50,
      ),
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.type.titleMedium,
      ),
      subtitle: FutureBuilder<String>(
        future: ref.watch(chatRepoProvider).preview(chat),
        builder: (context, snap) => Text(
          snap.data ?? '…',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.type.bodyMedium?.copyWith(
            color: unread ? t.text : t.textFaint,
            fontWeight: unread ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(timeAgo(chat.lastAt), style: context.type.bodySmall),
          const SizedBox(height: Space4.xs),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (chat.muted[uid] == true)
                Icon(
                  Icons.notifications_off_outlined,
                  size: 16,
                  color: t.textFaint,
                ),
              if (unread)
                Semantics(
                  label: 'Unread',
                  child: Container(
                    margin: const EdgeInsets.only(left: Space4.xs),
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: Tokens.brandPink,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
