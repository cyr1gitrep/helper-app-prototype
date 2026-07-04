import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTheme {
  static ThemeData get lightTheme {
    final fontFamily = GoogleFonts.inter().fontFamily;
    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.surface,
        error: AppColors.danger,
      ),
      scaffoldBackgroundColor: AppColors.background,
      textTheme: const TextTheme(
        displayLarge: TextStyle(fontWeight: FontWeight.w900, color: AppColors.textPrimary, letterSpacing: -1.0),
        displayMedium: TextStyle(fontWeight: FontWeight.w900, color: AppColors.textPrimary, letterSpacing: -0.5),
        displaySmall: TextStyle(fontWeight: FontWeight.w900, color: AppColors.textPrimary, letterSpacing: -0.5),
        headlineLarge: TextStyle(fontWeight: FontWeight.w900, color: AppColors.textPrimary, letterSpacing: -0.5),
        headlineMedium: TextStyle(fontWeight: FontWeight.w900, color: AppColors.textPrimary, letterSpacing: -0.5),
        headlineSmall: TextStyle(fontWeight: FontWeight.w900, color: AppColors.textPrimary, letterSpacing: -0.5),
        titleLarge: TextStyle(fontWeight: FontWeight.w900, color: AppColors.textPrimary, fontSize: 20, letterSpacing: -0.5),
        titleMedium: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary, fontSize: 16, letterSpacing: -0.2),
        titleSmall: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textSecondary, fontSize: 14, letterSpacing: -0.2),
        bodyLarge: TextStyle(fontWeight: FontWeight.w400, color: AppColors.textPrimary, fontSize: 16, letterSpacing: 0),
        bodyMedium: TextStyle(fontWeight: FontWeight.w400, color: AppColors.textSecondary, fontSize: 14, letterSpacing: 0),
        bodySmall: TextStyle(fontWeight: FontWeight.w400, color: AppColors.textMuted, fontSize: 12, letterSpacing: 0.1),
        labelLarge: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary, fontSize: 14, letterSpacing: 0.1),
      ),
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w900,
          color: AppColors.textPrimary,
          letterSpacing: -0.5,
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    final fontFamily = GoogleFonts.inter().fontFamily;
    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.textPrimary,
        error: AppColors.danger,
      ),
      scaffoldBackgroundColor: AppColors.textPrimary,
      textTheme: const TextTheme(
        displayLarge: TextStyle(fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -1.0),
        displayMedium: TextStyle(fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -0.5),
        displaySmall: TextStyle(fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -0.5),
        headlineLarge: TextStyle(fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -0.5),
        headlineMedium: TextStyle(fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -0.5),
        headlineSmall: TextStyle(fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -0.5),
        titleLarge: TextStyle(fontWeight: FontWeight.w900, color: Colors.white, fontSize: 20, letterSpacing: -0.5),
        titleMedium: TextStyle(fontWeight: FontWeight.w600, color: Colors.white, fontSize: 16, letterSpacing: -0.2),
        titleSmall: TextStyle(fontWeight: FontWeight.w600, color: Colors.white70, fontSize: 14, letterSpacing: -0.2),
        bodyLarge: TextStyle(fontWeight: FontWeight.w400, color: Colors.white, fontSize: 16, letterSpacing: 0),
        bodyMedium: TextStyle(fontWeight: FontWeight.w400, color: Colors.white70, fontSize: 14, letterSpacing: 0),
        bodySmall: TextStyle(fontWeight: FontWeight.w400, color: Colors.white54, fontSize: 12, letterSpacing: 0.1),
        labelLarge: TextStyle(fontWeight: FontWeight.w600, color: Colors.white, fontSize: 14, letterSpacing: 0.1),
      ),
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w900,
          color: Colors.white,
          letterSpacing: -0.5,
        ),
      ),
    );
  }
}
