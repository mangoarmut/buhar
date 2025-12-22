import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';

class ThemeProvider extends ChangeNotifier {
  static const String _themeKey = 'theme_mode';
  // Force Light Mode always
  final ThemeMode _themeMode = ThemeMode.light;

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => false;

  ThemeProvider() {
    // No need to load theme, always light
  }

  Future<void> _loadTheme() async {
    // No-op
  }

  Future<void> toggleTheme() async {
    // No-op: Dark mode disabled
    notifyListeners();
  }

  Future<void> setTheme(ThemeMode mode) async {
    // No-op
  }
}

// Shadcn UI Color Palette (OKLCH Converted)
// Shadcn UI Color Palette (Zinc/Slate Version) - Corporate Edit
class AppColors {
  // Primary (Deep Orange - Brand)
  static const primary = Color(0xFFF97316); 
  
  // Dark Theme Colors (Zinc Scale - Soft Dark)
  static const darkBackground = Color(0xFF0F172A); // Zinc 900
  static const darkSurface = Color(0xFF1E293B);    // Zinc 800 (Cards/Sidebar)
  static const darkBorder = Color(0xFF334155);     // Zinc 700
  static const darkInput = Color(0xFF1E293B);      // Zinc 800
  static const darkSidebar = Color(0xFF1E293B);    // Zinc 800 (Matches Surface, lighter than BG)
  
  // Light Theme Colors (Neutral Scale - Standard Clean)
  static const lightBackground = Color(0xFFF9FAFB); // Gray 50 (Warm/Neutral, no blue tint)
  static const lightSurface = Color(0xFFFFFFFF);    // White
  static const lightBorder = Color(0xFFE5E7EB);     // Gray 200 (Subtle Border)
  static const lightInput = Color(0xFFFFFFFF);      // White inputs for clean look (or Gray 50)
  static const lightSidebar = Color(0xFFFFFFFF);    // White Sidebar
  static const lightSidebarBorder = Color(0xFFE5E7EB); // Gray 200

  // Text Colors
  static const darkText = Color(0xFFF9FAFB);
  static const darkTextSecondary = Color(0xFF9CA3AF);
  static const lightText = Color(0xFF111827);       // Gray 900 (Sharp black-ish)
  static const lightTextSecondary = Color(0xFF6B7280); // Gray 500

  // Status Colors (Standardized)
  static const success = Color(0xFF10B981); // Emerald 500
  static const warning = Color(0xFFF59E0B); // Amber 500
  static const error = Color(0xFFEF4444);   // Red 500
  static const info = Color(0xFF3B82F6);    // Blue 500
  static const whatsapp = Color(0xFF25D366); // WhatsApp Brand
}

// Theme Data Factory
class AppTheme {
  static const double radius = 8.0; // Sharper corners for corporate look

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: AppColors.lightBackground,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        secondary: AppColors.primary,
        surface: AppColors.lightSurface,
        background: AppColors.lightBackground,
        onPrimary: Colors.white,
        onSurface: AppColors.lightText,
        outline: AppColors.lightBorder,
      ),
      textTheme: GoogleFonts.interTextTheme(ThemeData.light().textTheme).apply(
        bodyColor: AppColors.lightText,
        displayColor: AppColors.lightText,
      ),
      // cardTheme removed to avoid version conflict (CardTheme vs CardThemeData)
      /*
      cardTheme: CardTheme(
        color: AppColors.lightSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: const BorderSide(color: AppColors.lightBorder),
        ),
      ),
      */
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.lightSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: AppColors.lightText),
        titleTextStyle: TextStyle(color: AppColors.lightText, fontSize: 18, fontWeight: FontWeight.bold),
        shape: Border(bottom: BorderSide(color: AppColors.lightBorder)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.lightInput, // Light Gray background for contrast on White cards
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: const BorderSide(color: AppColors.lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: const BorderSide(color: AppColors.lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      dividerColor: AppColors.lightBorder,
      iconTheme: const IconThemeData(color: AppColors.lightTextSecondary),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: AppColors.lightSidebar,
        selectedIconTheme: IconThemeData(color: AppColors.primary),
        unselectedIconTheme: IconThemeData(color: AppColors.lightTextSecondary),
        selectedLabelTextStyle: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
        unselectedLabelTextStyle: TextStyle(color: AppColors.lightTextSecondary),
        useIndicator: true,
        indicatorColor: Color(0xFFFFF7ED), 
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: AppColors.darkBackground,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        secondary: AppColors.primary,
        surface: AppColors.darkSurface,
        background: AppColors.darkBackground,
        onPrimary: Colors.white,
        onSurface: AppColors.darkText,
        outline: AppColors.darkBorder,
      ),
      textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme).apply(
        bodyColor: AppColors.darkText,
        displayColor: AppColors.darkText,
      ),
      // cardTheme removed to avoid version conflict
      /*
      cardTheme: CardTheme(
        color: AppColors.darkSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: const BorderSide(color: AppColors.darkBorder, width: 1),
        ),
      ),
      */
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.darkSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: AppColors.darkText),
        titleTextStyle: TextStyle(color: AppColors.darkText, fontSize: 18, fontWeight: FontWeight.bold),
        shape: Border(bottom: BorderSide(color: AppColors.darkBorder)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkInput,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      dividerColor: AppColors.darkBorder,
      iconTheme: const IconThemeData(color: AppColors.darkTextSecondary),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: AppColors.darkSidebar,
        selectedIconTheme: IconThemeData(color: Colors.white),
        unselectedIconTheme: IconThemeData(color: AppColors.darkTextSecondary),
        selectedLabelTextStyle: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        unselectedLabelTextStyle: TextStyle(color: AppColors.darkTextSecondary),
        useIndicator: true,
        indicatorColor: AppColors.primary,
      ),
    );
  }
}
