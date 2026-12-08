import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../models/rami_card.dart';
import '../../utils/rami_constants.dart';
import '../../utils/rami_curves.dart';
import 'playing_card_widget.dart';

/// Fait voler une carte d'un widget (clé [from]) vers un autre (clé [to])
/// via l'Overlay : arc, rotation, flip. Se termine quand la carte est arrivée.
Future<void> flyCard({
  required BuildContext context,
  required GlobalKey from,
  required GlobalKey to,
  RamiCard? card,
  bool startFaceUp = false,
  bool endFaceUp = false,
  double fromWidth = RamiConstants.cardW,
  double toWidth = RamiConstants.cardW,
  Duration duration = RamiConstants.flyDuration,
  Duration delay = Duration.zero,
}) async {
  if (delay > Duration.zero) await Future.delayed(delay);
  final fromBox = from.currentContext?.findRenderObject() as RenderBox?;
  final toBox = to.currentContext?.findRenderObject() as RenderBox?;
  if (fromBox == null || toBox == null || !fromBox.attached || !toBox.attached) return;
  if (!context.mounted) return;
  final overlay = Overlay.maybeOf(context);
  if (overlay == null) return;

  final a = fromBox.localToGlobal(fromBox.size.center(Offset.zero));
  final b = toBox.localToGlobal(toBox.size.center(Offset.zero));
  final done = Completer<void>();
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _FlyingCard(
      from: a,
      to: b,
      card: card,
      startFaceUp: startFaceUp,
      endFaceUp: endFaceUp,
      fromWidth: fromWidth,
      toWidth: toWidth,
      duration: duration,
      onDone: () {
        entry.remove();
        if (!done.isCompleted) done.complete();
      },
    ),
  );
  overlay.insert(entry);
  return done.future;
}

/// Distribution façon Belote : le dos d'une carte part de la pioche, décrit un
/// arc avec une rotation (jusqu'à ~90° au milieu du trajet) puis se stabilise
/// chez le joueur. Le futur se termine à l'arrivée de la carte.
Future<void> dealFlight({
  required BuildContext context,
  required GlobalKey from,
  required GlobalKey to,
  double fromWidth = 46,
  double toWidth = 46,
  Duration duration = RamiConstants.dealFlight,
  Duration delay = Duration.zero,
}) async {
  if (delay > Duration.zero) await Future.delayed(delay);
  final fromBox = from.currentContext?.findRenderObject() as RenderBox?;
  final toBox = to.currentContext?.findRenderObject() as RenderBox?;
  if (fromBox == null || toBox == null || !fromBox.attached || !toBox.attached) return;
  if (!context.mounted) return;
  final overlay = Overlay.maybeOf(context);
  if (overlay == null) return;

  final a = fromBox.localToGlobal(fromBox.size.center(Offset.zero));
  final b = toBox.localToGlobal(toBox.size.center(Offset.zero));
  final done = Completer<void>();
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _DealFlyingCard(
      from: a,
      to: b,
      fromWidth: fromWidth,
      toWidth: toWidth,
      duration: duration,
      onDone: () {
        entry.remove();
        if (!done.isCompleted) done.complete();
      },
    ),
  );
  overlay.insert(entry);
  return done.future;
}

// ---------------------------------------------------------------------------
//  Carte volante classique (pioche, défausse, pose...)
// ---------------------------------------------------------------------------

class _FlyingCard extends StatefulWidget {
  final Offset from;
  final Offset to;
  final RamiCard? card;
  final bool startFaceUp;
  final bool endFaceUp;
  final double fromWidth;
  final double toWidth;
  final Duration duration;
  final VoidCallback onDone;

  const _FlyingCard({
    required this.from,
    required this.to,
    required this.card,
    required this.startFaceUp,
    required this.endFaceUp,
    required this.fromWidth,
    required this.toWidth,
    required this.duration,
    required this.onDone,
  });

  @override
  State<_FlyingCard> createState() => _FlyingCardState();
}

class _FlyingCardState extends State<_FlyingCard> with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final double _endTilt;

  @override
  void initState() {
    super.initState();
    _endTilt = (Random().nextDouble() - 0.5) * 0.35;
    _c = AnimationController(vsync: this, duration: widget.duration)
      ..addStatusListener((s) {
        if (s == AnimationStatus.completed) widget.onDone();
      })
      ..forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Le Positioned doit être dans un Stack : on l'enveloppe dans un Stack
    // plutôt que de le mettre directement sous un IgnorePointer.
    return IgnorePointer(
      child: Stack(
        children: [
          AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final t = RamiCurves.fly.transform(_c.value);
              final pos = Offset.lerp(widget.from, widget.to, t)!;
              final arc = -sin(pi * t) * 38; // petit arc vers le haut
              final w = widget.fromWidth + (widget.toWidth - widget.fromWidth) * t;
              final scale = 1 + sin(pi * t) * 0.12;
              final h = w * RamiConstants.cardH / RamiConstants.cardW;
              final faceUp = t < 0.5 ? widget.startFaceUp : widget.endFaceUp;
              return Positioned(
                left: pos.dx - w / 2,
                top: pos.dy - h / 2 + arc,
                child: Transform.rotate(
                  angle: _endTilt * t,
                  child: Transform.scale(
                    scale: scale,
                    child: PlayingCardWidget(
                      card: widget.card,
                      faceUp: faceUp,
                      width: w,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
//  Carte de distribution (style Belote)
// ---------------------------------------------------------------------------

class _DealFlyingCard extends StatefulWidget {
  final Offset from;
  final Offset to;
  final double fromWidth;
  final double toWidth;
  final Duration duration;
  final VoidCallback onDone;

  const _DealFlyingCard({
    required this.from,
    required this.to,
    required this.fromWidth,
    required this.toWidth,
    required this.duration,
    required this.onDone,
  });

  @override
  State<_DealFlyingCard> createState() => _DealFlyingCardState();
}

class _DealFlyingCardState extends State<_DealFlyingCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final bool _vertical; // trajet plutôt vertical ?
  late final double _arcDir; // sens de l'arc
  late final double _rotDir; // sens de la rotation

  @override
  void initState() {
    super.initState();
    final d = widget.to - widget.from;
    _vertical = d.dy.abs() > d.dx.abs();
    _arcDir = _vertical ? (d.dy < 0 ? 1.0 : -1.0) : (d.dx < 0 ? -1.0 : 1.0);
    _rotDir = (d.dx < 0 || d.dy < 0) ? -1.0 : 1.0;
    _c = AnimationController(vsync: this, duration: widget.duration)
      ..addStatusListener((s) {
        if (s == AnimationStatus.completed) widget.onDone();
      })
      ..forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final t = Curves.easeInOutCubic.transform(_c.value);
              final base = Offset.lerp(widget.from, widget.to, t)!;
              final arc = sin(pi * t) * 30 * _arcDir;
              final pos = _vertical ? base + Offset(arc, 0) : base + Offset(0, arc);
              // Rotation jusqu'à ~90° au milieu du trajet, légère inclinaison à l'arrivée
              const arrivalTilt = 0.18;
              final rotation = _rotDir *
                  (sin(pi * t) * (pi / 2 - arrivalTilt / 2) + arrivalTilt * t);
              final w = widget.fromWidth + (widget.toWidth - widget.fromWidth) * t;
              final h = w * RamiConstants.cardH / RamiConstants.cardW;
              final scale = 0.94 + 0.06 * t;
              return Positioned(
                left: pos.dx - w / 2,
                top: pos.dy - h / 2,
                child: Transform.rotate(
                  angle: rotation,
                  child: Transform.scale(
                    scale: scale,
                    child: PlayingCardWidget(card: null, faceUp: false, width: w),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
