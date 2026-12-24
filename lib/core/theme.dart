import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// PIGEON design tokens. Screens use these names, never raw hex values.
///
/// Brand colours decorate. Colours that carry text are darker or lighter
/// variants that keep at least 4.5:1 contrast (see test/theme_test.dart).
@immutable
class Tokens extends ThemeExtension<Tokens> {
  const Tokens({
    required this.background,
    required this.surface,
    required this.surfaceHigh,
    required this.text,
    required this.textSoft,
    required this.textFaint,
    required this.blue,
    required this.pink,
    required this.ai,
    required this.aiViolet,
    required this.success,
    required this.danger,
    required this.glassFill,
    required this.glassBorder,
    required this.outline,
  });

  final Color background;
  final Color surface;
  final Color surfaceHigh;
  final Color text;
  final Color textSoft;
  final Color textFaint;
  final Color blue;
  final Color pink;
  final Color ai;
  final Color aiViolet;
  final Color success;
  final Color danger;
  final Color glassFill;
  final Color glassBorder;
  final Color outline;

  // Brand constants, for gradients and decoration only.
  static const brandPink = Color(0xFFE91E8C);
  static const brandBlue = Color(0xFF2979FF);
  static const quantumCyan = Color(0xFF00E5FF);
  static const neuralViolet = Color(0xFF8B5CF6);

  /// Behind small white text, such as unread counts.
  static const badge = Color(0xFFC9157A);

  /// Fills that carry white text.
  static const brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1D63E8), Color(0xFF7B36D9), Color(0xFFC9157A)],
  );
  static const aiGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [quantumCyan, neuralViolet],
  );

  static const dark = Tokens(
    background: Color(0xFF070A18),
    surface: Color(0xFF111731),
    surfaceHigh: Color(0xFF1A2244),
    text: Color(0xFFF4F6FF),
    textSoft: Color(0xFFC3C9E2),
    textFaint: Color(0xFF959DBF),
    blue: Color(0xFF6FA8FF),
    pink: Color(0xFFFF6FB8),
    ai: quantumCyan,
    aiViolet: Color(0xFFB59CFF),
    success: Color(0xFF3DDC97),
    danger: Color(0xFFFF7B7B),
    glassFill: Color(0xB3121833),
    glassBorder: Color(0x26FFFFFF),
    outline: Color(0x2EFFFFFF),
  );

  static const light = Tokens(
    background: Color(0xFFF2F4FD),
    surface: Color(0xFFFFFFFF),
    surfaceHigh: Color(0xFFE7EBFA),
    text: Color(0xFF0D1B2A),
    textSoft: Color(0xFF36445E),
    textFaint: Color(0xFF55607D),
    blue: Color(0xFF1558C9),
    pink: Color(0xFFB7106D),
    ai: Color(0xFF006A78),
    aiViolet: Color(0xFF6236C9),
    success: Color(0xFF0B6B45),
    danger: Color(0xFFBE2431),
    glassFill: Color(0xC7FFFFFF),
    glassBorder: Color(0xE6FFFFFF),
    outline: Color(0x260D1B2A),
  );

  @override
  Tokens copyWith() => this;

  @override
  Tokens lerp(Tokens? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return Tokens(
      background: mix(background, other.background),
      surface: mix(surface, other.surface),
      surfaceHigh: mix(surfaceHigh, other.surfaceHigh),
      text: mix(text, other.text),
      textSoft: mix(textSoft, other.textSoft),
      textFaint: mix(textFaint, other.textFaint),
      blue: mix(blue, other.blue),
      pink: mix(pink, other.pink),
      ai: mix(ai, other.ai),
      aiViolet: mix(aiViolet, other.aiViolet),
      success: mix(success, other.success),
      danger: mix(danger, other.danger),
      glassFill: mix(glassFill, other.glassFill),
      glassBorder: mix(glassBorder, other.glassBorder),
      outline: mix(outline, other.outline),
    );
  }
}

extension TokensContext on BuildContext {
  Tokens get tokens => Theme.of(this).extension<Tokens>()!;
  TextTheme get type => Theme.of(this).textTheme;
}

/// Spacing on a 4-point grid and the three corner radii.
abstract final class Space4 {
  static const xs = 4.0;
  static const s = 8.0;
  static const m = 12.0;
  static const l = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
}

abstract final class Radii {
  static const s = 12.0;
  static const m = 18.0;
  static const l = 28.0;
}

ThemeData buildTheme(Brightness brightness, {bool useWebFonts = true}) {
  final t = brightness == Brightness.dark ? Tokens.dark : Tokens.light;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: Tokens.brandBlue,
        brightness: brightness,
      ).copyWith(
        primary: t.blue,
        onPrimary: brightness == Brightness.dark ? t.background : Colors.white,
        secondary: t.pink,
        secondaryContainer: Color.alphaBlend(
          t.blue.withValues(alpha: 0.24),
          t.surface,
        ),
        onSecondaryContainer: t.text,
        surface: t.surface,
        onSurface: t.text,
        onSurfaceVariant: t.textSoft,
        surfaceContainerHighest: t.surfaceHigh,
        error: t.danger,
        outline: t.outline,
        outlineVariant: t.outline,
      );

  final base = ThemeData(brightness: brightness, colorScheme: scheme);
  var body = base.textTheme.apply(bodyColor: t.text, displayColor: t.text);
  TextStyle display(double size, FontWeight weight) {
    final style = TextStyle(
      fontSize: size,
      fontWeight: weight,
      color: t.text,
      height: 1.2,
    );
    return useWebFonts ? GoogleFonts.outfit(textStyle: style) : style;
  }

  if (useWebFonts) body = GoogleFonts.dmSansTextTheme(body);
  final text = body.copyWith(
    displaySmall: display(34, FontWeight.w800),
    headlineSmall: display(24, FontWeight.w700),
    titleLarge: display(21, FontWeight.w700),
    titleMedium: display(17, FontWeight.w600),
    bodyLarge: body.bodyLarge?.copyWith(fontSize: 16, height: 1.45),
    bodyMedium: body.bodyMedium?.copyWith(fontSize: 14.5, height: 1.45),
    bodySmall: body.bodySmall?.copyWith(fontSize: 12.5, color: t.textFaint),
    labelLarge: body.labelLarge?.copyWith(
      fontSize: 15,
      fontWeight: FontWeight.w700,
    ),
  );

  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(Radii.m),
        borderSide: BorderSide(color: color, width: width),
      );

  return base.copyWith(
    extensions: [t],
    // Aurora paints the background, once per page.
    scaffoldBackgroundColor: Colors.transparent,
    textTheme: text,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: text.titleLarge,
      foregroundColor: t.text,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: t.surface,
      hoverColor: t.blue.withValues(alpha: 0.05),
      border: border(t.outline),
      enabledBorder: border(t.outline),
      focusedBorder: border(t.blue, 2),
      errorBorder: border(t.danger),
      focusedErrorBorder: border(t.danger, 2),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 50),
        textStyle: text.labelLarge,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.m),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        foregroundColor: t.text,
        side: BorderSide(color: t.outline),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.m),
        ),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: t.surface,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 640),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.l)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: t.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.l),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: t.surfaceHigh,
      contentTextStyle: text.bodyMedium,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.s),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: t.surface,
      side: BorderSide(color: t.outline),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
    ),
    dividerTheme: DividerThemeData(color: t.outline, space: 1),
    listTileTheme: ListTileThemeData(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      iconColor: t.textSoft,
    ),
  );
}
