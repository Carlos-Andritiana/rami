import 'dart:math';

import '../../models/rami_game_state.dart';
import 'rami_bot.dart';

/// Facile : pioche presque toujours, défausse au hasard.
class BotEasy extends RamiBot {
  const BotEasy();

  @override
  bool get usesLayOff => false;

  @override
  bool shouldTakeDiscard(RamiGameState s) =>
      s.topDiscard != null && Random().nextInt(100) < 15;

  @override
  int chooseDiscard(RamiGameState s) {
    final cands = RamiBot.discardable(s.activeHandOf(s.current));
    return cands[Random().nextInt(cands.length)].id;
  }
}
