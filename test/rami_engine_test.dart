import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:rami/game/rami_engine.dart';
import 'package:rami/game/rami_rules.dart';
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
    expect(state.discardPile, isEmpty);
    expect(state.drawPile.length, 108 - 2 * RamiConstants.handSize);
    expect(state.round, 1);
  });

  test('first move must draw from the pile because discard is empty', () {
    final state = RamiEngine.newGame(
      [
        RamiPlayer(id: 'a', name: 'A'),
        RamiPlayer(id: 'b', name: 'B'),
      ],
      random: Random(1),
    );

    expect(state.discardPile, isEmpty);
    expect(RamiEngine.drawFromDiscard(state), 'La défausse est vide.');
    expect(RamiEngine.drawFromPile(state), isNull);
    expect(state.phase, TurnPhase.play);
    expect(state.players.first.hand, hasLength(14));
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

  test('jokers replace a missing card in tri, escalier and quatri', () {
    const j1 = RamiCard(900, 0, null);
    const j2 = RamiCard(901, 0, null);
    const j3 = RamiCard(902, 0, null);
    const j4 = RamiCard(903, 0, null);
    const j5 = RamiCard(904, 0, null);

    final tri = RamiRules.arrange(const [
      RamiCard(1, 7, RamiSuit.heart),
      RamiCard(2, 7, RamiSuit.spade),
      j1,
    ]);
    expect(tri, isNotNull);
    expect(tri!.type, MeldType.set);
    expect(tri.points, 20);

    final lowRun = RamiRules.arrange(const [
      RamiCard(3, 1, RamiSuit.heart),
      RamiCard(4, 2, RamiSuit.heart),
      j2,
    ]);
    expect(lowRun, isNotNull);
    expect(lowRun!.type, MeldType.run);
    expect(lowRun.points, 20);

    final middleRun = RamiRules.arrange(const [
      RamiCard(5, 2, RamiSuit.heart),
      j3,
      RamiCard(6, 4, RamiSuit.heart),
    ]);
    expect(middleRun, isNotNull);
    expect(middleRun!.cards, hasLength(3));

    final startRun = RamiRules.arrange(const [
      j4,
      RamiCard(7, 12, RamiSuit.heart),
      RamiCard(8, 13, RamiSuit.heart),
      RamiCard(9, 1, RamiSuit.heart),
    ]);
    expect(startRun, isNotNull);
    expect(startRun!.type, MeldType.run);

    final quatriSet = RamiRules.arrange(const [
      RamiCard(10, 7, RamiSuit.heart),
      RamiCard(11, 7, RamiSuit.spade),
      RamiCard(12, 7, RamiSuit.diamond),
      j5,
    ]);
    expect(quatriSet, isNotNull);
    expect(quatriSet!.type, MeldType.set);
    expect(quatriSet.points, 40);

    final quatriRun = RamiRules.arrange(const [
      RamiCard(13, 1, RamiSuit.heart),
      RamiCard(14, 2, RamiSuit.heart),
      j1,
      RamiCard(15, 4, RamiSuit.heart),
    ]);
    expect(quatriRun, isNotNull);
    expect(quatriRun!.type, MeldType.run);
    expect(quatriRun.points, 40);

    expect(
      RamiRules.arrange(const [
        RamiCard(16, 7, RamiSuit.heart),
        RamiCard(17, 7, RamiSuit.spade),
        j2,
        j3,
      ]),
      isNull,
    );
    expect(
      RamiRules.arrange(const [
        RamiCard(18, 1, RamiSuit.heart),
        j3,
        j4,
        j5,
      ]),
      isNull,
    );
  });

  test('recognizes the two special seven examples', () {
    const exA = [
      RamiCard(1, 7, RamiSuit.heart),
      RamiCard(2, 7, RamiSuit.spade),
      RamiCard(3, 7, RamiSuit.diamond),
      RamiCard(4, 7, RamiSuit.club),
      RamiCard(5, 5, RamiSuit.club),
      RamiCard(6, 6, RamiSuit.club),
      RamiCard(7, 7, RamiSuit.club),
    ];
    final planA = RamiRules.findSpecialSeven(exA);
    expect(planA, isNotNull);
    expect(planA!.quatri.cards, hasLength(4));
    expect(planA.secondary.cards, hasLength(3));
    expect(planA.points, 60);

    const exB = [
      RamiCard(21, 1, RamiSuit.heart),
      RamiCard(22, 2, RamiSuit.heart),
      RamiCard(23, 3, RamiSuit.heart),
      RamiCard(24, 4, RamiSuit.heart),
      RamiCard(25, 9, RamiSuit.heart),
      RamiCard(26, 9, RamiSuit.spade),
      RamiCard(27, 9, RamiSuit.diamond),
    ];
    final planB = RamiRules.findSpecialSeven(exB);
    expect(planB, isNotNull);
    expect(planB!.quatri.type, MeldType.run);
    expect(planB.secondary.type, MeldType.set);

    const duplicate = [
      RamiCard(1, 7, RamiSuit.heart),
      RamiCard(2, 7, RamiSuit.spade),
      RamiCard(3, 7, RamiSuit.diamond),
      RamiCard(4, 7, RamiSuit.club),
      RamiCard(5, 5, RamiSuit.club),
      RamiCard(6, 6, RamiSuit.club),
      RamiCard(4, 7, RamiSuit.club),
    ];
    expect(RamiRules.findSpecialSeven(duplicate), isNull);
  });

  test('recognizes all four valid remainders of six cards', () {
    const twoTris = [
      RamiCard(1, 8, RamiSuit.heart),
      RamiCard(2, 8, RamiSuit.spade),
      RamiCard(3, 8, RamiSuit.diamond),
      RamiCard(4, 9, RamiSuit.heart),
      RamiCard(5, 9, RamiSuit.spade),
      RamiCard(6, 9, RamiSuit.diamond),
    ];
    const twoRuns = [
      RamiCard(11, 3, RamiSuit.heart),
      RamiCard(12, 4, RamiSuit.heart),
      RamiCard(13, 5, RamiSuit.heart),
      RamiCard(14, 7, RamiSuit.spade),
      RamiCard(15, 8, RamiSuit.spade),
      RamiCard(16, 9, RamiSuit.spade),
    ];
    const triAndRun = [
      RamiCard(21, 2, RamiSuit.heart),
      RamiCard(22, 3, RamiSuit.heart),
      RamiCard(23, 4, RamiSuit.heart),
      RamiCard(24, 8, RamiSuit.club),
      RamiCard(25, 8, RamiSuit.spade),
      RamiCard(26, 8, RamiSuit.diamond),
    ];
    const runSix = [
      RamiCard(31, 3, RamiSuit.diamond),
      RamiCard(32, 4, RamiSuit.diamond),
      RamiCard(33, 5, RamiSuit.diamond),
      RamiCard(34, 6, RamiSuit.diamond),
      RamiCard(35, 7, RamiSuit.diamond),
      RamiCard(36, 8, RamiSuit.diamond),
    ];
    for (final six in [twoTris, twoRuns, triAndRun, runSix]) {
      final groups = RamiRules.findRemainingSix(six);
      expect(groups, isNotNull);
      expect(
        groups!.expand((meld) => meld.cards).map((card) => card.id).toSet(),
        six.map((card) => card.id).toSet(),
      );
    }
    final invalid = [
      const RamiCard(41, 3, RamiSuit.heart),
      const RamiCard(42, 4, RamiSuit.heart),
      const RamiCard(43, 5, RamiSuit.heart),
      const RamiCard(44, 8, RamiSuit.heart),
      const RamiCard(45, 8, RamiSuit.spade),
      const RamiCard(46, 9, RamiSuit.spade),
    ];
    expect(RamiRules.findRemainingSix(invalid), isNull);
  });

  test('recognizes a complete 13-card hand and its subsets', () {
    const fullHand = [
      RamiCard(1, 7, RamiSuit.heart),
      RamiCard(2, 7, RamiSuit.spade),
      RamiCard(3, 7, RamiSuit.diamond),
      RamiCard(4, 7, RamiSuit.club),
      RamiCard(5, 5, RamiSuit.club),
      RamiCard(6, 6, RamiSuit.club),
      RamiCard(7, 7, RamiSuit.club),
      RamiCard(8, 8, RamiSuit.heart),
      RamiCard(9, 8, RamiSuit.spade),
      RamiCard(10, 8, RamiSuit.diamond),
      RamiCard(11, 9, RamiSuit.heart),
      RamiCard(12, 9, RamiSuit.spade),
      RamiCard(13, 9, RamiSuit.diamond),
    ];
    final plan = RamiRules.findFullHand(fullHand);
    expect(plan, isNotNull);
    expect(plan!.melds.expand((meld) => meld.cards).map((c) => c.id).toSet(),
        hasLength(13));
    expect(plan.points, 100);

    final selection = RamiRules.arrangeSelection(fullHand);
    expect(selection, isNotNull);
    expect(selection!.fold<int>(0, (sum, meld) => sum + meld.points), 100);

    const extra = RamiCard(99, 12, RamiSuit.spade);
    expect(RamiRules.findFullHandSubset([...fullHand, extra]), isNotNull);

    const invalid = [
      RamiCard(1, 7, RamiSuit.heart),
      RamiCard(2, 7, RamiSuit.spade),
      RamiCard(3, 7, RamiSuit.diamond),
      RamiCard(4, 7, RamiSuit.club),
      RamiCard(5, 5, RamiSuit.club),
      RamiCard(6, 6, RamiSuit.club),
      RamiCard(7, 7, RamiSuit.club),
      RamiCard(8, 8, RamiSuit.heart),
      RamiCard(9, 8, RamiSuit.spade),
      RamiCard(10, 8, RamiSuit.diamond),
      RamiCard(11, 9, RamiSuit.heart),
      RamiCard(12, 9, RamiSuit.spade),
      RamiCard(42, 12, RamiSuit.spade),
    ];
    expect(RamiRules.findFullHand(invalid), isNull);

    const withJokerInRemainder = [
      RamiCard(1, 7, RamiSuit.heart),
      RamiCard(2, 7, RamiSuit.spade),
      RamiCard(3, 7, RamiSuit.diamond),
      RamiCard(4, 7, RamiSuit.club),
      RamiCard(5, 5, RamiSuit.club),
      RamiCard(6, 6, RamiSuit.club),
      RamiCard(7, 7, RamiSuit.club),
      RamiCard(8, 1, RamiSuit.heart),
      RamiCard(9, 2, RamiSuit.heart),
      RamiCard(10, 0, null),
      RamiCard(11, 9, RamiSuit.heart),
      RamiCard(12, 9, RamiSuit.spade),
      RamiCard(13, 9, RamiSuit.diamond),
    ];
    expect(RamiRules.findFullHand(withJokerInRemainder), isNotNull);
  });

  test('plays a special seven then wins with the remaining six', () {
    const cards = [
      RamiCard(1, 7, RamiSuit.heart),
      RamiCard(2, 7, RamiSuit.spade),
      RamiCard(3, 7, RamiSuit.diamond),
      RamiCard(4, 7, RamiSuit.club),
      RamiCard(5, 5, RamiSuit.club),
      RamiCard(6, 6, RamiSuit.club),
      RamiCard(7, 7, RamiSuit.club),
      RamiCard(8, 8, RamiSuit.heart),
      RamiCard(9, 8, RamiSuit.spade),
      RamiCard(10, 8, RamiSuit.diamond),
      RamiCard(11, 9, RamiSuit.heart),
      RamiCard(12, 9, RamiSuit.spade),
      RamiCard(13, 9, RamiSuit.diamond),
    ];
    final player = RamiPlayer(id: 'a', name: 'A', hand: cards.toList());
    final state = RamiGameState(
      players: [player, RamiPlayer(id: 'b', name: 'B')],
      drawPile: const [],
      discardPile: const [],
      phase: TurnPhase.play,
    );

    expect(
      RamiEngine.playMelds(state, [
        [1, 2, 3, 4, 5, 6, 7],
      ]),
      isNull,
    );
    expect(player.score, 60);
    expect(player.opened, isTrue);
    expect(state.finished, isFalse);
    expect(state.activeHandOf(player), hasLength(6));

    expect(
      RamiEngine.playMelds(state, [
        [8, 9, 10],
        [11, 12, 13],
      ]),
      isNull,
    );
    expect(state.finished, isTrue);
    expect(state.winnerId, 'a');
    expect(player.score, RamiConstants.winningScore);
  });

  test('plays a complete 13-card hand at once and wins', () {
    const cards = [
      RamiCard(1, 1, RamiSuit.heart),
      RamiCard(2, 2, RamiSuit.heart),
      RamiCard(3, 3, RamiSuit.heart),
      RamiCard(4, 4, RamiSuit.heart),
      RamiCard(5, 9, RamiSuit.heart),
      RamiCard(6, 9, RamiSuit.spade),
      RamiCard(7, 9, RamiSuit.diamond),
      RamiCard(8, 3, RamiSuit.spade),
      RamiCard(9, 4, RamiSuit.spade),
      RamiCard(10, 5, RamiSuit.spade),
      RamiCard(11, 7, RamiSuit.club),
      RamiCard(12, 8, RamiSuit.club),
      RamiCard(13, 9, RamiSuit.club),
    ];
    final player = RamiPlayer(id: 'a', name: 'A', hand: cards.toList());
    final state = RamiGameState(
      players: [player, RamiPlayer(id: 'b', name: 'B')],
      drawPile: const [],
      discardPile: const [],
      phase: TurnPhase.play,
    );

    expect(
      RamiEngine.playMelds(state, [
        [for (var id = 1; id <= 13; id++) id],
      ]),
      isNull,
    );
    expect(state.finished, isTrue);
    expect(state.winnerId, 'a');
    expect(player.score, RamiConstants.winningScore);
    expect(state.table, isNotEmpty);
  });

  test('automatically wins with a complete hand after drawing', () {
    const fullHand = [
      RamiCard(1, 7, RamiSuit.heart),
      RamiCard(2, 7, RamiSuit.spade),
      RamiCard(3, 7, RamiSuit.diamond),
      RamiCard(4, 7, RamiSuit.club),
      RamiCard(5, 5, RamiSuit.club),
      RamiCard(6, 6, RamiSuit.club),
      RamiCard(7, 7, RamiSuit.club),
      RamiCard(8, 8, RamiSuit.heart),
      RamiCard(9, 8, RamiSuit.spade),
      RamiCard(10, 8, RamiSuit.diamond),
      RamiCard(11, 9, RamiSuit.heart),
      RamiCard(12, 9, RamiSuit.spade),
      RamiCard(13, 9, RamiSuit.diamond),
    ];
    final player =
        RamiPlayer(id: 'a', name: 'A', hand: fullHand.toList(), score: 25);
    final state = RamiGameState(
      players: [player, RamiPlayer(id: 'b', name: 'B', score: 40)],
      drawPile: [const RamiCard(99, 12, RamiSuit.spade)],
      discardPile: const [],
    );

    expect(RamiEngine.drawFromPile(state), isNull);
    expect(state.finished, isTrue);
    expect(state.gameFinished, isTrue);
    expect(state.winnerId, 'a');
    expect(player.score, RamiConstants.winningScore);
    expect(state.players[1].score, 40);
    expect(state.activeHandOf(player), hasLength(1));
  });

  test('wins immediately with a complete hand at the deal', () {
    const fullHand = [
      RamiCard(1, 7, RamiSuit.heart),
      RamiCard(2, 7, RamiSuit.spade),
      RamiCard(3, 7, RamiSuit.diamond),
      RamiCard(4, 7, RamiSuit.club),
      RamiCard(5, 5, RamiSuit.club),
      RamiCard(6, 6, RamiSuit.club),
      RamiCard(7, 7, RamiSuit.club),
      RamiCard(8, 8, RamiSuit.heart),
      RamiCard(9, 8, RamiSuit.spade),
      RamiCard(10, 8, RamiSuit.diamond),
      RamiCard(11, 9, RamiSuit.heart),
      RamiCard(12, 9, RamiSuit.spade),
      RamiCard(13, 9, RamiSuit.diamond),
    ];
    final otherHand = [
      for (var i = 0; i < 13; i++) RamiCard(200 + i, 2 + (i % 12), RamiSuit.spade),
    ];
    final removalOrder = <RamiCard>[];
    for (var i = 0; i < 13; i++) {
      removalOrder
        ..add(fullHand[i])
        ..add(otherHand[i]);
    }
    removalOrder.add(const RamiCard(500, 10, RamiSuit.heart));
    final player = RamiPlayer(id: 'a', name: 'A');
    final other = RamiPlayer(id: 'b', name: 'B');

    final state = RamiEngine.newGame(
      [player, other],
      deck: removalOrder.reversed.toList(),
    );
    expect(state.finished, isTrue);
    expect(state.winnerId, 'a');
    expect(player.score, RamiConstants.winningScore);
  });

  test('prevents reusing a physical card in special combinations', () {
    const cards = [
      RamiCard(1, 7, RamiSuit.heart),
      RamiCard(2, 7, RamiSuit.spade),
      RamiCard(3, 7, RamiSuit.diamond),
      RamiCard(4, 7, RamiSuit.club),
      RamiCard(5, 5, RamiSuit.club),
      RamiCard(6, 6, RamiSuit.club),
      RamiCard(7, 7, RamiSuit.club),
    ];
    final player = RamiPlayer(id: 'a', name: 'A', hand: cards.toList());
    final state = RamiGameState(
      players: [player, RamiPlayer(id: 'b', name: 'B')],
      drawPile: const [],
      discardPile: const [],
      phase: TurnPhase.play,
    );
    expect(
      RamiEngine.playMelds(state, [
        [1, 2, 3, 4, 5, 6, 4],
      ]),
      'Carte utilisée deux fois.',
    );
  });
}
