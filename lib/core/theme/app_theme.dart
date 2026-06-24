import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppTheme {
  static const String fontRounded = 'SFPro';
  static const String fontMono = 'SFPro';

  // Glass effect parameters
  static const double glassBlurRadius = 24.0;
  static const double glassOpacityLight = 0.18;
  static const double glassOpacityDark = 0.12;
  static const double glassBorderOpacity = 0.18;
  static const double glassShadowOpacity = 0.25;

  static ThemeData get darkTheme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        fontFamily: fontRounded,
        scaffoldBackgroundColor: Colors.transparent,
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFF8906),
          secondary: Color(0xFFE53170),
          surface: Color(0xFF1A1B2E),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          systemOverlayStyle: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.light,
          ),
        ),
        sliderTheme: SliderThemeData(
          activeTrackColor: const Color(0xFFFF8906),
          inactiveTrackColor: Colors.white.withValues(alpha: 0.15),
          thumbColor: const Color(0xFFFF8906),
          overlayColor: const Color(0xFFFF8906).withValues(alpha: 0.1),
          trackHeight: 3.0,
        ),
      );

  static ThemeData get lightTheme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        fontFamily: fontRounded,
        scaffoldBackgroundColor: Colors.transparent,
      );
}
