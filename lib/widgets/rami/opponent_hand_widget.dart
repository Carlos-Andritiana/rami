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

  double get badgeSize =>
      seat == OpponentSeat.north ? math.min(36, cardWidth) : 28;
  double get fanLift => 0; // un adversaire ne soulève pas de carte

  double get fanCardWidth => cardWidth;

  static double sideWidthFor(double cardWidth) => _sideFanWidth(cardWidth);

  static double _sideFanWidth(double cardWidth) =>
      cardWidth * 1.45 + 22;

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
      case OpponentSeat.east:
        final west = seat == OpponentSeat.west;
        final fan = SizedBox(
          width: _sideFanWidth(cardWidth),
          child: RotatedBox(quarterTurns: west ? 1 : 3, child: _fan()),
        );
        return SizedBox.expand(
          key: seatKey,
          child: Stack(
            children: [
              Positioned.fill(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: west
                      ? [fan, const Spacer()]
                      : [const Spacer(), fan],
                ),
              ),
              Align(
                alignment: west ? Alignment.centerLeft : Alignment.centerRight,
                child: badge,
              ),
            ],
          ),
        );
    }
  }

  double _fanHeightFor(double available) {
    final stepAngle = CardFanGeometry.stepAngle(
      available: available,
      cardWidth: fanCardWidth,
      count: cardCount,
      lift: fanLift,
      maxFanHeight:
          seat == OpponentSeat.north ? null : _sideFanWidth(cardWidth),
    );
    return CardFanGeometry.handHeight(
      count: cardCount,
      cardWidth: fanCardWidth,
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
          cardWidth: fanCardWidth,
          count: n,
          lift: fanLift,
          maxFanHeight:
              seat == OpponentSeat.north ? null : _sideFanWidth(cardWidth),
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
                      fanCardWidth / 2 +
                      CardFanGeometry.radius *
                          math.sin((i - center) * stepAngle),
                  top: CardFanGeometry.top((i - center) * stepAngle, fanLift),
                  child: Transform.rotate(
                    angle: (i - center) * stepAngle,
                    child: PlayingCardWidget(
                      card: null,
                      faceUp: false,
                      width: fanCardWidth,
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
