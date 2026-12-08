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
  int turn;
  TurnPhase phase;
  bool finished;
  String? winnerId;
  int round;
  int version; // +1 à chaque action (sert à la synchro en ligne)
  Map<String, int> penalties; // pénalités de la manche terminée

  RamiGameState({
    required this.players,
    required this.drawPile,
    required this.discardPile,
    List<RamiMeld>? table,
    this.turn = 0,
    this.phase = TurnPhase.draw,
    this.finished = false,
    this.winnerId,
    this.round = 1,
    this.version = 0,
    Map<String, int>? penalties,
  })  : table = table ?? [],
        penalties = penalties ?? {};

  RamiPlayer get current => players[turn];
  RamiCard? get topDiscard => discardPile.isEmpty ? null : discardPile.last;

  Map<String, dynamic> toJson() => {
        'players': players.map((p) => p.toJson()).toList(),
        'draw': drawPile.map((c) => c.toJson()).toList(),
        'discard': discardPile.map((c) => c.toJson()).toList(),
        'table': table.map((m) => m.toJson()).toList(),
        'turn': turn,
        'phase': phase.index,
        'finished': finished,
        'winner': winnerId,
        'round': round,
        'version': version,
        'penalties': penalties,
      };

  factory RamiGameState.fromJson(Map<String, dynamic> j) {
    List<RamiCard> cards(String k) => (j[k] as List)
        .map((e) => RamiCard.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    return RamiGameState(
      players: (j['players'] as List)
          .map((e) => RamiPlayer.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      drawPile: cards('draw'),
      discardPile: cards('discard'),
      table: (j['table'] as List)
          .map((e) => RamiMeld.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      turn: j['turn'] as int,
      phase: TurnPhase.values[j['phase'] as int],
      finished: j['finished'] as bool,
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
