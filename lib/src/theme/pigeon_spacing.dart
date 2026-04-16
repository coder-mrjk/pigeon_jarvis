/// PIGEON Glass Design System — Spacing & Border Radius Tokens
class PigeonSpacing {
  PigeonSpacing._();

  // ═══════════════════════════════════════════════════════════
  // SPACING SCALE
  // ═══════════════════════════════════════════════════════════

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const double xxxxl = 48;
  static const double xxxxxl = 64;

  // ═══════════════════════════════════════════════════════════
  // BORDER RADIUS SCALE
  // ═══════════════════════════════════════════════════════════

  static const double radiusXs = 6;
  static const double radiusSm = 10;
  static const double radiusMd = 14;
  static const double radiusLg = 20;
  static const double radiusXl = 24;
  static const double radiusXxl = 32;
  static const double radiusFull = 9999;

  // ═══════════════════════════════════════════════════════════
  // LAYOUT CONSTANTS
  // ═══════════════════════════════════════════════════════════

  /// Bottom Nav height (excluding safe area)
  static const double bottomNavHeight = 72;

  /// AppBar height (excluding status bar)
  static const double appBarHeight = 56;

  /// Message bubble max width ratio (75% of screen)
  static const double bubbleMaxWidthRatio = 0.75;

  /// Chat list item height
  static const double chatListItemHeight = 72;

  /// Contact list item height
  static const double contactListItemHeight = 64;

  /// Avatar sizes
  static const double avatarSmall = 32;
  static const double avatarList = 44;
  static const double avatarGroup = 56;
  static const double avatarProfileHeader = 96;
  static const double avatarFullProfile = 140;

  /// FAB
  static const double fabSize = 56;
  static const double fabRightMargin = 20;
  static const double fabBottomMargin = 88;

  // ═══════════════════════════════════════════════════════════
  // ANIMATION DURATIONS
  // ═══════════════════════════════════════════════════════════

  static const Duration durationFast = Duration(milliseconds: 150);
  static const Duration durationNormal = Duration(milliseconds: 250);
  static const Duration durationSlow = Duration(milliseconds: 400);
  static const Duration durationXSlow = Duration(milliseconds: 600);

  // ═══════════════════════════════════════════════════════════
  // SPRING ANIMATION CONSTANTS
  // ═══════════════════════════════════════════════════════════

  /// Bouncy spring for tab switches, button presses
  static const double springDamping = 0.6;
  static const double springStiffness = 300;

  /// Gentle spring for card reveals, page transitions  
  static const double gentleSpringDamping = 0.8;
  static const double gentleSpringStiffness = 200;
}
