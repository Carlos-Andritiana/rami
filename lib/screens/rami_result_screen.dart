import 'package:flutter/material.dart';

import '../models/rami_game_state.dart';
import '../utils/rami_theme.dart';
import '../widgets/rami/score_board_widget.dart';
import '../widgets/rami/table_background.dart';
import '../widgets/rami/win_confetti_widget.dart';

class RamiResultScreen extends StatelessWidget {
  final RamiGameState state;
  final String myId;
  final VoidCallback? onNext; // null = pas de bouton (invité en ligne)
  final VoidCallback onQuit;

  const RamiResultScreen({
    super.key,
    required this.state,
    required this.myId,
    required this.onNext,
    required this.onQuit,
  });

  @override
  Widget build(BuildContext context) {
    final won = state.winnerId == myId;
    final draw = state.winnerId == null;
    final title = state.gameFinished
        ? (won ? 'Partie remportée !' : 'Partie terminée')
        : (draw ? 'Manche nulle' : (won ? 'Victoire !' : 'Manche perdue'));
    final subtitle = state.gameFinished
        ? 'Victoire immédiate avec 3 jokers'
        : 'Manche ${state.round} · le plus petit total gagne';
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: TableBackground(
          child: Stack(
            children: [
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const SizedBox(height: 24),
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 38,
                          fontWeight: FontWeight.w900,
                          color: RamiColors.gold,
                        ),
                      ),
                      Text(subtitle,
                          style: const TextStyle(color: Colors.white70)),
                      const SizedBox(height: 20),
                      Expanded(
                        child: SingleChildScrollView(
                          child: ScoreBoardWidget(state: state, myId: myId),
                        ),
                      ),
                      if (onNext != null)
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: FilledButton(
                            onPressed: onNext,
                            child: const Text('Manche suivante'),
                          ),
                        ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: OutlinedButton(
                          onPressed: onQuit,
                          child: const Text('Quitter'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (won) const Positioned.fill(child: WinConfettiWidget()),
            ],
          ),
        ),
      ),
    );
  }
}
