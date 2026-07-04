import 'package:flutter/material.dart';

class AppColors {
  // Official Brand Palette
  static const Color primary = Color(0xFF1168D9); // Secondary Text / Action Blue
  static const Color secondary = Color(0xFF06BFAD); // Accent Teal

  // Backgrounds & Surfaces
  static const Color background = Color(0xFFF2F2F2); // Primary/Background
  static const Color surface = Color(0xFFFFFFFF); // Pure White
  static const Color surfaceAlt = Color(0xFFF8F8F8); // Very light gray

  // Text colors
  static const Color textPrimary = Color(0xFF041E40); // Primary Text
  static const Color textSecondary = Color(0xFF1168D9); // Secondary Text
  static const Color textMuted = Color(0xFFC7C7CC); // Light Gray

  // Dividers & Borders
  static const Color border = Color(0xFF147DD9); // Dividers / Borders

  // Status Colors
  static const Color success = Color(0xFF34C759);
  static const Color warning = Color(0xFFFF9500);
  static const Color danger = Color(0xFFFF3B30);

  // Brand Gradient (Teal to Blue)
  static const LinearGradient storyRingGradient = LinearGradient(
    colors: [
      Color(0xFF06BFAD),
      Color(0xFF1168D9),
    ],
    begin: Alignment.bottomLeft,
    end: Alignment.topRight,
  );

  // Legacy mappings to prevent compilation errors temporarily
  static const Color darkNavy = textPrimary;
  static const Color secondaryBlue = primary;
  static const Color lighterBlue = Color(0xFF5AC8FA);
  static const Color tealCyan = secondary;
  static const Color lightGrey = background;
  static const Color glass = surface;
  static const Color glassBorder = border;
  static const Color gradientA = Color(0x261168D9);
  static const Color gradientB = Color(0x1F1168D9);
  static const Color gradientC = Color(0x2606BFAD);
  static const LinearGradient brandGradient = storyRingGradient;
}
