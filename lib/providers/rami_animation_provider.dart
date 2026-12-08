import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../game/rami_game_controller.dart';

/// Dernier événement d'animation (pioche, défausse, pose...). Écouté par la table.
final ramiEventProvider = StateProvider<RamiAnimEvent?>((ref) => null);
