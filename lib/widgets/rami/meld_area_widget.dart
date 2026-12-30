import 'package:flutter/material.dart';

import '../../models/rami_meld.dart';

/// Combinaison targets remain interactive without showing cards or labels.
class MeldAreaWidget extends StatelessWidget {
  final List<RamiMeld> melds;
  final void Function(int meldIndex) onTapMeld;
  final void Function(int cardId, int meldIndex) onDropCard;
  final GlobalKey areaKey;
  final bool canDrop;

  const MeldAreaWidget({
    super.key,
    required this.melds,
    required this.onTapMeld,
    required this.onDropCard,
    required this.areaKey,
    this.canDrop = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      key: areaKey,
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      child: melds.isEmpty
          ? const SizedBox.shrink()
          : SingleChildScrollView(
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  for (var i = 0; i < melds.length; i++) _meld(i),
                ],
              ),
            ),
    );
  }

  Widget _meld(int i) {
    return DragTarget<int>(
      key: ValueKey('meld${melds[i].cards.first.id}-$i'),
      onWillAcceptWithDetails: (_) => canDrop,
      onAcceptWithDetails: (d) => onDropCard(d.data, i),
      builder: (context, candidate, rejected) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onTapMeld(i),
        child: const SizedBox(width: 88, height: 48),
      ),
    );
  }
}
