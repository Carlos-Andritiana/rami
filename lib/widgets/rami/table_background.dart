import 'dart:math';

import 'package:flutter/material.dart';

import '../../utils/rami_theme.dart';

/// Tapis de feutre vert avec lumière centrale et vignettage.
class TableBackground extends StatelessWidget {
  final Widget child;
  const TableBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, -0.2),
              radius: 1.1,
              colors: [RamiColors.feltLight, RamiColors.feltDark],
            ),
          ),
        ),
        CustomPaint(painter: _FeltNoisePainter()),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              radius: 1.3,
              colors: [Color(0x00000000), Color(0x66000000)],
              stops: [0.6, 1.0],
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _FeltNoisePainter extends CustomPainter {
  const _FeltNoisePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final r = Random(7);
    final paint = Paint()..color = const Color(0x0DFFFFFF);
    for (var i = 0; i < 350; i++) {
      canvas.drawCircle(
        Offset(r.nextDouble() * size.width, r.nextDouble() * size.height),
        r.nextDouble() * 1.2 + 0.3,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
