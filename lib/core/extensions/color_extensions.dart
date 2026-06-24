import 'package:flutter/material.dart';

extension ColorExtensions on Color {
  Color get contrastColor {
    final double relativeLuminance = computeLuminance();
    return relativeLuminance > 0.5 ? Colors.black : Colors.white;
  }
}

extension DurationExtensions on Duration {
  String get formatted {
    final minutes = inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = inSeconds.remainder(60).toString().padLeft(2, '0');
    if (inHours > 0) {
      return '$inHours:$minutes:$seconds';
    }
    return '$minutes:$seconds';
  }
}
