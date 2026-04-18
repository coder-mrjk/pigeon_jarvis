import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import '../../theme/pigeon_colors.dart';
import '../../theme/pigeon_spacing.dart';
import '../../services/firebase_auth_service.dart';
import '../../services/user_service.dart';
import '../../state/chat_providers.dart';
import '../../widgets/avatar_widget.dart';
import '../../widgets/glass/glass_card.dart';
import '../../models/user_model.dart';
import '../../models/community_model.dart';

/// PIGEON™ — Search Screen with Username & Email Search (Theme-Aware)
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen>
    with SingleTickerProviderStateMixin {
  final _searchController = TextEditingController();
  Timer? _searchDebounce;
  List<PigeonUser> _searchResults = [];
  List<Community> _communityResults = [];
  bool _isSearching = false;
  bool _hasSearched = false;

  late TabController _tabController;
  final _tabs = const ['All', 'Users', 'Communities'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchDebounce?.cancel();
    _tabController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    if (_searchDebounce?.isActive ?? false) _searchDebounce?.cancel();
    final query = _searchController.text.trim();

    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
        _hasSearched = false;
        _isSearching = false;
      });
      return;
    }

    setState(() => _isSearching = true);

    _searchDebounce = Timer(const Duration(milliseconds: 400), () async {
      await _performSearch(query);
    });
  }

  Future<void> _performSearch(String query) async {
    try {
      final userService = ref.read(userServiceProvider);
      final currentUser = ref.read(firebaseAuthProvider).currentUser;
      List<PigeonUser> results = [];

      // Search by username
      final usernameResults = await userService.searchUsersByUsername(
          query.replaceAll('@', '').toLowerCase());
      results.addAll(usernameResults);

      // If looks like email, also search by email
      if (query.contains('@') || query.contains('.')) {
        final emailResults = await userService.searchUsersByEmail(query);
        for (final user in emailResults) {
          if (!results.any((r) => r.id == user.id)) {
            results.add(user);
          }
        }
      }

      // Exact email match
      if (query.contains('@') && query.contains('.')) {
        final userId = await userService.getUserIdByEmail(query);
        if (userId != null && !results.any((r) => r.id == userId)) {
          final user = await userService.getUser(userId);
          if (user != null) results.insert(0, user);
        }
      }

      // Remove current user from results
      if (currentUser != null) {
        results.removeWhere((u) => u.id == currentUser.uid);
      }

      // Search communities (public + private visible in search)
      final communityResults = await ref.read(firestoreServiceProvider).searchAllCommunities(query);

      if (mounted) {
        setState(() {
          _searchResults = results;
          _communityResults = communityResults;
          _isSearching = false;
          _hasSearched = true;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSearching = false;
          _hasSearched = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = PigeonColors.isDark(context);

    return Scaffold(
      backgroundColor: PigeonColors.bgBase(context),
      body: Container(
        decoration: BoxDecoration(
          color: PigeonColors.bgBase(context),
          gradient: RadialGradient(
            center: const Alignment(0, -0.8),
            radius: 1.5,
            colors: [
              PigeonColors.primaryBlue(context)
                  .withValues(alpha: dark ? 0.05 : 0.09),
              PigeonColors.bgBase(context),
            ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  const Gap(12),

              // App bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Text(
                      'SEARCH',
                      style: GoogleFonts.outfit(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: PigeonColors.textPrimary(context),
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(),

              const Gap(16),

              // Search input
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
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
                        border: Border.all(
                            color: PigeonColors.glassBorder(context), width: 0.5),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.search_rounded,
                              color: PigeonColors.textTertiary(context), size: 22),
                          const Gap(10),
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              style: GoogleFonts.dmSans(
                                fontSize: 15,
                                color: PigeonColors.textPrimary(context),
                              ),
                              decoration: InputDecoration(
                                hintText: 'Search by @username or email...',
                                hintStyle: GoogleFonts.dmSans(
                                  fontSize: 15,
                                  color: PigeonColors.textTertiary(context),
                                ),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                          if (_isSearching)
                            SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: PigeonColors.primaryBlue(context),
                              ),
                            )
                          else if (_searchController.text.isNotEmpty)
                            GestureDetector(
                              onTap: () {
                                _searchController.clear();
                              },
                              child: Icon(Icons.close_rounded,
                                  color: PigeonColors.textTertiary(context), size: 20),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ).animate(delay: 100.ms).fadeIn(),

              const Gap(16),

              // Tabs
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  height: 36,
                  child: TabBar(
                    controller: _tabController,
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    labelColor: PigeonColors.primaryBlue(context),
                    unselectedLabelColor: PigeonColors.textTertiary(context),
                    labelStyle: GoogleFonts.dmSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                    indicator: BoxDecoration(
                      color: PigeonColors.primaryBlue(context).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    dividerColor: Colors.transparent,
                    tabs: _tabs
                        .map((tab) => Tab(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                child: Text(tab),
                              ),
                            ))
                        .toList(),
                  ),
                ),
              ).animate(delay: 150.ms).fadeIn(),

              const Gap(12),

              // Results
              Expanded(
                child: _buildSearchContent(context),
              ),
            ],
          ),
              // PIGEON Overlay Watermark
              Positioned.fill(
                child: IgnorePointer(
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
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchContent(BuildContext context) {
    if (!_hasSearched) return _buildSuggestions(context);
    if (_isSearching) return const Center(child: CircularProgressIndicator());

    final hasUsers = _searchResults.isNotEmpty;
    final hasCommunities = _communityResults.isNotEmpty;

    if (!hasUsers && !hasCommunities) {
      return Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            width: 64, height: 64,
            decoration: BoxDecoration(shape: BoxShape.circle, color: PigeonColors.textTertiary(context).withValues(alpha: 0.12)),
            child: Icon(Icons.search_off_rounded, color: PigeonColors.textTertiary(context), size: 28),
          ),
          const Gap(12),
          Text('No results found', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600, color: PigeonColors.textPrimary(context))),
          const Gap(4),
          Text('Try a different username, email or community name', style: GoogleFonts.dmSans(fontSize: 13, color: PigeonColors.textTertiary(context))),
        ]),
      );
    }

    final currentUser = ref.read(firebaseAuthProvider).currentUser;

    return TabBarView(
      controller: _tabController,
      children: [
        // Tab 0: All
        _buildCombinedResults(context, currentUser),
        // Tab 1: Users only
        _buildUserResults(context, currentUser),
        // Tab 2: Communities only
        _buildCommunityResults(context, currentUser),
      ],
    );
  }

  Widget _buildCombinedResults(BuildContext context, currentUser) {
    return ListView(padding: const EdgeInsets.symmetric(horizontal: 16), children: [
      if (_searchResults.isNotEmpty) ..._buildUserItems(context, currentUser),
      if (_communityResults.isNotEmpty) ..._buildCommunityItems(context, currentUser),
    ]);
  }

  Widget _buildUserResults(BuildContext context, currentUser) {
    if (_searchResults.isEmpty) {
      return Center(child: Text('No users found', style: GoogleFonts.dmSans(color: PigeonColors.textTertiary(context))));
    }
    return ListView(padding: const EdgeInsets.symmetric(horizontal: 16), children: _buildUserItems(context, currentUser));
  }

  Widget _buildCommunityResults(BuildContext context, currentUser) {
    if (_communityResults.isEmpty) {
      return Center(child: Text('No communities found', style: GoogleFonts.dmSans(color: PigeonColors.textTertiary(context))));
    }
    return ListView(padding: const EdgeInsets.symmetric(horizontal: 16), children: _buildCommunityItems(context, currentUser));
  }

  List<Widget> _buildUserItems(BuildContext context, currentUser) {
    return _searchResults.asMap().entries.map((entry) {
      final index = entry.key;
      final user = entry.value;
      final isFollowing = currentUser != null && user.isFollowedBy(currentUser.uid);
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: GlassCard(
          padding: EdgeInsets.zero,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: AvatarWidget(
              displayName: user.displayName,
              userId: user.id,
              avatarValue: user.avatarValue,
              size: 48,
              showOnlineIndicator: true,
              isOnline: user.isCurrentlyOnline,
            ),
            title: Row(children: [
              Flexible(child: Text(user.displayName, style: GoogleFonts.dmSans(fontSize: 15, fontWeight: FontWeight.w600, color: PigeonColors.textPrimary(context)), overflow: TextOverflow.ellipsis)),
              if (isFollowing) ...[const Gap(6), Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: PigeonColors.primaryBlue(context).withValues(alpha: 0.12), borderRadius: BorderRadius.circular(4)), child: Text('Following', style: GoogleFonts.dmSans(fontSize: 9, fontWeight: FontWeight.w600, color: PigeonColors.primaryBlue(context))))],
              if (user.isPrivate) ...[const Gap(6), Icon(Icons.lock_rounded, size: 12, color: PigeonColors.amber(context))],
            ]),
            subtitle: Text('@${user.username}', style: GoogleFonts.dmSans(fontSize: 13, color: PigeonColors.primaryBlue(context))),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              if (!isFollowing && currentUser != null)
                GestureDetector(
                  onTap: () async {
                    if (user.isPrivate) {
                      await ref.read(userServiceProvider).sendFollowRequest(currentUser.uid, user.id);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Follow request sent to ${user.displayName}'), backgroundColor: PigeonColors.green(context)));
                    } else {
                      await ref.read(userServiceProvider).followUser(currentUser.uid, user.id);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Now following ${user.displayName}!'), backgroundColor: PigeonColors.green(context)));
                      _performSearch(_searchController.text.trim());
                    }
                  },
                  child: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: PigeonColors.green(context).withValues(alpha: 0.12), shape: BoxShape.circle), child: Icon(Icons.person_add_rounded, size: 18, color: PigeonColors.green(context))),
                ),
              const Gap(6),
              GestureDetector(
                onTap: () async {
                  if (user.isPrivate && !isFollowing) {
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('Private account. Follow them first to message.'), backgroundColor: PigeonColors.amber(context)));
                    return;
                  }
                  if (currentUser != null) {
                    final chat = await ref.read(firestoreServiceProvider).createOrGetDirectChat(currentUser.uid, user.id);
                    if (!context.mounted) return;
                    context.push('/chat/${chat.id}');
                  }
                },
                child: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: PigeonColors.primaryBlue(context).withValues(alpha: 0.12), shape: BoxShape.circle), child: Icon(Icons.chat_bubble_outline_rounded, size: 18, color: PigeonColors.primaryBlue(context))),
              ),
            ]),
            onTap: () => context.push('/user/${user.id}'),
          ),
        ),
      ).animate(delay: Duration(milliseconds: 50 * index)).fadeIn().slideX(begin: 0.05);
    }).toList();
  }

  List<Widget> _buildCommunityItems(BuildContext context, currentUser) {
    return _communityResults.asMap().entries.map((entry) {
      final index = entry.key;
      final community = entry.value;
      final uid = currentUser?.uid ?? '';
      final isMember = community.members.contains(uid);
      final hasPending = community.joinRequests.contains(uid);
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: GlassCard(
          padding: EdgeInsets.zero,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            leading: Container(
              width: 48, height: 48,
              decoration: BoxDecoration(
                gradient: PigeonColors.primaryGradient(context),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(child: Text(community.avatarEmoji, style: const TextStyle(fontSize: 24))),
            ),
            title: Row(children: [
              Flexible(child: Text(community.communityName, style: GoogleFonts.dmSans(fontSize: 15, fontWeight: FontWeight.w600, color: PigeonColors.textPrimary(context)), overflow: TextOverflow.ellipsis)),
              const Gap(6),
              Icon(community.isPublic ? Icons.public_rounded : Icons.lock_rounded, size: 13, color: community.isPublic ? PigeonColors.green(context) : PigeonColors.amber(context)),
            ]),
            subtitle: Text('${community.memberCount} member${community.memberCount == 1 ? '' : 's'} • ${community.isPublic ? 'Public' : 'Private'}',
              style: GoogleFonts.dmSans(fontSize: 12, color: PigeonColors.textTertiary(context))),
            trailing: isMember
                ? GestureDetector(
                    onTap: () => context.push('/community/${community.id}'),
                    child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(gradient: PigeonColors.primaryGradient(context), borderRadius: BorderRadius.circular(8)),
                      child: Text('Open', style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white))),
                  )
                : hasPending
                    ? Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(color: PigeonColors.amber(context).withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8), border: Border.all(color: PigeonColors.amber(context).withValues(alpha: 0.3))),
                        child: Text('Pending', style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w600, color: PigeonColors.amber(context))))
                    : GestureDetector(
                        onTap: currentUser == null ? null : () async {
                          if (community.isPublic) {
                            // Public: send invitation (or direct join if creator)
                            await ref.read(firestoreServiceProvider).requestJoinCommunity(community.id, uid);
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Joined ${community.communityName}! 🎉'), backgroundColor: PigeonColors.green(context)));
                          } else {
                            // Private: send join request
                            await ref.read(firestoreServiceProvider).requestJoinCommunity(community.id, uid);
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Join request sent to ${community.communityName} admins.'), backgroundColor: PigeonColors.amber(context)));
                          }
                          _performSearch(_searchController.text.trim());
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            gradient: community.isPublic ? PigeonColors.primaryGradient(context) : null,
                            color: community.isPublic ? null : PigeonColors.amber(context).withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                            border: community.isPublic ? null : Border.all(color: PigeonColors.amber(context).withValues(alpha: 0.3)),
                          ),
                          child: Text(
                            community.isPublic ? 'Join' : 'Request',
                            style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w600,
                              color: community.isPublic ? Colors.white : PigeonColors.amber(context)),
                          ),
                        ),
                      ),
            onTap: isMember ? () => context.push('/community/${community.id}') : null,
          ),
        ),
      ).animate(delay: Duration(milliseconds: 50 * index)).fadeIn();
    }).toList();
  }

  Widget _buildSuggestions(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        const Gap(16),
        Text(
          'SUGGESTED ACTIONS',
          style: GoogleFonts.dmSans(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: PigeonColors.textTertiary(context),
            letterSpacing: 1.5,
          ),
        ),
        const Gap(12),
        _buildSuggestionTile(
          context,
          icon: Icons.auto_awesome_rounded,
          title: 'Ask JARVIS',
          subtitle: 'AI assistant at your service',
          color: PigeonColors.aiCyan(context),
          onTap: () => context.go('/ai'),
        ),
        _buildSuggestionTile(
          context,
          icon: Icons.group_add_rounded,
          title: 'Discover Communities',
          subtitle: 'Join groups and communities',
          color: PigeonColors.violet(context),
          onTap: () => context.go('/communities'),
        ),
        _buildSuggestionTile(
          context,
          icon: Icons.person_add_rounded,
          title: 'Add Contact',
          subtitle: 'Search by username or email',
          color: PigeonColors.green(context),
          onTap: () {
            _searchController.text = '@';
          },
        ),
      ].animate(interval: 50.ms).fadeIn().slideY(begin: 0.05),
    );
  }

  Widget _buildSuggestionTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GlassCard(
        padding: EdgeInsets.zero,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withValues(alpha: 0.25)),
            ),
            child: Icon(icon, size: 22, color: color),
          ),
          title: Text(
            title,
            style: GoogleFonts.dmSans(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: PigeonColors.textPrimary(context),
            ),
          ),
          subtitle: Text(
            subtitle,
            style: GoogleFonts.dmSans(
              fontSize: 12,
              color: PigeonColors.textSecondary(context),
            ),
          ),
          trailing: Icon(Icons.arrow_forward_ios_rounded,
              size: 14, color: PigeonColors.textTertiary(context)),
          onTap: onTap,
        ),
      ),
    );
  }
}
