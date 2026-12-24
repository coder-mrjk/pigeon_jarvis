import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../profile/profile_screens.dart';

final _discoverProvider = FutureProvider.autoDispose(
  (ref) => ref.watch(spaceRepoProvider).discover(),
);
final _spaceProvider = StreamProvider.autoDispose.family<Space?, String>(
  (ref, id) => ref.watch(spaceRepoProvider).watch(id),
);
final _channelsProvider = StreamProvider.autoDispose
    .family<List<Channel>, String>(
      (ref, id) => ref.watch(spaceRepoProvider).watchChannels(id),
    );

class SpacesScreen extends ConsumerWidget {
  const SpacesScreen({super.key});

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final name = await askText(
      context,
      title: 'Name your space',
      action: 'Next',
    );
    if (name == null || name.isEmpty || !context.mounted) return;
    final description = await askText(
      context,
      title: 'What is it about?',
      action: 'Next',
      maxLength: 300,
      maxLines: 4,
    );
    if (description == null || !context.mounted) return;
    final public = await showDialog<bool>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Who can join?'),
        children: [
          ListTile(
            leading: const Icon(Icons.public_rounded),
            title: const Text('Public'),
            subtitle: const Text('Anyone can find and join'),
            onTap: () => Navigator.pop(context, true),
          ),
          ListTile(
            leading: const Icon(Icons.lock_outline_rounded),
            title: const Text('Private'),
            subtitle: const Text('Only people you add'),
            onTap: () => Navigator.pop(context, false),
          ),
        ],
      ),
    );
    if (public == null || !context.mounted) return;
    await guard(context, () async {
      final id = await ref
          .read(spaceRepoProvider)
          .create(name: name, description: description, isPublic: public);
      ref.invalidate(_discoverProvider);
      if (context.mounted) await context.push('/space/$id');
    });
  }

  Widget _tile(
    BuildContext context,
    Space space, {
    Widget? trailing,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: Space4.m),
    child: Card2(
      onTap: () => context.push('/space/${space.id}'),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: Tokens.brandGradient,
              borderRadius: BorderRadius.circular(Radii.s),
            ),
            child: Text(
              space.name.characters.first.toUpperCase(),
              style: context.type.titleLarge?.copyWith(color: Colors.white),
            ),
          ),
          const SizedBox(width: Space4.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(space.name, style: context.type.titleMedium),
                Text(
                  '${space.members.length} ${space.members.length == 1 ? 'member' : 'members'} · ${space.isPublic ? 'public' : 'private'}',
                  style: context.type.bodySmall,
                ),
                if (space.description.isNotEmpty)
                  Text(
                    space.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uid = ref.watch(uidProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Spaces'),
        actions: [
          IconButton(
            tooltip: 'Create space',
            icon: const Icon(Icons.add_rounded),
            onPressed: () => _create(context, ref),
          ),
        ],
      ),
      body: AsyncView(
        value: ref.watch(mySpacesProvider),
        builder: (mine) {
          final discover =
              (ref.watch(_discoverProvider).valueOrNull ?? const <Space>[])
                  .where((s) => !s.members.contains(uid))
                  .toList();
          if (mine.isEmpty && discover.isEmpty) {
            return EmptyState(
              icon: Icons.hub_outlined,
              title: 'No spaces yet',
              message: 'A space is a community with its own channels.',
              actionLabel: 'Create the first one',
              onAction: () => _create(context, ref),
            );
          }
          return Centered(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                Space4.m,
                Space4.s,
                Space4.m,
                110,
              ),
              children: [
                for (final space in mine) _tile(context, space),
                if (discover.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: Space4.m),
                    child: Text('Discover', style: context.type.titleMedium),
                  ),
                  for (final space in discover)
                    _tile(
                      context,
                      space,
                      trailing: FilledButton(
                        onPressed: () => guard(context, () async {
                          await ref.read(spaceRepoProvider).join(space);
                          ref.invalidate(_discoverProvider);
                        }),
                        child: const Text('Join'),
                      ),
                    ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class SpaceScreen extends ConsumerWidget {
  const SpaceScreen({super.key, required this.spaceId});
  final String spaceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uid = ref.watch(uidProvider);
    final repo = ref.read(spaceRepoProvider);
    final space = ref.watch(_spaceProvider(spaceId));
    final value = space.valueOrNull;
    final admin = value?.admins.contains(uid) ?? false;
    final member = value?.members.contains(uid) ?? false;

    return Scaffold(
      appBar: AppBar(
        leading: const BackOrHome(),
        title: Text(value?.name ?? 'Space'),
        actions: [
          if (admin)
            IconButton(
              tooltip: 'Add member',
              icon: const Icon(Icons.person_add_alt_rounded),
              onPressed: () async {
                final person = await pickPerson(
                  context,
                  exclude: value!.members.toSet(),
                );
                if (person == null || !context.mounted) return;
                await guard(context, () async {
                  await repo.addMember(spaceId, person.id);
                  await ref
                      .read(socialRepoProvider)
                      .notify(person.id, 'space_add', targetId: spaceId);
                });
              },
            ),
          if (member)
            PopupMenuButton<String>(
              tooltip: 'Space options',
              onSelected: (action) async {
                final owner = value!.ownerId == uid;
                if (!await confirm(
                      context,
                      title: owner ? 'Delete this space?' : 'Leave this space?',
                      message: owner
                          ? 'All channels and messages are removed.'
                          : value.name,
                      action: owner ? 'Delete' : 'Leave',
                    ) ||
                    !context.mounted) {
                  return;
                }
                if (await guard(
                      context,
                      () => owner ? repo.delete(spaceId) : repo.leave(value),
                    ) &&
                    context.mounted) {
                  context.go('/spaces');
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'leave',
                  child: Text(
                    value!.ownerId == uid ? 'Delete space' : 'Leave space',
                  ),
                ),
              ],
            ),
        ],
      ),
      floatingActionButton: admin
          ? FloatingActionButton.extended(
              icon: const Icon(Icons.add_rounded),
              label: const Text('Channel'),
              onPressed: () async {
                final name = await askText(
                  context,
                  title: 'New channel',
                  action: 'Create',
                  maxLength: 40,
                );
                if (name == null || name.isEmpty || !context.mounted) return;
                await guard(
                  context,
                  () => repo.createChannel(spaceId, name, announcement: false),
                );
              },
            )
          : null,
      body: AsyncView(
        value: space,
        builder: (s) {
          if (s == null) {
            return const EmptyState(
              icon: Icons.hub_outlined,
              title: 'Space not found',
              message: 'It may have been deleted.',
            );
          }
          return Centered(
            child: ListView(
              padding: const EdgeInsets.all(Space4.l),
              children: [
                if (s.description.isNotEmpty) Text(s.description),
                const SizedBox(height: Space4.s),
                Text(
                  '${s.members.length} ${s.members.length == 1 ? 'member' : 'members'} · channels are not end-to-end encrypted',
                  style: context.type.bodySmall,
                ),
                const SizedBox(height: Space4.l),
                if (!member)
                  FilledButton(
                    onPressed: () => guard(context, () => repo.join(s)),
                    child: const Text('Join space'),
                  )
                else
                  for (final c
                      in ref.watch(_channelsProvider(spaceId)).valueOrNull ??
                          const <Channel>[])
                    ListTile(
                      leading: Icon(
                        c.announcement
                            ? Icons.campaign_outlined
                            : Icons.tag_rounded,
                      ),
                      title: Text(c.name),
                      onTap: () => context.push('/space/$spaceId/${c.id}'),
                      trailing: admin
                          ? IconButton(
                              tooltip: 'Delete channel',
                              icon: const Icon(Icons.delete_outline_rounded),
                              onPressed: () async {
                                if (!await confirm(
                                      context,
                                      title: 'Delete #${c.name}?',
                                      message: 'Its messages are removed.',
                                    ) ||
                                    !context.mounted) {
                                  return;
                                }
                                await guard(
                                  context,
                                  () => repo.deleteChannel(spaceId, c.id),
                                );
                              },
                            )
                          : null,
                    ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class ChannelScreen extends ConsumerStatefulWidget {
  const ChannelScreen({
    super.key,
    required this.spaceId,
    required this.channelId,
  });
  final String spaceId;
  final String channelId;

  @override
  ConsumerState<ChannelScreen> createState() => _ChannelScreenState();
}

class _ChannelScreenState extends ConsumerState<ChannelScreen> {
  final _input = TextEditingController();
  late final _messages = ref
      .read(spaceRepoProvider)
      .watchMessages(widget.spaceId, widget.channelId, limit: 100);

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    _input.clear();
    final ok = await guard(
      context,
      () => ref
          .read(spaceRepoProvider)
          .send(widget.spaceId, widget.channelId, text),
    );
    if (!ok && mounted && _input.text.isEmpty) _input.text = text;
  }

  void _actions(ChannelMessage message, bool canDelete) {
    final repo = ref.read(spaceRepoProvider);
    showModalBottomSheet<void>(
      context: context,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (final emoji in const ['❤️', '👍', '😂', '🔥', '👏'])
                  IconButton(
                    tooltip: 'React $emoji',
                    onPressed: () {
                      Navigator.pop(sheet);
                      guard(
                        context,
                        () => repo.react(
                          widget.spaceId,
                          widget.channelId,
                          message,
                          emoji,
                        ),
                      );
                    },
                    icon: Text(emoji, style: const TextStyle(fontSize: 26)),
                  ),
              ],
            ),
            ListTile(
              leading: const Icon(Icons.copy_rounded),
              title: const Text('Copy'),
              onTap: () {
                Navigator.pop(sheet);
                copyText(context, message.text);
              },
            ),
            if (canDelete)
              ListTile(
                leading: const Icon(Icons.delete_outline_rounded),
                title: const Text('Delete'),
                onTap: () {
                  Navigator.pop(sheet);
                  guard(
                    context,
                    () => repo.deleteMessage(
                      widget.spaceId,
                      widget.channelId,
                      message.id,
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = ref.watch(uidProvider);
    final admin =
        ref
            .watch(_spaceProvider(widget.spaceId))
            .valueOrNull
            ?.admins
            .contains(uid) ??
        false;
    final channel = ref
        .watch(_channelsProvider(widget.spaceId))
        .valueOrNull
        ?.where((c) => c.id == widget.channelId)
        .firstOrNull;
    final canSend = channel != null && (!channel.announcement || admin);

    return Scaffold(
      appBar: AppBar(
        leading: const BackOrHome(),
        title: Text(channel == null ? 'Channel' : '# ${channel.name}'),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<ChannelMessage>>(
              stream: _messages,
              builder: (context, snap) {
                if (snap.hasError) {
                  return EmptyState(
                    icon: Icons.lock_outline_rounded,
                    title: 'Could not load',
                    message: friendlyError(snap.error!),
                  );
                }
                final items = snap.data;
                if (items == null) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (items.isEmpty) {
                  return const EmptyState(
                    icon: Icons.tag_rounded,
                    title: 'Nothing here yet',
                    message: 'Be the first to post.',
                  );
                }
                return ListView.builder(
                  reverse: true,
                  itemCount: items.length,
                  // Keeps a long press on its own message when a new one
                  // shifts the list.
                  findChildIndexCallback: (key) {
                    final i = items.indexWhere((m) => ValueKey(m.id) == key);
                    return i < 0 ? null : i;
                  },
                  itemBuilder: (context, i) {
                    final m = items[i];
                    final counts = <String, int>{};
                    for (final e in m.reactions.values) {
                      counts[e] = (counts[e] ?? 0) + 1;
                    }
                    return Centered(
                      key: ValueKey(m.id),
                      child: WithProfile(
                        id: m.senderId,
                        builder: (context, p) => ListTile(
                          leading: Avatar(
                            name: p?.displayName ?? '',
                            mediaId: p?.avatarId,
                            size: 38,
                          ),
                          title: Text(
                            '${p?.displayName ?? '…'} · ${timeAgo(m.createdAt)}',
                            style: context.type.bodySmall,
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(m.text, style: context.type.bodyLarge),
                              if (counts.isNotEmpty)
                                Text(
                                  [
                                    for (final e in counts.entries)
                                      '${e.key} ${e.value}',
                                  ].join('  '),
                                ),
                            ],
                          ),
                          onLongPress: () =>
                              _actions(m, admin || m.senderId == uid),
                          trailing: IconButton(
                            tooltip: 'Message options',
                            icon: const Icon(Icons.more_horiz_rounded),
                            onPressed: () =>
                                _actions(m, admin || m.senderId == uid),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(Space4.m),
              child: canSend
                  ? TextField(
                      controller: _input,
                      maxLength: 4000,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: 'Message #${channel.name}',
                        counterText: '',
                        suffixIcon: IconButton(
                          tooltip: 'Send',
                          icon: const Icon(Icons.send_rounded),
                          onPressed: _send,
                        ),
                      ),
                    )
                  : Text(
                      channel == null ? '' : 'Only admins can post here.',
                      style: context.type.bodySmall,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
