import 'package:flutter/material.dart';

import '../../utils/rami_constants.dart';
import 'playing_card_widget.dart';
import 'turn_indicator_widget.dart';

class DrawPileWidget extends StatelessWidget {
  final int count;
  final bool enabled;
  final VoidCallback onTap;
  final GlobalKey pileKey;

  const DrawPileWidget({
    super.key,
    required this.count,
    required this.enabled,
    required this.onTap,
    required this.pileKey,
  });

  @override
  Widget build(BuildContext context) {
    const w = RamiConstants.cardW * 0.9;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PulseGlow(
            active: enabled,
            radius: 8,
            child: SizedBox(
              key: pileKey,
              width: w + 6,
              height: w * 1.45 + 4,
              child: Stack(
                children: [
                  for (var i = 0; i < 3; i++)
                    Positioned(
                      left: i * 2.0,
                      top: (2 - i) * 1.5,
                      child: const PlayingCardWidget(card: null, faceUp: false, width: w),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text('Pioche · $count',
              style: const TextStyle(fontSize: 11, color: Colors.white70)),
        ],
      ),
    );
  }
}
