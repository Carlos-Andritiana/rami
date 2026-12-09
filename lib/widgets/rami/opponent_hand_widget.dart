import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../models/rami_player.dart';
import 'player_badge_widget.dart';
import 'playing_card_widget.dart';

/// Place d'un adversaire autour de la table (comme dans la Belote).
enum OpponentSeat { north, west, east }

/// Adversaire : dos de cartes en éventail arrondi + pastille du joueur.
/// L'éventail est dessiné « joueur en bas » puis pivoté selon la place :
/// Nord = 180°, Ouest = 90°, Est = 270°.
class OpponentHandWidget extends StatelessWidget {
  static const double defaultCardWidth = 44;
  static const double fanRadius = 300;
  static const double maxStep = 15;

  final RamiPlayer player;
  final int cardCount; // cartes affichées (pendant la distribution : celles déjà reçues)
  final bool isTurn;
  final OpponentSeat seat;
  final GlobalKey seatKey;
  final double cardWidth;

  const OpponentHandWidget({
    super.key,
    required this.player,
    required this.cardCount,
    required this.isTurn,
    required this.seat,
    required this.seatKey,
    this.cardWidth = defaultCardWidth,
  });

  double get cardHeight => cardWidth * 1.4;
  double get badgeSize => math.min(36, cardWidth);
  double get fanHeight => cardHeight + cardWidth * 24 / defaultCardWidth;

  static double sideWidthFor(double cardWidth) =>
      math.max(72.0, cardWidth * (1.4 + 24 / defaultCardWidth));

  @override
  Widget build(BuildContext context) {
    final badge = PlayerBadge(
      name: player.name,
      isTurn: isTurn,
      opened: player.opened,
      cardCount: cardCount,
      score: player.score,
      statsVertical: seat != OpponentSeat.north,
      size: badgeSize,
    );

    switch (seat) {
      case OpponentSeat.north:
        return SizedBox(
          key: seatKey,
          width: double.infinity,
          height: badge.badgeHeight + 4 + fanHeight,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                top: badge.badgeHeight + 4,
                child: RotatedBox(quarterTurns: 2, child: _fan()),
              ),
              Align(alignment: Alignment.topCenter, child: badge),
            ],
          ),
        );
      case OpponentSeat.west:
        return SizedBox.expand(
          key: seatKey,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                top: badge.badgeHeight + 4,
                child: RotatedBox(quarterTurns: 1, child: _fan()),
              ),
              _overflowBadge(Alignment.topLeft, badge),
            ],
          ),
        );
      case OpponentSeat.east:
        return SizedBox.expand(
          key: seatKey,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                top: badge.badgeHeight + 4,
                child: RotatedBox(quarterTurns: 3, child: _fan()),
              ),
              _overflowBadge(Alignment.topRight, badge),
            ],
          ),
        );
    }
  }

  Widget _overflowBadge(Alignment alignment, PlayerBadge badge) => Align(
        alignment: alignment,
        child: OverflowBox(
          alignment: alignment,
          minWidth: badge.badgeWidth,
          maxWidth: badge.badgeWidth,
          child: badge,
        ),
      );

  Widget _fan() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.maxWidth;
        final n = cardCount;
        final center = (n - 1) / 2;
        final maxAngle = available <= cardWidth
            ? 0.0
            : math.asin(((available - cardWidth) / (2 * fanRadius)).clamp(0.0, 1.0));
        final stepAngle = n <= 1 || center == 0
            ? 0.0
            : math.min(
                maxStep * cardWidth / defaultCardWidth / fanRadius,
                maxAngle / center,
              );
        return SizedBox(
          height: fanHeight,
          width: double.infinity,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (var i = 0; i < n; i++)
                Positioned(
                  left: available / 2 -
                      cardWidth / 2 +
                      fanRadius * math.sin((i - center) * stepAngle),
                  top: cardWidth * 6 / defaultCardWidth +
                      fanRadius * (1 - math.cos((i - center) * stepAngle)),
                  child: Transform.rotate(
                    angle: (i - center) * stepAngle,
                    child: PlayingCardWidget(
                      card: null,
                      faceUp: false,
                      width: cardWidth,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
