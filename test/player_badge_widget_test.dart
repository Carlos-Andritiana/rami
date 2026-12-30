import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rami/widgets/rami/player_badge_widget.dart';

void main() {
  testWidgets('shows current hand size and score', (tester) async {
    Widget badge({required int cardCount, required int score}) => MaterialApp(
          home: Center(
            child: PlayerBadge(
              seatCode: 'N',
              isTurn: false,
              cardCount: cardCount,
              score: score,
              badgePosition: ScoreBadgePosition.above,
            ),
          ),
        );

    await tester.pumpWidget(badge(cardCount: 8, score: 45));
    expect(find.text('8 cartes'), findsOneWidget);
    expect(find.text('45 pts'), findsOneWidget);
    expect(find.text('N'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('8 cartes')).dy,
      lessThan(tester.getTopLeft(find.text('N')).dy),
    );

    await tester.pumpWidget(badge(cardCount: 7, score: 50));
    expect(find.text('7 cartes'), findsOneWidget);
    expect(find.text('50 pts'), findsOneWidget);
  });

  testWidgets('mirrors east and west score badges around their abbreviation',
      (tester) async {
    Future<void> pumpBadge(ScoreBadgePosition position, String seat) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: PlayerBadge(
              seatCode: seat,
              isTurn: false,
              cardCount: 8,
              score: 45,
              badgePosition: position,
              size: 36,
            ),
          ),
        ),
      );
    }

    await pumpBadge(ScoreBadgePosition.left, 'O');

    expect(find.text('O'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('8 cartes')).dx,
      lessThan(tester.getTopLeft(find.text('O')).dx),
    );

    await pumpBadge(ScoreBadgePosition.right, 'E');
    expect(find.text('E'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('E')).dx,
      lessThan(tester.getTopLeft(find.text('8 cartes')).dx),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('places south badge below its seat marker', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: PlayerBadge(
            seatCode: 'S',
            isTurn: false,
            cardCount: 13,
            score: 0,
            badgePosition: ScoreBadgePosition.below,
            size: 36,
          ),
        ),
      ),
    );

    expect(
      tester.getTopLeft(find.text('S')).dy,
      lessThan(tester.getTopLeft(find.text('13 cartes')).dy),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('uses the same seat letter size for every player', (tester) async {
    for (final seat in ['N', 'O', 'E', 'S']) {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: PlayerBadge(
              seatCode: seat,
              isTurn: false,
              cardCount: 8,
              score: 45,
              badgePosition: ScoreBadgePosition.above,
              size: 28,
            ),
          ),
        ),
      );

      final text = tester.widget<Text>(find.text(seat));
      expect(text.style?.fontSize, 16);
    }
  });
}
