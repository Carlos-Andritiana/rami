import 'package:flutter/material.dart';

class RamiColors {
  static const feltLight = Color(0xFF1F7A4D);
  static const feltDark = Color(0xFF0B3B27);
  static const gold = Color(0xFFF5C451);
  static const cardBack = Color(0xFF1B3A8C);
  static const ink = Color(0xFF111827);
  static const danger = Color(0xFFEF4444);
}

ThemeData ramiTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: RamiColors.feltLight,
      brightness: Brightness.dark,
    ),
    scaffoldBackgroundColor: RamiColors.feltDark,
  );
}
