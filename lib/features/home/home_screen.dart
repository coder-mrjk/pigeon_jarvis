import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import 'compose.dart';
import 'post_card.dart';

/// The social feed: stories and notes on top, then posts.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref
      ..invalidate(commentCountProvider)
      ..invalidate(storiesProvider)
      ..invalidate(feedProvider);
    await ref.read(feedProvider.future);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feed = ref.watch(feedProvider);
    final unread =
        ref
            .watch(notificationsProvider)
            .valueOrNull
            ?.where((n) => !n.read)
            .length ??
        0;
    final requests = ref.watch(requestsProvider).valueOrNull?.length ?? 0;

    return Scaffold(
      // The header lines up with the feed column on wide screens.
      appBar: AppBar(
        titleSpacing: 0,
        title: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Padding(
              padding: const EdgeInsets.only(left: Space4.l, right: Space4.xs),
              child: Row(
                children: [
                  ShaderMask(
                    shaderCallback: (r) => LinearGradient(
                      colors: [context.tokens.blue, context.tokens.pink],
                    ).createShader(r),
                    child: Text(
                      'PIGEON',
                      style: context.type.headlineSmall?.copyWith(
                        color: Colors.white,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Explore',
                    icon: const Icon(Icons.search_rounded),
                    onPressed: () => context.push('/explore'),
                  ),
                  IconButton(
                    tooltip: 'Activity',
                    onPressed: () => context.push('/activity'),
                    icon: Badge(
                      isLabelVisible: unread + requests > 0,
                      label: Text('${unread + requests}'),
                      backgroundColor: Tokens.badge,
                      textColor: Colors.white,
                      child: const Icon(Icons.favorite_border_rounded),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Create',
                    icon: const Icon(Icons.add_box_outlined),
                    onPressed: () => showCreateSheet(context),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () => _refresh(ref),
        child: AsyncView(
          value: feed,
          onRetry: () => _refresh(ref),
          builder: (posts) => ListView.builder(
            padding: const EdgeInsets.only(bottom: 100),
            itemCount: posts.length + 2,
            itemBuilder: (context, i) {
              if (i == 0) return const Centered(child: _Stories());
              if (i == posts.length + 1) {
                return posts.isEmpty
                    ? EmptyState(
                        icon: Icons.dynamic_feed_rounded,
                        title: 'Your feed is quiet',
                        message:
                            'Follow people, or share the first post yourself.',
                        actionLabel: 'Explore people',
                        onAction: () => context.push('/explore'),
                      )
                    : Padding(
                        padding: const EdgeInsets.all(Space4.xl),
                        child: Text(
                          'You are all caught up',
                          textAlign: TextAlign.center,
                          style: context.type.bodySmall,
                        ),
                      );
              }
              return Centered(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Space4.m,
                    0,
                    Space4.m,
                    Space4.m,
                  ),
                  child: PostCard(
                    key: ValueKey(posts[i - 1].id),
                    post: posts[i - 1],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Stories extends ConsumerWidget {
  const _Stories();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider);
    final stories = ref.watch(storiesProvider).valueOrNull ?? const <Story>[];
    final following =
        ref.watch(followedIdsProvider).valueOrNull ?? const <String>[];
    final uid = ref.watch(uidProvider);
    final byAuthor = <String, List<Story>>{};
    for (final s in stories) {
      (byAuthor[s.authorId] ??= []).add(s);
    }
    // People with a story first, then people who only left a note.
    final others = following.toList()
      ..sort(
        (a, b) =>
            (byAuthor.containsKey(b) ? 1 : 0) -
            (byAuthor.containsKey(a) ? 1 : 0),
      );

    return SizedBox(
      height: 124,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: Space4.s),
        children: [
          _Bubble(
            name: 'You',
            avatarId: me?.avatarId,
            fallback: me?.displayName ?? '',
            note: me?.activeNote ?? '',
            ring: byAuthor.containsKey(uid),
            showAdd: true,
            onTap: () => byAuthor.containsKey(uid)
                ? _view(context, byAuthor[uid]!)
                : showCreateSheet(context, story: true),
            onLongPress: () => showCreateSheet(context, story: true),
            onNote: () async {
              final note = await askText(
                context,
                title: 'Leave a note for 24 hours',
                initial: me?.activeNote ?? '',
                maxLength: 60,
              );
              if (note != null && context.mounted) {
                await guard(
                  context,
                  () => ref.read(userRepoProvider).setNote(note),
                );
              }
            },
          ),
          for (final id in others)
            WithProfile(
              id: id,
              builder: (context, p) {
                final mine = byAuthor[id];
                if (p == null || (mine == null && p.activeNote.isEmpty)) {
                  return const SizedBox.shrink();
                }
                return _Bubble(
                  name: p.username,
                  fallback: p.displayName,
                  avatarId: p.avatarId,
                  note: p.activeNote,
                  ring: mine != null,
                  onTap: () => mine != null
                      ? _view(context, mine)
                      : context.push('/u/$id'),
                );
              },
            ),
        ],
      ),
    );
  }

  void _view(BuildContext context, List<Story> stories) => showDialog<void>(
    context: context,
    builder: (_) => StoryViewer(stories: stories),
  );
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.name,
    required this.fallback,
    required this.avatarId,
    required this.note,
    required this.ring,
    required this.onTap,
    this.onLongPress,
    this.onNote,
    this.showAdd = false,
  });
  final String name;
  final String fallback;
  final String? avatarId;
  final String note;
  final bool ring;
  final bool showAdd;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onNote;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return SizedBox(
      width: 84,
      child: Column(
        children: [
          GestureDetector(
            onTap: onNote,
            child: Container(
              height: 24,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              alignment: Alignment.center,
              decoration: note.isEmpty && onNote == null
                  ? null
                  : BoxDecoration(
                      color: t.surfaceHigh,
                      borderRadius: BorderRadius.circular(12),
                    ),
              child: Text(
                note.isEmpty ? (onNote == null ? '' : '+ note') : note,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.type.bodySmall?.copyWith(
                  fontSize: 11,
                  color: t.text,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            onLongPress: onLongPress,
            child: Stack(
              children: [
                Avatar(
                  name: fallback,
                  mediaId: avatarId,
                  size: ring ? 56 : 64,
                  ring: ring,
                ),
                if (showAdd && !ring)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: CircleAvatar(
                      radius: 11,
                      backgroundColor: t.blue,
                      child: Icon(
                        Icons.add_rounded,
                        size: 16,
                        color: t.background,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.type.bodySmall,
          ),
        ],
      ),
    );
  }
}

/// Full-screen stories. Tap to advance, hold to pause.
class StoryViewer extends ConsumerStatefulWidget {
  const StoryViewer({super.key, required this.stories});
  final List<Story> stories;

  @override
  ConsumerState<StoryViewer> createState() => _StoryViewerState();
}

class _StoryViewerState extends ConsumerState<StoryViewer>
    with SingleTickerProviderStateMixin {
  late final _progress =
      AnimationController(vsync: this, duration: const Duration(seconds: 6))
        ..addStatusListener((s) {
          if (s == AnimationStatus.completed) _next();
        })
        ..forward();
  int _index = 0;

  void _next() {
    if (_index + 1 >= widget.stories.length) {
      Navigator.pop(context);
      return;
    }
    setState(() => _index++);
    _progress.forward(from: 0);
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final story = widget.stories[_index];
    final mine = story.authorId == ref.watch(uidProvider);
    return Dialog.fullscreen(
      backgroundColor: Colors.black,
      child: GestureDetector(
        onTap: _next,
        onLongPressStart: (_) => _progress.stop(),
        onLongPressEnd: (_) => _progress.forward(),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (story.mediaId != null)
              MediaImage(
                key: ValueKey(story.mediaId),
                id: story.mediaId,
                fit: BoxFit.contain,
              )
            else
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: storyGradients[story.style % storyGradients.length],
                  ),
                ),
              ),
            // Text alone fills the middle; a caption sits under its photo.
            if (story.text.isNotEmpty)
              Align(
                alignment: story.mediaId == null
                    ? Alignment.center
                    : const Alignment(0, 0.82),
                child: Semantics(
                  container: true,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Space4.l,
                      vertical: Space4.m,
                    ),
                    margin: const EdgeInsets.all(Space4.xl),
                    decoration: story.mediaId == null
                        ? null
                        : BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(Radii.m),
                          ),
                    child: Text(
                      story.text,
                      textAlign: TextAlign.center,
                      style: story.mediaId == null
                          ? context.type.headlineSmall?.copyWith(
                              color: Colors.white,
                            )
                          : context.type.bodyLarge?.copyWith(
                              color: Colors.white,
                            ),
                    ),
                  ),
                ),
              ),
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(Space4.s),
                    child: AnimatedBuilder(
                      animation: _progress,
                      builder: (context, _) => Row(
                        children: [
                          for (var i = 0; i < widget.stories.length; i++)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 2,
                                ),
                                child: ExcludeSemantics(
                                  child: LinearProgressIndicator(
                                    minHeight: 3,
                                    color: Colors.white,
                                    backgroundColor: Colors.white30,
                                    value: i < _index
                                        ? 1
                                        : i == _index
                                        ? _progress.value
                                        : 0,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  WithProfile(
                    id: story.authorId,
                    builder: (context, p) => Semantics(
                      container: true,
                      child: ListTile(
                        leading: Avatar(
                          name: p?.displayName ?? '',
                          mediaId: p?.avatarId,
                          size: 36,
                        ),
                        title: Text(
                          p?.displayName ?? '',
                          style: const TextStyle(color: Colors.white),
                        ),
                        subtitle: Text(
                          timeAgo(story.createdAt),
                          style: const TextStyle(color: Colors.white70),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (mine)
                              IconButton(
                                tooltip: 'Delete story',
                                color: Colors.white,
                                icon: const Icon(Icons.delete_outline_rounded),
                                onPressed: () async {
                                  _progress.stop();
                                  if (await guard(
                                        context,
                                        () => ref
                                            .read(postRepoProvider)
                                            .deleteStory(story),
                                      ) &&
                                      context.mounted) {
                                    ref.invalidate(storiesProvider);
                                    Navigator.pop(context);
                                  }
                                },
                              ),
                            CloseButton(
                              color: Colors.white,
                              onPressed: () => Navigator.pop(context),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
