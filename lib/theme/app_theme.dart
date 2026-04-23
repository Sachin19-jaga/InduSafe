// lib/theme/app_theme.dart
import 'package:flutter/material.dart';

class AppColors {
  static const bg          = Color(0xFF0B0C18);
  static const sidebar     = Color(0xFF0E0F1E);
  static const card        = Color(0xFF12131F);
  static const border      = Color(0xFF1E2240);
  static const textPrimary = Color(0xFFDDE3F0);
  static const textMuted   = Color(0xFF6677AA);
  static const accent      = Color(0xFF4DA6FF);
  static const blue        = Color(0xFF7EB8FF);
  static const normal      = Color(0xFF00C896);
  static const warning     = Color(0xFFFFAA00);
  static const critical    = Color(0xFFFF3B3B);
  static const offline     = Color(0xFF888888);

  // Light mode
  static const lightBg     = Color(0xFFF0F4FF);
  static const lightCard   = Color(0xFFFFFFFF);
  static const lightBorder = Color(0xFFDDE3F0);
  static const lightText   = Color(0xFF1A1D2E);
  static const lightMuted  = Color(0xFF556688);

  static Color status(String s) {
    switch (s) {
      case 'critical': return critical;
      case 'warning':  return warning;
      case 'normal':   return normal;
      default:         return offline;
    }
  }

  static Color health(int score) {
    if (score >= 80) return normal;
    if (score >= 50) return warning;
    if (score >= 20) return const Color(0xFFFF7700);
    return critical;
  }
}

class AppTheme {
  static ThemeData dark() => ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.bg,
    primaryColor: AppColors.accent,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.accent,
      secondary: AppColors.normal,
      surface: AppColors.card,
    ),
    cardColor: AppColors.card,
    dividerColor: AppColors.border,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.sidebar,
      foregroundColor: AppColors.textPrimary,
      elevation: 0,
      centerTitle: false,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.card,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.accent),
      ),
      hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 13),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    ),
  );

  static ThemeData light() => ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: AppColors.lightBg,
    primaryColor: AppColors.accent,
    colorScheme: const ColorScheme.light(
      primary: AppColors.accent,
      secondary: AppColors.normal,
      surface: AppColors.lightCard,
    ),
    cardColor: AppColors.lightCard,
    dividerColor: AppColors.lightBorder,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.lightCard,
      foregroundColor: AppColors.lightText,
      elevation: 0,
      centerTitle: false,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.lightCard,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.lightBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.lightBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.accent),
      ),
      hintStyle: const TextStyle(color: AppColors.lightMuted, fontSize: 13),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    ),
  );
}
