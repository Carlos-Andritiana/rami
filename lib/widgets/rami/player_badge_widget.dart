import 'package:flutter/material.dart';

import '../../utils/rami_theme.dart';

/// Avatar de joueur avec son nombre de cartes et son score.
class PlayerBadge extends StatelessWidget {
  final String name;
  final bool isTurn;
  final bool opened; // a déjà posé son ouverture
  final int cardCount;
  final int score;
  final bool statsOnLeft;
  final bool statsVertical;
  final double size;

  const PlayerBadge({
    super.key,
    required this.name,
    required this.isTurn,
    required this.cardCount,
    required this.score,
    this.opened = false,
    this.statsOnLeft = false,
    this.statsVertical = false,
    this.size = 56,
  });

  static const double _statsWidth = 72;
  static const double _gap = 6;
  static const double _verticalGap = 4;
  static const double _statsHeight = 36;

  double get badgeWidth => statsVertical ? _statsWidth : size + _gap + _statsWidth;
  double get badgeHeight =>
      statsVertical ? size + _verticalGap + _statsHeight : size;

  @override
  Widget build(BuildContext context) {
    final initial = name.isEmpty ? '?' : name.characters.first.toUpperCase();
    return SizedBox(
      width: badgeWidth,
      height: badgeHeight,
      child: statsVertical
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _avatar(initial),
                const SizedBox(height: _verticalGap),
                _stats(),
              ],
            )
          : Row(
              children: [
                if (statsOnLeft) ...[
                  _stats(),
                  const SizedBox(width: _gap),
                ],
                _avatar(initial),
                if (!statsOnLeft) ...[
                  const SizedBox(width: _gap),
                  _stats(),
                ],
              ],
            ),
    );
  }

  Widget _avatar(String initial) => SizedBox(
        width: size,
        height: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isTurn ? Colors.yellow : Colors.transparent,
                  width: 3,
                ),
              ),
              child: CircleAvatar(
                radius: size / 2,
                backgroundColor: Colors.grey[300],
                child: Text(
                  initial,
                  style: TextStyle(
                    fontSize: size * 0.43,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
            if (opened)
              const Positioned(
                right: -2,
                top: -2,
                child: Icon(Icons.check_circle, size: 16, color: RamiColors.gold),
              ),
          ],
        ),
      );

  Widget _stats() {
    return SizedBox(
      width: _statsWidth,
      height: _statsHeight,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xD91B241E),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: Colors.white24),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _stat('$cardCount cartes'),
            const SizedBox(height: 2),
            _stat('$score pts'),
          ],
        ),
      ),
    );
  }

  Widget _stat(String value) => Text(
        value,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          height: 1.1,
        ),
      );
}
