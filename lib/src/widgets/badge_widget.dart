import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/pigeon_colors.dart';

/// PIGEON™ — Badge Widget per SKILL.md (Theme-Aware)
class BadgeWidget extends StatelessWidget {
  final String label;
  final String emoji;
  final Color accentColor;

  const BadgeWidget({
    super.key,
    required this.label,
    required this.emoji,
    required this.accentColor,
  });

  /// Factory constructors for common badge types
  static BadgeWidget verified() => const BadgeWidget(
        label: 'Verified',
        emoji: '✓',
        accentColor: PigeonColors.lightPrimaryBlue,
      );

  static BadgeWidget earlyAdopter() => const BadgeWidget(
        label: 'Early Adopter',
        emoji: '🚀',
        accentColor: PigeonColors.warningAmber,
      );

  static BadgeWidget powerUser() => const BadgeWidget(
        label: 'Power User',
        emoji: '⚡',
        accentColor: PigeonColors.lightViolet,
      );

  static BadgeWidget aiExpert() => const BadgeWidget(
        label: 'AI Expert',
        emoji: '🤖',
        accentColor: PigeonColors.lightAccentPink,
      );

  static BadgeWidget moderator() => const BadgeWidget(
        label: 'Moderator',
        emoji: '🛡️',
        accentColor: PigeonColors.onlineGreen,
      );

  static BadgeWidget? fromString(String badge) {
    switch (badge) {
      case 'verified':
        return BadgeWidget.verified();
      case 'early_adopter':
        return BadgeWidget.earlyAdopter();
      case 'power_user':
        return BadgeWidget.powerUser();
      case 'ai_expert':
        return BadgeWidget.aiExpert();
      case 'moderator':
        return BadgeWidget.moderator();
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.40),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 12)),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.dmSans(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: accentColor,
            ),
          ),
        ],
      ),
    );
  }
}
