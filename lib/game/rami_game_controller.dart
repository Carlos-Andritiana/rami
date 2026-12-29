import 'dart:async';

import '../models/rami_card.dart';
import '../models/rami_game_state.dart';
import '../utils/rami_constants.dart';
import 'ai/rami_bot.dart';
import 'rami_engine.dart';
import 'rami_rules.dart';

enum RamiAnimKind { drawPile, drawDiscard, discard, meld, layOff }

/// Événement d'animation émis après chaque action (pour l'UI).
class RamiAnimEvent {
  final RamiAnimKind kind;
  final int player; // index du joueur
  final RamiCard? card;
  const RamiAnimEvent(this.kind, this.player, [this.card]);
}

/// Joue un tour complet de bot sur [s] (modifié en place).
/// [emit] est appelé après chaque action. Utilisé en mode IA et par l'hôte en ligne.
class RamiBotRunner {
  static Future<void> runTurn(
    RamiGameState s,
    void Function(RamiAnimEvent e) emit, {
    Duration delay = RamiConstants.botThink,
    bool Function()? cancelled,
  }) async {
    final p = s.current;
    final idx = s.turn;
    final bot = RamiBot.forLevel(p.botLevel);

    Future<bool> pause() async {
      await Future.delayed(delay);
      return cancelled?.call() != true;
    }

    if (!await pause()) return;

    // 1. Pioche
    final top = s.topDiscard;
    if (top != null && bot.shouldTakeDiscard(s)) {
      RamiEngine.drawFromDiscard(s);
      emit(RamiAnimEvent(RamiAnimKind.drawDiscard, idx, top));
      if (s.finished) return;
    } else {
      RamiEngine.drawFromPile(s);
      if (s.finished) {
        emit(RamiAnimEvent(RamiAnimKind.drawPile, idx));
        return;
      }
      emit(RamiAnimEvent(RamiAnimKind.drawPile, idx));
    }

    // 2. Poser des combinaisons
    if (!await pause()) return;
    final groups = bot.chooseMelds(s);
    if (groups.isNotEmpty) {
      final ids = groups.map((g) => g.map((c) => c.id).toList()).toList();
      final err = RamiEngine.playMelds(s, ids);
      if (err == null) {
        emit(RamiAnimEvent(RamiAnimKind.meld, idx, groups.first.first));
        if (s.finished) return;
      }
    }

    // 3. Compléter des combinaisons de la table
    if (p.opened && bot.usesLayOff) {
      var progressed = true;
      while (progressed && !s.finished && s.activeHandOf(p).length > 1) {
        progressed = false;
        for (final card in s.activeHandOf(p)) {
          final mi = s.table.indexWhere((m) => RamiRules.tryLayOff(m, card) != null);
          if (mi < 0) continue;
          if (!await pause()) return;
          if (RamiEngine.layOff(s, card.id, mi) == null) {
            emit(RamiAnimEvent(RamiAnimKind.layOff, idx, card));
            progressed = true;
          }
          break;
        }
      }
    }
    if (s.finished) return;

    // 4. Défausse
    if (!await pause()) return;
    final dId = bot.chooseDiscard(s);
    final dCard = p.hand.firstWhere((c) => c.id == dId);
    RamiEngine.discard(s, dId);
    emit(RamiAnimEvent(RamiAnimKind.discard, idx, dCard));
  }
}
