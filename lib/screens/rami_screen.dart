import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/rami_game_state.dart';
import '../providers/rami_game_provider.dart';
import '../widgets/rami/rami_table.dart';
import 'rami_result_screen.dart';

/// Table de jeu contre l'IA.
class RamiScreen extends ConsumerStatefulWidget {
  const RamiScreen({super.key});

  @override
  ConsumerState<RamiScreen> createState() => _RamiScreenState();
}

class _RamiScreenState extends ConsumerState<RamiScreen> {
  bool _resultScheduled = false;

  void _showResult(RamiGameState state) {
    if (_resultScheduled) return;
    _resultScheduled = true;
    Future.delayed(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (_) => RamiResultScreen(
            state: state,
            myId: 'me',
            onQuit: () {
              ref.read(ramiGameProvider.notifier).quit();
              Navigator.of(context).popUntil((r) => r.isFirst);
            },
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(ramiGameProvider);

    ref.listen<RamiGameState?>(ramiGameProvider, (prev, next) {
      if (next != null && next.finished && prev?.finished != true) {
        _showResult(next);
      }
    });

    if (state == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (state.finished) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showResult(state);
      });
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
