import 'rami_card.dart';

class RamiPlayer {
  final String id;
  final String name;
  final bool isBot;
  final int botLevel; // 0 facile, 1 moyen, 2 difficile
  List<RamiCard> hand;
  bool opened; // a déjà ouvert (20 points)
  int score; // total des combinaisons posées (le plus haut gagne)

  RamiPlayer({
    required this.id,
    required this.name,
    this.isBot = false,
    this.botLevel = 1,
    List<RamiCard>? hand,
    this.opened = false,
    this.score = 0,
  }) : hand = hand ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'n': name,
        'b': isBot,
        'l': botLevel,
        'h': hand.map((c) => c.toJson()).toList(),
        'o': opened,
        's': score,
      };

  factory RamiPlayer.fromJson(Map<String, dynamic> j) => RamiPlayer(
        id: j['id'] as String,
        name: j['n'] as String,
        isBot: j['b'] as bool,
        botLevel: j['l'] as int,
        hand: (j['h'] as List)
            .map((e) => RamiCard.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        opened: j['o'] as bool,
        score: j['s'] as int,
      );
}
