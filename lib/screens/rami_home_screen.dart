import 'package:flutter/material.dart';

import '../service/rami_online_service.dart';
import '../utils/rami_theme.dart';
import '../widgets/rami/playing_card_widget.dart';
import '../widgets/rami/table_background.dart';
import '../models/rami_card.dart';
import 'rami_ai_setup_screen.dart';
import 'rami_lobby_screen.dart';

class RamiHomeScreen extends StatelessWidget {
  const RamiHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const demo = [
      RamiCard(1, 1, RamiSuit.spade),
      RamiCard(2, 12, RamiSuit.heart),
      RamiCard(3, 0, null),
    ];
    return Scaffold(
      body: TableBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Spacer(),
                SizedBox(
                  height: 140,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      for (var i = 0; i < demo.length; i++)
                        _FloatIn(
                          delay: i * 150,
                          child: Transform.translate(
                            offset: Offset((i - 1) * 46.0, 0),
                            child: Transform.rotate(
                              angle: (i - 1) * 0.22,
                              child: PlayingCardWidget(card: demo[i], width: 78),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'RAMI',
                  style: TextStyle(
                    fontSize: 54,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 8,
                    color: RamiColors.gold,
                  ),
                ),
                const Spacer(),
                _FloatIn(
                  delay: 300,
                  child: _MenuButton(
                    icon: Icons.smart_toy,
                    label: "Jouer contre l'IA",
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const RamiAiSetupScreen()),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _FloatIn(
                  delay: 450,
                  child: _MenuButton(
                    icon: Icons.public,
                    label: 'Jouer en ligne',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const RamiLobbyScreen()),
                    ),
                  ),
                ),
                if (!RamiOnlineService.firebaseReady)
                  const Padding(
                    padding: EdgeInsets.only(top: 12),
                    child: Text(
                      'Mode en ligne : Firebase non configuré (voir README)',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: Colors.white54),
                    ),
                  ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _MenuButton({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: FilledButton.icon(
        onPressed: onTap,
        icon: Icon(icon),
        label: Text(label, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
      ),
    );
  }
}

/// Apparition en fondu + glissement avec délai (ms).
class _FloatIn extends StatefulWidget {
  final Widget child;
  final int delay;
  const _FloatIn({required this.child, this.delay = 0});

  @override
  State<_FloatIn> createState() => _FloatInState();
}

class _FloatInState extends State<_FloatIn> {
  bool _go = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) setState(() => _go = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSlide(
      offset: _go ? Offset.zero : const Offset(0, 0.4),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      child: AnimatedOpacity(
        opacity: _go ? 1 : 0,
        duration: const Duration(milliseconds: 600),
        child: widget.child,
      ),
    );
  }
}
