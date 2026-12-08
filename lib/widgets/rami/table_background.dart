import 'package:flutter/material.dart';

class TableBackground extends StatelessWidget {
  final Widget child;

  const TableBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const Positioned.fill(
          child: Image(
            image: AssetImage('asset/background.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, -0.2),
                radius: 1.3,
                colors: [Color(0x22000000), Color(0x77000000)],
                stops: [0.35, 1],
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}
