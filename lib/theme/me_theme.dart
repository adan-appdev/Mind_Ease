import 'package:flutter/material.dart';

class MeTheme {
  // Background
  static const String wallpaper = 'assets/image/wp_chat_screen.jpg';
  static const Color overlayColor = Color(0xFF06121A);
  static const double overlayOpacity = 0.62; // <- lebih transparan

  // Brand accents (match wallpaper: teal/cyan/blue)
  static const Color teal = Color(0xFF00C2A8);
  static const Color cyan = Color(0xFF0AA6C6);
  static const Color blue = Color(0xFF2F6BFF);

  static const LinearGradient gradPrimary = LinearGradient(
    colors: [teal, cyan],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient gradSecondary = LinearGradient(
    colors: [blue, cyan],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient gradDanger = LinearGradient(
    colors: [Color(0xFFFF5252), Color(0xFFFF1744)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}