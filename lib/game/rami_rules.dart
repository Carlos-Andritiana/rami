import '../models/rami_card.dart';
import '../models/rami_meld.dart';

/// Combinaison spéciale de 7 cartes : un quatri (4) + un tri ou escalier (3).
class SpecialSevenPlan {
  final RamiMeld quatri;
  final RamiMeld secondary;

  const SpecialSevenPlan(this.quatri, this.secondary);

  List<RamiMeld> get melds => [quatri, secondary];
  int get points => quatri.points + secondary.points;
}

/// Main complète : 7 cartes spéciales + 6 cartes restantes en combinaisons.
class FullHandPlan {
  final SpecialSevenPlan seven;
  final List<RamiMeld> remaining;

  const FullHandPlan(this.seven, this.remaining);

  List<RamiMeld> get melds => [...seven.melds, ...remaining];
  int get points => melds.fold<int>(0, (total, meld) => total + meld.points);
}

class _MaskedMeld {
  final int mask;
  final RamiMeld meld;
  const _MaskedMeld(this.mask, this.meld);
}

/// Règles des combinaisons.
/// - Tri : 3 cartes de même valeur, couleurs différentes (max 1 joker).
/// - Quatri : 4 cartes de même valeur ou escalier de 4 (max 1 ou 2 jokers).
/// - Escalier : 3+ cartes de même couleur, consécutives (As bas ou haut, max 2 jokers).
/// - Combinaison spéciale : quatri (4) + tri ou escalier (3), cartes distinctes.
class RamiRules {
  /// Barème d'une combinaison : 3 cartes = 20 pts, 4 cartes ou plus = 40 pts.
  static int meldPoints(int cardCount) => cardCount >= 4 ? 40 : 20;

  /// Valide et ordonne un groupe de cartes. Retourne null si invalide.
  /// [type] force le type (utile pour compléter une combinaison existante).
  static RamiMeld? arrange(List<RamiCard> cards, {MeldType? type}) {
    if (cards.length < 3) return null;
    if (!_distinctIds(cards)) return null;
    if (type == null || type == MeldType.set) {
      final s = _arrangeSet(cards);
      if (s != null || type == MeldType.set) return s;
    }
    return _arrangeRun(cards);
  }

  /// Quatri : exactement 4 cartes (même valeur ou escalier de 4).
  static RamiMeld? quatriOf(List<RamiCard> cards) {
    if (cards.length != 4) return null;
    return arrange(cards);
  }

  /// Combinaison spéciale de 7 cartes : quatri (4) + tri/escalier (3).
  static SpecialSevenPlan? findSpecialSeven(List<RamiCard> cards) {
    if (cards.length != 7 || !_distinctIds(cards)) return null;
    for (final idxs in _combinations(7, 4)) {
      final quatri = quatriOf([for (final i in idxs) cards[i]]);
      if (quatri == null) continue;
      final chosen = idxs.toSet();
      final rest = [
        for (var i = 0; i < 7; i++)
          if (!chosen.contains(i)) cards[i],
      ];
      final secondary = arrange(rest);
      if (secondary == null) continue;
      return SpecialSevenPlan(quatri, secondary);
    }
    return null;
  }

  /// Les 6 cartes restantes : deux tris, deux escaliers, tri + escalier,
  /// ou un escalier de 6 cartes.
  static List<RamiMeld>? findRemainingSix(List<RamiCard> cards) {
    if (cards.length != 6 || !_distinctIds(cards)) return null;
    for (final idxs in _combinations(6, 3)) {
      if (!idxs.contains(0)) continue;
      final first = arrange([for (final i in idxs) cards[i]]);
      if (first == null) continue;
      final chosen = idxs.toSet();
      final second = arrange([
        for (var i = 0; i < 6; i++)
          if (!chosen.contains(i)) cards[i],
      ]);
      if (second != null) return [first, second];
    }
    final run = arrange(cards, type: MeldType.run);
    if (run != null) return [run];
    return null;
  }

  /// Main complète de 13 cartes : 7 spéciales + 6 restantes valides.
  static FullHandPlan? findFullHand(List<RamiCard> hand) {
    if (hand.length != 13 || !_distinctIds(hand)) return null;
    final quatris = <_MaskedMeld>[];
    for (final idxs in _combinations(13, 4)) {
      final meld = quatriOf([for (final i in idxs) hand[i]]);
      if (meld != null) quatris.add(_MaskedMeld(_mask(idxs), meld));
    }
    if (quatris.isEmpty) return null;
    final thirds = <_MaskedMeld>[];
    for (final idxs in _combinations(13, 3)) {
      final meld = arrange([for (final i in idxs) hand[i]]);
      if (meld != null) thirds.add(_MaskedMeld(_mask(idxs), meld));
    }
    for (final quatri in quatris) {
      for (final third in thirds) {
        if (quatri.mask & third.mask != 0) continue;
        final used = quatri.mask | third.mask;
        final rest = [
          for (var i = 0; i < 13; i++)
            if (used & (1 << i) == 0) hand[i],
        ];
        final remaining = findRemainingSix(rest);
        if (remaining != null) {
          return FullHandPlan(
            SpecialSevenPlan(quatri.meld, third.meld),
            remaining,
          );
        }
      }
    }
    return null;
  }

  /// Cherche une main complète dans une main de 13 ou 14 cartes actives.
  static FullHandPlan? findFullHandSubset(List<RamiCard> cards) {
    if (cards.length == 13) return findFullHand(cards);
    if (cards.length == 14) {
      for (var i = 0; i < 14; i++) {
        final subset = [
          for (var j = 0; j < 14; j++)
            if (j != i) cards[j],
        ];
        final plan = findFullHand(subset);
        if (plan != null) return plan;
      }
    }
    return null;
  }

  /// Valide une sélection : combinaison classique, 7 spéciale ou main complète.
  static List<RamiMeld>? arrangeSelection(List<RamiCard> cards) {
    if (cards.length == 13) {
      final full = findFullHand(cards);
      if (full != null) return full.melds;
    }
    if (cards.length == 7) {
      final seven = findSpecialSeven(cards);
      if (seven != null) return seven.melds;
    }
    final single = arrange(cards);
    return single == null ? null : [single];
  }

  static bool _distinctIds(List<RamiCard> cards) {
    final ids = <int>{};
    for (final card in cards) {
      if (!ids.add(card.id)) return false;
    }
    return true;
  }

  static int _mask(List<int> idxs) {
    var mask = 0;
    for (final i in idxs) {
      mask |= 1 << i;
    }
    return mask;
  }

  static List<List<int>> _combinations(int n, int k) {
    final out = <List<int>>[];
    final current = <int>[];
    void gen(int start) {
      if (current.length == k) {
        out.add(List<int>.of(current));
        return;
      }
      for (var i = start; i < n; i++) {
        current.add(i);
        gen(i + 1);
        current.removeLast();
      }
    }

    gen(0);
    return out;
  }

  static RamiMeld? _arrangeSet(List<RamiCard> cards) {
    if (cards.length > 4) return null;
    final real = cards.where((c) => !c.isJoker).toList();
    final jokers = cards.where((c) => c.isJoker).toList();
    if (real.length < 2 || jokers.length > 1) return null;
    final rank = real.first.rank;
    if (real.any((c) => c.rank != rank)) return null;
    if (real.map((c) => c.suit).toSet().length != real.length) return null;
    return RamiMeld(MeldType.set, [...real, ...jokers], meldPoints(cards.length));
  }

  static RamiMeld? _arrangeRun(List<RamiCard> cards) {
    if (cards.length > 14) return null;
    final real = cards.where((c) => !c.isJoker).toList();
    final jokers = cards.where((c) => c.isJoker).toList();
    if (real.length < 2 || jokers.length > 2) return null;
    if (real.any((c) => c.suit != real.first.suit)) return null;

    for (final high in [false, true]) {
      int posOf(RamiCard c) => (c.rank == 1 && high) ? 14 : c.rank;
      final pos = real.map(posOf).toList()..sort();
      if (pos.toSet().length != pos.length) continue;
      var lo = pos.first;
      var hi = pos.last;
      final gaps = (hi - lo + 1) - pos.length;
      if (gaps > jokers.length) continue;
      var extra = jokers.length - gaps;
      while (extra > 0 && hi < 14) {
        hi++;
        extra--;
      }
      while (extra > 0 && lo > 1) {
        lo--;
        extra--;
      }
      if (extra > 0) continue;

      final pool = List<RamiCard>.of(jokers);
      final out = <RamiCard>[];
      for (var p = lo; p <= hi; p++) {
        final idx = real.indexWhere((c) => posOf(c) == p);
        out.add(idx >= 0 ? real[idx] : pool.removeLast());
      }
      return RamiMeld(MeldType.run, out, meldPoints(out.length));
    }
    return null;
  }

  static bool isValidMeld(List<RamiCard> c) => arrange(c) != null;

  /// Peut-on ajouter [card] à [meld] ?
  static RamiMeld? tryLayOff(RamiMeld meld, RamiCard card) =>
      arrange([...meld.cards, card], type: meld.type);
}
