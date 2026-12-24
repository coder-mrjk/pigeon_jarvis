import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../data/user_repo.dart';
import '../chat/composer.dart';
import '../home/post_card.dart';

final _countsProvider = FutureProvider.autoDispose.family<(int, int), String>((
  ref,
  id,
) async {
  ref.watch(followingProvider);
  final social = ref.watch(socialRepoProvider);
  return (await social.followerCount(id), await social.followingCount(id));
});

final _postsProvider = FutureProvider.autoDispose
    .family<List<Post>, (String, bool)>(
      (ref, args) =>
          ref.watch(postRepoProvider).byAuthor(args.$1, isFollower: args.$2),
    );

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key, this.userId});

  /// Null shows your own profile (the "You" tab).
  final String? userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uid = ref.watch(uidProvider);
    final id = userId ?? uid;
    final mine = id == uid;
    final follow = ref
        .watch(followingProvider)
        .valueOrNull
        ?.where((f) => f.target == id)
        .firstOrNull;
    final blocked =
        ref.watch(blockedProvider).valueOrNull?.contains(id) ?? false;

    return Scaffold(
      appBar: AppBar(
        leading: userId == null ? null : const BackOrHome(),
        title: Text(mine ? 'You' : 'Profile'),
        actions: [
          if (mine)
            IconButton(
              tooltip: 'Settings',
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => context.push('/settings'),
            )
          else
            PopupMenuButton<String>(
              tooltip: 'More',
              onSelected: (action) => guard(context, () async {
                final social = ref.read(socialRepoProvider);
                if (action == 'block') {
                  blocked ? await social.unblock(id) : await social.block(id);
                } else {
                  final reason = await askText(
                    context,
                    title: 'Report this account',
                    hint: 'What is wrong?',
                    action: 'Report',
                    maxLength: 300,
                    maxLines: 4,
                  );
                  if (reason != null && reason.isNotEmpty) {
                    await social.report('user', id, reason);
                  }
                }
              }),
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'block',
                  child: Text(blocked ? 'Unblock' : 'Block'),
                ),
                const PopupMenuItem(value: 'report', child: Text('Report')),
              ],
            ),
        ],
      ),
      body: AsyncView(
        value: ref.watch(profileProvider(id)),
        builder: (profile) {
          if (profile == null) {
            return const EmptyState(
              icon: Icons.person_off_outlined,
              title: 'Account not found',
              message: 'It may have been deleted.',
            );
          }
          final canSee =
              mine || !profile.isPrivate || (follow?.accepted ?? false);
          return Centered(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                Space4.m,
                Space4.s,
                Space4.m,
                110,
              ),
              children: [
                _Header(
                  profile: profile,
                  mine: mine,
                  follow: follow,
                  blocked: blocked,
                ),
                const SizedBox(height: Space4.l),
                if (blocked)
                  const EmptyState(
                    icon: Icons.block_rounded,
                    title: 'Blocked',
                    message: 'You blocked this account.',
                  )
                else if (!canSee)
                  const EmptyState(
                    icon: Icons.lock_outline_rounded,
                    title: 'This account is private',
                    message: 'Follow to see their posts.',
                  )
                else
                  AsyncView(
                    value: ref.watch(
                      _postsProvider((id, follow?.accepted ?? false)),
                    ),
                    builder: (posts) => posts.isEmpty
                        ? const EmptyState(
                            icon: Icons.photo_camera_back_outlined,
                            title: 'No posts yet',
                            message: 'Posts will show up here.',
                          )
                        : Column(
                            children: [
                              for (final p in posts)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: Space4.m,
                                  ),
                                  child: PostCard(key: ValueKey(p.id), post: p),
                                ),
                            ],
                          ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({
    required this.profile,
    required this.mine,
    required this.follow,
    required this.blocked,
  });
  final Profile profile;
  final bool mine;
  final Follow? follow;
  final bool blocked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final counts = ref.watch(_countsProvider(profile.id)).valueOrNull;
    final social = ref.read(socialRepoProvider);

    Widget stat(String label, int? value, String list) => Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(Radii.s),
        onTap: () => context.push('/u/${profile.id}/$list'),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Space4.s),
          child: Column(
            children: [
              Text('${value ?? '–'}', style: context.type.titleLarge),
              Text(label, style: context.type.bodySmall),
            ],
          ),
        ),
      ),
    );

    return Glass(
      radius: Radii.l,
      padding: const EdgeInsets.all(Space4.xl),
      child: Column(
        children: [
          Avatar(
            name: profile.displayName,
            mediaId: profile.avatarId,
            size: 96,
            ring: true,
          ),
          const SizedBox(height: Space4.m),
          Text(
            profile.displayName,
            style: context.type.headlineSmall,
            textAlign: TextAlign.center,
          ),
          Text('@${profile.username}', style: context.type.bodySmall),
          if (profile.bio.isNotEmpty) ...[
            const SizedBox(height: Space4.m),
            Text(profile.bio, textAlign: TextAlign.center),
          ],
          const SizedBox(height: Space4.l),
          Row(
            children: [
              stat('Followers', counts?.$1, 'followers'),
              stat('Following', counts?.$2, 'following'),
            ],
          ),
          const SizedBox(height: Space4.l),
          if (mine)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => context.push('/edit-profile'),
                child: const Text('Edit profile'),
              ),
            )
          else if (!blocked)
            Row(
              children: [
                Expanded(
                  child: follow == null
                      ? FilledButton(
                          onPressed: () =>
                              guard(context, () => social.follow(profile)),
                          child: Text(
                            profile.isPrivate ? 'Request to follow' : 'Follow',
                          ),
                        )
                      : OutlinedButton(
                          onPressed: () =>
                              guard(context, () => social.unfollow(profile.id)),
                          child: Text(
                            follow!.accepted ? 'Unfollow' : 'Requested',
                          ),
                        ),
                ),
                const SizedBox(width: Space4.m),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => guard(context, () async {
                      final me = ref.read(meProvider);
                      if (me == null) return;
                      final id = await ref
                          .read(chatRepoProvider)
                          .openDirect(me, profile);
                      if (context.mounted) await context.push('/chat/$id');
                    }),
                    child: const Text('Message'),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class PeopleScreen extends ConsumerStatefulWidget {
  const PeopleScreen({
    super.key,
    required this.userId,
    required this.followers,
  });
  final String userId;
  final bool followers;

  @override
  ConsumerState<PeopleScreen> createState() => _PeopleScreenState();
}

class _PeopleScreenState extends ConsumerState<PeopleScreen> {
  late Future<List<String>> _ids = _load();

  Future<List<String>> _load() {
    final social = ref.read(socialRepoProvider);
    return widget.followers
        ? social.followers(widget.userId)
        : social.following(widget.userId);
  }

  @override
  Widget build(BuildContext context) {
    final mine = widget.userId == ref.watch(uidProvider);
    return Scaffold(
      appBar: AppBar(
        leading: const BackOrHome(),
        title: Text(widget.followers ? 'Followers' : 'Following'),
      ),
      body: FutureBuilder<List<String>>(
        future: _ids,
        builder: (context, snap) {
          if (snap.hasError) {
            return EmptyState(
              icon: Icons.cloud_off_rounded,
              title: 'Could not load',
              message: friendlyError(snap.error!),
            );
          }
          final ids = snap.data;
          if (ids == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (ids.isEmpty) {
            return const EmptyState(
              icon: Icons.group_outlined,
              title: 'No one yet',
              message: 'This list is empty.',
            );
          }
          return Centered(
            child: ListView(
              children: [
                for (final id in ids)
                  WithProfile(
                    id: id,
                    builder: (context, p) => ListTile(
                      leading: Avatar(
                        name: p?.displayName ?? '',
                        mediaId: p?.avatarId,
                      ),
                      title: Text(p?.displayName ?? '…'),
                      subtitle: Text('@${p?.username ?? ''}'),
                      onTap: () => context.push('/u/$id'),
                      trailing: mine
                          ? TextButton(
                              onPressed: () => guard(context, () async {
                                final social = ref.read(socialRepoProvider);
                                widget.followers
                                    ? await social.removeFollower(id)
                                    : await social.unfollow(id);
                                setState(() => _ids = _load());
                              }),
                              child: Text(
                                widget.followers ? 'Remove' : 'Unfollow',
                              ),
                            )
                          : null,
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final Profile? _original = ref.read(meProvider);
  late final _name = TextEditingController(text: _original?.displayName);
  late final _username = TextEditingController(text: _original?.username);
  late final _bio = TextEditingController(text: _original?.bio);
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _username.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _changePhoto() async {
    await guard(context, () async {
      final photo = await pickPhoto(ImageSource.gallery);
      if (photo == null) return;
      setState(() => _busy = true);
      final id = await ref
          .read(mediaRepoProvider)
          .uploadPublic(photo.bytes, photo.contentType);
      await ref.read(userRepoProvider).update(avatarId: id);
    });
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _save() async {
    final original = _original;
    if (original == null || !_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final ok = await guard(context, () async {
      final users = ref.read(userRepoProvider);
      final handle = _username.text.trim();
      if (handle != original.username) {
        await users.changeUsername(original.username, handle);
      }
      await users.update(displayName: _name.text.trim(), bio: _bio.text.trim());
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(meProvider);
    return Scaffold(
      appBar: AppBar(
        leading: const BackOrHome(),
        title: const Text('Edit profile'),
      ),
      body: Centered(
        maxWidth: 480,
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(Space4.xl),
            children: [
              Center(
                child: Avatar(
                  name: me?.displayName ?? '',
                  mediaId: me?.avatarId,
                  size: 104,
                ),
              ),
              TextButton(
                onPressed: _busy ? null : _changePhoto,
                child: const Text('Change photo'),
              ),
              const SizedBox(height: Space4.l),
              TextFormField(
                controller: _name,
                maxLength: 50,
                decoration: const InputDecoration(labelText: 'Display name'),
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? 'Enter your name' : null,
              ),
              const SizedBox(height: Space4.s),
              TextFormField(
                controller: _username,
                maxLength: 20,
                decoration: const InputDecoration(
                  labelText: 'Username',
                  prefixText: '@',
                ),
                validator: (v) => usernamePattern.hasMatch((v ?? '').trim())
                    ? null
                    : '3-20 characters: a-z, 0-9 and _',
              ),
              const SizedBox(height: Space4.s),
              TextFormField(
                controller: _bio,
                maxLength: 300,
                maxLines: 4,
                minLines: 2,
                decoration: const InputDecoration(labelText: 'Bio'),
              ),
              const SizedBox(height: Space4.l),
              FilledButton(
                onPressed: _busy ? null : _save,
                child: Text(_busy ? 'Saving…' : 'Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Search field plus results; used for new chats and adding members.
class PeoplePicker extends ConsumerStatefulWidget {
  const PeoplePicker({
    super.key,
    required this.onTap,
    this.selected = const {},
    this.exclude = const {},
    this.selectable = false,
  });
  final ValueChanged<Profile> onTap;
  final Set<String> selected;
  final Set<String> exclude;
  final bool selectable;

  @override
  ConsumerState<PeoplePicker> createState() => _PeoplePickerState();
}

class _PeoplePickerState extends ConsumerState<PeoplePicker> {
  late Future<List<Profile>> _results = ref
      .read(userRepoProvider)
      .suggestions();

  @override
  Widget build(BuildContext context) {
    final uid = ref.watch(uidProvider);
    final blocked = ref.watch(blockedProvider).valueOrNull ?? const {};
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(Space4.l),
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'Search by username',
              prefixIcon: Icon(Icons.search_rounded),
            ),
            onChanged: (q) => setState(() {
              final users = ref.read(userRepoProvider);
              _results = q.trim().isEmpty
                  ? users.suggestions()
                  : users.search(q);
            }),
          ),
        ),
        Expanded(
          child: FutureBuilder<List<Profile>>(
            future: _results,
            builder: (context, snap) {
              if (snap.hasError) {
                return EmptyState(
                  icon: Icons.cloud_off_rounded,
                  title: 'Could not search',
                  message: friendlyError(snap.error!),
                );
              }
              final people = snap.data
                  ?.where(
                    (p) =>
                        p.id != uid &&
                        !widget.exclude.contains(p.id) &&
                        !blocked.contains(p.id),
                  )
                  .toList();
              if (people == null) {
                return const Center(child: CircularProgressIndicator());
              }
              if (people.isEmpty) {
                return const EmptyState(
                  icon: Icons.person_search_rounded,
                  title: 'No one found',
                  message: 'Try another username.',
                );
              }
              return ListView(
                padding: const EdgeInsets.only(bottom: 90),
                children: [
                  for (final p in people)
                    ListTile(
                      leading: Avatar(name: p.displayName, mediaId: p.avatarId),
                      title: Text(p.displayName),
                      subtitle: Text('@${p.username}'),
                      trailing: widget.selectable
                          ? Icon(
                              widget.selected.contains(p.id)
                                  ? Icons.check_circle_rounded
                                  : Icons.circle_outlined,
                              color: context.tokens.blue,
                            )
                          : null,
                      onTap: () => widget.onTap(p),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

Future<Profile?> pickPerson(
  BuildContext context, {
  Set<String> exclude = const {},
}) => showModalBottomSheet<Profile>(
  context: context,
  isScrollControlled: true,
  builder: (context) => SizedBox(
    height: MediaQuery.sizeOf(context).height * 0.75,
    child: PeoplePicker(
      exclude: exclude,
      onTap: (p) => Navigator.pop(context, p),
    ),
  ),
);
