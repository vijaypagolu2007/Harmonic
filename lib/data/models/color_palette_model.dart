import 'package:flutter/material.dart';

class DynamicTheme {
  final Color background;
  final Color surface;
  final Color accent;
  final Color vibrant;
  final Color muted;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final bool isDark;

  const DynamicTheme({
    required this.background,
    required this.surface,
    required this.accent,
    required this.vibrant,
    required this.muted,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    this.isDark = true,
  });

  static const DynamicTheme defaultTheme = DynamicTheme(
    background: Color(0xFF0F0E17),
    surface: Color(0xFF2E2F3E),
    accent: Color(0xFFFF8906),
    vibrant: Color(0xFFE53170),
    muted: Color(0xFF7F5AF0),
    textPrimary: Color(0xFFFFFFFE),
    textSecondary: Color(0xFFA7A9BE),
    textTertiary: Color(0xFF5F6C7B),
    isDark: true,
  );
}

class ColorPaletteModel {
  final Color primary;
  final Color secondary;
  final Color tertiary;

  const ColorPaletteModel({
    required this.primary,
    required this.secondary,
    required this.tertiary,
  });
}
