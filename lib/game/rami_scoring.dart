import '../models/rami_game_state.dart';
import '../models/rami_player.dart';
import '../utils/rami_constants.dart';

class RamiScoring {
  /// Pénalité d'un perdant : 100 s'il n'a jamais ouvert, sinon la valeur de sa main.
  static int handPenalty(RamiPlayer p) {
    if (!p.opened) return RamiConstants.notOpenedPenalty;
    return p.hand.fold<int>(
        0, (a, c) => a + (c.isJoker ? RamiConstants.jokerPenalty : c.points));
  }

  /// Termine la manche et applique les pénalités (le plus bas total gagne).
  static void settle(RamiGameState s, String? winnerId) {
    s.finished = true;
    s.winnerId = winnerId;
    s.penalties = {};
    for (final p in s.players) {
      final pen = p.id == winnerId ? 0 : handPenalty(p);
      s.penalties[p.id] = pen;
      p.score += pen;
    }
  }
}
