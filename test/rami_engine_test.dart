import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:rami/game/rami_engine.dart';
import 'package:rami/models/rami_card.dart';
import 'package:rami/models/rami_game_state.dart';
import 'package:rami/models/rami_meld.dart';
import 'package:rami/models/rami_player.dart';
import 'package:rami/utils/rami_constants.dart';

void main() {
  test('distributes 13 cards to every player', () {
    final state = RamiEngine.newGame(
      [
        RamiPlayer(id: 'a', name: 'A'),
        RamiPlayer(id: 'b', name: 'B'),
      ],
      random: Random(1),
    );

    expect(state.players.map((player) => player.hand.length), everyElement(13));
    expect(state.discardPile, hasLength(1));
    expect(state.drawPile.length, 108 - 2 * RamiConstants.handSize - 1);
    expect(state.round, 1);
  });

  test('a player dealt at least three jokers wins immediately with 100 points',
      () {
    RamiGameState? finishedState;
    for (var seed = 0; seed < 5000 && finishedState == null; seed++) {
      final state = RamiEngine.newGame(
        [
          RamiPlayer(id: 'a', name: 'A'),
          RamiPlayer(id: 'b', name: 'B'),
        ],
        random: Random(seed),
      );
      if (state.finished) finishedState = state;
    }

    expect(finishedState, isNotNull);
    final result = finishedState!;
    expect(result.gameFinished, isTrue);
    expect(result.winnerId, isNotNull);
    final winner = result.players
        .singleWhere((player) => player.id == result.winnerId);
    expect(
      winner.hand.where((card) => card.isJoker),
      hasLength(greaterThanOrEqualTo(3)),
    );
    expect(winner.score, RamiConstants.winningScore);
    for (final player in result.players) {
      if (player.id != winner.id) expect(player.score, 0);
    }
    expect(RamiGameState.decode(result.encode()).gameFinished, isTrue);
  });

  test('scores melds at 20 points for 3 cards and 40 from 4 cards', () {
    final hand = [
      const RamiCard(1, 9, RamiSuit.club),
      const RamiCard(2, 10, RamiSuit.club),
      const RamiCard(3, 11, RamiSuit.club),
      const RamiCard(4, 5, RamiSuit.heart),
      const RamiCard(5, 6, RamiSuit.heart),
      const RamiCard(6, 7, RamiSuit.heart),
      const RamiCard(7, 8, RamiSuit.heart),
      const RamiCard(8, 2, RamiSuit.spade),
    ];
    final player = RamiPlayer(id: 'a', name: 'A', hand: hand);
    final state = RamiGameState(
      players: [player, RamiPlayer(id: 'b', name: 'B')],
      drawPile: const [],
      discardPile: const [],
      phase: TurnPhase.play,
    );

    expect(RamiEngine.playMelds(state, [
      [1, 2, 3],
    ]), isNull);
    expect(state.table.single.points, 20);
    expect(player.score, 20);
    expect(player.opened, isTrue);
    expect(state.finished, isFalse);

    expect(RamiEngine.playMelds(state, [
      [4, 5, 6, 7],
    ]), isNull);
    expect(state.table.last.points, 40);
    expect(player.score, 60);
  });

  test('tracks each player owning cards on table, including lay-offs', () {
    final handA = [
      const RamiCard(1, 9, RamiSuit.club),
      const RamiCard(2, 10, RamiSuit.club),
      const RamiCard(3, 11, RamiSuit.club),
      const RamiCard(4, 10, RamiSuit.heart),
      const RamiCard(5, 11, RamiSuit.heart),
      const RamiCard(6, 12, RamiSuit.heart),
      const RamiCard(8, 5, RamiSuit.diamond),
    ];
    final handB = [const RamiCard(7, 8, RamiSuit.club)];
    final state = RamiGameState(
      players: [
        RamiPlayer(id: 'a', name: 'A', hand: handA),
        RamiPlayer(id: 'b', name: 'B', hand: handB, opened: true),
      ],
      drawPile: [],
      discardPile: [],
      phase: TurnPhase.play,
    );

    expect(
      RamiEngine.playMelds(state, [
        [1, 2, 3],
        [4, 5, 6],
      ]),
      isNull,
    );
    state
      ..turn = 1
      ..phase = TurnPhase.play;
    expect(RamiEngine.layOff(state, 7, 0), isNull);
    expect(handB, hasLength(1));
    expect(state.activeHandOf(state.players[1]), isEmpty);
    expect(state.players[1].score, 20);
    expect(state.finished, isFalse);
    expect(
      state.cardOwners,
      {
        1: 'a',
        2: 'a',
        3: 'a',
        4: 'a',
        5: 'a',
        6: 'a',
        7: 'b',
      },
    );
    expect(RamiGameState.decode(state.encode()).cardOwners, state.cardOwners);
  });

  test('keeps laid cards in hand, scores the meld, and prevents reusing them',
      () {
    final hand = [
      const RamiCard(1, 9, RamiSuit.club),
      const RamiCard(2, 10, RamiSuit.club),
      const RamiCard(3, 11, RamiSuit.club),
      const RamiCard(4, 10, RamiSuit.heart),
      const RamiCard(5, 11, RamiSuit.heart),
      const RamiCard(6, 12, RamiSuit.heart),
      const RamiCard(7, 5, RamiSuit.diamond),
    ];
    final player = RamiPlayer(id: 'a', name: 'A', hand: hand);
    final state = RamiGameState(
      players: [player, RamiPlayer(id: 'b', name: 'B')],
      drawPile: const [],
      discardPile: const [],
      phase: TurnPhase.play,
    );

    expect(
      RamiEngine.playMelds(state, [
        [1, 2, 3],
        [4, 5, 6],
      ]),
      isNull,
    );
    expect(player.hand, hasLength(7));
    expect(state.activeHandOf(player).map((card) => card.id), [7]);
    expect(player.score, 40);
    expect(RamiEngine.discard(state, 1), 'Cette carte est déjà posée.');
    final restored = RamiGameState.decode(state.encode());
    expect(restored.activeHandOf(restored.players.first), hasLength(1));
  });

  test('lay-off raises a meld from 20 to 40 and wins at 100', () {
    const c8 = RamiCard(10, 8, RamiSuit.club);
    const c9 = RamiCard(1, 9, RamiSuit.club);
    const c10 = RamiCard(2, 10, RamiSuit.club);
    const cJ = RamiCard(3, 11, RamiSuit.club);
    final player = RamiPlayer(
      id: 'a',
      name: 'A',
      hand: [c9, c10, cJ, c8],
      opened: true,
      score: 80,
    );
    final state = RamiGameState(
      players: [player, RamiPlayer(id: 'b', name: 'B')],
      drawPile: const [],
      discardPile: const [],
      table: [RamiMeld(MeldType.run, [c9, c10, cJ], 20)],
      phase: TurnPhase.play,
    );

    expect(RamiEngine.layOff(state, c8.id, 0), isNull);
    expect(state.table.single.points, 40);
    expect(player.score, 100);
    expect(state.finished, isTrue);
    expect(state.winnerId, 'a');
  });

  test('drawing a third joker wins immediately and keeps other scores', () {
    final player = RamiPlayer(
      id: 'a',
      name: 'A',
      hand: [
        const RamiCard(1, 0, null),
        const RamiCard(2, 0, null),
        const RamiCard(3, 5, RamiSuit.heart),
      ],
      score: 40,
    );
    final other = RamiPlayer(id: 'b', name: 'B', score: 60);
    final state = RamiGameState(
      players: [player, other],
      drawPile: [const RamiCard(4, 7, RamiSuit.club), const RamiCard(5, 0, null)],
      discardPile: const [],
    );

    expect(RamiEngine.drawFromPile(state), isNull);
    expect(state.finished, isTrue);
    expect(state.gameFinished, isTrue);
    expect(state.winnerId, 'a');
    expect(player.score, 100);
    expect(other.score, 60);
  });

  test('taking a third joker from the discard pile wins immediately', () {
    final player = RamiPlayer(
      id: 'a',
      name: 'A',
      hand: [
        const RamiCard(1, 0, null),
        const RamiCard(2, 0, null),
        const RamiCard(3, 5, RamiSuit.heart),
      ],
      score: 20,
    );
    final other = RamiPlayer(id: 'b', name: 'B', score: 40);
    final state = RamiGameState(
      players: [player, other],
      drawPile: const [],
      discardPile: [const RamiCard(5, 0, null)],
    );

    expect(RamiEngine.drawFromDiscard(state), isNull);
    expect(state.finished, isTrue);
    expect(state.winnerId, 'a');
    expect(player.score, 100);
    expect(other.score, 40);
  });

  test('ends the game when a player reaches the winning score', () {
    final hand = [
      for (var rank = 3; rank <= 6; rank++)
        for (final suit in RamiSuit.values)
          RamiCard(rank * 10 + suit.index, rank, suit),
    ];
    final player = RamiPlayer(id: 'a', name: 'A', hand: hand);
    final state = RamiGameState(
      players: [player, RamiPlayer(id: 'b', name: 'B')],
      drawPile: const [],
      discardPile: const [],
      phase: TurnPhase.play,
    );

    expect(
      RamiEngine.playMelds(state, [
        for (var rank = 3; rank <= 6; rank++)
          [for (final suit in RamiSuit.values) rank * 10 + suit.index],
      ]),
      isNull,
    );
    expect(state.finished, isTrue);
    expect(state.gameFinished, isTrue);
    expect(state.winnerId, player.id);
    expect(player.hand, hasLength(16));
    expect(state.activeHandOf(player), isEmpty);
    expect(player.score, RamiConstants.winningScore);
  });
}
