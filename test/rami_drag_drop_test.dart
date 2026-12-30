import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rami/models/rami_card.dart';
import 'package:rami/models/rami_meld.dart';
import 'package:rami/widgets/rami/discard_pile_widget.dart';
import 'package:rami/widgets/rami/meld_area_widget.dart';
import 'package:rami/widgets/rami/player_hand_widget.dart';
import 'package:rami/widgets/rami/playing_card_widget.dart';

Widget _dragSource(int id) {
  return Draggable<int>(
    data: id,
    feedback: const SizedBox(width: 36, height: 52),
    child: const ColoredBox(
      key: ValueKey('drag-source'),
      color: Colors.blue,
      child: SizedBox(width: 48, height: 64),
    ),
  );
}

RamiMeld _meld() => RamiMeld(
      MeldType.run,
      const [
        RamiCard(1, 5, RamiSuit.heart),
        RamiCard(2, 6, RamiSuit.heart),
        RamiCard(3, 7, RamiSuit.heart),
      ],
      18,
    );

void main() {
  testWidgets('drop sur une combinaison appelle onDropCard immédiatement',
      (tester) async {
    int? droppedCard;
    int? droppedMeld;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _dragSource(42),
                const SizedBox(width: 24),
                SizedBox(
                  width: 200,
                  height: 120,
                  child: MeldAreaWidget(
                    melds: [_meld()],
                    areaKey: GlobalKey(),
                    canDrop: true,
                    onTapMeld: (_) {},
                    onDropCard: (cardId, meldIndex) {
                      droppedCard = cardId;
                      droppedMeld = meldIndex;
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final source = tester.getCenter(find.byKey(const ValueKey('drag-source')));
    final target =
        tester.getCenter(find.byKey(const ValueKey('meld1-0')));
    await tester.dragFrom(source, target - source);
    await tester.pumpAndSettle();

    expect(droppedCard, 42);
    expect(droppedMeld, 0);
  });

  testWidgets('aucun drop accepté sur une combinaison si canDrop est faux',
      (tester) async {
    int? droppedCard;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _dragSource(42),
                const SizedBox(width: 24),
                SizedBox(
                  width: 200,
                  height: 120,
                  child: MeldAreaWidget(
                    melds: [_meld()],
                    areaKey: GlobalKey(),
                    canDrop: false,
                    onTapMeld: (_) {},
                    onDropCard: (cardId, _) => droppedCard = cardId,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final source = tester.getCenter(find.byKey(const ValueKey('drag-source')));
    final target =
        tester.getCenter(find.byKey(const ValueKey('meld1-0')));
    await tester.dragFrom(source, target - source);
    await tester.pumpAndSettle();

    expect(droppedCard, isNull);
  });

  testWidgets('drop sur la défausse appelle onDrop immédiatement',
      (tester) async {
    int? droppedCard;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _dragSource(7),
                const SizedBox(width: 24),
                DiscardPileWidget(
                  cards: const [],
                  canTake: false,
                  canDrop: true,
                  pileKey: GlobalKey(),
                  cardWidth: 56,
                  onTap: () {},
                  onDrop: (cardId) => droppedCard = cardId,
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final source = tester.getCenter(find.byKey(const ValueKey('drag-source')));
    final target = tester.getCenter(find.byType(DiscardPileWidget));
    await tester.dragFrom(source, target - source);
    await tester.pumpAndSettle();

    expect(droppedCard, 7);
  });

  testWidgets('aucun drop accepté sur la défausse si canDrop est faux',
      (tester) async {
    int? droppedCard;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _dragSource(7),
                const SizedBox(width: 24),
                DiscardPileWidget(
                  cards: const [],
                  canTake: false,
                  canDrop: false,
                  pileKey: GlobalKey(),
                  cardWidth: 56,
                  onTap: () {},
                  onDrop: (cardId) => droppedCard = cardId,
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final source = tester.getCenter(find.byKey(const ValueKey('drag-source')));
    final target = tester.getCenter(find.byType(DiscardPileWidget));
    await tester.dragFrom(source, target - source);
    await tester.pumpAndSettle();

    expect(droppedCard, isNull);
  });

  testWidgets('le tap sur une carte reste une simple sélection',
      (tester) async {
    int? tapped;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PlayerHandWidget(
            cards: const [RamiCard(9, 10, RamiSuit.spade)],
            selected: const {},
            hidden: const {},
            canDrag: false,
            onTap: (id) => tapped = id,
            handKey: GlobalKey(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(PlayingCardWidget));
    await tester.pump();

    expect(tapped, 9);
  });
}
