import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/rami_game_provider.dart';
import '../providers/rami_settings_provider.dart';
import '../widgets/rami/table_background.dart';
import 'rami_screen.dart';

class RamiAiSetupScreen extends ConsumerStatefulWidget {
  const RamiAiSetupScreen({super.key});

  @override
  ConsumerState<RamiAiSetupScreen> createState() => _RamiAiSetupScreenState();
}

class _RamiAiSetupScreenState extends ConsumerState<RamiAiSetupScreen> {
  late final TextEditingController _name =
      TextEditingController(text: ref.read(ramiSettingsProvider).name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final st = ref.watch(ramiSettingsProvider);
    void set(RamiSettings s) => ref.read(ramiSettingsProvider.notifier).state = s;
    const levels = ['Facile', 'Moyen', 'Difficile'];

    return Scaffold(
      appBar: AppBar(title: const Text("Contre l'IA"), backgroundColor: Colors.transparent),
      extendBodyBehindAppBar: true,
      body: TableBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const SizedBox(height: 40),
              TextField(
                controller: _name,
                maxLength: 14,
                decoration: const InputDecoration(
                  labelText: 'Ton nom',
                  border: OutlineInputBorder(),
                ),
                onChanged: (v) => set(st.copyWith(name: v)),
              ),
              const SizedBox(height: 16),
              const Text('Difficulté', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              SegmentedButton<int>(
                segments: [
                  for (var i = 0; i < 3; i++) ButtonSegment(value: i, label: Text(levels[i])),
                ],
                selected: {st.level},
                onSelectionChanged: (v) => set(st.copyWith(level: v.first)),
              ),
              const SizedBox(height: 24),
              const Text("Nombre d'adversaires", style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              SegmentedButton<int>(
                segments: [
                  for (var i = 1; i <= 3; i++) ButtonSegment(value: i, label: Text('$i')),
                ],
                selected: {st.bots},
                onSelectionChanged: (v) => set(st.copyWith(bots: v.first)),
              ),
              const SizedBox(height: 40),
              SizedBox(
                height: 56,
                child: FilledButton.icon(
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Commencer', style: TextStyle(fontSize: 17)),
                  onPressed: () {
                    ref.read(ramiGameProvider.notifier).start(
                          name: st.name,
                          bots: st.bots,
                          level: st.level,
                        );
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const RamiScreen()),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
