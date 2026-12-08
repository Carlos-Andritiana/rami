import 'package:flutter/material.dart';

import '../../utils/rami_layout.dart';

class PlayerAvatarWidget extends StatelessWidget {
  final String name;
  final int index;
  final double size;
  const PlayerAvatarWidget({
    super.key,
    required this.name,
    required this.index,
    this.size = 44,
  });

  @override
  Widget build(BuildContext context) {
    final color = RamiLayout.avatarColor(index);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color, Color.lerp(color, Colors.black, 0.35)!],
        ),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 6, offset: Offset(0, 3))],
      ),
      child: Text(
        name.isEmpty ? '?' : name.characters.first.toUpperCase(),
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.45,
        ),
      ),
    );
  }
}
