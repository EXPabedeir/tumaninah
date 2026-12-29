import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Exact semantic color tokens matching our Tuma'ninah Figma Design System.
class TumaColors {
  final Color canvas;
  final Color surface;
  final Color surfaceSubtle;
  final Color surfaceEmerald;
  final Color surfaceGold;
  final Color primary;
  final Color accentGold;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color textOnPrimary;
  final Color borderSubtle;
  final Color borderStrong;
  final Color success;
  final Color warning;
  final Color danger;

  // Tajweed 6 semantic colors
  final Color tajweedIdgham;
  final Color tajweedIkhfa;
  final Color tajweedIqlab;
  final Color tajweedQalqalah;
  final Color tajweedMadd;
  final Color tajweedSilent;

  const TumaColors({
    required this.canvas,
    required this.surface,
    required this.surfaceSubtle,
    required this.surfaceEmerald,
    required this.surfaceGold,
    required this.primary,
    required this.accentGold,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.textOnPrimary,
    required this.borderSubtle,
    required this.borderStrong,
    required this.success,
    required this.warning,
    required this.danger,
    required this.tajweedIdgham,
    required this.tajweedIkhfa,
    required this.tajweedIqlab,
    required this.tajweedQalqalah,
    required this.tajweedMadd,
    required this.tajweedSilent,
  });

  static const light = TumaColors(
    canvas: Color(0xFFFAF8F4),
    surface: Color(0xFFFFFFFF),
    surfaceSubtle: Color(0xFFF3EFE7),
    surfaceEmerald: Color(0xFFEDF5F1),
    surfaceGold: Color(0xFFFBF5E9),
    primary: Color(0xFF1F5642),
    accentGold: Color(0xFFC4A46B),
    textPrimary: Color(0xFF141917),
    textSecondary: Color(0xFF54605B),
    textTertiary: Color(0xFF88938E),
    textOnPrimary: Color(0xFFFFFFFF),
    borderSubtle: Color(0xFFE6E1D6),
    borderStrong: Color(0xFFCFC7B8),
    success: Color(0xFF1F7A53),
    warning: Color(0xFFC58B2B),
    danger: Color(0xFFC44536),
    tajweedIdgham: Color(0xFF1F7A53),
    tajweedIkhfa: Color(0xFF2B6CB0),
    tajweedIqlab: Color(0xFFB78A3E),
    tajweedQalqalah: Color(0xFFC44536),
    tajweedMadd: Color(0xFF8B3A62),
    tajweedSilent: Color(0xFF99A39E),
  );

  static const dark = TumaColors(
    canvas: Color(0xFF111513),
    surface: Color(0xFF1A201D),
    surfaceSubtle: Color(0xFF232B27),
    surfaceEmerald: Color(0xFF182D25),
    surfaceGold: Color(0xFF2A2419),
    primary: Color(0xFF8DCBB5),
    accentGold: Color(0xFFC4A46B),
    textPrimary: Color(0xFFF4F1EA),
    textSecondary: Color(0xFFA6B1AC),
    textTertiary: Color(0xFF6E7B75),
    textOnPrimary: Color(0xFF111513),
    borderSubtle: Color(0xFF2A332E),
    borderStrong: Color(0xFF3B4741),
    success: Color(0xFF4AC28B),
    warning: Color(0xFFE2AA4B),
    danger: Color(0xFFE06B5D),
    tajweedIdgham: Color(0xFF4AC28B),
    tajweedIkhfa: Color(0xFF63B3ED),
    tajweedIqlab: Color(0xFFE8CFA0),
    tajweedQalqalah: Color(0xFFFC8181),
    tajweedMadd: Color(0xFFD689B0),
    tajweedSilent: Color(0xFF6E7B75),
  );

  static TumaColors of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }
}

class TumaTheme {
  static ThemeData build(Brightness brightness) {
    final c = brightness == Brightness.dark ? TumaColors.dark : TumaColors.light;
    final rawBase = brightness == Brightness.dark ? ThemeData.dark().textTheme : ThemeData.light().textTheme;
    // Crisp Cairo for UI & English/Arabic readability + El Messiri for refined Islamic-modern headings!
    final cairoText = GoogleFonts.cairoTextTheme(rawBase).apply(bodyColor: c.textPrimary, displayColor: c.textPrimary);
    final baseText = cairoText.copyWith(
      displayLarge: GoogleFonts.elMessiri(textStyle: cairoText.displayLarge, fontWeight: FontWeight.bold),
      displayMedium: GoogleFonts.elMessiri(textStyle: cairoText.displayMedium, fontWeight: FontWeight.bold),
      headlineLarge: GoogleFonts.elMessiri(textStyle: cairoText.headlineLarge, fontWeight: FontWeight.bold),
      headlineMedium: GoogleFonts.elMessiri(textStyle: cairoText.headlineMedium, fontWeight: FontWeight.bold),
      titleLarge: GoogleFonts.elMessiri(textStyle: cairoText.titleLarge, fontWeight: FontWeight.bold),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: c.canvas,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: c.primary,
        onPrimary: c.textOnPrimary,
        secondary: c.accentGold,
        onSecondary: c.textOnPrimary,
        error: c.danger,
        onError: Colors.white,
        surface: c.surface,
        onSurface: c.textPrimary,
      ),
      textTheme: baseText,
      cardTheme: CardThemeData(
        color: c.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: c.borderSubtle),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: c.canvas,
        foregroundColor: c.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
    );
  }
}
