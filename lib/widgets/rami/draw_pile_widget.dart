import 'package:flutter/material.dart';

import '../../utils/rami_constants.dart';
import 'playing_card_widget.dart';
import 'turn_indicator_widget.dart';

class DrawPileWidget extends StatelessWidget {
  final int count;
  final bool enabled;
  final VoidCallback onTap;
  final GlobalKey pileKey;
  final double cardWidth;

  const DrawPileWidget({
    super.key,
    required this.count,
    required this.enabled,
    required this.onTap,
    required this.pileKey,
    this.cardWidth = RamiConstants.cardW * 0.9,
  });

  @override
  Widget build(BuildContext context) {
    final w = cardWidth;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PulseGlow(
            active: enabled,
            radius: 8,
            child: Container(
              key: pileKey,
              width: w + 4,
              height: w * 1.45 + 6,
              padding: const EdgeInsets.symmetric(vertical: 1),
              decoration: BoxDecoration(
                color: Colors.white12,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white24),
              ),
              child: Stack(
                children: [
                  for (var i = 0; i < 3; i++)
                    Positioned(
                      left: i * 2.0,
                      top: (2 - i) * 1.5,
                      child: PlayingCardWidget(
                        card: null,
                        faceUp: false,
                        width: w,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            width: w + 4,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'Pioche · $count',
                style: const TextStyle(fontSize: 11, color: Colors.white70),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
