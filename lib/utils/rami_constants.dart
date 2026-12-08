/// Constantes pures (aucune dépendance Flutter) : utilisables par le moteur.
class RamiConstants {
  static const int handSize = 13;
  static const int openingPoints = 51;
  static const int jokerCount = 4;
  static const int notOpenedPenalty = 100;
  static const int jokerPenalty = 25;

  static const double cardW = 62;
  static const double cardH = 86.8; // même ratio que la carte dessinée (757 x 1060)

  static const Duration flyDuration = Duration(milliseconds: 480);
  static const Duration botThink = Duration(milliseconds: 1000);

  // Distribution animée (style Belote : les cartes partent de la pioche une à une)
  static const Duration dealStagger = Duration(milliseconds: 55);
  static const Duration dealFlight = Duration(milliseconds: 260);

  /// Durée totale de la distribution pour [players] joueurs.
  /// Les bots attendent ce délai avant de jouer.
  static Duration dealTotal(int players) =>
      dealStagger * (players * handSize) + dealFlight + const Duration(milliseconds: 500);
}
