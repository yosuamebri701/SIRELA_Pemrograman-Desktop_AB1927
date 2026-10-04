import 'package:flutter/material.dart';

/// Palet warna utama aplikasi SIRELA, diambil dari desain:
/// ungu/indigo sebagai warna utama, oranye sebagai aksen.
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF4F3FE0);
  static const Color primaryDark = Color(0xFF3B2FB0);
  static const Color primaryLight = Color(0xFFEDEBFC);

  static const Color accentOrange = Color(0xFFF5A623);
  static const Color accentGreen = Color(0xFF1FA971);
  static const Color accentRed = Color(0xFFE5484D);

  static const Color background = Color(0xFFF6F6FB);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE3E2F2);

  static const Color textPrimary = Color(0xFF1F1B3A);
  static const Color textSecondary = Color(0xFF6B6886);
  static const Color textMuted = Color(0xFF9D9AB8);
}

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      fontFamily: 'Roboto',
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: AppColors.accentOrange,
        surface: AppColors.surface,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.background,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          elevation: 0,
        ),
      ),
    );
  }
}
