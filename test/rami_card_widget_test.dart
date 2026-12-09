import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rami/models/rami_card.dart';
import 'package:rami/models/rami_card_widget.dart';

void main() {
  testWidgets(
    'renders illustrated aces and court cards for every suit',
    (tester) async {
      for (final suit in RamiSuit.values) {
        for (final rank in [1, 11, 12, 13]) {
          await tester.pumpWidget(
            MaterialApp(
              home: Center(
                child: SizedBox(
                  width: 64,
                  height: 64 / kCardRatio,
                  child: RamiCardWidget(
                    card: RamiCard(rank, rank, suit),
                    width: 64,
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
      }
    },
  );

  testWidgets('renders the Joker and card-back assets', (tester) async {
    for (final faceDown in [false, true]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: SizedBox(
              width: 64,
              height: 64 / kCardRatio,
              child: RamiCardWidget(
                card: const RamiCard(0, 0, null),
                width: 64,
                faceDown: faceDown,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
