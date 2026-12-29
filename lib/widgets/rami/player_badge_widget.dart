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
  static const double _verticalGap = 4;
  static const double _statsHeight = 36;
  static const double _sideStatsHeight = 28;
  static const double _sideGap = 2;

  double get badgeWidth => switch (badgePosition) {
        ScoreBadgePosition.above || ScoreBadgePosition.below =>
          _statsWidth > size ? _statsWidth : size,
        ScoreBadgePosition.left || ScoreBadgePosition.right =>
          _sideStatsHeight + _sideGap + size,
      };

  double get badgeHeight => switch (badgePosition) {
        ScoreBadgePosition.above || ScoreBadgePosition.below =>
          _statsHeight + _verticalGap + size,
        ScoreBadgePosition.left || ScoreBadgePosition.right =>
          _statsWidth > size ? _statsWidth : size,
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
        // Côtés : comme au Nord (tableau, avatar, puis cartes), centré.
        ScoreBadgePosition.left => Row(
            children: [_sideStats(1), const SizedBox(width: _sideGap), _avatar()],
          ),
        ScoreBadgePosition.right => Row(
            children: [_avatar(), const SizedBox(width: _sideGap), _sideStats(3)],
          ),
      },
    );
  }

  Widget _sideStats(int quarterTurns) =>
      RotatedBox(quarterTurns: quarterTurns, child: _stats(side: true));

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

  Widget _stats({bool side = false}) {
    return SizedBox(
      width: _statsWidth,
      height: side ? _sideStatsHeight : _statsHeight,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 6, vertical: side ? 1 : 5),
        decoration: BoxDecoration(
          color: const Color(0xD91B241E),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: isTurn ? Colors.yellow : Colors.white24),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _stat(isTurn
                ? (seatCode == 'S' ? 'Ton tour' : 'Son tour')
                : '$cardCount cartes'),
            const SizedBox(height: 2),
            _stat('$score pts'),
          ],
        ),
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
