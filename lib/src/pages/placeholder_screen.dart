import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/pigeon_colors.dart';

/// PIGEON Placeholder Screen — for tabs that aren't built yet (Theme-Aware)
class PlaceholderScreen extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color? accentColor;

  const PlaceholderScreen({
    super.key,
    required this.title,
    required this.icon,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final accent = accentColor ?? PigeonColors.primaryBlue(context);
    return Scaffold(
      backgroundColor: PigeonColors.bgBase(context),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.2,
            colors: [
              accent.withValues(alpha: 0.06),
              PigeonColors.bgBase(context),
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accent.withValues(alpha: 0.12),
                  border: Border.all(color: accent.withValues(alpha: 0.3)),
                ),
                child: Icon(icon, size: 34, color: accent),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                style: GoogleFonts.outfit(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: PigeonColors.textPrimary(context),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Coming soon',
                style: GoogleFonts.dmSans(
                  fontSize: 14,
                  color: PigeonColors.textTertiary(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
