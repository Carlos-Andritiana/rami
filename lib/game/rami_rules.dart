import '../models/rami_card.dart';
import '../models/rami_meld.dart';

/// Règles des combinaisons.
/// - Brelan/carré : 3 ou 4 cartes de même valeur, couleurs différentes (max 1 joker).
/// - Suite : 3+ cartes de même couleur, valeurs consécutives (As bas ou haut, max 2 jokers).
class RamiRules {
  static int _posPoints(int pos) => (pos == 1 || pos == 14) ? 11 : (pos > 10 ? 10 : pos);

  /// Valide et ordonne un groupe de cartes. Retourne null si invalide.
  /// [type] force le type (utile pour compléter une combinaison existante).
  static RamiMeld? arrange(List<RamiCard> cards, {MeldType? type}) {
    if (cards.length < 3) return null;
    if (type == null || type == MeldType.set) {
      final s = _arrangeSet(cards);
      if (s != null || type == MeldType.set) return s;
    }
    return _arrangeRun(cards);
  }

  static RamiMeld? _arrangeSet(List<RamiCard> cards) {
    if (cards.length > 4) return null;
    final real = cards.where((c) => !c.isJoker).toList();
    final jokers = cards.where((c) => c.isJoker).toList();
    if (real.length < 2 || jokers.length > 1) return null;
    final rank = real.first.rank;
    if (real.any((c) => c.rank != rank)) return null;
    if (real.map((c) => c.suit).toSet().length != real.length) return null;
    final unit = rank == 1 ? 11 : (rank > 10 ? 10 : rank);
    return RamiMeld(MeldType.set, [...real, ...jokers], unit * cards.length);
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
      var pts = 0;
      for (var p = lo; p <= hi; p++) {
        final idx = real.indexWhere((c) => posOf(c) == p);
        out.add(idx >= 0 ? real[idx] : pool.removeLast());
        pts += _posPoints(p);
      }
      return RamiMeld(MeldType.run, out, pts);
    }
    return null;
  }

  static bool isValidMeld(List<RamiCard> c) => arrange(c) != null;

  /// Peut-on ajouter [card] à [meld] ?
  static RamiMeld? tryLayOff(RamiMeld meld, RamiCard card) =>
      arrange([...meld.cards, card], type: meld.type);
}
