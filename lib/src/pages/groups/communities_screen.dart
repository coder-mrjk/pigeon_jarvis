import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import '../../models/community_model.dart';
import '../../services/firebase_auth_service.dart';
import '../../state/chat_providers.dart';
import '../../theme/pigeon_colors.dart';
import '../../theme/pigeon_spacing.dart';

/// PIGEON™ — Explore Communities Screen (Real Firestore, Theme-Aware)
class CommunitiesScreen extends ConsumerStatefulWidget {
  const CommunitiesScreen({super.key});

  @override
  ConsumerState<CommunitiesScreen> createState() => _CommunitiesScreenState();
}

class _CommunitiesScreenState extends ConsumerState<CommunitiesScreen> {
  final _searchController = TextEditingController();
  List<Community> _searchResults = [];
  bool _isSearching = false;
  bool _hasSearched = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _searchCommunities(String query) async {
    if (query.trim().isEmpty) {
      setState(() { _searchResults = []; _hasSearched = false; });
      return;
    }
    setState(() => _isSearching = true);
    final results = await ref.read(firestoreServiceProvider).searchAllCommunities(query);
    if (mounted) setState(() { _searchResults = results; _isSearching = false; _hasSearched = true; });
  }

  Future<void> _joinCommunity(Community community) async {
    final currentUser = ref.read(firebaseAuthProvider).currentUser;
    if (currentUser == null) return;
    final uid = currentUser.uid;

    if (community.members.contains(uid)) {
      context.push('/community/${community.id}');
      return;
    }

    await ref.read(firestoreServiceProvider).requestJoinCommunity(community.id, uid);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(community.isPublic
          ? 'Joined ${community.communityName}! 🎉'
          : 'Join request sent to ${community.communityName} admins. ⏳'),
      backgroundColor: community.isPublic ? PigeonColors.green(context) : PigeonColors.amber(context),
    ));
    setState(() {}); // refresh UI
  }

  @override
  Widget build(BuildContext context) {
    final dark = PigeonColors.isDark(context);
    final uid = ref.read(firebaseAuthProvider).currentUser?.uid ?? '';
    final communitiesAsync = ref.watch(userCommunitiesStreamProvider);

    return Scaffold(
      backgroundColor: PigeonColors.bgBase(context),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0.5, -0.5),
            radius: 1.5,
            colors: [
              PigeonColors.green(context).withValues(alpha: dark ? 0.04 : 0.08),
              PigeonColors.primaryBlue(context).withValues(alpha: dark ? 0.03 : 0.05),
              PigeonColors.bgBase(context),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildAppBar(context),

              // Search bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(PigeonSpacing.radiusXl),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                    child: Container(
                      height: 44,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: PigeonColors.glassFill(context),
                        borderRadius: BorderRadius.circular(PigeonSpacing.radiusXl),
                        border: Border.all(color: PigeonColors.glassBorder(context), width: 0.5),
                      ),
                      child: Row(children: [
                        Icon(Icons.search_rounded, color: PigeonColors.textTertiary(context), size: 20),
                        const Gap(8),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onChanged: (v) => _searchCommunities(v),
                            style: GoogleFonts.dmSans(fontSize: 14, color: PigeonColors.textPrimary(context)),
                            decoration: InputDecoration(
                              hintText: 'Search communities by name...',
                              hintStyle: GoogleFonts.dmSans(fontSize: 14, color: PigeonColors.textTertiary(context)),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                        if (_isSearching)
                          SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: PigeonColors.primaryBlue(context)))
                        else if (_searchController.text.isNotEmpty)
                          GestureDetector(
                            onTap: () { _searchController.clear(); setState(() { _searchResults = []; _hasSearched = false; }); },
                            child: Icon(Icons.close_rounded, color: PigeonColors.textTertiary(context), size: 18),
                          ),
                      ]),
                    ),
                  ),
                ),
              ).animate(delay: 100.ms).fadeIn(),

              // Body
              Expanded(
                child: _hasSearched
                    ? _buildSearchResults(context, uid)
                    : _buildDefaultView(context, uid, communitiesAsync),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.fromLTRB(4, 8, 16, 8),
          child: Row(children: [
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: PigeonColors.textPrimary(context)),
            ),
            Text(
              'Explore Communities',
              style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w700, color: PigeonColors.textPrimary(context)),
            ).animate().fadeIn(duration: 300.ms),
          ]),
        ),
      ),
    );
  }

  Widget _buildDefaultView(BuildContext context, String uid, AsyncValue<List<Community>> communitiesAsync) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      children: [
        // My Communities section
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Text('MY COMMUNITIES', style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w700, color: PigeonColors.textTertiary(context), letterSpacing: 1.5)),
        ),
        communitiesAsync.when(
          loading: () => const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator())),
          error: (e, _) => _buildEmptyState(context, '🏘️', 'No communities yet', 'Create or join communities!'),
          data: (communities) => communities.isEmpty
              ? _buildEmptyState(context, '🏘️', 'No communities yet', 'Create a community or search above to find one to join!')
              : Column(children: communities.map((c) =>
                  _buildCommunityCard(context, c, uid).animate().fadeIn().slideY(begin: 0.04, end: 0)).toList()),
        ),
        const Gap(12),
        // Hint
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: PigeonColors.primaryBlue(context).withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(PigeonSpacing.radiusLg),
            border: Border.all(color: PigeonColors.primaryBlue(context).withValues(alpha: 0.15)),
          ),
          child: Row(children: [
            Icon(Icons.info_outline_rounded, size: 16, color: PigeonColors.primaryBlue(context)),
            const Gap(10),
            Expanded(
              child: Text(
                'Search above to find and join public communities, or request to join private ones.',
                style: GoogleFonts.dmSans(fontSize: 13, color: PigeonColors.textSecondary(context)),
              ),
            ),
          ]),
        ),
        const Gap(80),
      ],
    );
  }

  Widget _buildSearchResults(BuildContext context, String uid) {
    if (_searchResults.isEmpty) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('🔍', style: TextStyle(fontSize: 48)),
          const Gap(12),
          Text('No communities found', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600, color: PigeonColors.textPrimary(context))),
          const Gap(4),
          Text('Try a different name', style: GoogleFonts.dmSans(fontSize: 13, color: PigeonColors.textTertiary(context))),
        ]),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        final community = _searchResults[index];
        return _buildCommunityCard(context, community, uid)
            .animate(delay: (50 * index).ms).fadeIn().slideY(begin: 0.04, end: 0);
      },
    );
  }

  Widget _buildCommunityCard(BuildContext context, Community community, String uid) {
    final isMember = community.members.contains(uid);
    final hasPending = community.joinRequests.contains(uid);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      decoration: BoxDecoration(
        color: PigeonColors.glassFill(context),
        borderRadius: BorderRadius.circular(PigeonSpacing.radiusXl),
        border: Border.all(color: PigeonColors.glassBorder(context)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isMember ? () => context.push('/community/${community.id}') : null,
          borderRadius: BorderRadius.circular(PigeonSpacing.radiusXl),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Container(
                    width: 56, height: 56,
                    decoration: BoxDecoration(
                      gradient: PigeonColors.primaryGradient(context),
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [BoxShadow(color: PigeonColors.primaryBlue(context).withValues(alpha: 0.2), blurRadius: 12)],
                    ),
                    child: Center(child: Text(community.avatarEmoji, style: const TextStyle(fontSize: 28))),
                  ),
                  const Gap(14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Flexible(
                          child: Text(
                            community.communityName,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.outfit(fontSize: 17, fontWeight: FontWeight.w700, color: PigeonColors.textPrimary(context)),
                          ),
                        ),
                        const Gap(6),
                        Icon(
                          community.isPublic ? Icons.public_rounded : Icons.lock_rounded,
                          size: 13,
                          color: community.isPublic ? PigeonColors.green(context) : PigeonColors.amber(context),
                        ),
                      ]),
                      const Gap(3),
                      Text(
                        '${community.memberCount} member${community.memberCount == 1 ? '' : 's'} · ${community.nestedGroupIds.length} group${community.nestedGroupIds.length == 1 ? '' : 's'}',
                        style: GoogleFonts.dmSans(fontSize: 12, color: PigeonColors.textTertiary(context)),
                      ),
                    ]),
                  ),
                  // Status badge
                  if (isMember)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: PigeonColors.primaryBlue(context).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('Member', style: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w700, color: PigeonColors.primaryBlue(context))),
                    ),
                ]),
                if (community.description.isNotEmpty) ...[
                  const Gap(10),
                  Text(
                    community.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.dmSans(fontSize: 13, color: PigeonColors.textSecondary(context)),
                  ),
                ],
                const Gap(14),
                // Action button
                SizedBox(
                  width: double.infinity,
                  child: GestureDetector(
                    onTap: () => isMember
                        ? context.push('/community/${community.id}')
                        : hasPending
                            ? null
                            : _joinCommunity(community),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      decoration: BoxDecoration(
                        gradient: isMember || !hasPending ? PigeonColors.primaryGradient(context) : null,
                        color: hasPending && !isMember ? PigeonColors.amber(context).withValues(alpha: 0.1) : null,
                        borderRadius: BorderRadius.circular(10),
                        border: hasPending && !isMember ? Border.all(color: PigeonColors.amber(context).withValues(alpha: 0.4)) : null,
                        boxShadow: !hasPending ? [BoxShadow(color: PigeonColors.primaryBlue(context).withValues(alpha: 0.2), blurRadius: 8, offset: const Offset(0, 2))] : null,
                      ),
                      child: Center(
                        child: Text(
                          isMember
                              ? 'Open Community →'
                              : hasPending
                                  ? '⏳ Request Pending'
                                  : community.isPublic
                                      ? 'Join Community'
                                      : 'Request to Join 🔒',
                          style: GoogleFonts.dmSans(
                            fontWeight: FontWeight.w600,
                            color: hasPending && !isMember ? PigeonColors.amber(context) : Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, String emoji, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(emoji, style: const TextStyle(fontSize: 48)),
        const Gap(12),
        Text(title, style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600, color: PigeonColors.textPrimary(context))),
        const Gap(6),
        Text(subtitle, textAlign: TextAlign.center, style: GoogleFonts.dmSans(fontSize: 13, color: PigeonColors.textSecondary(context))),
      ]),
    );
  }
}
