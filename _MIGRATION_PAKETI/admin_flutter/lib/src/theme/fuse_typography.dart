import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui';

/// fuse_typography.dart
/// A strict typography system based on the 'Mate/Fuse' aesthetic.
/// Uses Inter font family with defined weights and sizes to prevent "3 fonts, 3 sizes" chaos.
class FuseTypography {
  static const _fontFamily = 'Inter';

  // Weights
  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semiBold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;

  /// Tabular figures style - for aligned numbers in tables/financial data
  static TextStyle tabular({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w500,
    Color? color,
  }) {
    return GoogleFonts.inter(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  /// Currency/Price style - bold with tabular figures
  static TextStyle currency({
    double fontSize = 15,
    Color? color,
    FontWeight fontWeight = FontWeight.w600,
  }) {
    return GoogleFonts.inter(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  // Text Theme Generator
  static TextTheme buildTextTheme(Color textColor) {
    final base = GoogleFonts.interTextTheme();
    
    return base.copyWith(
      // Display: Large numbers, Hero sections
      displayLarge: GoogleFonts.inter(fontSize: 32, fontWeight: bold, color: textColor, letterSpacing: -1.0),
      displayMedium: GoogleFonts.inter(fontSize: 28, fontWeight: bold, color: textColor, letterSpacing: -0.5),
      displaySmall: GoogleFonts.inter(fontSize: 24, fontWeight: bold, color: textColor, letterSpacing: -0.5),

      // Headlines: Card titles, Page headers
      headlineLarge: GoogleFonts.inter(fontSize: 20, fontWeight: semiBold, color: textColor, letterSpacing: -0.5),
      headlineMedium: GoogleFonts.inter(fontSize: 18, fontWeight: semiBold, color: textColor, letterSpacing: -0.2),
      headlineSmall: GoogleFonts.inter(fontSize: 16, fontWeight: semiBold, color: textColor),

      // Titles: Section headers, Dialog titles
      titleLarge: GoogleFonts.inter(fontSize: 16, fontWeight: medium, color: textColor),
      titleMedium: GoogleFonts.inter(fontSize: 15, fontWeight: medium, color: textColor),
      titleSmall: GoogleFonts.inter(fontSize: 14, fontWeight: medium, color: textColor),

      // Body: Standard text, Table content
      bodyLarge: GoogleFonts.inter(fontSize: 15, fontWeight: regular, color: textColor),
      bodyMedium: GoogleFonts.inter(fontSize: 14, fontWeight: regular, color: textColor), // Default
      bodySmall: GoogleFonts.inter(fontSize: 13, fontWeight: regular, color: textColor.withOpacity(0.7)),

      // Labels: Buttons, Tags, Captions
      labelLarge: GoogleFonts.inter(fontSize: 14, fontWeight: semiBold, color: textColor),
      labelMedium: GoogleFonts.inter(fontSize: 12, fontWeight: medium, color: textColor.withOpacity(0.7)),
      labelSmall: GoogleFonts.inter(fontSize: 11, fontWeight: semiBold, color: textColor.withOpacity(0.6), letterSpacing: 0.5),
    );
  }
}

