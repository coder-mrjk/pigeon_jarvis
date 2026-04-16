import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/pigeon_colors.dart';

/// PIGEON™ — What's New Dialog
/// Shows a premium changelog/feature tour after login when the version changes.
/// © 2025–2026 Jaikarthick T. S. | KarthiX Labs. All Rights Reserved.
class WhatsNewDialog {
  static const String _currentVersion = 'PV-2.5 Fantail';
  static const String _prefsKey = 'lastSeenAppVersion';

  /// Check if the dialog should be shown, and show it if needed.
  static Future<void> showIfNeeded(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final lastSeen = prefs.getString(_prefsKey);
    if (lastSeen == _currentVersion) return;

    // Mark as seen immediately to avoid duplicate shows
    await prefs.setString(_prefsKey, _currentVersion);

    if (!context.mounted) return;
    _show(context);
  }

  /// Force-show the dialog (e.g., from About screen).
  static void show(BuildContext context) => _show(context);

  static void _show(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'WhatsNew',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 400),
      transitionBuilder: (context, a1, a2, child) {
        return Transform.scale(
          scale: Curves.easeOutBack.transform(a1.value),
          child: FadeTransition(opacity: a1, child: child),
        );
      },
      pageBuilder: (context, _, __) => const _WhatsNewContent(),
    );
  }
}

class _WhatsNewContent extends StatelessWidget {
  const _WhatsNewContent();

  @override
  Widget build(BuildContext context) {
    final dark = PigeonColors.isDark(context);
    final size = MediaQuery.of(context).size;

    return Center(
      child: Container(
        width: size.width * 0.88,
        constraints: BoxConstraints(maxWidth: 420, maxHeight: size.height * 0.78),
        decoration: BoxDecoration(
          color: dark
              ? const Color(0xFF1A1A2E).withValues(alpha: 0.97)
              : Colors.white.withValues(alpha: 0.97),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: PigeonColors.glassBorder(context),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: PigeonColors.primaryBlue(context).withValues(alpha: 0.2),
              blurRadius: 40,
              spreadRadius: 5,
            ),
            BoxShadow(
              color: PigeonColors.accentPink(context).withValues(alpha: 0.1),
              blurRadius: 60,
              spreadRadius: 10,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Material(
              color: Colors.transparent,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ─── Header ────────────────
                  _buildHeader(context, dark),
                  // ─── Scrollable Content ────────────────
                  Flexible(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                      child: Column(
                        children: [
                          const Gap(8),
                          ..._features.asMap().entries.map((e) =>
                              _buildFeatureItem(context, e.value, e.key)),
                          const Gap(16),
                          _buildBirdBreedBadge(context, dark),
                          const Gap(8),
                        ],
                      ),
                    ),
                  ),
                  // ─── Footer Button ────────────────
                  _buildFooter(context),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool dark) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            PigeonColors.primaryBlue(context).withValues(alpha: dark ? 0.12 : 0.15),
            PigeonColors.accentPink(context).withValues(alpha: dark ? 0.06 : 0.08),
            Colors.transparent,
          ],
        ),
      ),
      child: Column(
        children: [
          // Icon row: sparkle + version badge
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: PigeonColors.primaryGradient(context),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: PigeonColors.primaryBlue(context).withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 24),
              ).animate().scale(duration: 500.ms, curve: Curves.elasticOut),
              const Gap(14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShaderMask(
                      shaderCallback: (bounds) =>
                          PigeonColors.primaryGradient(context).createShader(bounds),
                      child: Text(
                        "What's New",
                        style: GoogleFonts.outfit(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const Gap(2),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: PigeonColors.primaryBlue(context).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: PigeonColors.primaryBlue(context).withValues(alpha: 0.25),
                        ),
                      ),
                      child: Text(
                        'PV-2.5 Fantail',
                        style: GoogleFonts.dmMono(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: PigeonColors.primaryBlue(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: PigeonColors.glassFill(context),
                    border: Border.all(color: PigeonColors.glassBorder(context)),
                  ),
                  child: Icon(Icons.close_rounded,
                      size: 18, color: PigeonColors.textTertiary(context)),
                ),
              ),
            ],
          ),
          const Gap(12),
          Text(
            'Here\'s everything new in this update. We\'ve been busy making PIGEON™ even better for you! 🕊️',
            style: GoogleFonts.dmSans(
              fontSize: 13,
              color: PigeonColors.textSecondary(context),
              height: 1.4,
            ),
          ).animate(delay: 100.ms).fadeIn(),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(BuildContext context, _Feature feature, int index) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: feature.color.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: feature.color.withValues(alpha: 0.15),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: feature.color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: feature.color.withValues(alpha: 0.3)),
              ),
              child: Icon(feature.icon, color: feature.color, size: 20),
            ),
            const Gap(12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          feature.title,
                          style: GoogleFonts.outfit(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: PigeonColors.textPrimary(context),
                          ),
                        ),
                      ),
                      if (feature.isNew)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [feature.color, feature.color.withValues(alpha: 0.7)],
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'NEW',
                            style: GoogleFonts.dmMono(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const Gap(4),
                  Text(
                    feature.description,
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      color: PigeonColors.textSecondary(context),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ).animate(delay: Duration(milliseconds: 80 * index)).fadeIn().slideX(begin: 0.05);
  }

  Widget _buildBirdBreedBadge(BuildContext context, bool dark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: PigeonColors.glassFill(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: PigeonColors.glassBorder(context)),
      ),
      child: Row(
        children: [
          Text('🕊️', style: const TextStyle(fontSize: 28)),
          const Gap(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Why "Fantail"?',
                  style: GoogleFonts.outfit(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: PigeonColors.textPrimary(context),
                  ),
                ),
                const Gap(2),
                Text(
                  'Each PIGEON™ version is named after a real pigeon breed. The Fantail pigeon is known for its beautiful, fan-shaped tail — symbolizing elegance and grace.',
                  style: GoogleFonts.dmSans(
                    fontSize: 11,
                    color: PigeonColors.textTertiary(context),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate(delay: 600.ms).fadeIn();
  }

  Widget _buildFooter(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              width: double.infinity,
              height: 50,
              decoration: BoxDecoration(
                gradient: PigeonColors.primaryGradient(context),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: PigeonColors.primaryBlue(context).withValues(alpha: 0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Got it! Let\'s go',
                      style: GoogleFonts.dmSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const Gap(8),
                    const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 18),
                  ],
                ),
              ),
            ),
          ).animate(delay: 400.ms).fadeIn().slideY(begin: 0.1),
        ],
      ),
    );
  }
}

/// Feature model for the changelog
class _Feature {
  final IconData icon;
  final String title;
  final String description;
  final Color color;
  final bool isNew;

  const _Feature({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
    this.isNew = true,
  });
}

/// Current version features — update these with each release
const _features = <_Feature>[
  _Feature(
    icon: Icons.new_releases_rounded,
    title: 'Pigeon Breed Versioning',
    description: 'Each version is now named after a real pigeon breed! PV-2.5 Fantail — the elegant fan-tailed pigeon.',
    color: Color(0xFF5B9CF5),
  ),
  _Feature(
    icon: Icons.feedback_rounded,
    title: 'Direct Feedback Chat',
    description: 'Bug reports and feedback are now sent directly to the developer as in-app messages. Get personal responses!',
    color: Color(0xFFF48FB1),
  ),
  _Feature(
    icon: Icons.download_rounded,
    title: 'Download App Section',
    description: 'Download PIGEON™ for Android directly from the app. iOS, Windows, Mac & Linux coming soon!',
    color: Color(0xFF66BB6A),
  ),
  _Feature(
    icon: Icons.auto_awesome_rounded,
    title: 'What\'s New Dialog',
    description: 'You\'re looking at it! A professional changelog that shows after every update.',
    color: Color(0xFF9D4EFF),
  ),
  _Feature(
    icon: Icons.public_rounded,
    title: 'Global Reach',
    description: 'PIGEON™ is now positioned as the world\'s most intelligent messenger — built in India, made for everyone.',
    color: Color(0xFF4DD0E1),
  ),
  _Feature(
    icon: Icons.tips_and_updates_rounded,
    title: 'Enhanced User Guide',
    description: 'More pro tips, keyboard shortcuts, and did-you-know facts added to the in-app guide.',
    color: Color(0xFFFFB74D),
  ),
];
