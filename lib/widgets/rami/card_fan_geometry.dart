import 'dart:math' as math;

import '../../utils/rami_constants.dart';

class CardFanGeometry {
  static const double radius = 250;

  static double cardWidth(double available, {required bool compact}) =>
      (available / 6.6)
          .clamp(compact ? 38.0 : 46.0, compact ? 54.0 : 64.0)
          .toDouble();

  static double stepAngle({
    required double available,
    required double cardWidth,
    required int count,
    required double lift,
    double? maxFanHeight,
  }) {
    if (count <= 1) return 0;
    final step = ((available - cardWidth - 50) / (count - 1))
        .clamp(0.0, cardWidth * 0.62)
        .toDouble();
    var angle = step / radius;
    if (maxFanHeight != null) {
      final center = (count - 1) / 2;
      final cardHeight =
          cardWidth * RamiConstants.cardH / RamiConstants.cardW;
      final availableDrop = math.max(
        0.0,
        maxFanHeight - cardHeight - 6 - lift - 4,
      );
      final maxAngle = math.acos(
        (1 - availableDrop / radius).clamp(-1.0, 1.0),
      );
      angle = math.min(angle, maxAngle / center);
    }
    return angle;
  }

  static double drop(int count, double stepAngle) {
    final center = (count - 1) / 2;
    return radius * (1 - math.cos(center * stepAngle));
  }

  static double top(double angle, double lift) =>
      6 + radius * (1 - math.cos(angle)) + lift;

  static double handHeight({
    required int count,
    required double cardWidth,
    required double stepAngle,
    required double lift,
  }) {
    final cardHeight = cardWidth * RamiConstants.cardH / RamiConstants.cardW;
    return cardHeight + 6 + drop(count, stepAngle) + lift + 4;
  }
}
