import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../game/rami_game_controller.dart';
import '../../game/rami_rules.dart';
import '../../models/rami_card.dart';
import '../../models/rami_game_state.dart';
import '../../providers/rami_animation_provider.dart';
import '../../service/rami_audio_service.dart';
import '../../service/rami_haptics_service.dart';
import '../../utils/rami_constants.dart';
import '../../utils/rami_theme.dart';
import 'card_fan_geometry.dart';
import 'discard_pile_widget.dart';
import 'draw_pile_widget.dart';
import 'flying_card_overlay.dart';
import 'meld_area_widget.dart';
import 'opponent_hand_widget.dart';
import 'playing_card_widget.dart';
import 'player_badge_widget.dart';
import 'player_hand_widget.dart';
import 'table_background.dart';

/// Actions de jeu (branchées sur le mode IA ou le mode en ligne).
/// Chaque action retourne null si OK, sinon un message d'erreur.
class RamiActions {
  final String? Function() drawPile;
  final String? Function() drawDiscard;
  final String? Function(List<List<int>> groups) playMelds;
  final String? Function(int cardId, int meldIndex) layOff;
  final String? Function(int cardId) discard;

  const RamiActions({
    required this.drawPile,
    required this.drawDiscard,
    required this.playMelds,
    required this.layOff,
    required this.discard,
  });
}

/// Table de jeu commune aux modes IA et en ligne.
class RamiTable extends ConsumerStatefulWidget {
  final RamiGameState state;
  final int myIndex;
  final RamiActions actions;
  final VoidCallback onBack;

  const RamiTable({
    super.key,
    required this.state,
    required this.myIndex,
    required this.actions,
    required this.onBack,
  });

  @override
  ConsumerState<RamiTable> createState() => _RamiTableState();
}

class _RamiTableState extends ConsumerState<RamiTable> {
  final _drawKey = GlobalKey();
  final _discardKey = GlobalKey();
  final _meldKey = GlobalKey();
  final _handKey = GlobalKey();
  final Map<int, GlobalKey> _seatKeys = {};

  final Set<int> _sel = {};
  final List<List<int>> _staged = [];
  final List<int> _order = [];
  int? _hiddenId;
  bool _pendingDiscard = false;
  bool _skipNextDiscardFlight = false;
  bool _sortBySuit = true;
  // Distribution animée : cartes déjà reçues par joueur
  bool _dealing = true;
  int _dealSession = 0;
  final Map<int, int> _dealt = {};

  GlobalKey _seatKey(int i) => _seatKeys.putIfAbsent(i, GlobalKey.new);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _deal());
  }

  // ---------------- animations ----------------

  /// Distribution façon Belote : les cartes partent de la pioche une à une,
  /// par paquets de 3 par joueur, et apparaissent dans la main à l'arrivée.
  Future<void> _deal() async {
    if (!mounted) return;
    final s = widget.state;
    final n = s.players.length;
    final session = ++_dealSession;
    RamiAudioService.play(RamiSound.deal);

    // Ordre de distribution : 3 cartes à chaque joueur, en boucle
    final remaining = [for (final p in s.players) p.hand.length];
    final order = <int>[];
    while (remaining.any((r) => r > 0)) {
      for (var k = 0; k < n; k++) {
        final p = (widget.myIndex + k) % n;
        final take = math.min(3, remaining[p]);
        for (var i = 0; i < take; i++) {
          order.add(p);
        }
        remaining[p] -= take;
      }
    }

    final flights = <Future<void>>[];
    for (var k = 0; k < order.length; k++) {
      final p = order[k];
      final mine = p == widget.myIndex;
      flights.add(
        dealFlight(
          context: context,
          from: _drawKey,
          to: mine ? _handKey : _seatKey(p),
          fromWidth: 46,
          toWidth: mine ? 52 : 36,
          delay: RamiConstants.dealStagger * k,
        ).then((_) {
          if (!mounted || session != _dealSession) return;
          setState(() => _dealt[p] = (_dealt[p] ?? 0) + 1);
        }),
      );
    }
    await Future.wait(flights);
    if (!mounted || session != _dealSession) return;
    setState(() => _dealing = false);
  }

  void _onEvent(RamiAnimEvent e) {
    if (!mounted || _dealing) return;
    final mine = e.player == widget.myIndex;
    final seat = mine ? _handKey : _seatKey(e.player);
    switch (e.kind) {
      case RamiAnimKind.drawPile:
        if (mine && e.card != null) setState(() => _hiddenId = e.card!.id);
        RamiAudioService.play(RamiSound.deal);
        flyCard(
          context: context,
          from: _drawKey,
          to: seat,
          card: e.card,
          startFaceUp: false,
          endFaceUp: mine && e.card != null,
          fromWidth: 56,
          toWidth: mine ? 56 : 24,
        ).then((_) {
          if (mounted) setState(() => _hiddenId = null);
        });
        break;
      case RamiAnimKind.drawDiscard:
        if (mine && e.card != null) setState(() => _hiddenId = e.card!.id);
        RamiAudioService.play(RamiSound.flip);
        flyCard(
          context: context,
          from: _discardKey,
          to: seat,
          card: e.card,
          startFaceUp: true,
          endFaceUp: mine,
          fromWidth: 56,
          toWidth: mine ? 56 : 24,
        ).then((_) {
          if (mounted) setState(() => _hiddenId = null);
        });
        break;
      case RamiAnimKind.discard:
        final skipFlight = _skipNextDiscardFlight;
        _skipNextDiscardFlight = false;
        if (!skipFlight) {
          setState(() => _pendingDiscard = true);
        } else if (_pendingDiscard) {
          setState(() => _pendingDiscard = false);
        }
        RamiAudioService.play(RamiSound.place);
        RamiHapticsService.light();
        if (skipFlight) break;
        flyCard(
          context: context,
          from: seat,
          to: _discardKey,
          card: e.card,
          startFaceUp: mine,
          endFaceUp: true,
          fromWidth: mine ? 56 : 24,
          toWidth: 56,
        ).then((_) {
          if (mounted) setState(() => _pendingDiscard = false);
        });
        break;
      case RamiAnimKind.meld:
      case RamiAnimKind.layOff:
        RamiAudioService.play(RamiSound.place);
        RamiHapticsService.medium();
        break;
    }
  }

  // ---------------- interactions ----------------

  void _toast(String? err) {
    if (err == null || !mounted) return;
    final m = ScaffoldMessenger.of(context);
    m.hideCurrentSnackBar();
    m.showSnackBar(SnackBar(
      content: Text(err),
      duration: const Duration(seconds: 2),
      behavior: SnackBarBehavior.floating,
    ));
  }

  void _tapCard(int id) {
    RamiHapticsService.select();
    setState(() {
      if (!_sel.add(id)) _sel.remove(id);
    });
  }

  void _discard(int id, {bool fromDrop = false}) {
    _skipNextDiscardFlight = fromDrop;
    final err = widget.actions.discard(id);
    if (err != null) _skipNextDiscardFlight = false;
    if (err == null) setState(() => _sel.remove(id));
    _toast(err);
  }

  void _layOff(int cardId, int meldIdx) {
    final err = widget.actions.layOff(cardId, meldIdx);
    if (err == null) setState(() => _sel.remove(cardId));
    _toast(err);
  }

  void _sort() {
    setState(() {
      final me = widget.state.players[widget.myIndex];
      final byId = {for (final c in me.hand) c.id: c};
      int key(RamiCard c) => c.isJoker
          ? 1000
          : (_sortBySuit ? c.suit!.index * 20 + c.rank : c.rank * 10 + c.suit!.index);
      _order
        ..clear()
        ..addAll((me.hand.toList()..sort((a, b) => key(a).compareTo(key(b)))).map((c) => c.id));
      _order.removeWhere((id) => !byId.containsKey(id));
      _sortBySuit = !_sortBySuit;
    });
  }

  List<RamiCard> _cardsOf(List<int> ids, Map<int, RamiCard> byId) =>
      [for (final id in ids) if (byId[id] != null) byId[id]!];

  // ---------------- build ----------------

  @override
  Widget build(BuildContext context) {
    ref.listen<RamiAnimEvent?>(ramiEventProvider, (prev, e) {
      if (e != null) _onEvent(e);
    });

    final s = widget.state;
    if (widget.myIndex < 0 || widget.myIndex >= s.players.length) {
      return const Scaffold(body: Center(child: Text('Spectateur')));
    }
    final me = s.players[widget.myIndex];
    final byId = {for (final c in me.hand) c.id: c};
    final playedCardIds = s.playedCardIds;

    // maintient l'ordre d'affichage et nettoie les sélections obsolètes
    _order.removeWhere((id) => !byId.containsKey(id));
    for (final c in me.hand) {
      if (!_order.contains(c.id)) _order.add(c.id);
    }
    _sel.removeWhere(
      (id) => !byId.containsKey(id) || playedCardIds.contains(id),
    );
    _staged.removeWhere(
      (g) => g.any(
        (id) => !byId.containsKey(id) || playedCardIds.contains(id),
      ),
    );
    final stagedIds = {for (final g in _staged) ...g};
    _sel.removeAll(stagedIds);

    final hand = [for (final id in _order) byId[id]!];
    // Pendant la distribution, seules les cartes déjà reçues sont visibles
    final shownHand =
        _dealing ? hand.take(_dealt[widget.myIndex] ?? 0).toList() : hand;
    final myTurn = !s.finished && s.turn == widget.myIndex && !_dealing;
    final canDraw = myTurn && s.phase == TurnPhase.draw;
    final canPlay = myTurn && s.phase == TurnPhase.play;

    final selCards = hand
        .where(
          (c) => _sel.contains(c.id) && !playedCardIds.contains(c.id),
        )
        .toList();
    final selMeld = selCards.length >= 3
        ? RamiRules.arrangeSelection(selCards)
        : null;
    final selGroups = selMeld
            ?.map((meld) => meld.cards.map((card) => card.id).toList())
            .toList() ??
        const <List<int>>[];
    int pointsOf(List<RamiCard> cards) =>
        RamiRules.arrangeSelection(cards)
            ?.fold<int>(0, (total, meld) => total + meld.points) ??
        0;
    var stagedPts = 0;
    for (final g in _staged) {
      stagedPts += pointsOf(_cardsOf(g, byId));
    }
    final selPts = pointsOf(selCards);
    final totalPts = stagedPts + selPts;

    final others = [
      for (var k = 1; k < s.players.length; k++) (widget.myIndex + k) % s.players.length
    ];
    final seats = _seatsFor(others.length);
    final seatOf = <OpponentSeat, int>{
      for (var k = 0; k < others.length; k++) seats[k]: others[k],
    };
    String seatCode(int index) {
      if (index == widget.myIndex) return 'S';
      for (final entry in seatOf.entries) {
        if (entry.value != index) continue;
        return switch (entry.key) {
          OpponentSeat.north => 'N',
          OpponentSeat.west => 'O',
          OpponentSeat.east => 'E',
        };
      }
      return '';
    }

    // Pendant la distribution : pioche = cartes restantes + cartes pas encore reçues
    var undealt = 0;
    if (_dealing) {
      for (var i = 0; i < s.players.length; i++) {
        undealt += s.players[i].hand.length - (_dealt[i] ?? 0);
      }
    }
    final pileCount = s.drawPile.length + undealt;

    final discardShown = (_pendingDiscard && s.discardPile.isNotEmpty)
        ? s.discardPile.sublist(0, s.discardPile.length - 1)
        : s.discardPile;

    final String hint = s.finished
        ? 'Partie terminée'
        : _dealing
            ? 'Distribution…'
            : myTurn
                ? (s.phase == TurnPhase.draw
                ? 'À toi ! Prends la défausse ou pioche (pénalité)'
                    : 'Pose des combinaisons, complète la table, puis défausse')
                : 'Tour de ${seatCode(s.turn)}…';

    return Scaffold(
      body: TableBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final screenWidth = constraints.maxWidth;
              final isShort = constraints.maxHeight < 500;
              final isCompact =
                  constraints.maxHeight < 640 || screenWidth < 360;
              final horizontalInset = screenWidth < 340 ? 4.0 : 8.0;
              final contentWidth = screenWidth - horizontalInset * 2;
              final opponentCardWidth =
                  CardFanGeometry.cardWidth(contentWidth, compact: isCompact);
              final sideWidth =
                  OpponentHandWidget.sideWidthFor(opponentCardWidth);
              final sideCount = [
                OpponentSeat.west,
                OpponentSeat.east,
              ].where(seatOf.containsKey).length;
              final centerWidth =
                  math.max(0.0, contentWidth - sideWidth * sideCount);
              final pileGap =
                  (centerWidth * 0.12).clamp(8.0, 28.0).toDouble();
              final shortBoardHeight = (constraints.maxHeight * 0.3)
                  .clamp(120.0, 160.0)
                  .toDouble();
              final maxPileWidth = ((shortBoardHeight - 26) / 1.45)
                  .clamp(24.0, 66.0)
                  .toDouble();
              final pileCardWidth = math.min(opponentCardWidth, maxPileWidth);

              Widget? opponent(OpponentSeat seat) {
                final i = seatOf[seat];
                if (i == null) return null;
                return OpponentHandWidget(
                  player: s.players[i],
                  cardCount:
                      _dealing ? (_dealt[i] ?? 0) : s.players[i].hand.length,
                  isTurn: !s.finished && !_dealing && s.turn == i,
                  seat: seat,
                  seatKey: _seatKey(i),
                  cardWidth: opponentCardWidth,
                  compact: isCompact,
                );
              }

              final north = opponent(OpponentSeat.north);
              final west = opponent(OpponentSeat.west);
              final east = opponent(OpponentSeat.east);

              final board = Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (west != null) SizedBox(width: sideWidth, child: west),
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              Expanded(
                                child: MeldAreaWidget(
                                  melds: s.table,
                                  areaKey: _meldKey,
                                  canDrop: canPlay,
                                  onTapMeld: (i) {
                                    if (selCards.length == 1) {
                                      _layOff(selCards.first.id, i);
                                    }
                                  },
                                  onDropCard: _layOff,
                                ),
                              ),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  DrawPileWidget(
                                    count: pileCount,
                                    enabled: canDraw,
                                    pileKey: _drawKey,
                                    cardWidth: pileCardWidth,
                                    onTap: () => _toast(
                                      widget.actions.drawPile(),
                                    ),
                                  ),
                                  SizedBox(width: pileGap),
                                  DiscardPileWidget(
                                    cards: discardShown,
                                    canTake: canDraw,
                                    canDrop: canPlay,
                                    pileKey: _discardKey,
                                    cardWidth: pileCardWidth,
                                    onTap: () => _toast(
                                      widget.actions.drawDiscard(),
                                    ),
                                    onDrop: (id) => _discard(id, fromDrop: true),
                                  ),
                                ],
                                ),
                              ),
                              const Expanded(child: SizedBox.shrink()),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (east != null) SizedBox(width: sideWidth, child: east),
                ],
              );

              final content = Column(
                children: [
                  _topBar(s, compact: isCompact),
                  if (north != null) ...[
                    SizedBox(height: isCompact ? 2 : 4),
                    north,
                  ],
                  SizedBox(height: isCompact ? 4 : 8),
                  if (isShort)
                    SizedBox(
                      height: shortBoardHeight,
                      child: board,
                    )
                  else
                    Expanded(child: board),
                  SizedBox(height: isCompact ? 2 : 6),
                  if (_staged.isNotEmpty)
                    _stagingBar(byId, compact: isCompact),
                  Text(
                    hint,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: isCompact ? 11 : 12.5,
                      fontWeight: myTurn ? FontWeight.w700 : FontWeight.w400,
                      color: myTurn ? RamiColors.gold : Colors.white70,
                    ),
                  ),
                  PlayerHandWidget(
                    cards: shownHand,
                    selected: _sel,
                    hidden: {if (_hiddenId != null) _hiddenId!, ...stagedIds},
                    disabled: playedCardIds,
                    canDrag: canPlay,
                    onTap: _tapCard,
                    handKey: _handKey,
                    compact: isCompact,
                    badge: PlayerBadge(
                      seatCode: 'S',
                      isTurn: myTurn,
                      opened: me.opened,
                      cardCount: shownHand.length,
                      score: me.score,
                      badgePosition: ScoreBadgePosition.below,
                      size: math.min(36, opponentCardWidth),
                    ),
                  ),
                  _actionRow(
                    canPlay: canPlay,
                    selMeldOk: selMeld != null,
                    selCount: selCards.length,
                    selIds: selCards.map((c) => c.id).toList(),
                    selGroups: selGroups,
                    totalPts: totalPts,
                    opened: me.opened,
                    hasAnything: _staged.isNotEmpty || selMeld != null,
                    compact: isCompact,
                  ),
                  SizedBox(height: isCompact ? 2 : 6),
                ],
              );

              return Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalInset),
                child: isShort
                    ? SingleChildScrollView(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: content,
                        ),
                      )
                    : content,
              );
            },
          ),
        ),
      ),
    );
  }

  /// Places des adversaires autour de la table, dans l'ordre de jeu
  /// (le joueur suivant est à ta gauche) :
  /// 1 adversaire → Nord · 2 → Ouest, Est · 3 → Ouest, Nord, Est.
  List<OpponentSeat> _seatsFor(int count) {
    switch (count) {
      case 1:
        return const [OpponentSeat.north];
      case 2:
        return const [OpponentSeat.west, OpponentSeat.east];
      case 3:
        return const [OpponentSeat.west, OpponentSeat.north, OpponentSeat.east];
      default:
        return const [];
    }
  }

  Widget _topBar(RamiGameState s, {required bool compact}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 40, height: 40),
            icon: const Icon(Icons.arrow_back_ios_new, size: 18),
            onPressed: _confirmQuit,
          ),
          Text('Manche ${s.round}',
              style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(width: 6),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 7 : 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withAlpha(70),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Ouverture : ${RamiConstants.openingPoints} pts',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: compact ? 10 : 12,
                    color: Colors.white70,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmQuit() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Quitter la partie ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Rester')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Quitter')),
        ],
      ),
    );
    if (ok == true) widget.onBack();
  }

  Widget _stagingBar(Map<int, RamiCard> byId, {required bool compact}) {
    return SizedBox(
      height: compact ? 36 : 42,
      child: Row(
        children: [
          const SizedBox(width: 10),
          Expanded(
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final g in _staged)
                  Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: Colors.black.withAlpha(60),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: RamiColors.gold.withAlpha(150)),
                    ),
                    child: Row(
                      children: [
                        for (final c in _cardsOf(g, byId))
                          Padding(
                            padding: const EdgeInsets.only(right: 2),
                            child: PlayingCardWidget(
                              card: c,
                              width: compact ? 18 : 22,
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => setState(_staged.clear),
            style: TextButton.styleFrom(
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.symmetric(horizontal: compact ? 4 : 8),
            ),
            child: const Text('Annuler'),
          ),
        ],
      ),
    );
  }

  Widget _actionRow({
    required bool canPlay,
    required bool selMeldOk,
    required int selCount,
    required List<int> selIds,
    required List<List<int>> selGroups,
    required int totalPts,
    required bool opened,
    required bool hasAnything,
    required bool compact,
  }) {
    Widget btn(String label, IconData icon, VoidCallback? onTap, {bool primary = false}) {
      final style = ButtonStyle(
        padding: WidgetStateProperty.all(
          EdgeInsets.symmetric(
            horizontal: compact ? 2 : 4,
            vertical: compact ? 6 : 10,
          ),
        ),
        visualDensity: VisualDensity.compact,
      );
      final child = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: compact ? 14 : 16),
          SizedBox(width: compact ? 2 : 3),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: compact ? 10 : 12),
            ),
          ),
        ],
      );
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: primary
              ? FilledButton(style: style, onPressed: onTap, child: child)
              : FilledButton.tonal(style: style, onPressed: onTap, child: child),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Row(
        children: [
          btn('Trier', Icons.sort, _sort),
          btn('Combiner', Icons.layers, canPlay && selMeldOk
              ? () => setState(() {
                    for (final group in selGroups) {
                      _staged.add(List<int>.of(group));
                    }
                    _sel.clear();
                  })
              : null),
          btn(
            opened ? 'Poser $totalPts' : 'Poser $totalPts/${RamiConstants.openingPoints}',
            Icons.check,
            canPlay && hasAnything
                ? () {
                    final groups = <List<int>>[
                      ..._staged.map((g) => List<int>.of(g)),
                      for (final group in selGroups) List<int>.of(group),
                    ];
                    final err = widget.actions.playMelds(groups);
                    if (err == null) {
                      setState(() {
                        _staged.clear();
                        _sel.clear();
                      });
                    }
                    _toast(err);
                  }
                : null,
            primary: true,
          ),
          btn('Défausser', Icons.south, canPlay && selCount == 1 ? () => _discard(selIds.first) : null),
        ],
      ),
    );
  }
}
