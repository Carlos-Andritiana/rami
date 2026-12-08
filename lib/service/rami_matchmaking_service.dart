import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/rami_room.dart';

/// Recherche d'un salon public en attente (à brancher plus tard sur l'UI).
class RamiMatchmakingService {
  Future<RamiRoom?> findOpenRoom() async {
    final q = await FirebaseFirestore.instance
        .collection('rami_rooms')
        .where('status', isEqualTo: 'waiting')
        .limit(10)
        .get();
    for (final d in q.docs) {
      final room = RamiRoom.fromMap(d.data());
      if (room.players.length < room.maxPlayers) return room;
    }
    return null;
  }
}
