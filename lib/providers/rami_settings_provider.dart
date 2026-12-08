import 'package:flutter_riverpod/flutter_riverpod.dart';

class RamiSettings {
  final String name;
  final int bots; // 1..3
  final int level; // 0 facile, 1 moyen, 2 difficile
  final bool sound;

  const RamiSettings({
    this.name = 'Joueur',
    this.bots = 1,
    this.level = 1,
    this.sound = true,
  });

  RamiSettings copyWith({String? name, int? bots, int? level, bool? sound}) =>
      RamiSettings(
        name: name ?? this.name,
        bots: bots ?? this.bots,
        level: level ?? this.level,
        sound: sound ?? this.sound,
      );
}

final ramiSettingsProvider =
    StateProvider<RamiSettings>((ref) => const RamiSettings());
