import '../../models/rami_card.dart';
import '../../models/rami_game_state.dart';
import '../meld_finder.dart';
import 'rami_bot.dart';

/// Difficile : comme Moyen, mais prend aussi la défausse pour une paire utile,
/// et se débarrasse des grosses cartes quand un adversaire est proche de gagner.
class BotHard extends RamiBot {
  const BotHard();

  @override
  bool shouldTakeDiscard(RamiGameState s) {
    final p = s.current;
    final top = s.topDiscard;
    if (top == null) return false;
    if (p.opened && RamiBot.canLayOffOnTable(s, top)) return true;
    final hand = s.activeHandOf(p);
    final base = MeldFinder.best(hand).points;
    final withCard = MeldFinder.best([...hand, top]);
    final used = withCard.groups.any((g) => g.any((c) => c.id == top.id));
    if (used && withCard.points > base) return true;
    if (top.isJoker) return true;
    return RamiBot.connectivity(top, hand) >= 4;
  }

  @override
  int chooseDiscard(RamiGameState s) {
    final p = s.current;
    final hand = s.activeHandOf(p);
    final danger = s.players.any(
      (o) => o.id != p.id && s.activeHandOf(o).length <= 3,
    );
    final cands = RamiBot.discardable(hand);
    int score(RamiCard c) {
      final conn = RamiBot.connectivity(c, hand);
      return danger ? conn * 3 - c.points : conn * 10 - c.points;
    }

    cands.sort((a, b) => score(a).compareTo(score(b)));
    return cands.first.id;
  }
}
