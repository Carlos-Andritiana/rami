import 'package:flutter/services.dart';

class RamiHapticsService {
  static void light() => HapticFeedback.lightImpact();
  static void medium() => HapticFeedback.mediumImpact();
  static void success() => HapticFeedback.heavyImpact();
  static void select() => HapticFeedback.selectionClick();
}
