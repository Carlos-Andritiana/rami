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
  final RamiPlayer player;
  final int cardCount; // cartes affichées (pendant la distribution : celles déjà reçues)
  final bool isTurn;
  final OpponentSeat seat;
  final GlobalKey seatKey;

  const OpponentHandWidget({
    super.key,
    required this.player,
    required this.cardCount,
    required this.isTurn,
    required this.seat,
    required this.seatKey,
  });

  static const double cardW = 44;
  static const double cardH = 61.6; // ratio 1:1.4
  static const double fanRadius = 300;
  static const double maxStep = 15;

  /// Largeur de la colonne d'un adversaire Ouest / Est (= hauteur d'une carte + 24).
  static const double sideWidth = cardH + 24;

  /// Hauteur de la zone de l'adversaire Nord.
  static const double northHeight = cardH + 24;

  @override
  Widget build(BuildContext context) {
    final badge = PlayerBadge(name: player.name, isTurn: isTurn, opened: player.opened);

    switch (seat) {
      case OpponentSeat.north:
        return SizedBox(
          key: seatKey,
          width: double.infinity,
          height: northHeight,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(child: RotatedBox(quarterTurns: 2, child: _fan())),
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
              Positioned.fill(child: RotatedBox(quarterTurns: 1, child: _fan())),
              Align(alignment: Alignment.centerLeft, child: badge),
            ],
          ),
        );
      case OpponentSeat.east:
        return SizedBox.expand(
          key: seatKey,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(child: RotatedBox(quarterTurns: 3, child: _fan())),
              Align(alignment: Alignment.centerRight, child: badge),
            ],
          ),
        );
    }
  }

  Widget _fan() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.maxWidth;
        final n = cardCount;
        final stepAngle = n <= 1 ? 0.0 : math.min(0.10, maxStep / fanRadius);
        final center = (n - 1) / 2;
        return SizedBox(
          height: cardH + 24,
          width: double.infinity,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (var i = 0; i < n; i++)
                Positioned(
                  left: available / 2 -
                      cardW / 2 +
                      fanRadius * math.sin((i - center) * stepAngle),
                  top: 6 + fanRadius * (1 - math.cos((i - center) * stepAngle)),
                  child: Transform.rotate(
                    angle: (i - center) * stepAngle,
                    child: const PlayingCardWidget(card: null, faceUp: false, width: cardW),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
