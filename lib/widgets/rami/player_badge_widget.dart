import 'package:flutter/material.dart';

import '../../utils/rami_theme.dart';

enum ScoreBadgePosition { above, below, left, right }

/// Avatar de siège avec le nombre de cartes et le score du joueur.
class PlayerBadge extends StatelessWidget {
  final String seatCode;
  final bool isTurn;
  final bool opened; // a déjà posé son ouverture
  final int cardCount;
  final int score;
  final ScoreBadgePosition badgePosition;
  final double size;

  const PlayerBadge({
    super.key,
    required this.seatCode,
    required this.isTurn,
    required this.cardCount,
    required this.score,
    required this.badgePosition,
    this.opened = false,
    this.size = 56,
  });

  static const double _statsWidth = 72;
  static const double _sideStatsWidth = 60;
  static const double _gap = 6;
  static const double _verticalGap = 4;
  static const double _statsHeight = 36;

  double get badgeWidth => switch (badgePosition) {
        ScoreBadgePosition.above || ScoreBadgePosition.below =>
          _statsWidth > size ? _statsWidth : size,
        ScoreBadgePosition.left || ScoreBadgePosition.right =>
          _sideStatsWidth + _gap + size,
      };

  double get badgeHeight => switch (badgePosition) {
        ScoreBadgePosition.above || ScoreBadgePosition.below =>
          _statsHeight + _verticalGap + size,
        ScoreBadgePosition.left || ScoreBadgePosition.right =>
          _statsHeight > size ? _statsHeight : size,
      };

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: badgeWidth,
      height: badgeHeight,
      child: switch (badgePosition) {
        ScoreBadgePosition.above => Column(
            children: [
              _stats(),
              const SizedBox(height: _verticalGap),
              _avatar(),
            ],
          ),
        ScoreBadgePosition.below => Column(
            children: [
              _avatar(),
              const SizedBox(height: _verticalGap),
              _stats(),
            ],
          ),
        ScoreBadgePosition.left => Row(
            children: [
              _stats(width: _sideStatsWidth),
              const SizedBox(width: _gap),
              _avatar(),
            ],
          ),
        ScoreBadgePosition.right => Row(
            children: [
              _avatar(),
              const SizedBox(width: _gap),
              _stats(width: _sideStatsWidth),
            ],
          ),
      },
    );
  }

  Widget _avatar() => SizedBox(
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
                  seatCode,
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

  Widget _stats({double width = _statsWidth}) {
    return SizedBox(
      width: width,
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
