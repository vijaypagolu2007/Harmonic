import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'liquid_glass_container.dart';

class LiquidGlassButton extends StatefulWidget {
  final VoidCallback onPressed;
  final Widget child;
  final double? width;
  final double? height;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final Color? tintColor;

  const LiquidGlassButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.width,
    this.height,
    this.borderRadius = 16,
    this.padding,
    this.tintColor,
  });

  @override
  State<LiquidGlassButton> createState() => _LiquidGlassButtonState();
}

class _LiquidGlassButtonState extends State<LiquidGlassButton> 
    with SingleTickerProviderStateMixin {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onPressed,
      behavior: HitTestBehavior.opaque,
      child: AnimatedScale(
        scale: _isPressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutCubic,
        child: LiquidGlassContainer(
          borderRadius: widget.borderRadius,
          padding: widget.padding ?? const EdgeInsets.symmetric(
            horizontal: 24, 
            vertical: 14,
          ),
          tintColor: widget.tintColor,
          child: SizedBox(
            width: widget.width,
            height: widget.height,
            child: Center(child: widget.child),
          ),
        ),
      ),
    ).animate(
      effects: [
        ScaleEffect(
          begin: const Offset(0.95, 0.95),
          end: const Offset(1, 1),
          duration: 300.ms,
          curve: Curves.elasticOut,
        ),
      ],
    );
  }
}
