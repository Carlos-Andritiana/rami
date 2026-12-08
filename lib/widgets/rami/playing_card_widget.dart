import 'dart:math';

import 'package:flutter/material.dart';

import '../../models/rami_card.dart';
import '../../models/rami_card_widget.dart';
import '../../utils/rami_constants.dart';
import '../../utils/rami_theme.dart';

/// Carte avec flip 3D (perspective) quand [faceUp] change.
class PlayingCardWidget extends StatefulWidget {
  final RamiCard? card; // null = dos uniquement
  final bool faceUp;
  final double width;
  final bool selected;
  final bool glow;

  const PlayingCardWidget({
    super.key,
    required this.card,
    this.faceUp = true,
    this.width = RamiConstants.cardW,
    this.selected = false,
    this.glow = false,
  });

  double get height => width * RamiConstants.cardH / RamiConstants.cardW;

  @override
  State<PlayingCardWidget> createState() => _PlayingCardWidgetState();
}

class _PlayingCardWidgetState extends State<PlayingCardWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  bool get _up => widget.faceUp && widget.card != null;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
      value: _up ? 1 : 0,
    );
  }

  @override
  void didUpdateWidget(covariant PlayingCardWidget old) {
    super.didUpdateWidget(old);
    _c.animateTo(_up ? 1 : 0, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.width;
    final h = widget.height;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final angle = (1 - _c.value) * pi; // 0 = face, pi = dos
        final showFront = angle <= pi / 2;
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0012)
            ..rotateY(angle),
          child: showFront
              ? _front(w, h)
              : Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.rotationY(pi),
                  child: _back(w, h),
                ),
        );
      },
    );
  }

  List<BoxShadow> _shadow() => [
        BoxShadow(
          color: Colors.black.withAlpha(widget.selected ? 110 : 80),
          blurRadius: widget.selected ? 14 : 6,
          offset: Offset(0, widget.selected ? 8 : 3),
        ),
        if (widget.glow)
          const BoxShadow(color: RamiColors.gold, blurRadius: 14, spreadRadius: 1),
      ];

  Widget _front(double w, double h) {
    // Nouveau design de carte (voir models/rami_card_widget.dart)
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(w * 0.065),
        boxShadow: [
          if (widget.glow)
            const BoxShadow(color: RamiColors.gold, blurRadius: 14, spreadRadius: 1),
        ],
      ),
      child: SizedBox(
        width: w,
        height: h,
        child: RamiCardWidget(
          card: widget.card!,
          width: w,
          selected: widget.selected,
        ),
      ),
    );
  }

  Widget _back(double w, double h) {
    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(w * 0.065),
        boxShadow: _shadow(),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(w * 0.065),
        child: Image.asset(
          'asset/card/dos.png',
          width: w,
          height: h,
          fit: BoxFit.fill,
          filterQuality: FilterQuality.high,
        ),
      ),
    );
  }
}

/// Apparition animée (glisse + zoom + fondu), avec délai optionnel.
class CardEntrance extends StatefulWidget {
  final Widget child;
  final Duration delay;
  const CardEntrance({super.key, required this.child, this.delay = Duration.zero});

  @override
  State<CardEntrance> createState() => _CardEntranceState();
}

class _CardEntranceState extends State<CardEntrance> {
  bool _go = false;

  @override
  void initState() {
    super.initState();
    if (widget.delay == Duration.zero) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _go = true);
      });
    } else {
      Future.delayed(widget.delay, () {
        if (mounted) setState(() => _go = true);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSlide(
      offset: _go ? Offset.zero : const Offset(0, -0.8),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutBack,
      child: AnimatedScale(
        scale: _go ? 1 : 0.6,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutBack,
        child: AnimatedOpacity(
          opacity: _go ? 1 : 0,
          duration: const Duration(milliseconds: 250),
          child: widget.child,
        ),
      ),
    );
  }
}
