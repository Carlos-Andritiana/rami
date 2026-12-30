import 'dart:math' as math;

import '../../utils/rami_constants.dart';

/// Géométrie des mains façon Belote : cartes à plat, superposées et alignées.
class CardHandLayout {
  static const double preferredCardWidth = RamiConstants.cardW;
  static const double minOverlap = 10;

  static double cardHeight(double cardWidth) =>
      RamiConstants.cardHeight(cardWidth);

  /// Largeur de la main du joueur : 80 par défaut (comme Belote), réduite
  /// uniquement si la largeur disponible ne suffit plus.
  static double playerCardWidth(
    double available, {
    required int count,
    required bool compact,
  }) {
    if (count <= 1) {
      return math.min(preferredCardWidth, math.max(available, 0));
    }
    if (preferredCardWidth + (count - 1) * minOverlap <= available) {
      return preferredCardWidth;
    } 
    const ratio = minOverlap / preferredCardWidth;
    final w = (available / (1 + (count - 1) * ratio))
        .clamp(compact ? 32.0 : 40.0, preferredCardWidth);
    return w.toDouble();
  }

  /// Superposition horizontale : 36 px (Belote) tant que ça rentre.
  static double overlap(
    double available,
    double cardWidth,
    int count, {
    double? preferred,
  }) {
    if (count <= 1) return 0;
    final pref = preferred ?? preferredCardWidth * 0.45;
    final fit = (available - cardWidth) / (count - 1);
    return math.min(pref, math.max(0.0, fit)).clamp(0.0, cardWidth).toDouble();
  }

  /// Largeur des cartes adverses, adaptée à l'écran.
  static double opponentCardWidth(double available, {required bool compact}) =>
      (available / 6.6)
          .clamp(compact ? 38.0 : 46.0, compact ? 54.0 : 64.0)
          .toDouble();

  /// Largeur de la colonne latérale pour une carte tournée à 90°.
  static double sideWidthFor(double cardWidth) =>
      math.max(102.0, cardHeight(cardWidth) + 12);

  /// Pas vertical des adversaires latéraux pour tenir dans [availableHeight].
  static double sideStep(
    double availableHeight,
    double cardWidth,
    int count,
  ) {
    if (count <= 1) return 0;
    final visualHeight =
        cardWidth; // carte tournée : largeur = hauteur visuelle
    final fit = (availableHeight - visualHeight) / (count - 1);
    final pref = cardWidth * 0.45;
    return math.min(pref, math.max(0.0, fit)).toDouble();
  }
}
