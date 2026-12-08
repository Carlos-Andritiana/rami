import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../game/rami_engine.dart';
import '../models/rami_game_state.dart';
import '../models/rami_player.dart';
import '../models/rami_room.dart';
import '../utils/rami_layout.dart';

/// Mode en ligne via Firestore (collection `rami_rooms`).
/// MVP : l'état complet est dans le document. Voir README pour sécuriser (Cloud Functions).
class RamiOnlineService {
  /// Passe à true dans main() si Firebase est configuré.
  static bool firebaseReady = false;

  FirebaseFirestore get _db => FirebaseFirestore.instance;
  CollectionReference<Map<String, dynamic>> get _rooms => _db.collection('rami_rooms');

  Future<String> ensureUser() async {
    final auth = FirebaseAuth.instance;
    if (auth.currentUser == null) await auth.signInAnonymously();
    return auth.currentUser!.uid;
  }

  String _newCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final r = Random();
    return List.generate(5, (_) => chars[r.nextInt(chars.length)]).join();
  }

  Future<RamiRoom> createRoom(String uid, String name, int maxPlayers) async {
    var code = _newCode();
    while ((await _rooms.doc(code).get()).exists) {
      code = _newCode();
    }
    final room = RamiRoom(
      code: code,
      hostId: uid,
      status: 'waiting',
      maxPlayers: maxPlayers,
      players: [RamiRoomPlayer(uid, name)],
    );
    await _rooms.doc(code).set(room.toMap());
    return room;
  }

  Future<RamiRoom> joinRoom(String code, String uid, String name) async {
    final ref = _rooms.doc(code.toUpperCase().trim());
    return _db.runTransaction<RamiRoom>((tx) async {
      final snap = await tx.get(ref);
      if (!snap.exists) throw 'Salon introuvable.';
      final room = RamiRoom.fromMap(snap.data()!);
      if (room.players.any((p) => p.id == uid)) return room;
      if (room.status != 'waiting') throw 'La partie a déjà commencé.';
      if (room.players.length >= room.maxPlayers) throw 'Salon plein.';
      final players = [...room.players, RamiRoomPlayer(uid, name)];
      tx.update(ref, {'players': players.map((p) => p.toMap()).toList()});
      return RamiRoom(
        code: room.code,
        hostId: room.hostId,
        status: room.status,
        maxPlayers: room.maxPlayers,
        players: players,
      );
    });
  }

  Stream<RamiRoom?> watchRoom(String code) => _rooms
      .doc(code)
      .snapshots()
      .map((s) => s.exists ? RamiRoom.fromMap(s.data()!) : null);

  /// L'hôte lance la partie : les sièges libres sont remplis par des bots.
  Future<void> startGame(RamiRoom room) async {
    final seats = <RamiRoomPlayer>[...room.players];
    final total = max(2, room.maxPlayers);
    var b = 0;
    while (seats.length < total) {
      seats.add(RamiRoomPlayer('bot$b', RamiLayout.botNames[b % 3], isBot: true));
      b++;
    }
    final players = seats
        .map((p) => RamiPlayer(id: p.id, name: p.name, isBot: p.isBot, botLevel: 1))
        .toList();
    final state = RamiEngine.newGame(players);
    await _rooms.doc(room.code).update({
      'status': state.finished ? 'finished' : 'playing',
      'players': seats.map((p) => p.toMap()).toList(),
      'state': state.encode(),
      'version': state.version,
    });
  }

  /// Envoie un nouvel état si personne n'a joué entre-temps (version attendue).
  Future<bool> submit(String code, RamiGameState s) {
    final ref = _rooms.doc(code);
    return _db.runTransaction<bool>((tx) async {
      final snap = await tx.get(ref);
      if (!snap.exists) return false;
      final stored = (snap.data()!['version'] as int?) ?? 0;
      if (stored != s.version - 1) return false;
      tx.update(ref, {
        'state': s.encode(),
        'version': s.version,
        'status': s.finished ? 'finished' : 'playing',
      });
      return true;
    });
  }

  /// Nouvelle manche (hôte) : repart à la version 0.
  Future<void> newRound(String code, RamiGameState s) => _rooms.doc(code).update({
        'state': s.encode(),
        'version': s.version,
        'status': 'playing',
      });

  Future<void> leave(RamiRoom room, String uid) async {
    final ref = _rooms.doc(room.code);
    if (room.status == 'waiting') {
      if (room.hostId == uid) {
        await ref.delete();
      } else {
        final players = room.players.where((p) => p.id != uid).toList();
        await ref.update({'players': players.map((p) => p.toMap()).toList()});
      }
    }
  }
}
