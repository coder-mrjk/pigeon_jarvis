import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';
import '../../data/providers.dart';

final _likedProvider = StreamProvider.autoDispose.family<bool, String>(
  (ref, id) => ref.watch(postRepoProvider).watchLiked(id),
);
final _postProvider = StreamProvider.autoDispose.family<Post?, String>(
  (ref, id) => ref.watch(postRepoProvider).watch(id),
);
final commentCountProvider = FutureProvider.autoDispose.family<int, String>(
  (ref, id) => ref.watch(postRepoProvider).commentCount(id),
);

class PostCard extends ConsumerWidget {
  const PostCard({super.key, required this.post});
  final Post post;

  Future<void> _setLiked(BuildContext context, WidgetRef ref, bool liked) =>
      guard(context, () async {
        // Read both before awaiting: the card can scroll away meanwhile.
        final social = ref.read(socialRepoProvider);
        await ref.read(postRepoProvider).setLiked(post.id, liked);
        if (liked) {
          await social.notify(post.authorId, 'like', targetId: post.id);
        }
      });

  Future<void> _report(BuildContext context, WidgetRef ref) async {
    final reason = await askText(
      context,
      title: 'Report post',
      hint: 'What is wrong?',
      action: 'Report',
      maxLength: 300,
      maxLines: 4,
    );
    if (reason == null || reason.isEmpty || !context.mounted) return;
    await guard(context, () async {
      await ref.read(socialRepoProvider).report('post', post.id, reason);
      if (context.mounted) showMessage(context, 'Thanks. The report was sent.');
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final uid = ref.watch(uidProvider);
    // Live copy for the like counter; a deleted post disappears.
    final live = ref.watch(_postProvider(post.id));
    if (live.hasValue && live.value == null) return const SizedBox.shrink();
    final current = live.valueOrNull ?? post;
    final liked = ref.watch(_likedProvider(post.id)).valueOrNull ?? false;
    final comments = ref.watch(commentCountProvider(post.id)).valueOrNull ?? 0;

    return Card2(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WithProfile(
            id: post.authorId,
            builder: (context, author) => ListTile(
              contentPadding: const EdgeInsets.only(
                left: Space4.l,
                right: Space4.s,
              ),
              onTap: () => context.push('/u/${post.authorId}'),
              leading: Avatar(
                name: author?.displayName ?? '',
                mediaId: author?.avatarId,
              ),
              title: Text(
                author?.displayName ?? '…',
                style: context.type.titleMedium,
              ),
              subtitle: Text(
                '@${author?.username ?? ''} · ${timeAgo(post.createdAt)}${post.visibility == 'followers' ? ' · followers' : ''}',
                style: context.type.bodySmall,
              ),
              trailing: PopupMenuButton<String>(
                tooltip: 'Post options',
                onSelected: (action) async {
                  if (action == 'report') return _report(context, ref);
                  if (!await confirm(
                        context,
                        title: 'Delete post?',
                        message: 'This cannot be undone.',
                      ) ||
                      !context.mounted) {
                    return;
                  }
                  await guard(
                    context,
                    () => ref.read(postRepoProvider).delete(post),
                  );
                },
                itemBuilder: (_) => [
                  if (post.authorId == uid)
                    const PopupMenuItem(value: 'delete', child: Text('Delete'))
                  else
                    const PopupMenuItem(value: 'report', child: Text('Report')),
                ],
              ),
            ),
          ),
          if (current.text.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space4.l,
                0,
                Space4.l,
                Space4.m,
              ),
              child: SelectableText(
                current.text,
                style: context.type.bodyLarge,
              ),
            ),
          if (post.mediaId != null)
            GestureDetector(
              onDoubleTap: () {
                if (!liked) {
                  _setLiked(context, ref, true);
                }
              },
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 520),
                child: MediaImage(id: post.mediaId, width: double.infinity),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Space4.s,
              vertical: Space4.xs,
            ),
            child: Row(
              children: [
                TextButton.icon(
                  onPressed: () => _setLiked(context, ref, !liked),
                  icon: Icon(
                    liked
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: liked ? t.pink : t.textSoft,
                  ),
                  label: Text(
                    '${current.likeCount}',
                    semanticsLabel: '${current.likeCount} likes',
                    style: TextStyle(color: t.textSoft),
                  ),
                ),
                TextButton.icon(
                  onPressed: () async {
                    await showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      useRootNavigator: true,
                      builder: (_) => _Comments(post: post),
                    );
                    ref.invalidate(commentCountProvider(post.id));
                  },
                  icon: Icon(Icons.mode_comment_outlined, color: t.textSoft),
                  label: Text(
                    '$comments',
                    semanticsLabel: '$comments comments',
                    style: TextStyle(color: t.textSoft),
                  ),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Share',
                  onPressed: () => SharePlus.instance.share(
                    ShareParams(
                      text: current.text.isEmpty
                          ? 'A post on PIGEON'
                          : current.text,
                    ),
                  ),
                  icon: Icon(Icons.ios_share_rounded, color: t.textSoft),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Comments extends ConsumerStatefulWidget {
  const _Comments({required this.post});
  final Post post;

  @override
  ConsumerState<_Comments> createState() => _CommentsState();
}

class _CommentsState extends ConsumerState<_Comments> {
  final _input = TextEditingController();
  late final _stream = ref.read(postRepoProvider).watchComments(widget.post.id);

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    _input.clear();
    await guard(context, () async {
      await ref.read(postRepoProvider).comment(widget.post.id, text);
      await ref
          .read(socialRepoProvider)
          .notify(widget.post.authorId, 'comment', targetId: widget.post.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final uid = ref.watch(uidProvider);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.7,
        child: Column(
          children: [
            Text('Comments', style: context.type.titleMedium),
            Expanded(
              child: StreamBuilder<List<Comment>>(
                stream: _stream,
                builder: (context, snap) {
                  final items = snap.data;
                  if (items == null) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (items.isEmpty) {
                    return const EmptyState(
                      icon: Icons.mode_comment_outlined,
                      title: 'No comments yet',
                      message: 'Start the conversation.',
                    );
                  }
                  return ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (context, i) {
                      final c = items[i];
                      return WithProfile(
                        id: c.authorId,
                        builder: (context, p) => ListTile(
                          leading: Avatar(
                            name: p?.displayName ?? '',
                            mediaId: p?.avatarId,
                            size: 36,
                          ),
                          title: Text(
                            '${p?.displayName ?? '…'} · ${timeAgo(c.createdAt)}',
                            style: context.type.bodySmall,
                          ),
                          subtitle: Text(
                            c.text,
                            style: context.type.bodyMedium,
                          ),
                          trailing:
                              c.authorId == uid || widget.post.authorId == uid
                              ? IconButton(
                                  tooltip: 'Delete comment',
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                  ),
                                  onPressed: () => guard(
                                    context,
                                    () => ref
                                        .read(postRepoProvider)
                                        .deleteComment(widget.post.id, c.id),
                                  ),
                                )
                              : null,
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
                child: TextField(
                  controller: _input,
                  maxLength: 1000,
                  onSubmitted: (_) => _send(),
                  decoration: InputDecoration(
                    hintText: 'Add a comment',
                    counterText: '',
                    suffixIcon: IconButton(
                      tooltip: 'Post comment',
                      icon: const Icon(Icons.send_rounded),
                      onPressed: _send,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
