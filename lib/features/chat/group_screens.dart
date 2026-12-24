import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/crypto.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../profile/profile_screens.dart';
import 'composer.dart';

/// Start a direct chat, or select several people for a group.
class NewChatScreen extends ConsumerStatefulWidget {
  const NewChatScreen({super.key});

  @override
  ConsumerState<NewChatScreen> createState() => _NewChatScreenState();
}

class _NewChatScreenState extends ConsumerState<NewChatScreen> {
  final _selected = <String, Profile>{};
  bool _group = false;
  bool _busy = false;

  Future<void> _open(Future<String> Function() create) async {
    setState(() => _busy = true);
    await guard(context, () async {
      final id = await create();
      if (mounted) context.pushReplacement('/chat/$id');
    });
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _createGroup() async {
    final me = ref.read(meProvider);
    if (me == null || _selected.isEmpty) return;
    final name = await askText(
      context,
      title: 'Name the group',
      action: 'Create',
    );
    if (name == null || name.isEmpty || !mounted) return;
    await _open(
      () => ref.read(chatRepoProvider).createGroup(name, [
        me,
        ..._selected.values,
      ]),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: const BackOrHome(),
      title: Text(_group ? 'New group' : 'New chat'),
      actions: [
        TextButton(
          onPressed: () => setState(() {
            _group = !_group;
            _selected.clear();
          }),
          child: Text(_group ? 'Direct chat' : 'New group'),
        ),
      ],
      bottom: _busy
          ? const PreferredSize(
              preferredSize: Size.fromHeight(3),
              child: LinearProgressIndicator(),
            )
          : null,
    ),
    floatingActionButton: _group && _selected.isNotEmpty
        ? FloatingActionButton.extended(
            onPressed: _busy ? null : _createGroup,
            icon: const Icon(Icons.check_rounded),
            label: Text('Create (${_selected.length})'),
          )
        : null,
    body: Centered(
      child: PeoplePicker(
        selected: _selected.keys.toSet(),
        selectable: _group,
        onTap: (person) {
          if (_group) {
            setState(() {
              if (_selected.remove(person.id) == null) {
                _selected[person.id] = person;
              }
            });
            return;
          }
          final me = ref.read(meProvider);
          if (me == null || _busy) return;
          _open(() => ref.read(chatRepoProvider).openDirect(me, person));
        },
      ),
    ),
  );
}

/// Details for a chat: members, safety number and settings.
class ChatInfoScreen extends ConsumerWidget {
  const ChatInfoScreen({super.key, required this.chatId});
  final String chatId;

  Future<List<Profile>> _profiles(WidgetRef ref, List<String> ids) async {
    final users = ref.read(userRepoProvider);
    return (await Future.wait(ids.map(users.get))).nonNulls.toList();
  }

  static const _timers = {
    null: 'Off',
    3600: '1 hour',
    86400: '1 day',
    604800: '1 week',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uid = ref.watch(uidProvider);
    return Scaffold(
      appBar: AppBar(
        leading: const BackOrHome(),
        title: const Text('Chat details'),
      ),
      body: AsyncView(
        value: ref.watch(chatProvider(chatId)),
        builder: (chat) {
          if (chat == null || !chat.members.contains(uid)) {
            return const EmptyState(
              icon: Icons.forum_outlined,
              title: 'Chat unavailable',
              message: 'You are no longer a member.',
            );
          }
          final repo = ref.read(chatRepoProvider);
          final admin = chat.admins.contains(uid);
          return Centered(
            child: ListView(
              padding: const EdgeInsets.all(Space4.l),
              children: [
                if (chat.isGroup) ...[
                  Center(
                    child: Avatar(
                      name: chat.name,
                      mediaId: chat.avatarId,
                      group: true,
                      size: 88,
                    ),
                  ),
                  const SizedBox(height: Space4.m),
                  Text(
                    chat.name,
                    textAlign: TextAlign.center,
                    style: context.type.headlineSmall,
                  ),
                  if (admin)
                    TextButton(
                      onPressed: () => guard(context, () async {
                        final media = ref.read(mediaRepoProvider);
                        final photo = await pickPhoto(ImageSource.gallery);
                        if (photo == null) return;
                        await repo.setAvatar(
                          chat.id,
                          await media.uploadPublic(
                            photo.bytes,
                            photo.contentType,
                          ),
                        );
                      }),
                      child: const Text('Change photo'),
                    ),
                  if (admin)
                    TextButton(
                      onPressed: () async {
                        final name = await askText(
                          context,
                          title: 'Rename group',
                          initial: chat.name,
                        );
                        if (name != null &&
                            name.isNotEmpty &&
                            context.mounted) {
                          await guard(
                            context,
                            () => repo.rename(chat.id, name),
                          );
                        }
                      },
                      child: const Text('Rename'),
                    ),
                ],
                if (!chat.isGroup)
                  WithProfile(
                    id: chat.partnerOf(uid),
                    builder: (context, p) => InkWell(
                      borderRadius: BorderRadius.circular(Radii.l),
                      onTap: () => context.push('/u/${chat.partnerOf(uid)}'),
                      child: Padding(
                        padding: const EdgeInsets.all(Space4.l),
                        child: Column(
                          children: [
                            Avatar(
                              name: p?.displayName ?? '',
                              mediaId: p?.avatarId,
                              size: 88,
                            ),
                            const SizedBox(height: Space4.m),
                            Text(
                              p?.displayName ?? '…',
                              style: context.type.headlineSmall,
                              textAlign: TextAlign.center,
                            ),
                            Text(
                              '@${p?.username ?? ''}',
                              style: context.type.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                SwitchListTile(
                  title: const Text('Mute'),
                  value: chat.muted[uid] == true,
                  onChanged: (v) =>
                      guard(context, () => repo.setMuted(chat.id, v)),
                ),
                ListTile(
                  leading: const Icon(Icons.timer_outlined),
                  title: const Text('Disappearing messages'),
                  trailing: DropdownButton<int?>(
                    value: _timers.containsKey(chat.disappearSeconds)
                        ? chat.disappearSeconds
                        : null,
                    underline: const SizedBox.shrink(),
                    items: [
                      for (final e in _timers.entries)
                        DropdownMenuItem(value: e.key, child: Text(e.value)),
                    ],
                    onChanged: (v) =>
                        guard(context, () => repo.setDisappearing(chat.id, v)),
                  ),
                ),
                if (!chat.isGroup)
                  _SafetyNumber(partnerId: chat.partnerOf(uid)),
                if (chat.isGroup) ...[
                  Padding(
                    padding: const EdgeInsets.all(Space4.l),
                    child: Text(
                      '${chat.members.length} ${chat.members.length == 1 ? 'member' : 'members'}',
                      style: context.type.titleMedium,
                    ),
                  ),
                  if (admin)
                    ListTile(
                      leading: const Icon(Icons.person_add_alt_rounded),
                      title: const Text('Add member'),
                      onTap: () async {
                        final person = await pickPerson(
                          context,
                          exclude: chat.members.toSet(),
                        );
                        if (person == null || !context.mounted) return;
                        await guard(context, () async {
                          final current = await _profiles(ref, chat.members);
                          await repo.setMembers(chat, [...current, person]);
                          await ref
                              .read(socialRepoProvider)
                              .notify(
                                person.id,
                                'group_add',
                                targetId: chat.id,
                              );
                        });
                      },
                    ),
                  for (final id in chat.members)
                    WithProfile(
                      id: id,
                      builder: (context, p) => ListTile(
                        leading: Avatar(
                          name: p?.displayName ?? '',
                          mediaId: p?.avatarId,
                        ),
                        title: Text(p?.displayName ?? '…'),
                        subtitle: Text(
                          id == chat.ownerId
                              ? 'Owner'
                              : chat.admins.contains(id)
                              ? 'Admin'
                              : '@${p?.username ?? ''}',
                        ),
                        onTap: () => context.push('/u/$id'),
                        trailing: admin && id != uid && id != chat.ownerId
                            ? PopupMenuButton<String>(
                                tooltip: 'Member options',
                                onSelected: (action) =>
                                    guard(context, () async {
                                      if (action == 'admin') {
                                        await repo.setAdmin(
                                          chat,
                                          id,
                                          !chat.admins.contains(id),
                                        );
                                      } else {
                                        final rest = chat.members
                                            .where((m) => m != id)
                                            .toList();
                                        await repo.setMembers(
                                          chat,
                                          await _profiles(ref, rest),
                                        );
                                      }
                                    }),
                                itemBuilder: (_) => [
                                  PopupMenuItem(
                                    value: 'admin',
                                    child: Text(
                                      chat.admins.contains(id)
                                          ? 'Remove admin'
                                          : 'Make admin',
                                    ),
                                  ),
                                  const PopupMenuItem(
                                    value: 'remove',
                                    child: Text('Remove'),
                                  ),
                                ],
                              )
                            : null,
                      ),
                    ),
                ],
                const Divider(height: Space4.xxl),
                ListTile(
                  leading: const Icon(Icons.cleaning_services_outlined),
                  title: const Text('Clear messages for everyone'),
                  enabled: !chat.isGroup || admin,
                  onTap: () async {
                    if (!await confirm(
                          context,
                          title: 'Clear messages?',
                          message: 'This cannot be undone.',
                        ) ||
                        !context.mounted) {
                      return;
                    }
                    await guard(context, () => repo.clear(chat.id));
                  },
                ),
                if (chat.isGroup && uid != chat.ownerId)
                  ListTile(
                    leading: Icon(
                      Icons.logout_rounded,
                      color: context.tokens.danger,
                    ),
                    title: const Text('Leave group'),
                    onTap: () async {
                      if (!await confirm(
                            context,
                            title: 'Leave group?',
                            message: 'You will stop receiving messages.',
                            action: 'Leave',
                          ) ||
                          !context.mounted) {
                        return;
                      }
                      if (await guard(context, () => repo.leave(chat)) &&
                          context.mounted) {
                        context.go('/chats');
                      }
                    },
                  )
                else
                  ListTile(
                    leading: Icon(
                      Icons.delete_outline_rounded,
                      color: context.tokens.danger,
                    ),
                    title: Text(chat.isGroup ? 'Delete group' : 'Delete chat'),
                    onTap: () async {
                      if (!await confirm(
                            context,
                            title: 'Delete for everyone?',
                            message:
                                'All messages are removed. This cannot be undone.',
                          ) ||
                          !context.mounted) {
                        return;
                      }
                      if (await guard(
                            context,
                            () => repo.deleteChat(chat.id),
                          ) &&
                          context.mounted) {
                        context.go('/chats');
                      }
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

class _SafetyNumber extends ConsumerWidget {
  const _SafetyNumber({required this.partnerId});
  final String partnerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mine = ref.watch(sessionProvider).keys?.publicKey;
    final theirs = ref.watch(profileProvider(partnerId)).valueOrNull?.publicKey;
    if (mine == null || theirs == null) return const SizedBox.shrink();
    return ListTile(
      leading: const Icon(Icons.verified_user_outlined),
      title: const Text('Safety number'),
      subtitle: const Text(
        'Compare it in person to confirm the chat is private.',
      ),
      onTap: () async {
        final number = await PigeonCrypto.safetyNumber(mine, theirs);
        if (!context.mounted) return;
        await showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Safety number'),
            content: CopyableText(number, style: context.type.titleLarge),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
        );
      },
    );
  }
}
