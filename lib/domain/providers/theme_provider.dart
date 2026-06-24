import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../data/services/color_palette_service.dart';
import '../../data/models/color_palette_model.dart';
export '../../data/models/color_palette_model.dart';

final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.system);

final dynamicThemeProvider = StateProvider<DynamicTheme>((ref) => DynamicTheme.defaultTheme);

final colorPaletteProvider = FutureProvider.family<ColorPaletteModel, ImageProvider>((ref, imageProvider) async {
  final service = ColorPaletteService();
  return await service.extractFromImage(imageProvider);
});

final adaptiveThemeProvider = Provider<ThemeData>((ref) {
  final themeMode = ref.watch(themeModeProvider);
  final dynamicTheme = ref.watch(dynamicThemeProvider);
  
  // Determine base brightness
  final brightness = switch (themeMode) {
    ThemeMode.light => Brightness.light,
    ThemeMode.dark => Brightness.dark,
    ThemeMode.system => dynamicTheme.isDark ? Brightness.dark : Brightness.light,
  };
  
  // Build theme with dynamic colors
  final baseTheme = brightness == Brightness.dark 
      ? AppTheme.darkTheme 
      : AppTheme.lightTheme;
      
  return baseTheme.copyWith(
    colorScheme: baseTheme.colorScheme.copyWith(
      primary: dynamicTheme.accent,
      secondary: dynamicTheme.vibrant,
      surface: dynamicTheme.surface,
    ),
  );
});
