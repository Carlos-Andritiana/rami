import 'dart:math';

import 'package:flutter/material.dart';

import '../../utils/rami_theme.dart';

/// Anneau animé autour de [child] : pulse doux quand [active].
class TurnIndicator extends StatefulWidget {
  final Widget child;
  final bool active;
  final double size;
  const TurnIndicator({
    super.key,
    required this.child,
    required this.active,
    this.size = 56,
  });

  @override
  State<TurnIndicator> createState() => _TurnIndicatorState();
}

class _TurnIndicatorState extends State<TurnIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))
        ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size + 12,
      height: widget.size + 12,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, child) {
          return CustomPaint(
            painter: widget.active ? _RingPainter(_c.value) : null,
            child: Center(
              child: AnimatedScale(
                scale: widget.active ? 1.0 + 0.04 * sin(_c.value * 2 * pi) : 0.94,
                duration: const Duration(milliseconds: 200),
                child: child,
              ),
            ),
          );
        },
        child: widget.child,
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double t;
  _RingPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.width / 2 - 2;
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = RamiColors.gold.withAlpha(70);
    canvas.drawCircle(center, r, base);
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..color = RamiColors.gold;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: r),
      t * 2 * pi,
      pi * 0.9,
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.t != t;
}

/// Halo doré pulsant (pioche/défausse cliquables).
class PulseGlow extends StatefulWidget {
  final Widget child;
  final bool active;
  final double radius;
  const PulseGlow({super.key, required this.child, required this.active, this.radius = 10});

  @override
  State<PulseGlow> createState() => _PulseGlowState();
}

class _PulseGlowState extends State<PulseGlow> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active) return widget.child;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) => DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.radius),
          boxShadow: [
            BoxShadow(
              color: RamiColors.gold.withAlpha((60 + 120 * _c.value).round()),
              blurRadius: 10 + 12 * _c.value,
              spreadRadius: 1 + 2 * _c.value,
            ),
          ],
        ),
        child: child,
      ),
      child: widget.child,
    );
  }
}
