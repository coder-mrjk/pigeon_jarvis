import 'package:flutter/material.dart';

/// PIGEON™ Glass Design System — Color Tokens
/// Apple Tahoe Liquid Glassmorphism · Blue × Pink × Violet
/// PV-2.5 Fantail · Premium Edition
class PigeonColors {
  PigeonColors._();

  // ═══════════════════════════════════════════════════════════
  // LIGHT BACKGROUNDS — Rich sky blue, not white
  // ═══════════════════════════════════════════════════════════

  static const Color lightBgBase = Color(0xFFC8DEFF);
  static const Color lightBgSurface = Color(0xFFD6E8FF);
  static const Color lightBgElevated = Color(0xFFE4F0FF);
  static const Color lightBgPage = Color(0xFFB8D4F8);

  // ═══════════════════════════════════════════════════════════
  // DARK BACKGROUNDS — Deep navy blue
  // ═══════════════════════════════════════════════════════════

  static const Color darkBgBase = Color(0xFF0A0E1F);
  static const Color darkBgSurface = Color(0xFF0F1530);
  static const Color darkBgElevated = Color(0xFF141B3A);
  static const Color darkBgPage = Color(0xFF070C1A);

  // ═══════════════════════════════════════════════════════════
  // LIGHT GLASS FILLS
  // ═══════════════════════════════════════════════════════════

  static const Color lightGlassFill = Color(0x73FFFFFF); // 0.45
  static const Color lightGlassFillHeavy = Color(0x99FFFFFF); // 0.60
  static const Color lightGlassFillLight = Color(0x40FFFFFF); // 0.25
  static const Color lightGlassBorder = Color(0xCCFFFFFF); // 0.80
  static const Color lightGlassBorderSoft = Color(0x73FFFFFF); // 0.45
  static const Color lightGlassInnerRim = Color(0xE6FFFFFF); // 0.90
  static const Color lightGlassGlow = Color(0x99C8DCFF); // 0.60

  // ═══════════════════════════════════════════════════════════
  // DARK GLASS FILLS
  // ═══════════════════════════════════════════════════════════

  static const Color darkGlassFill = Color(0x0DFFFFFF); // 0.05
  static const Color darkGlassFillHeavy = Color(0x17FFFFFF); // 0.09
  static const Color darkGlassBorder = Color(0x1FFFFFFF); // 0.12
  static const Color darkGlassInnerRim = Color(0x24FFFFFF); // 0.14

  // ═══════════════════════════════════════════════════════════
  // ACCENT COLORS — LIGHT THEME
  // ═══════════════════════════════════════════════════════════

  static const Color lightPrimaryBlue = Color(0xFF2979FF);
  static const Color lightAccentPink = Color(0xFFE91E8C);
  static const Color lightViolet = Color(0xFF7B2FFF);
  static const Color lightAiCyan = Color(0xFF00C4EE);

  // ═══════════════════════════════════════════════════════════
  // ACCENT COLORS — DARK THEME
  // ═══════════════════════════════════════════════════════════

  static const Color darkPrimaryBlue = Color(0xFF4D94FF);
  static const Color darkAccentPink = Color(0xFFFF2D9B);
  static const Color darkViolet = Color(0xFF9D4EFF);
  static const Color darkAiCyan = Color(0xFF00D4FF);

  // ═══════════════════════════════════════════════════════════
  // SHARED ACCENTS (same in both themes)
  // ═══════════════════════════════════════════════════════════

  static const Color onlineGreen = Color(0xFF00C853);
  static const Color darkOnlineGreen = Color(0xFF00E676);
  static const Color warningAmber = Color(0xFFFF8F00);
  static const Color darkWarningAmber = Color(0xFFFFB300);
  static const Color dangerRed = Color(0xFFF44336);
  static const Color darkDangerRed = Color(0xFFFF4444);

  // ═══════════════════════════════════════════════════════════
  // TEXT — LIGHT THEME
  // ═══════════════════════════════════════════════════════════

  static const Color lightTextPrimary = Color(0xFF0D1B2A);
  static const Color lightTextSecondary = Color(0xA60D1B2A); // 0.65
  static const Color lightTextTertiary = Color(0x660D1B2A); // 0.40
  static const Color lightTextDisabled = Color(0x400D1B2A); // 0.25

  // ═══════════════════════════════════════════════════════════
  // TEXT — DARK THEME
  // ═══════════════════════════════════════════════════════════

  static const Color darkTextPrimary = Color(0xFFFFFFFF);
  static const Color darkTextSecondary = Color(0xB3FFFFFF); // 0.70
  static const Color darkTextTertiary = Color(0x66FFFFFF); // 0.40
  static const Color darkTextDisabled = Color(0x40FFFFFF); // 0.25

  // ═══════════════════════════════════════════════════════════
  // GRADIENT POOLS (for avatars)
  // ═══════════════════════════════════════════════════════════

  static const List<Color> avatarGradients = [
    lightPrimaryBlue,
    lightAccentPink,
    lightViolet,
    warningAmber,
    onlineGreen,
  ];

  // ═══════════════════════════════════════════════════════════
  // PREMIUM GRADIENT SETS — Instagram-tier visual luxury
  // ═══════════════════════════════════════════════════════════

  /// Instagram-style story ring gradient (blue → violet → pink → orange)
  static const List<Color> storyRingColors = [
    Color(0xFF405DE6), // Royal blue
    Color(0xFF5851DB), // Violet
    Color(0xFF833AB4), // Purple
    Color(0xFFC13584), // Magenta
    Color(0xFFE1306C), // Hot pink
    Color(0xFFFD1D1D), // Red
    Color(0xFFF56040), // Orange-red
    Color(0xFFF77737), // Orange
    Color(0xFFFCAF45), // Gold
    Color(0xFFFFDC80), // Light gold
  ];

  /// Aurora gradient — flowing blue-violet-pink for hero sections & banners
  static List<Color> auroraColors(BuildContext context) => [
    primaryBlue(context),
    violet(context),
    accentPink(context),
  ];

  /// Shimmer gradient — subtle loading animation
  static List<Color> shimmerColors(BuildContext context) => isDark(context)
      ? [
          const Color(0xFF1A1F35),
          const Color(0xFF252D4A),
          const Color(0xFF1A1F35),
        ]
      : [
          const Color(0xFFE8EFFF),
          const Color(0xFFF5F8FF),
          const Color(0xFFE8EFFF),
        ];

  /// Celebration gradient — for milestones, achievements, badges
  static LinearGradient celebrationGradient(BuildContext context) => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      const Color(0xFFFFD700), // Gold
      const Color(0xFFFF8C00), // Dark orange
      const Color(0xFFFF4500), // Orange-red
    ],
  );

  // ═══════════════════════════════════════════════════════════
  // THEME-AWARE HELPERS — call with context to get correct color
  // ═══════════════════════════════════════════════════════════

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  // Backgrounds
  static Color bgBase(BuildContext context) =>
      isDark(context) ? darkBgBase : lightBgBase;
  static Color bgSurface(BuildContext context) =>
      isDark(context) ? darkBgSurface : lightBgSurface;
  static Color bgElevated(BuildContext context) =>
      isDark(context) ? darkBgElevated : lightBgElevated;

  // Glass
  static Color glassFill(BuildContext context) =>
      isDark(context) ? darkGlassFill : lightGlassFill;
  static Color glassFillHeavy(BuildContext context) =>
      isDark(context) ? darkGlassFillHeavy : lightGlassFillHeavy;
  static Color glassBorder(BuildContext context) =>
      isDark(context) ? darkGlassBorder : lightGlassBorder;
  static Color glassInnerRim(BuildContext context) =>
      isDark(context) ? darkGlassInnerRim : lightGlassInnerRim;

  // Accents
  static Color primaryBlue(BuildContext context) =>
      isDark(context) ? darkPrimaryBlue : lightPrimaryBlue;
  static Color accentPink(BuildContext context) =>
      isDark(context) ? darkAccentPink : lightAccentPink;
  static Color violet(BuildContext context) =>
      isDark(context) ? darkViolet : lightViolet;
  static Color aiCyan(BuildContext context) =>
      isDark(context) ? darkAiCyan : lightAiCyan;
  static Color green(BuildContext context) =>
      isDark(context) ? darkOnlineGreen : onlineGreen;
  static Color amber(BuildContext context) =>
      isDark(context) ? darkWarningAmber : warningAmber;
  static Color red(BuildContext context) =>
      isDark(context) ? darkDangerRed : dangerRed;

  // Text
  static Color textPrimary(BuildContext context) =>
      isDark(context) ? darkTextPrimary : lightTextPrimary;
  static Color textSecondary(BuildContext context) =>
      isDark(context) ? darkTextSecondary : lightTextSecondary;
  static Color textTertiary(BuildContext context) =>
      isDark(context) ? darkTextTertiary : lightTextTertiary;
  static Color textDisabled(BuildContext context) =>
      isDark(context) ? darkTextDisabled : lightTextDisabled;

  // Gradients
  static LinearGradient primaryGradient(BuildContext context) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          primaryBlue(context),
          primaryBlue(context).withValues(alpha: 0.85),
          accentPink(context),
        ],
        stops: const [0.0, 0.45, 1.0],
      );

  /// Aurora hero gradient — flowing blue → violet → pink (for banners, headers)
  static LinearGradient auroraGradient(BuildContext context) => LinearGradient(
        begin: const Alignment(-1.0, -0.5),
        end: const Alignment(1.0, 0.5),
        colors: [
          primaryBlue(context),
          violet(context),
          accentPink(context),
        ],
        stops: const [0.0, 0.5, 1.0],
      );

  /// Subtle tinted glass gradient — for elevated card backgrounds
  static LinearGradient glassCardGradient(BuildContext context) => LinearGradient(
        begin: const Alignment(-0.3, -1.0),
        end: const Alignment(0.3, 1.0),
        colors: [
          primaryBlue(context).withValues(alpha: isDark(context) ? 0.06 : 0.08),
          accentPink(context).withValues(alpha: isDark(context) ? 0.03 : 0.05),
          Colors.transparent,
        ],
      );

  static LinearGradient softGlassGradient(BuildContext context) =>
      LinearGradient(
        begin: Alignment(-0.5, -0.8),
        end: Alignment(0.5, 0.8),
        colors: [
          primaryBlue(context).withValues(alpha: isDark(context) ? 0.08 : 0.12),
          accentPink(context).withValues(alpha: isDark(context) ? 0.05 : 0.08),
        ],
      );

  // Glass shadow for cards
  static List<BoxShadow> glassCardShadow(BuildContext context) => [
        BoxShadow(
          color: isDark(context)
              ? Colors.black.withValues(alpha: 0.50)
              : lightPrimaryBlue.withValues(alpha: 0.16), // increased blue presence
          blurRadius: 32,
          offset: const Offset(0, 8),
        ),
      ];

  // Nav bar glass
  static Color navBarBg(BuildContext context) => isDark(context)
      ? const Color(0xD10A0E1F) // rgba(10,14,31,0.82)
      : const Color(0xBFC8DEFF); // rgba(200,222,255,0.75)

  static Color navBarBorder(BuildContext context) => isDark(context)
      ? Colors.white.withValues(alpha: 0.09)
      : Colors.white.withValues(alpha: 0.90);

  /// Story ring gradient for notes/stories (Instagram-style)
  static SweepGradient storyRingGradient() => const SweepGradient(
    colors: storyRingColors,
    startAngle: 0.0,
    endAngle: 6.28,
  );
}
