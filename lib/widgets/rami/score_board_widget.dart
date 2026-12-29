import 'package:flutter/material.dart';

import '../../models/rami_game_state.dart';
import '../../utils/rami_theme.dart';
import 'player_avatar_widget.dart';

/// Tableau des scores (le plus haut score est en tête).
class ScoreBoardWidget extends StatelessWidget {
  final RamiGameState state;
  final String myId;
  const ScoreBoardWidget({super.key, required this.state, required this.myId});

  @override
  Widget build(BuildContext context) {
    final order = List.generate(state.players.length, (i) => i)
      ..sort((a, b) => state.players[b].score.compareTo(state.players[a].score));
    return Column(
      children: [
        for (final i in order)
          Container(
            margin: const EdgeInsets.symmetric(vertical: 4),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.black.withAlpha(state.players[i].id == myId ? 90 : 50),
              borderRadius: BorderRadius.circular(12),
              border: state.players[i].id == state.winnerId
                  ? Border.all(color: RamiColors.gold, width: 2)
                  : null,
            ),
            child: Row(
              children: [
                PlayerAvatarWidget(name: state.players[i].name, index: i, size: 36),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    state.players[i].name +
                        (state.players[i].id == state.winnerId ? '  🏆' : ''),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                SizedBox(
                  width: 48,
                  child: Text(
                    '${state.players[i].score}',
                    textAlign: TextAlign.right,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
