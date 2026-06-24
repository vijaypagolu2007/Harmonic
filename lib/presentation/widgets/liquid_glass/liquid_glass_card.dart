import 'package:flutter/material.dart';
import 'liquid_glass_container.dart';

class LiquidGlassCard extends StatelessWidget {
  final Widget child;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final HeroTag? heroTag;

  const LiquidGlassCard({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.padding,
    this.onTap,
    this.heroTag,
  });

  @override
  Widget build(BuildContext context) {
    Widget content = LiquidGlassContainer(
      padding: padding ?? const EdgeInsets.all(16),
      child: SizedBox(
        width: width,
        height: height,
        child: child,
      ),
    );

    if (heroTag != null) {
      content = Hero(tag: heroTag!, child: content);
    }

    if (onTap != null) {
      content = GestureDetector(
        onTap: onTap,
        child: content,
      );
    }

    return content;
  }
}

class HeroTag {
  final String value;
  const HeroTag(this.value);
  
  @override
  String toString() => value;
}
