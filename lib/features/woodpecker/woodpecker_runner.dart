import 'dart:async';

import 'package:chessground/chessground.dart' show Arrow;
import 'package:dartchess/dartchess.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/artwork.dart';
import '../../app/async_view.dart';
import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../domain/puzzle.dart';
import '../../domain/puzzle_session.dart';
import '../../l10n/app_localizations.dart';
import '../board/game_board.dart';
import '../board/position_board.dart';
import '../sound/sounds.dart';

/// The puzzles that are left in the current round.
class WoodpeckerRunnerScreen extends ConsumerWidget {
  const WoodpeckerRunnerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(woodpeckerSessionProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(switch (session.value?.progress) {
          final progress? => AppLocalizations.of(
            context,
          ).woodpeckerRound(progress.current.number, progress.plan.days.length),
          null => '',
        }),
      ),
      body: SafeArea(
        child: AsyncView(
          value: session,
          onRetry: () => ref.invalidate(woodpeckerSessionProvider),
          builder: (session) => session == null || session.puzzles.isEmpty
              ? const SizedBox.shrink()
              : _Runner(session),
        ),
      ),
    );
  }
}

class _Runner extends ConsumerStatefulWidget {
  const _Runner(this.session);

  final WoodpeckerSession session;

  @override
  ConsumerState<_Runner> createState() => _RunnerState();
}

/// Unlike normal training there are no hints: the first wrong move decides,
/// and playing the solution shown is the fastest way on.
class _RunnerState extends ConsumerState<_Runner> {
  static const _moveDelay = Duration(milliseconds: 600);

  late final _progress = widget.session.progress;
  late final AppLifecycleListener _lifecycle;
  late PuzzleSession _session;
  final _clock = Stopwatch();
  Timer? _timer;
  int _index = 0;
  bool _setupShown = false;
  bool _missed = false;

  /// Whether the first try has been saved.
  bool _saved = false;

  Puzzle get _puzzle => widget.session.puzzles[_index];
  bool get _last => _index + 1 == widget.session.puzzles.length;

  @override
  void initState() {
    super.initState();
    // Time spent in another app is not thinking time.
    _lifecycle = AppLifecycleListener(
      onHide: _clock.stop,
      onShow: () {
        if (_setupShown && !_missed && !_session.solved) _clock.start();
      },
    );
    _start();
  }

  void _start() {
    _session = PuzzleSession(_puzzle);
    _setupShown = _missed = _saved = false;
    _clock
      ..stop()
      ..reset();
    _timer?.cancel();
    _timer = Timer(_moveDelay, () {
      setState(() => _setupShown = true);
      _clock.start();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _save({required bool correct}) async {
    _clock.stop();
    await ref
        .read(progressProvider)
        .recordWoodpecker(
          _progress,
          _puzzle.id,
          correct: correct,
          time: _clock.elapsed,
        );
    if (mounted) setState(() => _saved = true);
  }

  void _miss() {
    if (_missed) return;
    setState(() => _missed = true);
    unawaited(_save(correct: false));
  }

  void _onMove(Move move) {
    final outcome = _session.play(move);
    switch (outcome) {
      case MoveOutcome.wrong:
        ref.read(soundsProvider.notifier).effect(SoundEffect.wrong);
        _miss();
      case MoveOutcome.correct:
        setState(() {});
        _timer = Timer(_moveDelay, () => setState(_session.playReply));
      case MoveOutcome.solved:
        setState(() {});
        if (!_missed) unawaited(_save(correct: true));
    }
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        _message(AppLocalizations.of(context)),
        Directionality.of(context),
      ),
    );
  }

  void _next() {
    if (_last) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _index++;
        _start();
      });
    }
  }

  String _message(AppLocalizations l10n) =>
      switch ((_session.solved, _missed)) {
        (true, true) => l10n.woodpeckerMissedDone,
        (true, false) => l10n.solvedUnaided,
        (false, true) => l10n.woodpeckerMissed,
        (false, false) =>
          _session.replyPending || _session.line.isNotEmpty
              ? l10n.goodKeepGoing
              : l10n.findBestMove,
      };

  String _time(AppLocalizations l10n) {
    String seconds(Duration time) =>
        l10n.woodpeckerTime((time.inMilliseconds / 1000).round());
    final now = seconds(_clock.elapsed);
    return switch (_progress.previous(_puzzle.id)) {
      final before? => l10n.woodpeckerTimeBefore(now, seconds(before.time)),
      null => now,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final session = _session;
    final solution = session.solution;
    final topic = _puzzle.topic!;
    final done = _progress.current.done + _index;
    final size = _progress.current.size;
    return BoardLayout(
      board: (size) => GameBoard(
        position: _setupShown ? session.position : session.setupPosition,
        lastMove: _setupShown ? session.lastMove : null,
        orientation: session.playerSide,
        size: size,
        shapes: {
          if (_missed && solution != null)
            Arrow(
              color: AppColors.gold,
              orig: solution.from,
              dest: solution.to,
            ),
        },
        onMove: _setupShown && session.playerToMove ? _onMove : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          ExcludeSemantics(child: LinearProgressIndicator(value: done / size)),
          if (session.solved)
            FilledButton(
              // Wait for the result to be saved before moving on.
              onPressed: _saved ? _next : null,
              child: Text(_last ? l10n.finish : l10n.next),
            )
          else if (!_missed)
            OutlinedButton(
              onPressed: _setupShown && session.playerToMove ? _miss : null,
              child: Text(l10n.hintMove),
            ),
          CoachCard(
            title: session.solved
                ? l10n.topicName(topic.name)
                : session.playerSide == Side.white
                ? l10n.whiteToMove
                : l10n.blackToMove,
            children: [
              Text(_message(l10n)),
              if (session.solved) ...[
                if (!_missed) Text(_time(l10n)),
                IconLine(
                  Icons.psychology,
                  l10n.topicMemory(topic.name),
                  color: AppColors.sky,
                ),
              ] else
                Text(l10n.puzzleProgress(done + 1, size)),
            ],
          ),
        ],
      ),
    );
  }
}
