import 'rami_card.dart';

enum MeldType { set, run }

/// Combinaison posée sur la table (brelan/carré ou suite).
class RamiMeld {
  final MeldType type;
  final List<RamiCard> cards; // ordonnées (suite : de la plus basse à la plus haute)
  final int points;

  const RamiMeld(this.type, this.cards, this.points);

  Map<String, dynamic> toJson() => {
        't': type.index,
        'c': cards.map((c) => c.toJson()).toList(),
        'p': points,
      };

  factory RamiMeld.fromJson(Map<String, dynamic> j) => RamiMeld(
        MeldType.values[j['t'] as int],
        (j['c'] as List)
            .map((e) => RamiCard.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        j['p'] as int,
      );
}
