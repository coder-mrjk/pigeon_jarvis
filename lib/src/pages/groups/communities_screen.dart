import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import '../../services/mock_data.dart';
import '../../theme/pigeon_colors.dart';
import '../../theme/pigeon_spacing.dart';

/// PIGEON™ — Communities Screen (Theme-Aware)
class CommunitiesScreen extends StatelessWidget {
  const CommunitiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final communities = MockData.communities;
    final dark = PigeonColors.isDark(context);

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

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Discover public communities to join conversations about topics you care about.',
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    color: PigeonColors.textSecondary(context),
                  ),
                ),
              ).animate(delay: 100.ms).fadeIn(),

              const Gap(16),

              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  itemCount: communities.length,
                  itemBuilder: (context, index) {
                    final community = communities[index];
                    return _buildCommunityCard(context, community)
                        .animate(delay: (200 + index * 50).ms)
                        .fadeIn()
                        .slideY(begin: 0.05, end: 0);
                  },
                ),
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
          padding: const EdgeInsets.fromLTRB(12, 12, 20, 12),
          child: Row(
            children: [
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 20,
                  color: PigeonColors.textPrimary(context),
                ),
              ),
              Text(
                'Explore Communities',
                style: GoogleFonts.outfit(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: PigeonColors.textPrimary(context),
                ),
              ).animate().fadeIn(duration: 300.ms),
              const Spacer(),
              _buildAppBarAction(context, Icons.search_rounded),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBarAction(BuildContext context, IconData icon) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: PigeonColors.glassFill(context),
        shape: BoxShape.circle,
        border: Border.all(
            color: PigeonColors.glassBorder(context), width: 0.5),
      ),
      child: Icon(icon, color: PigeonColors.textSecondary(context), size: 22),
    );
  }

  Widget _buildCommunityCard(BuildContext context, dynamic community) {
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
          onTap: () {},
          borderRadius: BorderRadius.circular(PigeonSpacing.radiusXl),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: PigeonColors.violet(context)
                            .withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: PigeonColors.violet(context)
                                .withValues(alpha: 0.20)),
                      ),
                      child: Center(
                        child: Text(
                          community.avatarEmoji,
                          style: const TextStyle(fontSize: 28),
                        ),
                      ),
                    ),
                    const Gap(16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  community.communityName,
                                  style: GoogleFonts.outfit(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color:
                                        PigeonColors.textPrimary(context),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const Gap(4),
                              if (community.isPublic)
                                Icon(Icons.verified_rounded,
                                    color: PigeonColors.accentPink(context),
                                    size: 16),
                            ],
                          ),
                          const Gap(4),
                          Text(
                            '${community.memberCount} members',
                            style: GoogleFonts.dmSans(
                              fontSize: 13,
                              color: PigeonColors.primaryBlue(context),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Gap(12),
                Text(
                  community.description,
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    color: PigeonColors.textSecondary(context),
                  ),
                ),
                const Gap(16),
                SizedBox(
                  width: double.infinity,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: PigeonColors.primaryGradient(context),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: PigeonColors.primaryBlue(context)
                              .withValues(alpha: 0.25),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {},
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Center(
                            child: Text(
                              'Join Community',
                              style: GoogleFonts.dmSans(
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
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
}
