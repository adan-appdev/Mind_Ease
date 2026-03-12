import 'dart:ui';
import 'package:flutter/material.dart';

class Glass extends StatelessWidget {
  final Widget child;
  final double radius;
  final double blur;

  /// Semakin kecil => semakin transparan
  final double topOpacity;
  final double bottomOpacity;

  final double borderOpacity;
  final double shadowOpacity;

  final EdgeInsetsGeometry? padding;

  const Glass({
    super.key,
    required this.child,
    this.radius = 22,
    this.blur = 10,
    this.topOpacity = 0.15,
    this.bottomOpacity = 0.03,
    this.borderOpacity = 0.12,
    this.shadowOpacity = 0.20,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final content =
        padding == null ? child : Padding(padding: padding!, child: child);

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withOpacity(topOpacity),
                Colors.white.withOpacity(bottomOpacity),
              ],
            ),
            border: Border.all(color: Colors.white.withOpacity(borderOpacity)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(shadowOpacity),
                blurRadius: 26,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          child: content,
        ),
      ),
    );
  }
}