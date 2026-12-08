import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/rami_game_state.dart';
import '../providers/rami_game_provider.dart';
import '../widgets/rami/rami_table.dart';
import 'rami_result_screen.dart';

/// Table de jeu contre l'IA.
class RamiScreen extends ConsumerWidget {
  const RamiScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(ramiGameProvider);

    ref.listen<RamiGameState?>(ramiGameProvider, (prev, next) {
      if (next != null && next.finished && prev?.finished != true) {
        final snapshot = next;
        Future.delayed(const Duration(milliseconds: 1400), () {
          if (!context.mounted) return;
          Navigator.push(
            context,
            MaterialPageRoute(
              fullscreenDialog: true,
              builder: (_) => RamiResultScreen(
                state: snapshot,
                myId: 'me',
                onNext: snapshot.gameFinished
                    ? null
                    : () {
                        ref.read(ramiGameProvider.notifier).nextRound();
                        Navigator.pop(context);
                      },
                onQuit: () {
                  ref.read(ramiGameProvider.notifier).quit();
                  Navigator.of(context).popUntil((r) => r.isFirst);
                },
              ),
            ),
          );
        });
      }
    });

    if (state == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final n = ref.read(ramiGameProvider.notifier);
    return RamiTable(
      state: state,
      myIndex: 0,
      onBack: () {
        n.quit();
        Navigator.of(context).popUntil((r) => r.isFirst);
      },
      actions: RamiActions(
        drawPile: n.drawFromPile,
        drawDiscard: n.drawFromDiscard,
        playMelds: n.playMelds,
        layOff: n.layOff,
        discard: n.discard,
      ),
    );
  }
}
