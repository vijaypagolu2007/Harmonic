import 'package:flutter/material.dart';
import '../models/color_palette_model.dart';

class ColorPaletteService {
  Future<ColorPaletteModel> extractFromImage(ImageProvider imageProvider) async {
    return const ColorPaletteModel(
      primary: Color(0xFFFF8906),
      secondary: Color(0xFFE53170),
      tertiary: Color(0xFF7F5AF0),
    );
  }
}
