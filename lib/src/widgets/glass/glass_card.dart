import 'dart:ui';
import 'package:flutter/material.dart';
import '../../theme/pigeon_colors.dart';
import '../../theme/pigeon_spacing.dart';

/// PIGEON Glass Card — Base glass surface component
///
/// Translucent panel with backdrop blur, subtle border rim light,
/// and ambient shadow. Theme-aware per SKILL.md.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;
  final double blurSigma;
  final Color? fillColor;
  final Color? borderColor;
  final double borderWidth;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.borderRadius = PigeonSpacing.radiusLg,
    this.blurSigma = 28,
    this.fillColor,
    this.borderColor,
    this.borderWidth = 1,
  });

  @override
  Widget build(BuildContext context) {
    final dark = PigeonColors.isDark(context);
    final fill = fillColor ?? PigeonColors.glassFill(context);
    final border = borderColor ?? PigeonColors.glassBorder(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(color: border, width: borderWidth),
            boxShadow: [
              // Ambient shadow
              BoxShadow(
                color: dark
                    ? Colors.black.withValues(alpha: 0.50)
                    : PigeonColors.lightPrimaryBlue.withValues(alpha: 0.12),
                blurRadius: 32,
                offset: const Offset(0, 8),
              ),
              // Pink accent glow (subtle)
              BoxShadow(
                color: dark
                    ? Colors.transparent
                    : PigeonColors.lightAccentPink.withValues(alpha: 0.06),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}
