import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ReadyBlockColors {
  // Light mode
  static const blockTeal = Color(0xFF1D5C5C);
  static const paper = Color(0xFFFAF7F2);
  static const ink = Color(0xFF1C1917);
  static const inkSoft = Color(0xFF3D3B38);
  static const coral = Color(0xFFE05C3A);
  static const hearthstone = Color(0xFFF5F0E8);
  static const morningMist = Color(0xFFE6F3F0);

  // Dark mode
  static const signalTeal = Color(0xFF4DB8A0);
  static const stormDeep = Color(0xFF0D2B2B);
  static const stormSurface = Color(0xFF1A4A4A);
  static const moonlight = Color(0xFFF0EDE6);

  // Status
  static const statusSafe = Color(0xFF2D9B83);
  static const statusAlert = Color(0xFFE05C3A);
  static const statusCaution = Color(0xFFF59E0B);
  static const statusNeutral = Color(0xFF6B7280);

  // Teal palette
  static const teal50 = Color(0xFFE6F3F0);
  static const teal100 = Color(0xFFCCE7E1);
  static const teal200 = Color(0xFF99CFC3);
  static const teal300 = Color(0xFF66B7A5);
  static const teal400 = Color(0xFF339F87);
  static const teal500 = Color(0xFF2D9B83);
  static const teal600 = Color(0xFF1D5C5C);
  static const teal700 = Color(0xFF174A4A);
  static const teal800 = Color(0xFF113838);
  static const teal900 = Color(0xFF0D2B2B);

  // Amber palette
  static const amber400 = Color(0xFFFBBF24);
  static const amber500 = Color(0xFFF59E0B);
}

class ReadyBlockTheme {
  static ThemeData light() {
    final textTheme = GoogleFonts.dmSansTextTheme(ThemeData.light().textTheme);
    const displayFont = GoogleFonts.dmSerifDisplay;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: ReadyBlockColors.paper,
      colorScheme: const ColorScheme.light(
        primary: ReadyBlockColors.blockTeal,
        onPrimary: Colors.white,
        secondary: ReadyBlockColors.morningMist,
        onSecondary: ReadyBlockColors.blockTeal,
        surface: Colors.white,
        onSurface: ReadyBlockColors.ink,
        error: ReadyBlockColors.coral,
        onError: Colors.white,
      ),
      textTheme: textTheme.copyWith(
        headlineLarge: displayFont(
          fontSize: 32,
          fontWeight: FontWeight.w400,
          color: ReadyBlockColors.ink,
        ),
        headlineMedium: displayFont(
          fontSize: 28,
          fontWeight: FontWeight.w400,
          color: ReadyBlockColors.ink,
        ),
        headlineSmall: displayFont(
          fontSize: 24,
          fontWeight: FontWeight.w400,
          color: ReadyBlockColors.ink,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        color: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: ReadyBlockColors.paper,
        foregroundColor: ReadyBlockColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        surfaceTintColor: ReadyBlockColors.blockTeal.withValues(alpha: 0.05),
        titleTextStyle: GoogleFonts.dmSans(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: ReadyBlockColors.ink,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 64,
        elevation: 0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        indicatorColor: ReadyBlockColors.morningMist,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return GoogleFonts.dmSans(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: ReadyBlockColors.blockTeal,
            );
          }
          return GoogleFonts.dmSans(
            fontSize: 12,
            color: ReadyBlockColors.inkSoft.withValues(alpha: 0.5),
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: ReadyBlockColors.blockTeal,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: ReadyBlockColors.blockTeal.withValues(alpha: 0.06),
        thickness: 0.5,
      ),
      splashFactory: InkSparkle.splashFactory,
    );
  }

  static ThemeData dark() {
    final textTheme = GoogleFonts.dmSansTextTheme(ThemeData.dark().textTheme);
    const displayFont = GoogleFonts.dmSerifDisplay;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: ReadyBlockColors.stormDeep,
      colorScheme: const ColorScheme.dark(
        primary: ReadyBlockColors.signalTeal,
        onPrimary: ReadyBlockColors.stormDeep,
        secondary: ReadyBlockColors.teal800,
        onSecondary: ReadyBlockColors.signalTeal,
        surface: ReadyBlockColors.stormSurface,
        onSurface: ReadyBlockColors.moonlight,
        error: ReadyBlockColors.coral,
        onError: Colors.white,
      ),
      textTheme: textTheme.copyWith(
        headlineLarge: displayFont(
          fontSize: 32,
          fontWeight: FontWeight.w400,
          color: ReadyBlockColors.moonlight,
        ),
        headlineMedium: displayFont(
          fontSize: 28,
          fontWeight: FontWeight.w400,
          color: ReadyBlockColors.moonlight,
        ),
        headlineSmall: displayFont(
          fontSize: 24,
          fontWeight: FontWeight.w400,
          color: ReadyBlockColors.moonlight,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        color: ReadyBlockColors.stormSurface,
        surfaceTintColor: Colors.transparent,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: ReadyBlockColors.stormDeep,
        foregroundColor: ReadyBlockColors.moonlight,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        surfaceTintColor: ReadyBlockColors.signalTeal.withValues(alpha: 0.05),
        titleTextStyle: GoogleFonts.dmSans(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: ReadyBlockColors.moonlight,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 64,
        elevation: 0,
        backgroundColor: ReadyBlockColors.stormSurface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: ReadyBlockColors.teal800,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return GoogleFonts.dmSans(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: ReadyBlockColors.signalTeal,
            );
          }
          return GoogleFonts.dmSans(
            fontSize: 12,
            color: ReadyBlockColors.moonlight.withValues(alpha: 0.45),
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: ReadyBlockColors.stormSurface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: ReadyBlockColors.signalTeal,
          foregroundColor: ReadyBlockColors.stormDeep,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: ReadyBlockColors.signalTeal.withValues(alpha: 0.08),
        thickness: 0.5,
      ),
      splashFactory: InkSparkle.splashFactory,
    );
  }
}
