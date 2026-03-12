import 'package:flutter/material.dart';
import 'package:mind_ease_ui/theme/me_theme.dart';

class Wallpaper extends StatelessWidget {
  final Widget child;
  const Wallpaper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Image.asset(MeTheme.wallpaper, fit: BoxFit.cover),
        ),
        Positioned.fill(
          child: Container(
            color: MeTheme.overlayColor.withOpacity(MeTheme.overlayOpacity),
          ),
        ),
        child,
      ],
    );
  }
}