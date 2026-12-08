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
}
