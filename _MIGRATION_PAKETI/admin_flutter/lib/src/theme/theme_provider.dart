import 'package:flutter/material.dart';
import 'fuse_typography.dart';
import 'app_colors.dart';
export 'app_colors.dart';

class ThemeProvider extends ChangeNotifier {
  // ... (keep existing properties)
  ThemeMode _themeMode = ThemeMode.light;
  Color _primaryColor = const Color(0xFF0EA5E9); 

  // ... (keep getters and methods)
  ThemeMode get themeMode => _themeMode;
  Color get primaryColor => _primaryColor;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  void setPrimaryColor(Color color) {
    _primaryColor = color;
    notifyListeners();
  }

  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  static Color parseColor(String hex) {
    hex = hex.replaceAll('#', '');
    if (hex.length == 6) {
      hex = 'FF$hex';
    }
    try {
      return Color(int.parse('0x$hex'));
    } catch (e) {
      return const Color(0xFF0EA5E9);
    }
  }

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
    
    final bg = isDark ? AppColors.darkBg : AppColors.lightBg;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final surfaceHover = isDark ? AppColors.darkSurfaceHover : AppColors.lightSurfaceHover;
    final text = isDark ? AppColors.darkText : AppColors.lightText;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return base.copyWith(
      useMaterial3: true,
      brightness: brightness,
      primaryColor: _primaryColor,
      scaffoldBackgroundColor: bg,
      canvasColor: bg,
      cardColor: surface,
      dividerColor: border, // Ultra-light border for table dividers
      
      colorScheme: ColorScheme.fromSeed(
        seedColor: _primaryColor,
        brightness: brightness,
        primary: _primaryColor,
        surface: surface,
        onSurface: text,
        outline: border,
        surfaceContainerHighest: surfaceHover,
        error: AppColors.error,
      ),
      
      textTheme: FuseTypography.buildTextTheme(text),
      
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: text,
        surfaceTintColor: Colors.transparent, // Fix pink tint
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: textSecondary),
        titleTextStyle: TextStyle(
          color: text,
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
        ),
        shape: Border(bottom: BorderSide(color: border, width: 1)),
      ),
      
      dividerTheme: DividerThemeData(
        color: border,
        thickness: 1,
        space: 1,
      ),
      
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.radius),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.radius),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.radius),
          borderSide: BorderSide(color: _primaryColor, width: 1.5),
        ),
        hoverColor: surfaceHover,
        labelStyle: TextStyle(color: textSecondary),
        hintStyle: TextStyle(color: textSecondary.withOpacity(0.6)),
      ),
      
      iconTheme: IconThemeData(color: textSecondary),
      
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radius),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            letterSpacing: -0.2,
          ),
        ),
      ),
      
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: text,
          side: BorderSide(color: border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radius),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            letterSpacing: -0.2,
          ),
        ),
      ),
      
      cardTheme: CardThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent, // Fix pink tint
        elevation: 0,
        shadowColor: Colors.black.withOpacity(0.04),
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16), // Match Marka & PWA reference
          side: BorderSide(color: border, width: 1),
        ),
      ),
      
      drawerTheme: DrawerThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent, // Fix pink tint
        elevation: 0,
        shape: const RoundedRectangleBorder(),
      ),
      
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent, // Fix pink tint
      ),
      
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent, // Fix pink tint
        modalBackgroundColor: surface,
      ),
    );
  }
}



// V2 Theme Data Constants
class AppTheme {
  static const double radius = 12.0; 
}
