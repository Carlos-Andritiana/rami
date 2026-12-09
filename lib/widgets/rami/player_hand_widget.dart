import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../models/rami_card.dart';
import '../../utils/rami_constants.dart';
import '../../utils/rami_curves.dart';
import 'playing_card_widget.dart';

/// Main du joueur en éventail arrondi (comme dans la Belote) :
/// les cartes des extrémités descendent et s'inclinent progressivement.
/// Sélection au toucher + drag & drop.
class PlayerHandWidget extends StatelessWidget {
  final List<RamiCard> cards; // ordre d'affichage
  final Set<int> selected;
  final Set<int> hidden; // cartes cachées (en vol ou posées en attente)
  final bool canDrag;
  final void Function(int id) onTap;
  final GlobalKey handKey;
  final bool compact;

  /// Avatar et statistiques du joueur, placés sous son éventail.
  final Widget? badge;

  const PlayerHandWidget({
    super.key,
    required this.cards,
    required this.selected,
    required this.hidden,
    required this.canDrag,
    required this.onTap,
    required this.handKey,
    this.compact = false,
    this.badge,
  });

  static const double _radius = 250;
  static const double _badgeRowHeight = 48;

  @override
  Widget build(BuildContext context) {
    final n = cards.length;
    return LayoutBuilder(
      builder: (context, box) {
        final available = box.maxWidth;
        final minCardWidth = compact ? 38.0 : 46.0;
        final maxCardWidth = compact ? 54.0 : 64.0;
        final lift = compact ? 12.0 : 20.0;
        final double cw =
            (available / 6.6).clamp(minCardWidth, maxCardWidth).toDouble();
        final ch = cw * RamiConstants.cardH / RamiConstants.cardW;

        // Écart entre deux cartes : on resserre l'éventail quand la main grossit
        final double step = n > 1
            ? ((available - cw - 50) / (n - 1)).clamp(0.0, cw * 0.62).toDouble()
            : 0.0;
        final stepAngle = step / _radius;
        final center = (n - 1) / 2;
        final maxAngle = (n > 1 ? center : 0.0) * stepAngle;
        final drop = _radius * (1 - math.cos(maxAngle));
        final handHeight = ch + 6 + drop + lift + 4;
        final badgeHeight = compact ? 42.0 : _badgeRowHeight;
        final height = handHeight + (badge == null ? 0 : badgeHeight);

        return SizedBox(
          height: height,
          width: available,
          child: Column(
            children: [
              SizedBox(
                key: handKey,
                height: handHeight,
                width: available,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    for (var i = 0; i < n; i++)
                      _slot(
                        cards[i],
                        (i - center) * stepAngle,
                        cw,
                        available,
                        lift,
                      ),
                  ],
                ),
              ),
              if (badge != null)
                SizedBox(
                  height: badgeHeight,
                  width: available,
                  child: Center(
                    child: IgnorePointer(child: badge!),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _slot(
    RamiCard c,
    double angle,
    double cw,
    double available,
    double lift,
  ) {
    final sel = selected.contains(c.id);
    final card = PlayingCardWidget(card: c, width: cw, selected: sel);
    Widget body = GestureDetector(
      onTap: () => onTap(c.id),
      child: card,
    );
    if (canDrag) {
      body = Draggable<int>(
        data: c.id,
        maxSimultaneousDrags: 1,
        feedback: Material(
          color: Colors.transparent,
          child: Transform.scale(
            scale: 1.12,
            child: PlayingCardWidget(card: c, width: cw, selected: true),
          ),
        ),
        childWhenDragging: Opacity(opacity: 0.25, child: card),
        child: body,
      );
    }
    return AnimatedPositioned(
      key: ValueKey(c.id),
      duration: const Duration(milliseconds: 260),
      curve: RamiCurves.lift,
      left: available / 2 - cw / 2 + _radius * math.sin(angle),
      top: 6 + _radius * (1 - math.cos(angle)) + (sel ? 0.0 : lift),
      child: AnimatedRotation(
        turns: angle / (2 * math.pi),
        duration: const Duration(milliseconds: 260),
        curve: RamiCurves.lift,
        child: Opacity(
          opacity: hidden.contains(c.id) ? 0 : 1,
          child: body,
        ),
      ),
    );
  }
}
