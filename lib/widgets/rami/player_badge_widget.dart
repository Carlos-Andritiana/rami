import 'package:flutter/material.dart';

import '../../utils/rami_theme.dart';

/// Pastille de joueur façon Belote : rond gris avec l'initiale,
/// anneau jaune autour du joueur dont c'est le tour.
class PlayerBadge extends StatelessWidget {
  final String name;
  final bool isTurn;
  final bool opened; // a déjà posé son ouverture
  final double size;

  const PlayerBadge({
    super.key,
    required this.name,
    required this.isTurn,
    this.opened = false,
    this.size = 56,
  });

  @override
  Widget build(BuildContext context) {
    final initial = name.isEmpty ? '?' : name.characters.first.toUpperCase();
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isTurn ? Colors.yellow : Colors.transparent,
                width: 3,
              ),
            ),
            child: CircleAvatar(
              radius: size / 2,
              backgroundColor: Colors.grey[300],
              child: Text(
                initial,
                style: TextStyle(
                  fontSize: size * 0.43,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
          ),
          if (opened)
            const Positioned(
              right: -2,
              top: -2,
              child: Icon(Icons.check_circle, size: 16, color: RamiColors.gold),
            ),
        ],
      ),
    );
  }
}
