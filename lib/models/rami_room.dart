class RamiRoomPlayer {
  final String id;
  final String name;
  final bool isBot;
  const RamiRoomPlayer(this.id, this.name, {this.isBot = false});

  Map<String, dynamic> toMap() => {'id': id, 'name': name, 'bot': isBot};

  factory RamiRoomPlayer.fromMap(Map<String, dynamic> m) =>
      RamiRoomPlayer(m['id'] as String, m['name'] as String,
          isBot: (m['bot'] as bool?) ?? false);
}

/// Salon en ligne : waiting -> playing -> finished
class RamiRoom {
  final String code;
  final String hostId;
  final String status;
  final int maxPlayers;
  final List<RamiRoomPlayer> players;
  final String? stateJson;
  final int version;

  const RamiRoom({
    required this.code,
    required this.hostId,
    required this.status,
    required this.maxPlayers,
    required this.players,
    this.stateJson,
    this.version = 0,
  });

  Map<String, dynamic> toMap() => {
        'code': code,
        'hostId': hostId,
        'status': status,
        'maxPlayers': maxPlayers,
        'players': players.map((p) => p.toMap()).toList(),
        'state': stateJson,
        'version': version,
      };

  factory RamiRoom.fromMap(Map<String, dynamic> m) => RamiRoom(
        code: m['code'] as String,
        hostId: m['hostId'] as String,
        status: m['status'] as String,
        maxPlayers: m['maxPlayers'] as int,
        players: (m['players'] as List)
            .map((e) => RamiRoomPlayer.fromMap(Map<String, dynamic>.from(e as Map)))
            .toList(),
        stateJson: m['state'] as String?,
        version: (m['version'] as int?) ?? 0,
      );
}
