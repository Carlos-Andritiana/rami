import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../models/rami_player.dart';
import 'card_fan_geometry.dart';
import 'player_badge_widget.dart';
import 'playing_card_widget.dart';

/// Place d'un adversaire autour de la table (comme dans la Belote).
enum OpponentSeat { north, west, east }

/// Adversaire : dos de cartes en éventail arrondi + pastille du joueur.
/// L'éventail est dessiné « joueur en bas » puis pivoté selon la place :
/// Nord = 180°, Ouest = 90°, Est = 270°.
class OpponentHandWidget extends StatelessWidget {
  static const double defaultCardWidth = 44;

  final RamiPlayer player;
  final int cardCount; // cartes affichées (pendant la distribution : celles déjà reçues)
  final bool isTurn;
  final OpponentSeat seat;
  final GlobalKey seatKey;
  final double cardWidth;
  final bool compact;

  const OpponentHandWidget({
    super.key,
    required this.player,
    required this.cardCount,
    required this.isTurn,
    required this.seat,
    required this.seatKey,
    required this.compact,
    this.cardWidth = defaultCardWidth,
  });

  double get badgeSize => math.min(36, cardWidth);
  double get fanLift => compact ? 12 : 20;

  static double sideWidthFor(double cardWidth) =>
      math.max(102.0, cardWidth * (1.4 + 24 / defaultCardWidth));

  @override
  Widget build(BuildContext context) {
    final badge = PlayerBadge(
      seatCode: switch (seat) {
        OpponentSeat.north => 'N',
        OpponentSeat.west => 'O',
        OpponentSeat.east => 'E',
      },
      isTurn: isTurn,
      opened: player.opened,
      cardCount: cardCount,
      score: player.score,
      badgePosition: switch (seat) {
        OpponentSeat.north => ScoreBadgePosition.above,
        OpponentSeat.west => ScoreBadgePosition.left,
        OpponentSeat.east => ScoreBadgePosition.right,
      },
      size: badgeSize,
    );

    switch (seat) {
      case OpponentSeat.north:
        return LayoutBuilder(
          builder: (context, constraints) {
            final fanHeight = _fanHeightFor(constraints.maxWidth);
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
          },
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
              Align(alignment: Alignment.topCenter, child: badge),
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
              Align(alignment: Alignment.topCenter, child: badge),
            ],
          ),
        );
    }
  }

  double _fanHeightFor(double available) {
    final stepAngle = CardFanGeometry.stepAngle(
      available: available,
      cardWidth: cardWidth,
      count: cardCount,
      lift: fanLift,
      maxFanHeight:
          seat == OpponentSeat.north ? null : sideWidthFor(cardWidth),
    );
    return CardFanGeometry.handHeight(
      count: cardCount,
      cardWidth: cardWidth,
      stepAngle: stepAngle,
      lift: fanLift,
    );
  }

  Widget _fan() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.maxWidth;
        final n = cardCount;
        final center = (n - 1) / 2;
        final stepAngle = CardFanGeometry.stepAngle(
          available: available,
          cardWidth: cardWidth,
          count: n,
          lift: fanLift,
          maxFanHeight:
              seat == OpponentSeat.north ? null : sideWidthFor(cardWidth),
        );
        return SizedBox(
          height: _fanHeightFor(available),
          width: double.infinity,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (var i = 0; i < n; i++)
                Positioned(
                  left: available / 2 -
                      cardWidth / 2 +
                      CardFanGeometry.radius *
                          math.sin((i - center) * stepAngle),
                  top: CardFanGeometry.top((i - center) * stepAngle, fanLift),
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
