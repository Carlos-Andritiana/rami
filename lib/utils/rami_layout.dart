import 'package:flutter/material.dart';

class RamiLayout {
  static const botNames = ['Nord', 'Est', 'Ouest'];
  static const avatarColors = [
    Color(0xFFF59E0B),
    Color(0xFF3B82F6),
    Color(0xFFEC4899),
    Color(0xFF8B5CF6),
  ];
  static Color avatarColor(int i) => avatarColors[i % avatarColors.length];
}
