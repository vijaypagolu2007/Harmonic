import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';

/// Glassmorphism container that blurs whatever is drawn behind it.
/// IMPORTANT: must be placed on top of a gradient/image background,
/// not on a plain opaque Scaffold — otherwise the blur has nothing to render.
class LiquidGlassContainer extends StatelessWidget {
  final Widget child;
  final double blurRadius;
  final double glassOpacity;
  final double borderOpacity;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? tintColor;
  final List<BoxShadow>? shadows;

  const LiquidGlassContainer({
    super.key,
    required this.child,
    this.blurRadius = AppTheme.glassBlurRadius,
    this.glassOpacity = AppTheme.glassOpacityDark,
    this.borderOpacity = AppTheme.glassBorderOpacity,
    this.borderRadius = AppConstants.cornerRadius,
    this.padding,
    this.margin,
    this.tintColor,
    this.shadows,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final effectiveTint = tintColor ??
        (isDark
            ? Colors.white.withValues(alpha: glassOpacity)
            : Colors.white.withValues(alpha: glassOpacity + 0.15));

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: shadows ??
            [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.25),
                blurRadius: 24,
                spreadRadius: -2,
                offset: const Offset(0, 6),
              ),
            ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurRadius, sigmaY: blurRadius),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              // Semi-transparent fill — this is what makes it look "glassy"
              color: effectiveTint,
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(
                color: Colors.white.withValues(alpha: borderOpacity),
                width: 0.8,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Widget for displaying song artwork (Uint8List bytes).
/// Shows a beautiful gradient placeholder when no artwork is available.
class SongArtwork extends StatelessWidget {
  final Uint8List? artwork;
  final double size;
  final double borderRadius;
  final String songTitle;

  const SongArtwork({
    super.key,
    required this.artwork,
    required this.songTitle,
    this.size = 48,
    this.borderRadius = 10,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        width: size,
        height: size,
        child: artwork != null
            ? Image.memory(
                artwork!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _buildPlaceholder(),
              )
            : _buildPlaceholder(),
      ),
    );
  }

  Widget _buildPlaceholder() {
    // Generate a deterministic color from the song title
    final hash = songTitle.codeUnits.fold(0, (a, b) => a + b);
    final hue = (hash * 47) % 360;
    final color1 = HSLColor.fromAHSL(1, hue.toDouble(), 0.6, 0.4).toColor();
    final color2 =
        HSLColor.fromAHSL(1, (hue + 40) % 360, 0.7, 0.5).toColor();

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color1, color2],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.music_note_rounded,
          color: Colors.white.withValues(alpha: 0.9),
          size: size * 0.45,
        ),
      ),
    );
  }
}
