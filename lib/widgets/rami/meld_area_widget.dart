import 'package:flutter/material.dart';

import '../../models/rami_meld.dart';
import '../../utils/rami_theme.dart';
import 'playing_card_widget.dart';

/// Combinaisons posées sur la table. Chaque combinaison accepte un drop (compléter).
class MeldAreaWidget extends StatelessWidget {
  final List<RamiMeld> melds;
  final Map<int, String> cardOwners;
  final String viewerId;
  final Set<int> highlight; // index des combinaisons où la carte choisie va
  final void Function(int meldIndex) onTapMeld;
  final void Function(int cardId, int meldIndex) onDropCard;
  final GlobalKey areaKey;

  const MeldAreaWidget({
    super.key,
    required this.melds,
    required this.cardOwners,
    required this.viewerId,
    required this.highlight,
    required this.onTapMeld,
    required this.onDropCard,
    required this.areaKey,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      key: areaKey,
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      child: melds.isEmpty
          ? const Center(
              child: Text(
                'Aucune combinaison posée',
                style: TextStyle(color: Colors.white38),
              ),
            )
          : SingleChildScrollView(
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: [
                  for (var i = 0; i < melds.length; i++) _meld(i),
                ],
              ),
            ),
    );
  }

  Widget _meld(int i) {
    final m = melds[i];
    const cw = 34.0;
    const ch = cw * 90 / 62;
    const step = cw * 0.58;
    final width = cw + step * (m.cards.length - 1);
    return DragTarget<int>(
      key: ValueKey('meld${m.cards.first.id}-$i'),
      onWillAcceptWithDetails: (_) => true,
      onAcceptWithDetails: (d) => onDropCard(d.data, i),
      builder: (context, candidate, rejected) {
        final active = highlight.contains(i) || candidate.isNotEmpty;
        return GestureDetector(
          onTap: () => onTapMeld(i),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.6, end: 1),
            duration: const Duration(milliseconds: 420),
            curve: Curves.easeOutBack,
            builder: (context, s, child) => Transform.scale(scale: s, child: child),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: Colors.black.withAlpha(active ? 70 : 40),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: active ? RamiColors.gold : Colors.white12,
                  width: active ? 2 : 1,
                ),
              ),
              child: SizedBox(
                width: width,
                height: ch,
                child: Stack(
                  children: [
                    for (var k = 0; k < m.cards.length; k++)
                      Positioned(
                        left: k * step,
                        child: PlayingCardWidget(
                          card: m.cards[k],
                          faceUp: cardOwners[m.cards[k].id] == viewerId,
                          width: cw,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
