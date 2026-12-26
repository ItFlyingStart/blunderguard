import 'dart:async';

import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/async_view.dart';
import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../domain/champions.dart';
import '../../domain/engine_rules.dart';
import '../../l10n/app_localizations.dart';
import '../board/game_board.dart';
import '../board/position_board.dart';
import '../board/replay_controls.dart';
import '../notation/move_words.dart';
import '../sound/sounds.dart';
import 'matches_screen.dart';

/// Replays a title game, and asks for its best moves.
class ChampionGameScreen extends ConsumerWidget {
  const ChampionGameScreen({
    required this.matchId,
    required this.index,
    super.key,
  });

  final String matchId;
  final int index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final match = ref
        .watch(championsProvider)
        .whenData((all) => all.firstWhere((m) => m.id == matchId));
    return Scaffold(
      appBar: AppBar(
        title: Text(switch (match.value) {
          final match? => championGameTitle(l10n, match.games[index]),
          null => '',
        }),
      ),
      body: SafeArea(
        child: AsyncView(
          value: match,
          onRetry: () => ref.invalidate(championsProvider),
          builder: (match) => _GameViewer(match: match, index: index),
        ),
      ),
    );
  }
}

class _GameViewer extends ConsumerStatefulWidget {
  const _GameViewer({required this.match, required this.index});

  final ChampionMatch match;
  final int index;

  @override
  ConsumerState<_GameViewer> createState() => _GameViewerState();
}

class _GameViewerState extends ConsumerState<_GameViewer> {
  late final ({List<Position> positions, List<Move> moves}) _replay = _game
      .replay();

  int _ply = 0;

  /// Which key moment is being practised, or null while replaying.
  int? _moment;
  bool _wrong = false;
  bool _revealed = false;
  int _unaided = 0;

  /// The answer to the current moment, by the player or after giving up.
  Move? _answer;

  late DateTime _shownAt;

  ChampionGame get _game => widget.match.games[widget.index];

  void _go(int ply) => setState(() => _ply = ply);

  void _practise(int index) => setState(() {
    _moment = index;
    _ply = _game.moments[index].ply;
    _wrong = _revealed = false;
    _answer = null;
    _shownAt = ref.read(clockProvider)();
  });

  void _start() {
    _unaided = 0;
    _practise(0);
  }

  /// Back to replaying, right after the last moment.
  void _stop() => setState(() => _moment = null);

  void _onMove(Move move) {
    final moment = _game.moments[_moment!];
    final right = moment.best.contains(
      standardMove(_replay.positions[_ply], move).uci,
    );
    setState(() {
      if (right) {
        _answer = move;
        if (!_wrong) _unaided++;
      } else {
        _wrong = true;
      }
    });
    if (right) {
      _save();
    } else {
      ref.read(soundsProvider.notifier).effect(SoundEffect.wrong);
    }
  }

  void _reveal() {
    setState(() {
      _revealed = true;
      _answer = Move.parse(_game.moments[_moment!].best.first);
    });
    _save();
  }

  void _save() => unawaited(
    ref
        .read(progressProvider)
        .recordMoment(
          widget.match.momentKey(widget.index, _game.moments[_moment!]),
          correctFirstTry: !_wrong && !_revealed,
          shown: _revealed,
          duration: ref.read(clockProvider)().difference(_shownAt),
        ),
  );

  String _numbered(int ply, String san) {
    final position = _replay.positions[ply];
    final dots = position.turn == Side.white ? '.' : '…';
    return '${position.fullmoves}$dots $san';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final position = _replay.positions[_ply];
    final answer = _answer;
    final solving = _moment != null && answer == null;
    return BoardLayout(
      board: (size) => GameBoard(
        position: _moment != null && answer != null
            ? position.play(answer)
            : position,
        lastMove: _moment != null && answer != null
            ? answer
            : _ply == 0
            ? null
            : _replay.moves[_ply - 1],
        orientation: _moment == null ? Side.white : position.turn,
        size: size,
        onMove: solving ? _onMove : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: switch (_moment) {
          null => _replaying(l10n),
          final index => _practising(l10n, index),
        },
      ),
    );
  }

  List<Widget> _replaying(AppLocalizations l10n) {
    final language = Localizations.localeOf(context).languageCode;
    final game = _game;
    final results = ref.watch(momentResultsProvider).value ?? const {};
    return [
      ReplayControls(ply: _ply, length: _replay.moves.length, onGo: _go),
      CoachCard(
        title: _ply == 0
            ? l10n.startPosition
            : _numbered(_ply - 1, game.sans[_ply - 1]),
        children: [
          if (_ply > 0) Text(moveInWords(l10n, game.sans[_ply - 1])),
          Text(l10n.whiteChance(game.whiteChances[_ply])),
          Text(
            l10n.gameAndResult(
              l10n.gameTitle(game.white, game.black),
              championResult(game.result),
            ),
          ),
          Text(game.opening),
        ],
      ),
      if (game.note case final note?)
        CoachCard(
          title: l10n.famousGame,
          children: [Text(note.forLanguage(language))],
        ),
      if (game.moments.isEmpty)
        Text(l10n.noKeyMoments)
      else ...[
        FilledButton(onPressed: _start, child: Text(l10n.practiseMoments)),
        CoachCard(
          title: l10n.keyMoments,
          children: [
            // Without the moves, so that they can still be found.
            for (final moment in game.moments)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () => _go(moment.ply),
                  icon: switch (results[widget.match.momentKey(
                    widget.index,
                    moment,
                  )]) {
                    true => Icon(
                      Icons.check_circle,
                      color: AppColors.emerald,
                      semanticLabel: l10n.momentFound,
                    ),
                    false => Icon(
                      Icons.replay,
                      color: AppColors.flame,
                      semanticLabel: l10n.momentMissed,
                    ),
                    null => const Icon(Icons.radio_button_unchecked),
                  },
                  label: Text(
                    l10n.momentLabel(
                      _replay.positions[moment.ply].fullmoves,
                      _replay.positions[moment.ply].turn.name,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    ];
  }

  List<Widget> _practising(AppLocalizations l10n, int index) {
    final total = _game.moments.length;
    final answer = _answer;
    final last = index + 1 == total;
    final player = _replay.positions[_ply].turn == Side.white
        ? _game.white
        : _game.black;
    return [
      if (answer != null)
        FilledButton(
          onPressed: last ? _stop : () => _practise(index + 1),
          child: Text(last ? l10n.finish : l10n.next),
        ),
      CoachCard(
        title: l10n.momentProgress(index + 1, total),
        children: [
          if (answer == null) ...[
            Text(l10n.momentTask(player)),
            if (_wrong)
              Semantics(
                liveRegion: true,
                child: Text(
                  l10n.notBest,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
          ] else
            Semantics(
              liveRegion: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: _explanation(l10n, player, answer),
              ),
            ),
          if (answer != null && last) Text(l10n.sessionResult(_unaided, total)),
        ],
      ),
      if (answer == null)
        TextButton(onPressed: _reveal, child: Text(l10n.hintMove)),
    ];
  }

  List<Widget> _explanation(AppLocalizations l10n, String player, Move answer) {
    final moment = _game.moments[_moment!];
    final before = _replay.positions[_ply];
    final played = _replay.moves[_ply];
    final san = _numbered(_ply, _game.sans[_ply]);
    final found = moment.best.contains(standardMove(before, played).uci);
    final same = standardMove(before, answer) == standardMove(before, played);
    final line = <String>[];
    var position = before;
    for (final uci in moment.line) {
      final (next, san) = position.makeSan(Move.parse(uci)!);
      line.add(
        position.turn == Side.white
            ? '${position.fullmoves}. $san'
            : line.isEmpty
            ? '${position.fullmoves}… $san'
            : san,
      );
      position = next;
    }
    return [
      Text(
        found
            ? _revealed
                  ? l10n.championFound(player, san)
                  : same
                  ? l10n.sameAsChampion(player)
                  : l10n.goodAsChampion(player, san)
            : _revealed
            ? l10n.championMissed(line.first, player, san)
            : l10n.betterThanChampion(player, san),
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      Text(l10n.otherMoves(moment.loss)),
      Text(l10n.bestLine(line.join(' '))),
    ];
  }
}
