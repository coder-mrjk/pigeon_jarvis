import 'package:flutter/material.dart';
import 'pigeon_colors.dart';
import 'pigeon_typography.dart';

/// PIGEON Glass Design System — Material 3 Theme Configurations
/// Apple Tahoe Liquid Glassmorphism · Blue × Pink
class PigeonTheme {
  PigeonTheme._();

  // ═══════════════════════════════════════════════════════════
  // LIGHT THEME — Rich sky blue + pink accent, full glass
  // ═══════════════════════════════════════════════════════════

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: PigeonColors.lightBgBase,
        colorScheme: const ColorScheme.light(
          primary: PigeonColors.lightPrimaryBlue,
          onPrimary: Colors.white,
          secondary: PigeonColors.lightAccentPink,
          onSecondary: Colors.white,
          tertiary: PigeonColors.lightViolet,
          surface: PigeonColors.lightBgSurface,
          onSurface: PigeonColors.lightTextPrimary,
          error: PigeonColors.dangerRed,
          onError: Colors.white,
          outline: PigeonColors.lightGlassBorder,
        ),
        textTheme: PigeonTypography.lightTextTheme,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: false,
          iconTheme: IconThemeData(color: PigeonColors.lightTextPrimary),
          titleTextStyle: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: PigeonColors.lightTextPrimary,
          ),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: PigeonColors.lightPrimaryBlue,
          unselectedItemColor: PigeonColors.lightTextTertiary,
          type: BottomNavigationBarType.fixed,
        ),
        cardTheme: CardThemeData(
          color: PigeonColors.lightGlassFill,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(
                color: PigeonColors.lightGlassBorder, width: 1),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: PigeonColors.lightGlassFill,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(24),
            borderSide: const BorderSide(
                color: PigeonColors.lightGlassBorder, width: 1),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(24),
            borderSide: const BorderSide(
                color: PigeonColors.lightGlassBorder, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(24),
            borderSide: const BorderSide(
                color: PigeonColors.lightPrimaryBlue, width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(24),
            borderSide: const BorderSide(color: PigeonColors.dangerRed),
          ),
          hintStyle: const TextStyle(
            color: PigeonColors.lightTextTertiary,
            fontSize: 14,
          ),
          labelStyle: const TextStyle(
            color: PigeonColors.lightTextSecondary,
            fontSize: 14,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: PigeonColors.lightPrimaryBlue,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: PigeonColors.lightPrimaryBlue,
            side: const BorderSide(color: PigeonColors.lightPrimaryBlue),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: PigeonColors.lightPrimaryBlue,
            textStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: PigeonColors.lightPrimaryBlue,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: CircleBorder(),
        ),
        dividerTheme: const DividerThemeData(
          color: PigeonColors.lightGlassBorderSoft,
          thickness: 0.5,
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: PigeonColors.lightBgElevated,
          contentTextStyle:
              const TextStyle(color: PigeonColors.lightTextPrimary),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(
                color: PigeonColors.lightGlassBorder, width: 0.5),
          ),
          behavior: SnackBarBehavior.floating,
        ),
        dialogTheme: DialogThemeData(
          backgroundColor: PigeonColors.lightGlassFillHeavy,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
            side: const BorderSide(
                color: PigeonColors.lightGlassBorder, width: 1),
          ),
        ),
        bottomSheetTheme: const BottomSheetThemeData(
          backgroundColor: Color(0xE0D2E4FF), // light frosted glass
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            side: BorderSide(color: PigeonColors.lightGlassBorder, width: 1),
          ),
          modalBarrierColor: Color(0x330D1B2A), // light scrim
        ),
        switchTheme: SwitchThemeData(
          thumbColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return Colors.white;
            }
            return PigeonColors.lightTextTertiary;
          }),
          trackColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return PigeonColors.lightPrimaryBlue;
            }
            return PigeonColors.lightBgElevated;
          }),
        ),
      );

  // ═══════════════════════════════════════════════════════════
  // DARK THEME — Deep navy blue + neon pink accent, full glass
  // ═══════════════════════════════════════════════════════════

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: PigeonColors.darkBgBase,
        colorScheme: const ColorScheme.dark(
          primary: PigeonColors.darkPrimaryBlue,
          onPrimary: Colors.white,
          secondary: PigeonColors.darkAccentPink,
          onSecondary: Colors.white,
          tertiary: PigeonColors.darkViolet,
          surface: PigeonColors.darkBgSurface,
          onSurface: PigeonColors.darkTextPrimary,
          error: PigeonColors.darkDangerRed,
          onError: Colors.white,
          outline: PigeonColors.darkGlassBorder,
        ),
        textTheme: PigeonTypography.darkTextTheme,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: false,
          iconTheme: IconThemeData(color: PigeonColors.darkTextPrimary),
          titleTextStyle: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: PigeonColors.darkTextPrimary,
          ),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: PigeonColors.darkPrimaryBlue,
          unselectedItemColor: PigeonColors.darkTextTertiary,
          type: BottomNavigationBarType.fixed,
        ),
        cardTheme: CardThemeData(
          color: PigeonColors.darkGlassFill,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(
                color: PigeonColors.darkGlassBorder, width: 1),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: PigeonColors.darkGlassFill,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(24),
            borderSide: const BorderSide(
                color: PigeonColors.darkGlassBorder, width: 1),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(24),
            borderSide: const BorderSide(
                color: PigeonColors.darkGlassBorder, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(24),
            borderSide: const BorderSide(
                color: PigeonColors.darkPrimaryBlue, width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(24),
            borderSide: const BorderSide(color: PigeonColors.darkDangerRed),
          ),
          hintStyle: const TextStyle(
            color: PigeonColors.darkTextTertiary,
            fontSize: 14,
          ),
          labelStyle: const TextStyle(
            color: PigeonColors.darkTextSecondary,
            fontSize: 14,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: PigeonColors.darkPrimaryBlue,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: PigeonColors.darkPrimaryBlue,
            side: const BorderSide(color: PigeonColors.darkPrimaryBlue),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: PigeonColors.darkPrimaryBlue,
            textStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: PigeonColors.darkPrimaryBlue,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: CircleBorder(),
        ),
        dividerTheme: const DividerThemeData(
          color: PigeonColors.darkGlassBorder,
          thickness: 0.5,
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: PigeonColors.darkBgSurface,
          contentTextStyle:
              const TextStyle(color: PigeonColors.darkTextPrimary),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(
                color: PigeonColors.darkGlassBorder, width: 0.5),
          ),
          behavior: SnackBarBehavior.floating,
        ),
        dialogTheme: DialogThemeData(
          backgroundColor: PigeonColors.darkGlassFillHeavy,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
            side: const BorderSide(
                color: PigeonColors.darkGlassBorder, width: 1),
          ),
        ),
        bottomSheetTheme: const BottomSheetThemeData(
          backgroundColor: Color(0xE60A0E1F), // dark frosted glass
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            side: BorderSide(color: PigeonColors.darkGlassBorder, width: 1),
          ),
          modalBarrierColor: Colors.black54,
        ),
        switchTheme: SwitchThemeData(
          thumbColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return Colors.white;
            }
            return PigeonColors.darkTextSecondary;
          }),
          trackColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return PigeonColors.darkPrimaryBlue;
            }
            return PigeonColors.darkBgSurface;
          }),
        ),
      );
}
