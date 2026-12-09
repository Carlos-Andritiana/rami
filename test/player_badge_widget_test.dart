import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rami/widgets/rami/player_badge_widget.dart';

void main() {
  testWidgets('shows current hand size and score', (tester) async {
    Widget badge({required int cardCount, required int score}) => MaterialApp(
          home: Center(
            child: PlayerBadge(
              name: 'Joueur',
              isTurn: false,
              cardCount: cardCount,
              score: score,
            ),
          ),
        );

    await tester.pumpWidget(badge(cardCount: 8, score: 45));
    expect(find.text('8 cartes'), findsOneWidget);
    expect(find.text('45 pts'), findsOneWidget);

    await tester.pumpWidget(badge(cardCount: 7, score: 50));
    expect(find.text('7 cartes'), findsOneWidget);
    expect(find.text('50 pts'), findsOneWidget);
  });
}
