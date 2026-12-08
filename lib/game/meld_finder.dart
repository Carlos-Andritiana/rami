import '../models/rami_card.dart';
import 'rami_rules.dart';

class MeldPlan {
  final List<List<RamiCard>> groups;
  final int points;
  const MeldPlan(this.groups, this.points);
  static const empty = MeldPlan([], 0);
}

class _Cand {
  final int mask;
  final int points;
  final List<RamiCard> cards;
  _Cand(this.mask, this.points, this.cards);
}

/// Trouve le meilleur ensemble de combinaisons disjointes dans une main.
class MeldFinder {
  static MeldPlan best(List<RamiCard> hand, {int maxSize = 6, int maxNodes = 40000}) {
    final n = hand.length;
    if (n < 3) return MeldPlan.empty;
    final cands = <_Cand>[];
    final idx = <int>[];

    void check() {
      var jokers = 0;
      int? rank;
      RamiSuit? suit;
      var sameRank = true;
      var sameSuit = true;
      for (final i in idx) {
        final c = hand[i];
        if (c.isJoker) {
          jokers++;
          continue;
        }
        rank ??= c.rank;
        suit ??= c.suit;
        if (c.rank != rank) sameRank = false;
        if (c.suit != suit) sameSuit = false;
      }
      final real = idx.length - jokers;
      if (real < 2 || (!sameRank && !sameSuit)) return;
      final cards = idx.map((i) => hand[i]).toList();
      final m = RamiRules.arrange(cards);
      if (m == null) return;
      var mask = 0;
      for (final i in idx) {
        mask |= 1 << i;
      }
      cands.add(_Cand(mask, m.points, m.cards));
    }

    void gen(int start, int size) {
      if (idx.length == size) {
        check();
        return;
      }
      for (var i = start; i < n; i++) {
        idx.add(i);
        gen(i + 1, size);
        idx.removeLast();
      }
    }

    for (var size = 3; size <= maxSize && size <= n; size++) {
      gen(0, size);
    }
    if (cands.isEmpty) return MeldPlan.empty;
    cands.sort((a, b) => b.points.compareTo(a.points));

    var bestPts = 0;
    var bestSel = <_Cand>[];
    var nodes = 0;
    final sel = <_Cand>[];

    void dfs(int start, int used, int pts) {
      if (++nodes > maxNodes) return;
      if (pts > bestPts) {
        bestPts = pts;
        bestSel = List<_Cand>.of(sel);
      }
      for (var i = start; i < cands.length; i++) {
        final c = cands[i];
        if (c.mask & used != 0) continue;
        sel.add(c);
        dfs(i + 1, used | c.mask, pts + c.points);
        sel.removeLast();
        if (nodes > maxNodes) return;
      }
    }

    dfs(0, 0, 0);
    return MeldPlan(bestSel.map((c) => c.cards).toList(), bestPts);
  }
}
