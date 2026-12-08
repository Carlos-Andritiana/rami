import 'package:flutter/services.dart';

enum RamiSound { deal, flip, place, win }

/// Sons système par défaut (aucun asset requis).
/// Pour de vrais sons : ajouter `audioplayers`, mettre les mp3 dans assets/rami/sounds/
/// et remplacer le corps de [play].
class RamiAudioService {
  static bool enabled = true;

  static void play(RamiSound sound) {
    if (!enabled) return;
    SystemSound.play(SystemSoundType.click);
  }
}
