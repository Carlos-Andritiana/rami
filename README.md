# Rami (Flutter)

Jeu de Rami — **contre l'IA** (3 niveaux) et **en ligne** (Firestore). Même arborescence que `miloka` :
`lib/{game,models,providers,screens,service,utils,widgets}` + `main.dart`.

## Lancer

```bash
cd rami
flutter create . --project-name rami --org com.miloka   # génère android/ ios/ etc. (ne touche pas à lib/)
flutter pub get
flutter run
```

Si `flutter create` ajoute `test/widget_test.dart`, supprime-le (il référence l'app par défaut).
Prérequis : Flutter >= 3.22.

Le **mode IA fonctionne sans aucune configuration**. Sans Firebase, le bouton « en ligne » affiche un message.

## Activer le mode en ligne

1. Crée un projet Firebase, active **Authentication → Anonyme** et **Firestore**.
2. `dart pub global activate flutterfire_cli` puis `flutterfire configure` (ajoute google-services.json / GoogleService-Info.plist).
3. Android : si erreur de minSdk, mets `minSdk = 23` dans `android/app/build.gradle`.
4. Règles Firestore minimales (MVP) :

```
rules_version = '2';
service cloud.firestore {
  match /databases/{db}/documents {
    match /rami_rooms/{room} {
      allow read, write: if request.auth != null;
    }
  }
}
```

## Règles implémentées

- 2 jeux de 52 + 4 jokers (108 cartes), 13 cartes chacun, 1 carte en défausse.
- Tour : prendre la défausse ou piocher une carte de pénalité → poser / compléter → défausser.
- La partie se joue en une seule manche. Dès qu'un joueur a au moins 3 jokers dans sa main active (à la distribution ou après une pioche), il gagne immédiatement avec **100 points** ; les autres gardent leur score.
- **Ouverture : 20 points** posés en une fois.
- Combinaisons : **tri** (3 cartes de même valeur, couleurs différentes), **escalier** (3+ cartes consécutives de même couleur, As avant 2 ou après Roi), **quatri** (4 cartes de même valeur ou escalier de 4).
- Jokers sauvages : remplacent une carte manquante au début, au milieu ou à la fin d'un escalier ; limites conservées (1 joker max dans un tri/quatri de valeur, 2 jokers max dans un escalier/quatri en escalier).
- **Combinaison spéciale de 7 cartes** : un quatri (4 cartes) + un tri ou un escalier (3 cartes), sans réutiliser une même carte physique. Les **6 cartes restantes** doivent former deux tris, deux escaliers, un tri + un escalier, ou un escalier de 6.
- **Main complète de 13 cartes** (7 spéciale + 6 restantes valides) : victoire immédiate à 100 points, détectée automatiquement à la distribution/pioche ou via la sélection de cartes. Les cartes posées restent des combinaisons `set`/`run` pour compatibilité.
- Après ouverture : compléter n'importe quelle combinaison de la table. Les cartes posées restent visibles dans la main, mais ne peuvent plus être rejouées ni défaussées ; la table affiche uniquement le type et les points de chaque combinaison.
- Barème des combinaisons : **3 cartes = 20 points, 4 cartes ou plus = 40 points** (plafonné). Le score du joueur est la somme de ses combinaisons posées, plafonné à 100. La partie se termine dès qu'un joueur atteint **100 points** ; le score le plus élevé gagne.

Les constantes sont dans `lib/utils/rami_constants.dart`, les règles dans `lib/game/rami_rules.dart` : facile à adapter à ta variante (marocain, tunisien...).

## Jouer

- Touche une carte pour la sélectionner, ou glisse-la.
- **Combiner** : met la sélection de côté (pour poser plusieurs combinaisons d'un coup). **Poser** : valide.
- **Défausser** : bouton, ou glisse la carte sur la défausse. Glisser une carte sur une combinaison de la table la complète.

## Limites connues du MVP

- Les mains adverses restent affichées face cachée quel que soit leur nombre de cartes ; aucune carte posée n'est affichée sur la table. **Triche possible en ligne** : l'état complet (mains comprises) est dans un seul document Firestore, et les clients valident eux-mêmes. Pour rendre les mains réellement privées : mains dans `rooms/{id}/hands/{uid}`, pioche côté serveur, validation avec Cloud Functions.
- Pas de remplacement d'un joueur déconnecté, ni de chronomètre de tour.
- Pas de remplacement de joker déjà posé sur la table.
- Sons : sons système uniquement (`RamiAudioService`) ; ajoute `audioplayers` + des mp3 pour de vrais sons.
- Portrait uniquement.
- Les bots en ligne sont joués par l'hôte.

## Structure

```
lib/
├── game/        rami_rules, rami_engine, rami_deck, rami_scoring, meld_finder, ai/, rami_game_controller
├── models/      rami_card, rami_meld, rami_player, rami_game_state, rami_room
├── providers/   rami_game_provider (IA), rami_online_provider, rami_animation_provider, rami_settings_provider
├── screens/     home, ai_setup, rami_screen, lobby, online_screen, result
├── service/     online (Firestore), matchmaking, audio, haptics
├── utils/       constants, theme, curves, layout
└── widgets/rami playing_card (flip 3D), player_hand (éventail + drag), flying_card_overlay,
                 piles, meld_area, opponent, turn_indicator, confetti, table...
```
