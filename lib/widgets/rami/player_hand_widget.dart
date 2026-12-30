import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../models/rami_card.dart';
import '../../utils/rami_curves.dart';
import 'card_fan_geometry.dart';
import 'player_badge_widget.dart';
import 'playing_card_widget.dart';

const _dragFeedbackScale = 1.12;

Offset _scaledDragAnchor(
  Draggable<Object> draggable,
  BuildContext context,
  Offset position,
) {
  final anchor = childDragAnchorStrategy(draggable, context, position);
  final box = context.findRenderObject() as RenderBox;
  final center = box.size.center(Offset.zero);
  return center + (anchor - center) * _dragFeedbackScale;
}

/// Main du joueur en éventail arrondi (comme dans la Belote) :
/// les cartes des extrémités descendent et s'inclinent progressivement.
/// Sélection au toucher + drag & drop.
class PlayerHandWidget extends StatelessWidget {
  final List<RamiCard> cards; // ordre d'affichage
  final Set<int> selected;
  final Set<int> hidden; // cartes cachées (en vol ou posées en attente)
  final Set<int> disabled;
  final bool canDrag;
  final void Function(int id) onTap;
  final GlobalKey handKey;
  final bool compact;

  /// Avatar et statistiques du joueur, placés sous son éventail.
  final PlayerBadge? badge;

  const PlayerHandWidget({
    super.key,
    required this.cards,
    required this.selected,
    required this.hidden,
    this.disabled = const {},
    required this.canDrag,
    required this.onTap,
    required this.handKey,
    this.compact = false,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final n = cards.length;
    return LayoutBuilder(
      builder: (context, box) {
        final available = box.maxWidth;
        final lift = compact ? 12.0 : 20.0;
        final cw = CardFanGeometry.cardWidth(available, compact: compact);
        final stepAngle = CardFanGeometry.stepAngle(
          available: available,
          cardWidth: cw,
          count: n,
          lift: lift,
        );
        final center = (n - 1) / 2;
        final handHeight = CardFanGeometry.handHeight(
          count: n,
          cardWidth: cw,
          stepAngle: stepAngle,
          lift: lift,
        );
        final badgeHeight = badge?.badgeHeight ?? 0;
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
    Widget body = card;
    if (!disabled.contains(c.id)) {
      body = GestureDetector(
        onTap: () => onTap(c.id),
        child: card,
      );
      if (canDrag) {
        body = Draggable<int>(
          data: c.id,
          maxSimultaneousDrags: 1,
          dragAnchorStrategy: _scaledDragAnchor,
          feedback: Material(
            color: Colors.transparent,
            child: Transform.scale(
              scale: _dragFeedbackScale,
              child: PlayingCardWidget(card: c, width: cw, selected: true),
            ),
          ),
          childWhenDragging: Opacity(opacity: 0, child: card),
          child: body,
        );
      }
    }
    return AnimatedPositioned(
      key: ValueKey(c.id),
      duration: const Duration(milliseconds: 260),
      curve: RamiCurves.lift,
      left: available / 2 -
          cw / 2 +
          CardFanGeometry.radius * math.sin(angle),
      top: CardFanGeometry.top(angle, sel ? 0 : lift),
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
