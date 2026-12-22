import '../../models/rami_game_state.dart';
import '../meld_finder.dart';
import 'rami_bot.dart';

/// Moyen : prend la défausse si elle crée/agrandit une combinaison,
/// défausse la carte la moins connectée.
class BotMedium extends RamiBot {
  const BotMedium();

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
    return used && withCard.points > base;
  }

  @override
  int chooseDiscard(RamiGameState s) {
    final hand = s.activeHandOf(s.current);
    final cands = RamiBot.discardable(hand);
    cands.sort((a, b) {
      final ca = RamiBot.connectivity(a, hand);
      final cb = RamiBot.connectivity(b, hand);
      if (ca != cb) return ca.compareTo(cb);
      return b.points.compareTo(a.points);
    });
    return cands.first.id;
  }
}
