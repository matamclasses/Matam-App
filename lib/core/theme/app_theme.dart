import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ── MATAM Dark Theme (Sahara Nocturne) ──────────────────────────────
  static const Color darkBg = Color(0xFF161311);
  static const Color darkSurfaceLow = Color(0xFF1F1B19);
  static const Color darkSurface = Color(0xFF161311);
  static const Color darkSurfaceHigh = Color(0xFF2E2927);

  static const Color darkPrimary = Color(0xFFFFB68E);     // Burnt Sienna
  static const Color darkPrimaryContainer = Color(0xFFD9773A);

  static const Color darkSecondary = Color(0xFFCFC4BE);
  static const Color darkSecondaryContainer = Color(0xFF4D4541);

  static const Color darkOnSurface = Color(0xFFEAE1DD);   // Warm Linen
  static const Color darkError = Color(0xFFFFB4AB);

  // ── MATAM Light Theme (Academic Modernist) ──────────────────────────
  static const Color lightBg = Color(0xFFFFF8F6);         // Cream
  static const Color lightSurfaceLow = Color(0xFFFDF1ED);
  static const Color lightSurface = Color(0xFFFFF8F6);
  static const Color lightSurfaceHigh = Color(0xFFF1E6E2);

  static const Color lightPrimary = Color(0xFF964408);    // Terracotta
  static const Color lightPrimaryContainer = Color(0xFFB55C22);

  static const Color lightSecondary = Color(0xFF625D5C);  // Charcoal
  static const Color lightSecondaryContainer = Color(0xFFE6DEDC);

  static const Color lightOnSurface = Color(0xFF201A18);
  static const Color lightError = Color(0xFFBA1A1A);

  static const double _cardRadius = 16.0; // 1rem
  static const double _buttonRadius = 8.0; // 0.5rem for Academic Modernist

  static TextTheme _buildTextTheme(TextTheme base, Color textColor) {
    return GoogleFonts.manropeTextTheme(base).copyWith(
      displayLarge: GoogleFonts.sourceSerif4(
          color: textColor, fontWeight: FontWeight.bold, fontSize: 32, height: 40/32),
      displayMedium: GoogleFonts.sourceSerif4(
          color: textColor, fontWeight: FontWeight.bold, fontSize: 28, height: 36/28),
      headlineLarge: GoogleFonts.sourceSerif4(
          color: textColor, fontWeight: FontWeight.w600, fontSize: 24, height: 32/24),
      headlineMedium: GoogleFonts.sourceSerif4(
          color: textColor, fontWeight: FontWeight.w600, fontSize: 20, height: 28/20),
      headlineSmall: GoogleFonts.sourceSerif4(
          color: textColor, fontWeight: FontWeight.w600, fontSize: 18),
      titleLarge: GoogleFonts.sourceSerif4(
          color: textColor, fontWeight: FontWeight.w600, fontSize: 16),
      titleMedium: GoogleFonts.manrope(
          color: textColor, fontWeight: FontWeight.w600, fontSize: 16),
      titleSmall: GoogleFonts.manrope(
          color: textColor, fontWeight: FontWeight.w600, fontSize: 14),
      bodyLarge: GoogleFonts.manrope(
          color: textColor, fontWeight: FontWeight.normal, fontSize: 16, height: 24/16),
      bodyMedium: GoogleFonts.manrope(
          color: textColor, fontWeight: FontWeight.normal, fontSize: 14, height: 20/14),
      bodySmall: GoogleFonts.manrope(
          color: textColor, fontWeight: FontWeight.normal, fontSize: 12, height: 16/12),
      labelLarge: GoogleFonts.manrope(
          color: textColor, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 0.05 * 12),
      labelMedium: GoogleFonts.manrope(
          color: textColor, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 0.05 * 11),
      labelSmall: GoogleFonts.manrope(
          color: textColor, fontWeight: FontWeight.bold, fontSize: 10, letterSpacing: 0.05 * 10),
    );
  }

  // ── Light Theme ──────────────────────────────────────────────────────────
  static ThemeData get lightTheme {
    final base = ThemeData.light(useMaterial3: true);
    const colorScheme = ColorScheme.light(
      primary: lightPrimary,
      primaryContainer: lightPrimaryContainer,
      secondary: lightSecondary,
      secondaryContainer: lightSecondaryContainer,
      surface: lightBg,
      surfaceContainerHighest: lightSurfaceHigh,
      onSurface: lightOnSurface,
      error: lightError,
    );

    return base.copyWith(
      brightness: Brightness.light,
      primaryColor: lightPrimary,
      scaffoldBackgroundColor: lightBg,
      colorScheme: colorScheme,
      textTheme: _buildTextTheme(base.textTheme, lightOnSurface),
      appBarTheme: AppBarTheme(
        backgroundColor: lightBg,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: lightOnSurface),
        titleTextStyle: GoogleFonts.sourceSerif4(
          color: lightOnSurface,
          fontWeight: FontWeight.w600,
          fontSize: 20,
        ),
      ),
      cardTheme: CardThemeData(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_cardRadius)),
        color: lightSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: lightPrimary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(_buttonRadius)),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
          textStyle: GoogleFonts.manrope(
              fontWeight: FontWeight.w700, fontSize: 16),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: lightSurfaceHigh,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_buttonRadius),
          borderSide: const BorderSide(color: Color(0xFFDBC1B5), width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_buttonRadius),
          borderSide: const BorderSide(color: Color(0xFFDBC1B5), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_buttonRadius),
          borderSide: const BorderSide(color: lightPrimary, width: 2),
        ),
        labelStyle: GoogleFonts.manrope(color: lightSecondary, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 0.05 * 12),
        hintStyle: GoogleFonts.manrope(color: lightSecondary),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      ),
      dividerColor: const Color(0xFFEBE0DC), // surface-variant
      dividerTheme: const DividerThemeData(color: Color(0xFFEBE0DC), space: 24, thickness: 1),
    );
  }

  // ── Dark Theme ───────────────────────────────────────────────────────────
  static ThemeData get darkTheme {
    final base = ThemeData.dark(useMaterial3: true);
    const colorScheme = ColorScheme.dark(
      primary: darkPrimary,
      primaryContainer: darkPrimaryContainer,
      secondary: darkSecondary,
      secondaryContainer: darkSecondaryContainer,
      surface: darkBg,
      surfaceContainerHighest: darkSurfaceHigh,
      onSurface: darkOnSurface,
      error: darkError,
    );

    return base.copyWith(
      brightness: Brightness.dark,
      primaryColor: darkPrimary,
      scaffoldBackgroundColor: darkBg,
      colorScheme: colorScheme,
      textTheme: _buildTextTheme(base.textTheme, darkOnSurface),
      appBarTheme: AppBarTheme(
        backgroundColor: darkBg,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: darkOnSurface),
        titleTextStyle: GoogleFonts.sourceSerif4(
          color: darkOnSurface,
          fontWeight: FontWeight.w600,
          fontSize: 20,
        ),
      ),
      cardTheme: CardThemeData(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_cardRadius)),
        color: darkSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: darkPrimary,
          foregroundColor: const Color(0xFF542200), // on-primary
          elevation: 0,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(_buttonRadius)),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
          textStyle: GoogleFonts.manrope(
              fontWeight: FontWeight.w700, fontSize: 16),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkSurfaceHigh,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_buttonRadius),
          borderSide: const BorderSide(color: Color(0xFF554339), width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_buttonRadius),
          borderSide: const BorderSide(color: Color(0xFF554339), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_buttonRadius),
          borderSide: const BorderSide(color: darkPrimary, width: 2),
        ),
        labelStyle: GoogleFonts.manrope(color: darkSecondary, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 0.05 * 12),
        hintStyle: GoogleFonts.manrope(color: darkSecondary),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      ),
      dividerColor: const Color(0xFF393431), // surface-variant
      dividerTheme: const DividerThemeData(color: Color(0xFF393431), space: 24, thickness: 1),
    );
  }

  static List<BoxShadow> get ambientShadow => [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 20,
          offset: const Offset(0, 4),
        )
      ];
}
