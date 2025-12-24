import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';
export 'app_colors.dart';

class ThemeProvider extends ChangeNotifier {
  // Config
  ThemeMode _themeMode = ThemeMode.light;
  Color _primaryColor = const Color(0xFF0EA5E9); // Sky Blue (softer, professional)

  // Getters
  ThemeMode get themeMode => _themeMode;
  Color get primaryColor => _primaryColor;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  // Methods
  void setPrimaryColor(Color color) {
    _primaryColor = color;
    notifyListeners();
  }

  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  // Helper to parse Hex
  static Color parseColor(String hex) {
    hex = hex.replaceAll('#', '');
    if (hex.length == 6) {
      hex = 'FF$hex';
    }
    try {
      return Color(int.parse('0x$hex'));
    } catch (e) {
      return const Color(0xFF0EA5E9); // Sky Blue fallback
    }
  }

  // Theme Generation
  ThemeData get lightTheme {
    final base = ThemeData.light();
    return _buildTheme(base, Brightness.light);
  }

  ThemeData get darkTheme {
    final base = ThemeData.dark();
    return _buildTheme(base, Brightness.dark);
  }

  ThemeData _buildTheme(ThemeData base, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    
    // Color Palette
    final bg = isDark ? AppColors.slate900 : AppColors.slate50;
    final surface = isDark ? AppColors.slate800 : Colors.white;
    final text = isDark ? AppColors.slate50 : AppColors.slate900;
    final border = isDark ? AppColors.slate700 : AppColors.slate200;
    final inputFill = isDark ? AppColors.slate800 : Colors.white;

    return base.copyWith(
      useMaterial3: true,
      brightness: brightness,
      primaryColor: _primaryColor,
      scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: _primaryColor,
        brightness: brightness,
        primary: _primaryColor,
        surface: surface,
        onSurface: text,
        outline: border,
      ),
      textTheme: GoogleFonts.interTextTheme(base.textTheme).apply(
        bodyColor: text,
        displayColor: text,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: text,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: isDark ? AppColors.slate400 : AppColors.slate600),
        titleTextStyle: TextStyle(color: text, fontSize: 16, fontWeight: FontWeight.bold),
        shape: Border(bottom: BorderSide(color: border)),
      ),
      dividerTheme: DividerThemeData(
        color: border,
        thickness: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFill,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppTheme.radius), borderSide: BorderSide(color: border)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppTheme.radius), borderSide: BorderSide(color: border)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppTheme.radius), borderSide: BorderSide(color: _primaryColor, width: 2)),
        labelStyle: const TextStyle(color: AppColors.slate500),
        hintStyle: const TextStyle(color: AppColors.slate400),
      ),
      iconTheme: const IconThemeData(color: AppColors.slate500),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _primaryColor, // Use dynamic primary
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: _primaryColor,
           side: BorderSide(color: border),
           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        ),
      ),
      /*
      cardTheme: CardTheme(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radius),
          side: BorderSide(color: border),
        ),
      ),
      */
    );
  }
}



// V2 Theme Data Constants
class AppTheme {
  static const double radius = 12.0; 
}
