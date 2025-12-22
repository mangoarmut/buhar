import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';

class ThemeProvider extends ChangeNotifier {
  static const String _themeKey = 'theme_mode';
  // V2: Support Dark Mode but default to Light for now (Corporate Look)
  final ThemeMode _themeMode = ThemeMode.light;

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  ThemeProvider() {
    // _loadTheme(); // Persist later if needed
  }

  Future<void> toggleTheme() async {
    // notifyListeners();
  }
}

// V2 Design System: Slate Scale
class AppColors {
  // Primary Brand (Orange kept for contrast/action)
  static const primary = Color(0xFFF97316); 
  
  // Slate Scale (Cool Gray)
  static const slate50 = Color(0xFFF8FAFC);
  static const slate100 = Color(0xFFF1F5F9);
  static const slate200 = Color(0xFFE2E8F0);
  static const slate300 = Color(0xFFCBD5E1);
  static const slate400 = Color(0xFF94A3B8);
  static const slate500 = Color(0xFF64748B);
  static const slate600 = Color(0xFF475569);
  static const slate700 = Color(0xFF334155);
  static const slate800 = Color(0xFF1E293B);
  static const slate900 = Color(0xFF0F172A);

  // Semantic Colors
  static const success = Color(0xFF10B981); // Emerald
  static const warning = Color(0xFFF59E0B); // Amber
  static const error = Color(0xFFEF4444);   // Red
  static const info = Color(0xFF3B82F6);    // Blue

  // Legacy / Compat
  static const whatsapp = Color(0xFF25D366); 
  static const darkSidebar = slate800;
  static const lightSidebar = slate50;
  static const lightSidebarBorder = slate200;

  // Light Theme Mapping
  static const lightBackground = slate50;
  static const lightSurface = Colors.white;
  static const lightBorder = slate200;
  static const lightText = slate900;
  static const lightTextSecondary = slate500;
  static const lightInput = Colors.white;

  // Flowkit Inspired Accents
  static const emerald = Color(0xFF10B981); // Growth / Sales
  static const blue = Color(0xFF3B82F6);    // Customers / Active
  static const violet = Color(0xFF8B5CF6);  // Orders / Total
  static const amber = Color(0xFFF59E0B);   // Low Stock / Warning
  static const rose = Color(0xFFF43F5E);    // Error / Decrease
  
  // Dark Theme Mapping (Future Proofing)
  static const darkBackground = slate900;
  static const darkSurface = slate800;
  static const darkBorder = slate700;
  static const darkText = slate50;
  static const darkTextSecondary = slate400;
}

// V2 Theme Data
class AppTheme {
  static const double radius = 12.0; // Modern smooth corners

  static ThemeData get lightTheme {
    final base = ThemeData.light();
    return base.copyWith(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: AppColors.lightBackground,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        surface: AppColors.lightSurface,
        onSurface: AppColors.lightText,
        outline: AppColors.lightBorder,
      ),
      textTheme: GoogleFonts.interTextTheme(base.textTheme).apply(
        bodyColor: AppColors.lightText,
        displayColor: AppColors.lightText,
      ),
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
        iconTheme: IconThemeData(color: AppColors.slate600),
        titleTextStyle: TextStyle(color: AppColors.slate900, fontSize: 16, fontWeight: FontWeight.bold),
        shape: Border(bottom: BorderSide(color: AppColors.lightBorder)),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.lightBorder,
        thickness: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.lightInput,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: const BorderSide(color: AppColors.slate200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: const BorderSide(color: AppColors.slate200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        labelStyle: const TextStyle(color: AppColors.slate500),
        hintStyle: const TextStyle(color: AppColors.slate400),
      ),
      iconTheme: const IconThemeData(color: AppColors.slate500),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.slate900, // Black buttons for primary actions
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.slate700,
          side: const BorderSide(color: AppColors.slate200),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        ),
      ),
    );
  }
}
