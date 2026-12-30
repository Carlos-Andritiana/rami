import 'package:flutter/material.dart';

import '../../models/rami_card.dart';
import '../../utils/rami_constants.dart';
import '../../utils/rami_theme.dart';
import 'playing_card_widget.dart';
import 'turn_indicator_widget.dart';

/// Défausse : cible de drag & drop (défausser) et bouton pour la prendre.
class DiscardPileWidget extends StatelessWidget {
  final List<RamiCard> cards; // déjà tronquée si une carte est en vol
  final bool canTake;
  final bool canDrop;
  final VoidCallback onTap;
  final void Function(int cardId) onDrop;
  final GlobalKey pileKey;
  final double cardWidth;

  const DiscardPileWidget({
    super.key,
    required this.cards,
    required this.canTake,
    required this.canDrop,
    required this.onTap,
    required this.onDrop,
    required this.pileKey,
    this.cardWidth = RamiConstants.cardW * 0.9,
  });

  @override
  Widget build(BuildContext context) {
    final w = cardWidth;
    final visible = cards.length > 3 ? cards.sublist(cards.length - 3) : cards;
    return DragTarget<int>(
      onWillAcceptWithDetails: (_) => canDrop,
      onAcceptWithDetails: (d) => onDrop(d.data),
      builder: (context, candidate, rejected) {
        final hover = candidate.isNotEmpty;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PulseGlow(
                active: canTake || hover,
                radius: 8,
                child: AnimatedContainer(
                  key: pileKey,
                  duration: const Duration(milliseconds: 150),
                  width: w + 4,
                  height: w * 1.45 + 6,
                  decoration: BoxDecoration(
                    color: Colors.white12,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: hover ? RamiColors.gold : Colors.white24,
                      width: hover ? 2 : 1,
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      for (var i = 0; i < visible.length; i++)
                        Transform.rotate(
                          angle: ((visible[i].id % 7) - 3) * 0.04,
                          child: PlayingCardWidget(card: visible[i], width: w),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 4),
              SizedBox(
                width: w + 4,
                child: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Défausse',
                    style: TextStyle(fontSize: 11, color: Colors.white70),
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
