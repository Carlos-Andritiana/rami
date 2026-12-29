import 'dart:math';

import '../models/rami_card.dart';
import '../models/rami_game_state.dart';
import '../models/rami_meld.dart';
import '../models/rami_player.dart';
import '../utils/rami_constants.dart';
import 'rami_deck.dart';
import 'rami_rules.dart';
import 'rami_scoring.dart';

/// Moteur pur : chaque méthode modifie l'état et retourne null (OK)
/// ou un message d'erreur en français.
class RamiEngine {
  static RamiGameState newGame(
    List<RamiPlayer> players, {
    Random? random,
  }) {
    final deck = RamiDeck.shuffled(random);
    for (final p in players) {
      p.hand = [];
      p.opened = false;
    }
    for (var i = 0; i < RamiConstants.handSize; i++) {
      for (final p in players) {
        p.hand.add(deck.removeLast());
      }
    }
    final discard = <RamiCard>[deck.removeLast()];
    final state = RamiGameState(
      players: players,
      drawPile: deck,
      discardPile: discard,
      turn: 0,
      round: 1,
    );
    for (final p in players) {
      if (_checkJokerWin(state, p)) break;
    }
    return state;
  }

  /// Un joueur avec au moins trois jokers dans sa main active gagne aussitôt.
  static bool _checkJokerWin(RamiGameState s, RamiPlayer p) {
    final jokers = s.activeHandOf(p).where((c) => c.isJoker).length;
    if (jokers < RamiConstants.jokerWinCount) return false;
    RamiScoring.jokerWin(s, p.id);
    return true;
  }

  static String? drawFromPile(RamiGameState s) {
    if (s.finished) return 'La partie est terminée.';
    if (s.phase != TurnPhase.draw) return 'Tu as déjà pioché.';
    if (s.drawPile.isEmpty) {
      if (s.discardPile.length <= 1) {
        RamiScoring.settle(s, null); // plus de cartes : manche nulle
        s.version++;
        return null;
      }
      final top = s.discardPile.removeLast();
      final rest = List<RamiCard>.of(s.discardPile)..shuffle();
      s.discardPile
        ..clear()
        ..add(top);
      s.drawPile.addAll(rest);
    }
    s.current.hand.add(s.drawPile.removeLast());
    s.phase = TurnPhase.play;
    _checkJokerWin(s, s.current);
    s.version++;
    return null;
  }

  static String? drawFromDiscard(RamiGameState s) {
    if (s.finished) return 'La partie est terminée.';
    if (s.phase != TurnPhase.draw) return 'Tu as déjà pioché.';
    if (s.discardPile.isEmpty) return 'La défausse est vide.';
    s.current.hand.add(s.discardPile.removeLast());
    s.phase = TurnPhase.play;
    _checkJokerWin(s, s.current);
    s.version++;
    return null;
  }

  /// Pose une ou plusieurs combinaisons (ids de cartes de la main).
  /// Pour ouvrir : total >= 20 points dans la même action.
  static String? playMelds(RamiGameState s, List<List<int>> groups) {
    if (s.finished) return 'La partie est terminée.';
    if (s.phase != TurnPhase.play) return "Pioche d'abord une carte.";
    if (groups.isEmpty) return 'Aucune combinaison.';
    final p = s.current;
    final played = s.playedCardIds;
    final used = <int>{};
    final melds = <RamiMeld>[];
    for (final g in groups) {
      final cards = <RamiCard>[];
      for (final id in g) {
        if (!used.add(id)) return 'Carte utilisée deux fois.';
        if (played.contains(id)) return 'Cette carte est déjà posée.';
        final idx = p.hand.indexWhere((c) => c.id == id);
        if (idx < 0) return 'Carte introuvable dans ta main.';
        cards.add(p.hand[idx]);
      }
      final m = RamiRules.arrange(cards);
      if (m == null) return 'Combinaison invalide.';
      melds.add(m);
    }
    final total = melds.fold<int>(0, (a, m) => a + m.points);
    if (!p.opened && total < RamiConstants.openingPoints) {
      return 'Il faut ${RamiConstants.openingPoints} points pour ouvrir (tu as $total).';
    }
    s.table.addAll(melds);
    s.cardOwners.addEntries(
      melds.expand((meld) => meld.cards).map((card) => MapEntry(card.id, p.id)),
    );
    p.score = min(RamiConstants.winningScore, p.score + total);
    p.opened = true;
    s.version++;
    if (!_checkJokerWin(s, p) &&
        p.score >= RamiConstants.winningScore) {
      RamiScoring.settle(s, p.id);
    }
    return null;
  }

  /// Ajoute une carte à une combinaison de la table (après ouverture).
  static String? layOff(RamiGameState s, int cardId, int meldIndex) {
    if (s.finished) return 'La partie est terminée.';
    if (s.phase != TurnPhase.play) return "Pioche d'abord une carte.";
    final p = s.current;
    if (!p.opened) return "Tu dois d'abord ouvrir.";
    if (meldIndex < 0 || meldIndex >= s.table.length) return 'Combinaison introuvable.';
    final idx = p.hand.indexWhere((c) => c.id == cardId);
    if (idx < 0) return 'Carte introuvable dans ta main.';
    if (s.playedCardIds.contains(cardId)) return 'Cette carte est déjà posée.';
    final oldMeld = s.table[meldIndex];
    final m = RamiRules.tryLayOff(oldMeld, p.hand[idx]);
    if (m == null) return 'Cette carte ne va pas ici.';
    s.table[meldIndex] = m;
    s.cardOwners[cardId] = p.id;
    p.score = min(
      RamiConstants.winningScore,
      p.score + (m.points - oldMeld.points),
    );
    s.version++;
    if (p.score >= RamiConstants.winningScore) {
      RamiScoring.settle(s, p.id);
    }
    return null;
  }

  static String? discard(RamiGameState s, int cardId) {
    if (s.finished) return 'La partie est terminée.';
    if (s.phase != TurnPhase.play) return "Pioche d'abord une carte.";
    final p = s.current;
    final idx = p.hand.indexWhere((c) => c.id == cardId);
    if (idx < 0) return 'Carte introuvable dans ta main.';
    if (s.playedCardIds.contains(cardId)) return 'Cette carte est déjà posée.';
    s.discardPile.add(p.hand.removeAt(idx));
    s.version++;
    s.turn = (s.turn + 1) % s.players.length;
    s.phase = TurnPhase.draw;
    return null;
  }
}
