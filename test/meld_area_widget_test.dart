import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rami/models/rami_card.dart';
import 'package:rami/models/rami_meld.dart';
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
    expect(find.byType(DragTarget<int>), findsNothing);
  });

  testWidgets('keeps laid melds invisible and interactive', (tester) async {
    var tapped = false;
    final meld = RamiMeld(
      MeldType.run,
      const [
        RamiCard(1, 5, RamiSuit.heart),
        RamiCard(2, 6, RamiSuit.heart),
        RamiCard(3, 7, RamiSuit.heart),
      ],
      18,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          height: 240,
          child: MeldAreaWidget(
            melds: [meld],
            areaKey: GlobalKey(),
            canDrop: true,
            onTapMeld: (_) => tapped = true,
            onDropCard: (_, __) {},
          ),
        ),
      ),
    );

    expect(find.textContaining('Suite'), findsNothing);
    expect(find.textContaining('Brelan'), findsNothing);
    expect(find.textContaining('pts'), findsNothing);
    expect(find.byType(PlayingCardWidget), findsNothing);
    expect(find.byType(DragTarget<int>), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('meld1-0')));
    expect(tapped, isTrue);
  });
}
