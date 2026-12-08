enum RamiSuit { spade, heart, diamond, club }

extension RamiSuitX on RamiSuit {
  String get symbol => const ['♠', '♥', '♦', '♣'][index];
  bool get isRed => this == RamiSuit.heart || this == RamiSuit.diamond;
}

class RamiCard {
  final int id; // unique (2 jeux de cartes)
  final int rank; // 1..13, 0 = joker
  final RamiSuit? suit;

  const RamiCard(this.id, this.rank, this.suit);

  bool get isJoker => rank == 0;

  /// Points de la carte (As = 11, figures = 10).
  int get points => isJoker ? 0 : (rank == 1 ? 11 : (rank > 10 ? 10 : rank));

  String get rankLabel {
    if (isJoker) return '★';
    switch (rank) {
      case 1:
        return 'A';
      case 11:
        return 'J';
      case 12:
        return 'Q';
      case 13:
        return 'K';
      default:
        return '$rank';
    }
  }

  Map<String, dynamic> toJson() => {'i': id, 'r': rank, 's': suit?.index};

  factory RamiCard.fromJson(Map<String, dynamic> j) => RamiCard(
        j['i'] as int,
        j['r'] as int,
        j['s'] == null ? null : RamiSuit.values[j['s'] as int],
      );

  @override
  bool operator ==(Object other) => other is RamiCard && other.id == id;

  @override
  int get hashCode => id;

  @override
  String toString() => isJoker ? 'Joker#$id' : '$rankLabel${suit!.symbol}#$id';
}
