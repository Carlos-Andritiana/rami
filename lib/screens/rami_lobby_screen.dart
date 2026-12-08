import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/rami_online_provider.dart';
import '../providers/rami_settings_provider.dart';
import '../utils/rami_theme.dart';
import '../widgets/rami/player_avatar_widget.dart';
import '../widgets/rami/table_background.dart';
import 'rami_online_screen.dart';

/// Créer ou rejoindre un salon, puis salle d'attente.
class RamiLobbyScreen extends ConsumerStatefulWidget {
  const RamiLobbyScreen({super.key});

  @override
  ConsumerState<RamiLobbyScreen> createState() => _RamiLobbyScreenState();
}

class _RamiLobbyScreenState extends ConsumerState<RamiLobbyScreen> {
  late final TextEditingController _name =
      TextEditingController(text: ref.read(ramiSettingsProvider).name);
  final _code = TextEditingController();
  int _max = 2;
  bool _navigated = false;

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    super.dispose();
  }

  String get _playerName => _name.text.trim().isEmpty ? 'Joueur' : _name.text.trim();

  @override
  Widget build(BuildContext context) {
    final st = ref.watch(ramiOnlineProvider);
    final notifier = ref.read(ramiOnlineProvider.notifier);

    ref.listen<RamiOnlineState>(ramiOnlineProvider, (prev, next) {
      if (!_navigated && next.room?.status == 'playing' && next.game != null) {
        _navigated = true;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const RamiOnlineScreen()),
        );
      }
    });

    final room = st.room;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rami en ligne'),
        backgroundColor: Colors.transparent,
        leading: BackButton(onPressed: () async {
          await notifier.leave();
          if (context.mounted) Navigator.pop(context);
        }),
      ),
      extendBodyBehindAppBar: true,
      body: TableBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: room == null ? _entry(st, notifier) : _waiting(st, notifier),
          ),
        ),
      ),
    );
  }

  Widget _entry(RamiOnlineState st, RamiOnlineNotifier n) {
    return ListView(
      children: [
        const SizedBox(height: 48),
        TextField(
          controller: _name,
          maxLength: 14,
          decoration: const InputDecoration(labelText: 'Ton nom', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 8),
        const Text('Nombre de joueurs du salon', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        SegmentedButton<int>(
          segments: [
            for (var i = 2; i <= 4; i++) ButtonSegment(value: i, label: Text('$i')),
          ],
          selected: {_max},
          onSelectionChanged: (v) => setState(() => _max = v.first),
        ),
        const SizedBox(height: 4),
        const Text(
          'Les places libres seront remplies par des bots au lancement.',
          style: TextStyle(fontSize: 12, color: Colors.white60),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 52,
          child: FilledButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('Créer un salon'),
            onPressed: st.loading ? null : () => n.create(_playerName, _max),
          ),
        ),
        const SizedBox(height: 28),
        TextField(
          controller: _code,
          textCapitalization: TextCapitalization.characters,
          maxLength: 5,
          decoration: const InputDecoration(labelText: 'Code du salon', border: OutlineInputBorder()),
        ),
        SizedBox(
          height: 52,
          child: FilledButton.tonalIcon(
            icon: const Icon(Icons.login),
            label: const Text('Rejoindre'),
            onPressed: st.loading ? null : () => n.join(_code.text, _playerName),
          ),
        ),
        if (st.loading)
          const Padding(
            padding: EdgeInsets.only(top: 16),
            child: Center(child: CircularProgressIndicator()),
          ),
        if (st.error != null)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Text(st.error!, style: const TextStyle(color: RamiColors.danger)),
          ),
      ],
    );
  }

  Widget _waiting(RamiOnlineState st, RamiOnlineNotifier n) {
    final room = st.room!;
    return Column(
      children: [
        const SizedBox(height: 48),
        const Text('Code du salon', style: TextStyle(color: Colors.white70)),
        Text(
          room.code,
          style: const TextStyle(
            fontSize: 48,
            fontWeight: FontWeight.w900,
            letterSpacing: 8,
            color: RamiColors.gold,
          ),
        ),
        const SizedBox(height: 4),
        Text('${room.players.length}/${room.maxPlayers} joueurs',
            style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 20),
        Expanded(
          child: ListView(
            children: [
              for (var i = 0; i < room.players.length; i++)
                ListTile(
                  leading: PlayerAvatarWidget(name: room.players[i].name, index: i, size: 38),
                  title: Text(room.players[i].name),
                  trailing: room.players[i].id == room.hostId
                      ? const Icon(Icons.star, color: RamiColors.gold)
                      : null,
                ),
            ],
          ),
        ),
        if (st.error != null)
          Text(st.error!, style: const TextStyle(color: RamiColors.danger)),
        if (st.isHost)
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: n.startGame,
              child: const Text('Lancer la partie'),
            ),
          )
        else
          const Text("En attente de l'hôte…", style: TextStyle(color: Colors.white70)),
      ],
    );
  }
}
