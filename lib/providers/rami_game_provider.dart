import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../game/rami_engine.dart';
import '../game/rami_game_controller.dart';
import '../models/rami_card.dart';
import '../models/rami_game_state.dart';
import '../models/rami_player.dart';
import '../utils/rami_constants.dart';
import '../utils/rami_layout.dart';
import 'rami_animation_provider.dart';

/// Partie contre l'IA. Le joueur humain est toujours l'index 0.
class RamiGameNotifier extends Notifier<RamiGameState?> {
  RamiGameState? _work;
  bool _busy = false;
  int _session = 0;

  @override
  RamiGameState? build() => null;

  void start({required String name, required int bots, required int level}) {
    _session++;
    _busy = false;
    final players = <RamiPlayer>[
      RamiPlayer(id: 'me', name: name.trim().isEmpty ? 'Joueur' : name.trim()),
      for (var i = 0; i < bots; i++)
        RamiPlayer(
          id: 'bot$i',
          name: RamiLayout.botNames[i % RamiLayout.botNames.length],
          isBot: true,
          botLevel: level,
        ),
    ];
    _work = RamiEngine.newGame(players);
    state = _work!.clone();
    _afterAction(initialDelay: RamiConstants.dealTotal(_work!.players.length));
  }

  void nextRound() {
    final w = _work;
    if (w == null || w.gameFinished) return;
    _session++;
    _busy = false;
    _work = RamiEngine.nextRound(w);
    state = _work!.clone();
    _afterAction(initialDelay: RamiConstants.dealTotal(_work!.players.length));
  }

  void quit() {
    _session++;
    _busy = false;
    _work = null;
    state = null;
  }

  void _publish(RamiAnimEvent? e) {
    if (e != null) ref.read(ramiEventProvider.notifier).state = e;
    state = _work!.clone();
  }

  String? _guard() {
    final w = _work;
    if (w == null || w.finished) return 'La manche est terminée.';
    if (_busy || w.current.id != 'me') return "Ce n'est pas ton tour.";
    return null;
  }

  // ---- actions du joueur humain ----

  String? drawFromPile() {
    final g = _guard();
    if (g != null) return g;
    final w = _work!;
    final i = w.turn;
    final err = RamiEngine.drawFromPile(w);
    if (err != null) return err;
    _publish(w.finished ? null : RamiAnimEvent(RamiAnimKind.drawPile, i, w.players[i].hand.last));
    return null;
  }

  String? drawFromDiscard() {
    final g = _guard();
    if (g != null) return g;
    final w = _work!;
    final i = w.turn;
    final card = w.topDiscard;
    final err = RamiEngine.drawFromDiscard(w);
    if (err != null) return err;
    _publish(RamiAnimEvent(RamiAnimKind.drawDiscard, i, card));
    return null;
  }

  String? playMelds(List<List<int>> groups) {
    final g = _guard();
    if (g != null) return g;
    final w = _work!;
    final i = w.turn;
    RamiCard? first;
    if (groups.isNotEmpty && groups.first.isNotEmpty) {
      final id = groups.first.first;
      final idx = w.players[i].hand.indexWhere((c) => c.id == id);
      if (idx >= 0) first = w.players[i].hand[idx];
    }
    final err = RamiEngine.playMelds(w, groups);
    if (err != null) return err;
    _publish(RamiAnimEvent(RamiAnimKind.meld, i, first));
    return null;
  }

  String? layOff(int cardId, int meldIndex) {
    final g = _guard();
    if (g != null) return g;
    final w = _work!;
    final i = w.turn;
    final idx = w.players[i].hand.indexWhere((c) => c.id == cardId);
    final card = idx >= 0 ? w.players[i].hand[idx] : null;
    final err = RamiEngine.layOff(w, cardId, meldIndex);
    if (err != null) return err;
    _publish(RamiAnimEvent(RamiAnimKind.layOff, i, card));
    return null;
  }

  String? discard(int cardId) {
    final g = _guard();
    if (g != null) return g;
    final w = _work!;
    final i = w.turn;
    final idx = w.players[i].hand.indexWhere((c) => c.id == cardId);
    final card = idx >= 0 ? w.players[i].hand[idx] : null;
    final err = RamiEngine.discard(w, cardId);
    if (err != null) return err;
    _publish(RamiAnimEvent(RamiAnimKind.discard, i, card));
    _afterAction();
    return null;
  }

  // ---- tours des bots ----

  void _afterAction({Duration initialDelay = Duration.zero}) {
    final w = _work;
    if (w == null || w.finished) return;
    if (w.current.isBot) _runBots(initialDelay);
  }

  Future<void> _runBots(Duration initialDelay) async {
    if (_busy) return;
    _busy = true;
    final session = _session;
    try {
      if (initialDelay > Duration.zero) {
        await Future.delayed(initialDelay);
      }
      while (session == _session &&
          _work != null &&
          !_work!.finished &&
          _work!.current.isBot) {
        await RamiBotRunner.runTurn(
          _work!,
          (e) {
            if (session == _session) _publish(e);
          },
          delay: RamiConstants.botThink,
          cancelled: () => session != _session,
        );
      }
    } finally {
      if (session == _session) _busy = false;
    }
  }
}

final ramiGameProvider =
    NotifierProvider<RamiGameNotifier, RamiGameState?>(RamiGameNotifier.new);
