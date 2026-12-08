import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/rami_card.dart';

const double kCardRatio = 757 / 1060;

const Color _jokerColor = Color(0xFF6A1B9A);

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
    final radius = w * 0.065;

    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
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
        borderRadius: BorderRadius.circular(radius),
        child: faceDown
            ? _asset('asset/card/dos.png', w, h)
            : card.isJoker
                ? _joker(w, h)
                : _asset(_faceAsset, w, h),
      ),
    );
  }

  String get _faceAsset {
    final suit = switch (card.suit!) {
      RamiSuit.spade => 'pique',
      RamiSuit.heart => 'coeur',
      RamiSuit.diamond => 'carreau',
      RamiSuit.club => 'trefle',
    };
    return 'asset/card/$suit-${card.rankLabel}.png';
  }

  Widget _asset(String path, double w, double h) => Image.asset(
        path,
        width: w,
        height: h,
        fit: BoxFit.fill,
        filterQuality: FilterQuality.high,
      );

  Widget _joker(double w, double h) {
    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(w * 0.065),
            ),
          ),
        ),
        Positioned(
          left: w * 0.06,
          top: h * 0.03,
          child: Text(
            '★',
            style: TextStyle(color: _jokerColor, fontSize: w * 0.2),
          ),
        ),
        Positioned(
          right: w * 0.06,
          bottom: h * 0.03,
          child: Transform.rotate(
            angle: math.pi,
            child: Text(
              '★',
              style: TextStyle(color: _jokerColor, fontSize: w * 0.2),
            ),
          ),
        ),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '★',
                style: TextStyle(color: _jokerColor, fontSize: w * 0.6),
              ),
              Text(
                'JOKER',
                style: TextStyle(
                  fontFamily: 'serif',
                  color: _jokerColor,
                  fontWeight: FontWeight.bold,
                  fontSize: w * 0.15,
                  letterSpacing: w * 0.02,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
