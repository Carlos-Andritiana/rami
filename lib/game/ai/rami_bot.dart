import '../../models/rami_card.dart';
import '../../models/rami_game_state.dart';
import '../meld_finder.dart';
import '../rami_rules.dart';
import '../../utils/rami_constants.dart';
import 'bot_easy.dart';
import 'bot_hard.dart';
import 'bot_medium.dart';

abstract class RamiBot {
  const RamiBot();

  static RamiBot forLevel(int level) {
    switch (level) {
      case 0:
        return const BotEasy();
      case 2:
        return const BotHard();
      default:
        return const BotMedium();
    }
  }

  bool get usesLayOff => true;

  /// Prendre la carte de la défausse ? (main = 14 cartes)
  bool shouldTakeDiscard(RamiGameState s);

  /// Combinaisons à poser (main = 15 cartes après pioche). Vide = rien.
  List<List<RamiCard>> chooseMelds(RamiGameState s) {
    final p = s.current;
    final hand = s.activeHandOf(p);
    final plan = MeldFinder.best(hand);
    if (plan.groups.isEmpty) return [];
    if (!p.opened && plan.points < RamiConstants.openingPoints) return [];
    return plan.groups;
  }

  /// Id de la carte à défausser.
  int chooseDiscard(RamiGameState s);

  // ---- utilitaires partagés ----

  /// Une carte est-elle posable sur la table (bot déjà ouvert) ?
  static bool canLayOffOnTable(RamiGameState s, RamiCard c) {
    for (final m in s.table) {
      if (RamiRules.tryLayOff(m, c) != null) return true;
    }
    return false;
  }

  /// Nombre de "voisines" utiles de la carte dans la main.
  static int connectivity(RamiCard c, List<RamiCard> hand) {
    var n = 0;
    for (final o in hand) {
      if (o.id == c.id) continue;
      if (o.isJoker) {
        n += 2;
        continue;
      }
      if (o.rank == c.rank && o.suit != c.suit) {
        n += 2;
      } else if (o.suit == c.suit) {
        final d = (o.rank - c.rank).abs();
        if (d == 1 || d == 12) {
          n += 2;
        } else if (d == 2 || d == 11) {
          n += 1;
        }
      }
    }
    return n;
  }

  /// Cartes défaussables (on garde les jokers sauf s'il n'y a rien d'autre).
  static List<RamiCard> discardable(List<RamiCard> hand) {
    final nonJoker = hand.where((c) => !c.isJoker).toList();
    return nonJoker.isEmpty ? hand : nonJoker;
  }
}
