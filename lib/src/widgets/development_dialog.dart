import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import '../theme/pigeon_colors.dart';
import '../theme/pigeon_spacing.dart';

class DevelopmentDialog extends StatelessWidget {
  final String featureName;
  final IconData? icon;
  final Color? color;

  const DevelopmentDialog({
    super.key,
    required this.featureName,
    this.icon,
    this.color,
  });

  static void show(BuildContext context, String featureName, {IconData? icon, Color? color}) {
    showDialog(
      context: context,
      builder: (ctx) => DevelopmentDialog(featureName: featureName, icon: icon, color: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dark = PigeonColors.isDark(context);
    final dialogIcon = icon ?? Icons.handyman_rounded;
    final dialogColor = color ?? PigeonColors.primaryBlue(context);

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
                  ? PigeonColors.darkBgSurface.withValues(alpha: 0.90)
                  : PigeonColors.lightGlassFillHeavy,
              borderRadius: BorderRadius.circular(PigeonSpacing.radiusLg),
              border: Border.all(color: PigeonColors.glassBorder(context)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: dialogColor.withValues(alpha: 0.12),
                    border: Border.all(color: dialogColor.withValues(alpha: 0.3)),
                  ),
                  child: Icon(dialogIcon, color: dialogColor, size: 30),
                ),
                const Gap(20),
                Text(
                  featureName,
                  style: GoogleFonts.outfit(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: PigeonColors.textPrimary(context),
                  ),
                  textAlign: TextAlign.center,
                ),
                const Gap(12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        PigeonColors.primaryBlue(context).withValues(alpha: 0.15),
                        PigeonColors.accentPink(context).withValues(alpha: 0.10),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: PigeonColors.primaryBlue(context).withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    '🚧  Under Development',
                    style: GoogleFonts.dmSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: PigeonColors.primaryBlue(context),
                    ),
                  ),
                ),
                const Gap(16),
                Text(
                  'This feature is currently under active development and will be available in a future update. Stay tuned!',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    color: PigeonColors.textSecondary(context),
                    height: 1.5,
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
                          'Got it',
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
