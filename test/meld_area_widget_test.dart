import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rami/widgets/rami/meld_area_widget.dart';
import 'package:rami/widgets/rami/playing_card_widget.dart';

void main() {
  testWidgets('keeps the empty meld area blank', (tester) async {
    final areaKey = GlobalKey();

    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          height: 240,
          child: MeldAreaWidget(
            melds: const [],
            cardOwners: const {},
            viewerId: 'player',
            highlight: const {},
            areaKey: areaKey,
            onTapMeld: (_) {},
            onDropCard: (_, __) {},
          ),
        ),
      ),
    );

    expect(find.text('Aucune combinaison posée'), findsNothing);
    expect(find.byKey(areaKey), findsOneWidget);
    expect(find.byType(PlayingCardWidget), findsNothing);
  });
}
