import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../game/rami_engine.dart';
import '../game/rami_game_controller.dart';
import '../models/rami_card.dart';
import '../models/rami_game_state.dart';
import '../models/rami_room.dart';
import '../service/rami_online_service.dart';
import 'rami_animation_provider.dart';

class RamiOnlineState {
  final String? uid;
  final RamiRoom? room;
  final RamiGameState? game;
  final String? error;
  final bool loading;

  const RamiOnlineState({
    this.uid,
    this.room,
    this.game,
    this.error,
    this.loading = false,
  });

  int get myIndex => game == null ? -1 : game!.players.indexWhere((p) => p.id == uid);
  bool get isHost => room != null && room!.hostId == uid;
}

class RamiOnlineNotifier extends Notifier<RamiOnlineState> {
  final _service = RamiOnlineService();
  StreamSubscription<RamiRoom?>? _sub;
  bool _botBusy = false;
  int _expectedVersion = 0;

  @override
  RamiOnlineState build() {
    ref.onDispose(() => _sub?.cancel());
    return const RamiOnlineState();
  }

  void _fail(Object e) {
    state = RamiOnlineState(uid: state.uid, room: state.room, game: state.game, error: '$e');
  }

  Future<bool> create(String name, int maxPlayers) async {
    if (!RamiOnlineService.firebaseReady) {
      _fail('Firebase non configuré (voir README).');
      return false;
    }
    try {
      state = RamiOnlineState(uid: state.uid, loading: true);
      final uid = await _service.ensureUser();
      final room = await _service.createRoom(uid, name, maxPlayers);
      state = RamiOnlineState(uid: uid, room: room);
      _listen(room.code);
      return true;
    } catch (e) {
      _fail(e);
      return false;
    }
  }

  Future<bool> join(String code, String name) async {
    if (!RamiOnlineService.firebaseReady) {
      _fail('Firebase non configuré (voir README).');
      return false;
    }
    try {
      state = RamiOnlineState(uid: state.uid, loading: true);
      final uid = await _service.ensureUser();
      final room = await _service.joinRoom(code, uid, name);
      state = RamiOnlineState(uid: uid, room: room);
      _listen(room.code);
      return true;
    } catch (e) {
      _fail(e);
      return false;
    }
  }

  void _listen(String code) {
    _sub?.cancel();
    _expectedVersion = 0;
    _sub = _service.watchRoom(code).listen(_onRoom, onError: _fail);
  }

  Future<void> startGame() async {
    final room = state.room;
    if (room == null || !state.isHost) return;
    try {
      await _service.startGame(room);
    } catch (e) {
      _fail(e);
    }
  }

  Future<void> leave() async {
    final room = state.room;
    final uid = state.uid;
    await _sub?.cancel();
    _sub = null;
    if (room != null && uid != null) {
      try {
        await _service.leave(room, uid);
      } catch (_) {}
    }
    state = RamiOnlineState(uid: uid);
  }

  void _onRoom(RamiRoom? room) {
    if (room == null) {
      state = RamiOnlineState(uid: state.uid, error: 'Le salon a été fermé.');
      return;
    }
    RamiGameState? g;
    if (room.stateJson != null) g = RamiGameState.decode(room.stateJson!);
    final prev = state.game;
    if (prev != null && g != null) _emitDiff(prev, g);
    state = RamiOnlineState(uid: state.uid, room: room, game: g);
    _maybeRunBots();
  }

  /// Déduit l'animation à jouer en comparant deux états consécutifs.
  void _emitDiff(RamiGameState a, RamiGameState b) {
    if (b.round != a.round || b.version <= a.version) return;
    final i = a.turn;
    RamiAnimEvent? e;
    if (b.drawPile.length == a.drawPile.length - 1) {
      e = RamiAnimEvent(RamiAnimKind.drawPile, i);
    } else if (b.discardPile.length == a.discardPile.length - 1) {
      e = RamiAnimEvent(RamiAnimKind.drawDiscard, i, a.discardPile.last);
    } else if (b.discardPile.length == a.discardPile.length + 1) {
      e = RamiAnimEvent(RamiAnimKind.discard, i, b.discardPile.last);
    } else if (b.table.length > a.table.length) {
      e = RamiAnimEvent(RamiAnimKind.meld, i, b.table.last.cards.first);
    } else if (b.table.length == a.table.length) {
      for (var k = 0; k < b.table.length; k++) {
        if (b.table[k].cards.length > a.table[k].cards.length) {
          e = RamiAnimEvent(RamiAnimKind.layOff, i, b.table[k].cards.first);
          break;
        }
      }
    }
    if (e != null) ref.read(ramiEventProvider.notifier).state = e;
  }

  // ---- bots : joués par l'hôte uniquement ----

  Future<void> _maybeRunBots() async {
    final g = state.game;
    final room = state.room;
    if (g == null || room == null || !state.isHost || g.finished) return;
    if (!g.current.isBot || _botBusy) return;
    if (g.version < _expectedVersion) return; // snapshot en retard
    _botBusy = true;
    final work = g.clone();
    try {
      await RamiBotRunner.runTurn(work, (e) {
        _expectedVersion = work.version;
        _service.submit(room.code, work.clone()).then((ok) {
          if (!ok) _expectedVersion = 0;
        }).catchError((_) {
          _expectedVersion = 0;
        });
      });
    } finally {
      _botBusy = false;
    }
  }

  // ---- actions du joueur local ----

  String? _act(String? Function(RamiGameState g) apply, RamiAnimEvent? Function(RamiGameState before, RamiGameState after) event) {
    final cur = state.game;
    final room = state.room;
    if (cur == null || room == null) return 'Pas de partie.';
    if (cur.finished) return 'La manche est terminée.';
    if (cur.current.id != state.uid) return "Ce n'est pas ton tour.";
    final before = cur.clone();
    final g = cur.clone();
    final err = apply(g);
    if (err != null) return err;
    final e = event(before, g);
    if (e != null) ref.read(ramiEventProvider.notifier).state = e;
    state = RamiOnlineState(uid: state.uid, room: room, game: g);
    _service.submit(room.code, g).then((ok) {
      if (!ok) {
        // Refusé : le prochain snapshot rétablira l'état réel.
        state = RamiOnlineState(uid: state.uid, room: state.room, game: cur, error: 'Action refusée, resynchronisation...');
      }
    }).catchError((e) {
      _fail(e);
    });
    return null;
  }

  RamiCard? _inHand(RamiGameState g, int i, int id) {
    final idx = g.players[i].hand.indexWhere((c) => c.id == id);
    return idx >= 0 ? g.players[i].hand[idx] : null;
  }

  String? drawFromPile() => _act(
        RamiEngine.drawFromPile,
        (b, a) => a.finished ? null : RamiAnimEvent(RamiAnimKind.drawPile, b.turn, a.players[b.turn].hand.last),
      );

  String? drawFromDiscard() => _act(
        RamiEngine.drawFromDiscard,
        (b, a) => RamiAnimEvent(RamiAnimKind.drawDiscard, b.turn, b.topDiscard),
      );

  String? playMelds(List<List<int>> groups) => _act(
        (g) => RamiEngine.playMelds(g, groups),
        (b, a) => RamiAnimEvent(RamiAnimKind.meld, b.turn,
            groups.isNotEmpty && groups.first.isNotEmpty ? _inHand(b, b.turn, groups.first.first) : null),
      );

  String? layOff(int cardId, int meldIndex) => _act(
        (g) => RamiEngine.layOff(g, cardId, meldIndex),
        (b, a) => RamiAnimEvent(RamiAnimKind.layOff, b.turn, _inHand(b, b.turn, cardId)),
      );

  String? discard(int cardId) => _act(
        (g) => RamiEngine.discard(g, cardId),
        (b, a) => RamiAnimEvent(RamiAnimKind.discard, b.turn, _inHand(b, b.turn, cardId)),
      );

  /// Nouvelle manche (hôte).
  Future<void> nextRound() async {
    final g = state.game;
    final room = state.room;
    if (g == null || room == null || !state.isHost || g.gameFinished) return;
    final ng = RamiEngine.nextRound(g);
    _expectedVersion = 0;
    try {
      await _service.newRound(room.code, ng);
    } catch (e) {
      _fail(e);
    }
  }
}

final ramiOnlineProvider =
    NotifierProvider<RamiOnlineNotifier, RamiOnlineState>(RamiOnlineNotifier.new);
