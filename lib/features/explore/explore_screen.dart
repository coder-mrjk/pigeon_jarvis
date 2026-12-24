import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../home/post_card.dart';

/// Find people by username, and browse public posts.
class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  Timer? _debounce;
  Future<List<Profile>>? _results;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _search(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      setState(() {
        _results = query.trim().isEmpty
            ? null
            : ref.read(userRepoProvider).search(query);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final blocked = ref.watch(blockedProvider).valueOrNull ?? const {};
    return Scaffold(
      appBar: AppBar(
        leading: const BackOrHome(),
        title: TextField(
          autofocus: false,
          onChanged: _search,
          decoration: const InputDecoration(
            hintText: 'Search by username',
            prefixIcon: Icon(Icons.search_rounded),
            isDense: true,
          ),
        ),
      ),
      body: _results != null
          ? FutureBuilder<List<Profile>>(
              future: _results,
              builder: (context, snap) {
                if (snap.hasError) {
                  return EmptyState(
                    icon: Icons.cloud_off_rounded,
                    title: 'Search failed',
                    message: friendlyError(snap.error!),
                  );
                }
                final people = snap.data;
                if (people == null) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (people.isEmpty) {
                  return const EmptyState(
                    icon: Icons.person_search_rounded,
                    title: 'No one found',
                    message: 'Check the spelling of the username.',
                  );
                }
                return Centered(
                  child: ListView(
                    children: [
                      for (final p in people)
                        if (!blocked.contains(p.id))
                          ListTile(
                            leading: Avatar(
                              name: p.displayName,
                              mediaId: p.avatarId,
                            ),
                            title: Text(p.displayName),
                            subtitle: Text('@${p.username}'),
                            onTap: () => context.push('/u/${p.id}'),
                          ),
                    ],
                  ),
                );
              },
            )
          : RefreshIndicator(
              onRefresh: () => ref.refresh(exploreProvider.future),
              child: AsyncView(
                value: ref.watch(exploreProvider),
                onRetry: () => ref.invalidate(exploreProvider),
                builder: (posts) {
                  final shown = posts
                      .where((p) => !blocked.contains(p.authorId))
                      .toList();
                  if (shown.isEmpty) {
                    return const EmptyState(
                      icon: Icons.explore_outlined,
                      title: 'Nothing to explore yet',
                      message: 'Public posts from everyone appear here.',
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.all(Space4.m),
                    itemCount: shown.length,
                    itemBuilder: (context, i) => Centered(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: Space4.m),
                        child: PostCard(
                          key: ValueKey(shown[i].id),
                          post: shown[i],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
