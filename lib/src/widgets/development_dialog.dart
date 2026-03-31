import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import '../theme/pigeon_colors.dart';
import '../theme/pigeon_spacing.dart';

class DevelopmentDialog extends StatelessWidget {
  final String featureName;

  const DevelopmentDialog({
    super.key,
    required this.featureName,
  });

  static void show(BuildContext context, String featureName) {
    showDialog(
      context: context,
      builder: (ctx) => DevelopmentDialog(featureName: featureName),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dark = PigeonColors.isDark(context);

    return Dialog(
      backgroundColor: Colors.transparent,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(PigeonSpacing.radiusLg),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: dark 
                  ? PigeonColors.darkBgSurface.withValues(alpha: 0.85)
                  : PigeonColors.lightGlassFillHeavy,
              borderRadius: BorderRadius.circular(PigeonSpacing.radiusLg),
              border: Border.all(color: PigeonColors.glassBorder(context)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: PigeonColors.primaryBlue(context).withValues(alpha: 0.12),
                  ),
                  child: Icon(Icons.handyman_rounded, color: PigeonColors.primaryBlue(context), size: 26),
                ),
                const Gap(16),
                Text(
                  'Under Development',
                  style: GoogleFonts.outfit(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: PigeonColors.textPrimary(context),
                  ),
                ),
                const Gap(8),
                Text(
                  'The "$featureName" feature is not yet fully implemented. Stay tuned for future updates!',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    color: PigeonColors.textSecondary(context),
                  ),
                ),
                const Gap(24),
                SizedBox(
                  width: double.infinity,
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        gradient: PigeonColors.primaryGradient(context),
                        borderRadius: BorderRadius.circular(PigeonSpacing.radiusMd),
                      ),
                      child: Center(
                        child: Text(
                          'Got It',
                          style: GoogleFonts.dmSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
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
