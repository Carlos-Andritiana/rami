import 'dart:math';

import 'package:flutter/material.dart';

/// Confettis en CustomPainter (aucune dépendance).
class WinConfettiWidget extends StatefulWidget {
  const WinConfettiWidget({super.key});

  @override
  State<WinConfettiWidget> createState() => _WinConfettiWidgetState();
}

class _WinConfettiWidgetState extends State<WinConfettiWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 5))..forward();
  final _r = Random(3);
  late final List<_Piece> _pieces = List.generate(90, (_) => _Piece(_r));

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => CustomPaint(
          size: Size.infinite,
          painter: _ConfettiPainter(_pieces, _c.value),
        ),
      ),
    );
  }
}

class _Piece {
  final double x, delay, speed, size, spin, sway;
  final Color color;
  _Piece(Random r)
      : x = r.nextDouble(),
        delay = r.nextDouble() * 0.5,
        speed = 0.5 + r.nextDouble() * 0.6,
        size = 6 + r.nextDouble() * 6,
        spin = r.nextDouble() * 10,
        sway = r.nextDouble() * 30,
        color = Colors.primaries[r.nextInt(Colors.primaries.length)];
}

class _ConfettiPainter extends CustomPainter {
  final List<_Piece> pieces;
  final double t;
  _ConfettiPainter(this.pieces, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in pieces) {
      final lt = ((t - p.delay) / (1 - p.delay)).clamp(0.0, 1.0);
      if (lt <= 0) continue;
      final y = -20 + lt * p.speed * (size.height + 60);
      final x = p.x * size.width + sin(lt * 8 + p.spin) * p.sway;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(lt * p.spin * 2);
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 0.5),
        Paint()..color = p.color.withAlpha((255 * (1 - lt * 0.4)).round()),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter old) => old.t != t;
}
