import 'package:flutter/material.dart';

/// Premium Color System
/// Light Mode: Vercel/Supabase aesthetic (warm grays, subtle accents)
/// Dark Mode: Antigravity aesthetic (deep blacks, vibrant glows)
class AppColors {
  // ============ PRIMARY BRAND ============
  static const primary = Color(0xFF0EA5E9); // Sky Blue (professional)
  static const primaryDark = Color(0xFF0284C7); // Darker variant
  
  // ============ LIGHT MODE (Vercel/Supabase) ============
  // Backgrounds
  static const lightBg = Color(0xFFFAFAFA);        // Warm gray, not pure white
  static const lightSurface = Color(0xFFFFFFFF);   // Pure white for cards
  static const lightSurfaceHover = Color(0xFFF5F5F5); // Subtle hover
  
  // Text
  static const lightText = Color(0xFF171717);      // Near black
  static const lightTextSecondary = Color(0xFF737373); // Medium gray
  static const lightTextTertiary = Color(0xFFA3A3A3);  // Light gray
  
  // Borders (Ultra-light like Marka & PWA reference)
  static const lightBorder = Color(0xFFF1F5F9);    // Slate-100, barely visible
  static const lightBorderHover = Color(0xFFE2E8F0); // Slate-200, hover state
  
  // ============ DARK MODE (Antigravity) ============
  // Backgrounds
  static const darkBg = Color(0xFF0A0A0A);         // Deep black
  static const darkSurface = Color(0xFF171717);    // Elevated surface
  static const darkSurfaceHover = Color(0xFF262626); // Hover state
  
  // Text
  static const darkText = Color(0xFFFAFAFA);       // Near white
  static const darkTextSecondary = Color(0xFFA3A3A3); // Medium gray
  static const darkTextTertiary = Color(0xFF737373);  // Darker gray
  
  // Borders
  static const darkBorder = Color(0xFF262626);     // Subtle border
  static const darkBorderHover = Color(0xFF404040); // Hover state
  
  // ============ SLATE SCALE (Legacy support) ============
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

  // ============ SEMANTIC COLORS ============
  static const success = Color(0xFF10B981);  // Emerald
  static const warning = Color(0xFFF59E0B);  // Amber
  static const error = Color(0xFFEF4444);    // Red
  static const info = Color(0xFF3B82F6);     // Blue

  // ============ ACCENT COLORS ============
  static const emerald = Color(0xFF10B981);  // Growth / Sales
  static const blue = Color(0xFF3B82F6);     // Customers / Active
  static const violet = Color(0xFF8B5CF6);   // Orders / Total
  static const amber = Color(0xFFF59E0B);    // Low Stock / Warning
  static const rose = Color(0xFFF43F5E);     // Error / Decrease
  static const whatsapp = Color(0xFF25D366); // WhatsApp green
}
