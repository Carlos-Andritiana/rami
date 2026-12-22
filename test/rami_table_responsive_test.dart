import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rami/models/rami_card.dart';
import 'package:rami/models/rami_game_state.dart';
import 'package:rami/models/rami_player.dart';
import 'package:rami/service/rami_audio_service.dart';
import 'package:rami/widgets/rami/rami_table.dart';

void main() {
  testWidgets('keeps the table usable on portrait and short landscape screens',
      (tester) async {
    final wasAudioEnabled = RamiAudioService.enabled;
    RamiAudioService.enabled = false;
    addTearDown(() => RamiAudioService.enabled = wasAudioEnabled);
    addTearDown(() => tester.binding.setSurfaceSize(null));

    for (final size in [
      const Size(320, 568),
      const Size(375, 812),
      const Size(430, 932),
      const Size(568, 320),
      const Size(812, 375),
    ]) {
      await tester.binding.setSurfaceSize(size);
      final state = RamiGameState(
        players: [
          for (var i = 0; i < 4; i++)
            RamiPlayer(id: 'p$i', name: 'Joueur ${i + 1}'),
        ],
        drawPile: const [],
        discardPile: const [],
      );
      final key = ValueKey(size);

      Widget app() => MaterialApp(
            home: ProviderScope(
              child: RamiTable(
                key: key,
                state: state,
                myIndex: 0,
                onBack: () {},
                actions: RamiActions(
                  drawPile: () => null,
                  drawDiscard: () => null,
                  playMelds: (_) => null,
                  layOff: (_, __) => null,
                  discard: (_) => null,
                ),
              ),
            ),
          );

      await tester.pumpWidget(app());
      await tester.pump();
      await tester.pump();

      for (var player = 0; player < state.players.length; player++) {
        state.players[player].hand = [
          for (var i = 0; i < 13; i++)
            RamiCard(
              player * 13 + i + 1,
              2 + i % 9,
              RamiSuit.values[i % RamiSuit.values.length],
            ),
        ];
      }

      await tester.pumpWidget(app());
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull, reason: 'Viewport: $size');
      expect(
        find.byType(SingleChildScrollView),
        size.height < 500 ? findsOneWidget : findsNothing,
        reason: 'Viewport: $size',
      );
    }
  });
}
