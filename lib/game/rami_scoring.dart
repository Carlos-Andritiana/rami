import '../models/rami_game_state.dart';
import '../utils/rami_constants.dart';

class RamiScoring {
  /// Termine la partie et désigne le vainqueur (le plus haut score gagne).
  static void settle(RamiGameState s, String? winnerId) {
    s.finished = true;
    s.gameFinished = true;
    s.winnerId = winnerId;
    s.penalties = {};
  }

  /// Victoire immédiate aux trois jokers : le vainqueur marque 100 points,
  /// les autres gardent leur score.
  static void jokerWin(RamiGameState s, String winnerId) {
    for (final p in s.players) {
      if (p.id == winnerId) p.score = RamiConstants.winningScore;
    }
    settle(s, winnerId);
  }

  /// Victoire par main complète (7 spéciale + 6 restantes valides).
  static void fullHandWin(RamiGameState s, String winnerId) {
    for (final p in s.players) {
      if (p.id == winnerId) p.score = RamiConstants.winningScore;
    }
    settle(s, winnerId);
  }
}
