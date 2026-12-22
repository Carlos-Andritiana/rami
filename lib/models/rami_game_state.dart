import 'dart:convert';

import 'rami_card.dart';
import 'rami_meld.dart';
import 'rami_player.dart';

enum TurnPhase { draw, play }

class RamiGameState {
  List<RamiPlayer> players;
  List<RamiCard> drawPile;
  List<RamiCard> discardPile;
  List<RamiMeld> table;
  Map<int, String> cardOwners;
  int turn;
  TurnPhase phase;
  bool finished;
  bool gameFinished;
  String? winnerId;
  int round;
  int version; // +1 à chaque action (sert à la synchro en ligne)
  Map<String, int> penalties; // pénalités de la partie terminée

  RamiGameState({
    required this.players,
    required this.drawPile,
    required this.discardPile,
    List<RamiMeld>? table,
    Map<int, String>? cardOwners,
    this.turn = 0,
    this.phase = TurnPhase.draw,
    this.finished = false,
    this.gameFinished = false,
    this.winnerId,
    this.round = 1,
    this.version = 0,
    Map<String, int>? penalties,
  })  : table = table ?? [],
        cardOwners = cardOwners ?? {},
        penalties = penalties ?? {};

  RamiPlayer get current => players[turn];
  RamiCard? get topDiscard => discardPile.isEmpty ? null : discardPile.last;
  Set<int> get playedCardIds => {
        for (final meld in table)
          for (final card in meld.cards) card.id,
      };

  List<RamiCard> activeHandOf(RamiPlayer player) {
    final played = playedCardIds;
    return player.hand.where((card) => !played.contains(card.id)).toList();
  }

  Map<String, dynamic> toJson() => {
        'players': players.map((p) => p.toJson()).toList(),
        'draw': drawPile.map((c) => c.toJson()).toList(),
        'discard': discardPile.map((c) => c.toJson()).toList(),
        'table': table.map((m) => m.toJson()).toList(),
        'cardOwners': cardOwners.map((id, owner) => MapEntry('$id', owner)),
        'turn': turn,
        'phase': phase.index,
        'finished': finished,
        'gameFinished': gameFinished,
        'winner': winnerId,
        'round': round,
        'version': version,
        'penalties': penalties,
      };

  factory RamiGameState.fromJson(Map<String, dynamic> j) {
    List<RamiCard> cards(String k) => (j[k] as List)
        .map((e) => RamiCard.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final rawOwners = j['cardOwners'];
    final owners = rawOwners == null
        ? <int, String>{}
        : (rawOwners as Map).map<int, String>(
            (id, owner) => MapEntry(int.parse(id.toString()), owner as String),
          );
    return RamiGameState(
      players: (j['players'] as List)
          .map((e) => RamiPlayer.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      drawPile: cards('draw'),
      discardPile: cards('discard'),
      table: (j['table'] as List)
          .map((e) => RamiMeld.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      cardOwners: owners,
      turn: j['turn'] as int,
      phase: TurnPhase.values[j['phase'] as int],
      finished: j['finished'] as bool,
      gameFinished: (j['gameFinished'] as bool?) ?? false,
      winnerId: j['winner'] as String?,
      round: j['round'] as int,
      version: j['version'] as int,
      penalties: Map<String, int>.from(j['penalties'] as Map),
    );
  }

  String encode() => jsonEncode(toJson());

  static RamiGameState decode(String s) =>
      RamiGameState.fromJson(Map<String, dynamic>.from(jsonDecode(s) as Map));

  RamiGameState clone() => RamiGameState.decode(encode());
}
