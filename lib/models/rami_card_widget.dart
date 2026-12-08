import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/rami_card.dart';

/// Ratio largeur / hauteur de la carte (identique à l'image : 757 x 1060).
const double kCardRatio = 757 / 1060;

const Color _kRed = Color(0xFFEE2A24);
const Color _kBlack = Color(0xFF1B1B1B);
const Color _kJoker = Color(0xFF6A1B9A);

/// Carte de Rami dessinée en code (aucune image à charger).
///
/// Utilisation :
/// ```dart
/// RamiCardWidget(card: maCarte, width: 64)
/// RamiCardWidget(card: maCarte, width: 64, selected: true)
/// RamiCardWidget(card: maCarte, width: 64, faceDown: true) // dos
/// ```
class RamiCardWidget extends StatelessWidget {
  final RamiCard card;
  final double width;
  final bool selected;
  final bool faceDown;

  const RamiCardWidget({
    super.key,
    required this.card,
    this.width = 64,
    this.selected = false,
    this.faceDown = false,
  });

  double get height => width / kCardRatio;

  @override
  Widget build(BuildContext context) {
    final w = width;
    final h = height;
    final r = w * 0.065;

    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(r),
        border: selected
            ? Border.all(color: Colors.amber, width: 2.5)
            : Border.all(color: Colors.black12, width: 0.6),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.28),
            blurRadius: 3,
            offset: Offset(0, 1.5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(r),
        child: faceDown ? _back(w) : _front(w, h),
      ),
    );
  }

  // ---------------------------------------------------------------- FACE

  Widget _background() {
    return Positioned.fill(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFFEDEDED),
              Colors.white,
              Colors.white,
              const Color(0xFFEDEDED),
            ],
            stops: const [0, 0.07, 0.93, 1],
          ),
        ),
      ),
    );
  }

  Widget _front(double w, double h) {
    if (card.isJoker) return _joker(w, h);

    final suit = card.suit!;
    final color = suit.isRed ? _kRed : _kBlack;

    return Stack(
      children: [
        _background(),
        // Coin haut-gauche
        Positioned.fill(child: _corner(w, h, card.rankLabel, suit, color)),
        // Coin bas-droite (retourné à 180°)
        Positioned.fill(
          child: Transform.rotate(
            angle: math.pi,
            child: _corner(w, h, card.rankLabel, suit, color),
          ),
        ),
        // Centre
        Positioned.fill(child: _center(w, h, suit, color)),
      ],
    );
  }

  Widget _corner(double w, double h, String label, RamiSuit suit, Color color) {
    return Align(
      alignment: Alignment.topLeft,
      child: Padding(
        padding: EdgeInsets.only(left: w * 0.035, top: h * 0.03),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontFamily: 'serif',
                fontWeight: FontWeight.w500,
                color: color,
                fontSize: w * 0.19,
                height: 1.0,
                letterSpacing: -w * 0.012,
              ),
            ),
            SizedBox(height: w * 0.02),
            _SuitIcon(suit: suit, height: w * 0.13, color: color),
          ],
        ),
      ),
    );
  }

  Widget _center(double w, double h, RamiSuit suit, Color color) {
    final rank = card.rank;

    // Valets, dames, rois : cadre + grande lettre
    if (rank >= 11) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: w * 0.22, vertical: h * 0.14),
        child: Container(
          decoration: BoxDecoration(
            color: color.withAlpha(18),
            border: Border.all(color: color, width: w * 0.012),
            borderRadius: BorderRadius.circular(w * 0.03),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _SuitIcon(suit: suit, height: w * 0.17, color: color),
              Text(
                card.rankLabel,
                style: TextStyle(
                  fontFamily: 'serif',
                  fontWeight: FontWeight.w500,
                  color: color,
                  fontSize: w * 0.40,
                  height: 1.0,
                ),
              ),
              Transform.rotate(
                angle: math.pi,
                child: _SuitIcon(suit: suit, height: w * 0.17, color: color),
              ),
            ],
          ),
        ),
      );
    }

    // As à 10 : symboles placés comme sur une vraie carte
    return CustomPaint(
      painter: _PipsPainter(suit: suit, rank: rank, color: color),
    );
  }

  // --------------------------------------------------------------- JOKER

  Widget _joker(double w, double h) {
    return Stack(
      children: [
        _background(),
        Positioned.fill(
          child: Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: EdgeInsets.only(left: w * 0.06, top: h * 0.03),
              child: Text('★',
                  style: TextStyle(color: _kJoker, fontSize: w * 0.2)),
            ),
          ),
        ),
        Positioned.fill(
          child: Transform.rotate(
            angle: math.pi,
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: EdgeInsets.only(left: w * 0.06, top: h * 0.03),
                child: Text('★',
                    style: TextStyle(color: _kJoker, fontSize: w * 0.2)),
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('★',
                    style: TextStyle(color: _kJoker, fontSize: w * 0.6)),
                Text(
                  'JOKER',
                  style: TextStyle(
                    fontFamily: 'serif',
                    color: _kJoker,
                    fontWeight: FontWeight.bold,
                    fontSize: w * 0.15,
                    letterSpacing: w * 0.02,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------- DOS

  Widget _back(double w) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.all(w * 0.06),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(w * 0.035),
        child: CustomPaint(
          painter: _BackPainter(),
          size: Size.infinite,
        ),
      ),
    );
  }
}

// ===================================================================
//  Positions des symboles (x, y en fraction de la largeur / hauteur)
//  Mêmes colonnes et lignes que l'image du 10 de carreau.
// ===================================================================

const double _l = 0.317;
const double _c = 0.5;
const double _r = 0.683;

const Map<int, List<Offset>> _layouts = {
  1: [Offset(_c, 0.5)],
  2: [Offset(_c, 0.2), Offset(_c, 0.8)],
  3: [Offset(_c, 0.2), Offset(_c, 0.5), Offset(_c, 0.8)],
  4: [Offset(_l, 0.2), Offset(_r, 0.2), Offset(_l, 0.8), Offset(_r, 0.8)],
  5: [
    Offset(_l, 0.2), Offset(_r, 0.2),
    Offset(_c, 0.5),
    Offset(_l, 0.8), Offset(_r, 0.8),
  ],
  6: [
    Offset(_l, 0.2), Offset(_r, 0.2),
    Offset(_l, 0.5), Offset(_r, 0.5),
    Offset(_l, 0.8), Offset(_r, 0.8),
  ],
  7: [
    Offset(_l, 0.2), Offset(_r, 0.2),
    Offset(_c, 0.35),
    Offset(_l, 0.5), Offset(_r, 0.5),
    Offset(_l, 0.8), Offset(_r, 0.8),
  ],
  8: [
    Offset(_l, 0.2), Offset(_r, 0.2),
    Offset(_c, 0.35),
    Offset(_l, 0.5), Offset(_r, 0.5),
    Offset(_c, 0.65),
    Offset(_l, 0.8), Offset(_r, 0.8),
  ],
  9: [
    Offset(_l, 0.2), Offset(_r, 0.2),
    Offset(_l, 0.4), Offset(_r, 0.4),
    Offset(_c, 0.5),
    Offset(_l, 0.6), Offset(_r, 0.6),
    Offset(_l, 0.8), Offset(_r, 0.8),
  ],
  10: [
    Offset(_l, 0.2), Offset(_r, 0.2),
    Offset(_c, 0.294),
    Offset(_l, 0.4), Offset(_r, 0.4),
    Offset(_l, 0.6), Offset(_r, 0.6),
    Offset(_c, 0.706),
    Offset(_l, 0.8), Offset(_r, 0.8),
  ],
};

// ===================================================================
//  Symboles (formes dessinées en code)
// ===================================================================

/// Proportion largeur / hauteur d'un symbole.
double _aspect(RamiSuit s) => s == RamiSuit.diamond ? 0.78 : 0.95;

/// Chemin du symbole dans un carré unité [-0.5, 0.5] x [-0.5, 0.5].
Path _suitPath(RamiSuit suit) {
  final p = Path();
  switch (suit) {
    case RamiSuit.diamond:
      // Losange aux côtés concaves, comme sur l'image
      p.moveTo(0, -0.5);
      p.quadraticBezierTo(0.08, -0.08, 0.5, 0);
      p.quadraticBezierTo(0.08, 0.08, 0, 0.5);
      p.quadraticBezierTo(-0.08, 0.08, -0.5, 0);
      p.quadraticBezierTo(-0.08, -0.08, 0, -0.5);
      p.close();
      break;
    case RamiSuit.heart:
      p.moveTo(0, 0.5);
      p.cubicTo(-0.15, 0.35, -0.5, 0.1, -0.5, -0.15);
      p.cubicTo(-0.5, -0.4, -0.2, -0.5, 0, -0.25);
      p.cubicTo(0.2, -0.5, 0.5, -0.4, 0.5, -0.15);
      p.cubicTo(0.5, 0.1, 0.15, 0.35, 0, 0.5);
      p.close();
      break;
    case RamiSuit.spade:
      p.moveTo(0, -0.5);
      p.cubicTo(0.15, -0.35, 0.5, -0.05, 0.5, 0.15);
      p.cubicTo(0.5, 0.38, 0.2, 0.4, 0.05, 0.2);
      p.lineTo(0.12, 0.5);
      p.lineTo(-0.12, 0.5);
      p.lineTo(-0.05, 0.2);
      p.cubicTo(-0.2, 0.4, -0.5, 0.38, -0.5, 0.15);
      p.cubicTo(-0.5, -0.05, -0.15, -0.35, 0, -0.5);
      p.close();
      break;
    case RamiSuit.club:
      p.addOval(Rect.fromCircle(center: const Offset(0, -0.27), radius: 0.23));
      p.addOval(Rect.fromCircle(center: const Offset(-0.26, 0.08), radius: 0.23));
      p.addOval(Rect.fromCircle(center: const Offset(0.26, 0.08), radius: 0.23));
      p.addOval(Rect.fromCircle(center: const Offset(0, 0.0), radius: 0.16));
      p.moveTo(0, 0.05);
      p.quadraticBezierTo(0.02, 0.35, 0.15, 0.5);
      p.lineTo(-0.15, 0.5);
      p.quadraticBezierTo(-0.02, 0.35, 0, 0.05);
      p.close();
      break;
  }
  return p;
}

/// Petit symbole utilisé dans les coins et sur les figures.
class _SuitIcon extends StatelessWidget {
  final RamiSuit suit;
  final double height;
  final Color color;

  const _SuitIcon({
    required this.suit,
    required this.height,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: height * _aspect(suit),
      height: height,
      child: CustomPaint(painter: _SuitPainter(suit, color)),
    );
  }
}

class _SuitPainter extends CustomPainter {
  final RamiSuit suit;
  final Color color;

  _SuitPainter(this.suit, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(size.width, size.height);
    canvas.drawPath(_suitPath(suit), Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _SuitPainter old) =>
      old.suit != suit || old.color != color;
}

/// Dessine les gros symboles du centre (As à 10).
class _PipsPainter extends CustomPainter {
  final RamiSuit suit;
  final int rank;
  final Color color;

  _PipsPainter({required this.suit, required this.rank, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final points = _layouts[rank];
    if (points == null) return;

    final path = _suitPath(suit);
    final paint = Paint()..color = color;

    // Hauteur d'un symbole (l'As est beaucoup plus gros)
    final baseH = size.width * (suit == RamiSuit.diamond ? 0.23 : 0.20);
    final ph = rank == 1 ? baseH * 2.4 : baseH;
    final pw = ph * _aspect(suit);

    for (final p in points) {
      canvas.save();
      canvas.translate(p.dx * size.width, p.dy * size.height);
      // Les symboles de la moitié basse sont retournés, comme sur l'image
      if (p.dy > 0.5) canvas.rotate(math.pi);
      canvas.scale(pw, ph);
      canvas.drawPath(path, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _PipsPainter old) =>
      old.suit != suit || old.rank != rank || old.color != color;
}

/// Motif du dos de la carte (quadrillage losange bleu).
class _BackPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF1F4E9C),
    );
    final line = Paint()
      ..color = const Color(0x55FFFFFF)
      ..strokeWidth = 1;
    final step = size.width / 6;
    for (double x = -size.height; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x + size.height, size.height), line);
      canvas.drawLine(Offset(x, size.height), Offset(x + size.height, 0), line);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
