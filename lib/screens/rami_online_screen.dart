import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/rami_online_provider.dart';
import '../widgets/rami/rami_table.dart';
import 'rami_result_screen.dart';

/// Table de jeu en ligne.
class RamiOnlineScreen extends ConsumerStatefulWidget {
  const RamiOnlineScreen({super.key});

  @override
  ConsumerState<RamiOnlineScreen> createState() => _RamiOnlineScreenState();
}

class _RamiOnlineScreenState extends ConsumerState<RamiOnlineScreen> {
  bool _resultOpen = false;

  @override
  Widget build(BuildContext context) {
    final st = ref.watch(ramiOnlineProvider);
    final n = ref.read(ramiOnlineProvider.notifier);

    ref.listen<RamiOnlineState>(ramiOnlineProvider, (prev, next) {
      final g = next.game;
      if (g != null && g.finished && !_resultOpen) {
        _resultOpen = true;
        Future.delayed(const Duration(milliseconds: 1400), () {
          if (!mounted) return;
          Navigator.push(
            context,
            MaterialPageRoute(
              fullscreenDialog: true,
              builder: (_) => Consumer(
                builder: (ctx, ref, _) {
                  final cur = ref.watch(ramiOnlineProvider);
                  final game = cur.game ?? g;
                  // Quand l'hôte lance la manche suivante, on revient à la table.
                  if (!game.finished) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (ctx.mounted && Navigator.canPop(ctx)) Navigator.pop(ctx);
                    });
                  }
                  return RamiResultScreen(
                    state: game,
                    myId: cur.uid ?? '',
                    onNext: cur.isHost && !game.gameFinished ? n.nextRound : null,
                    onQuit: () async {
                      await n.leave();
                      if (ctx.mounted) Navigator.of(ctx).popUntil((r) => r.isFirst);
                    },
                  );
                },
              ),
            ),
          ).then((_) => _resultOpen = false);
        });
      }
    });

    final g = st.game;
    if (g == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return RamiTable(
      state: g,
      myIndex: st.myIndex,
      onBack: () async {
        await n.leave();
        if (context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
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
