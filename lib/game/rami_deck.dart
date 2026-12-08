import 'dart:math';

import '../models/rami_card.dart';
import '../utils/rami_constants.dart';

class RamiDeck {
  /// 2 jeux de 52 cartes + 4 jokers = 108 cartes.
  static List<RamiCard> build() {
    final cards = <RamiCard>[];
    var id = 0;
    for (var d = 0; d < 2; d++) {
      for (final suit in RamiSuit.values) {
        for (var rank = 1; rank <= 13; rank++) {
          cards.add(RamiCard(id++, rank, suit));
        }
      }
    }
    for (var j = 0; j < RamiConstants.jokerCount; j++) {
      cards.add(RamiCard(id++, 0, null));
    }
    return cards;
  }

  static List<RamiCard> shuffled([Random? random]) =>
      build()..shuffle(random ?? Random());
}
