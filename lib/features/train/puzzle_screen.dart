import 'dart:async';

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart' hide File;
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/artwork.dart';
import '../../app/async_view.dart';
import '../../app/empty_state.dart';
import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../data/progress_repository.dart';
import '../../domain/puzzle.dart';
import '../../domain/puzzle_session.dart';
import '../../domain/scheduler.dart';
import '../../l10n/app_localizations.dart';
import '../board/game_board.dart';
import '../board/position_board.dart';
import '../review/move_explanation.dart';
import '../sound/sounds.dart';
import 'session_result.dart';

class PuzzleScreen extends ConsumerWidget {
  const PuzzleScreen({required this.topic, super.key})
    : mistakeId = null,
      moves = null;

  /// One mistake from the player's own game.
  const PuzzleScreen.mistake(int this.mistakeId, {super.key})
    : topic = null,
      moves = null;

  /// Puzzles to solve without seeing the pieces move.
  const PuzzleScreen.calculate(int this.moves, {super.key})
    : topic = null,
      mistakeId = null;

  /// Null for the daily training.
  final PuzzleTopic? topic;
  final int? mistakeId;
  final int? moves;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final (value, title) = switch ((mistakeId, topic, moves)) {
      (_, _, final moves?) => (
        ref.watch(calculationProvider(moves)),
        l10n.calculate(moves),
      ),
      (final id?, _, _) => (
        ref.watch(mistakeSessionProvider(id)),
        l10n.ownMistake,
      ),
      (_, final topic?, _) => (
        ref.watch(sessionProvider(topic)),
        l10n.topicName(topic.name),
      ),
      _ => (ref.watch(sessionProvider(null)), l10n.navTrain),
    };
    return AsyncView(
      value: value,
      onRetry: () => switch ((mistakeId, moves)) {
        (_, final moves?) => ref.invalidate(calculationProvider(moves)),
        (final id?, _) => ref.invalidate(mistakeSessionProvider(id)),
        _ => ref.invalidate(sessionProvider(topic)),
      },
      builder: (puzzles) => puzzles.isEmpty
          ? Scaffold(
              appBar: AppBar(title: Text(title)),
              body: EmptyState(
                icon: Icons.done_all,
                message: mistakeId == null ? l10n.noPuzzlesLeft : l10n.gameGone,
              ),
            )
          : PuzzleRunner(
              puzzles: puzzles,
              title: title,
              calculate: moves != null,
            ),
    ).withScaffold(title);
  }
}

extension on AsyncView<List<Puzzle>> {
  /// Loading and errors need a page around them; the runner brings its own.
  Widget withScaffold(String title) => value.hasValue
      ? this
      : Scaffold(
          appBar: AppBar(title: Text(title)),
          body: this,
        );
}

/// Runs through [puzzles]. Ones that needed help come back once at the end, as
/// practice that does not count as spaced recall.
class PuzzleRunner extends ConsumerStatefulWidget {
  const PuzzleRunner({
    required this.puzzles,
    required this.title,
    this.calculate = false,
    super.key,
  });

  final List<Puzzle> puzzles;
  final String title;

  /// Keeps the pieces where they are until the puzzle is solved.
  final bool calculate;

  @override
  ConsumerState<PuzzleRunner> createState() => _PuzzleRunnerState();
}

class _PuzzleRunnerState extends ConsumerState<PuzzleRunner> {
  static const _moveDelay = Duration(milliseconds: 600);

  /// Unaided solves after which the checklist shrinks to one line.
  static const _reminderFadesAfter = 15;

  late final ProgressRepository _progress = ref.read(progressProvider);
  late final List<Puzzle> _queue = [...widget.puzzles];
  late PuzzleSession _session;
  final _clock = Stopwatch();
  Timer? _timer;
  int _index = 0;
  int _unaided = 0;
  bool _setupShown = false;
  bool _recorded = false;
  bool _finished = false;
  bool _fullReminder = true;

  /// The player asked to see the pieces.
  bool _shown = false;
  MoveOutcome? _outcome;
  ReviewState? _review;

  bool get _blind =>
      widget.calculate && _setupShown && !_shown && !_session.solved;
  bool get _isRepeat => _index >= widget.puzzles.length;

  @override
  void initState() {
    super.initState();
    _start();
    unawaited(_loadReminder());
  }

  Future<void> _loadReminder() async {
    final summary = await _progress.summary();
    if (mounted) {
      setState(() => _fullReminder = summary.unaided < _reminderFadesAfter);
    }
  }

  void _start() {
    _session = PuzzleSession(_queue[_index]);
    _setupShown = false;
    _shown = false;
    _recorded = false;
    _outcome = null;
    _review = null;
    _timer?.cancel();
    _timer = Timer(_moveDelay, () {
      setState(() => _setupShown = true);
      _clock
        ..reset()
        ..start();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    // Leaving after a mistake or hint is a failed recall, not a clean slate.
    if (!_recorded && !_session.unaided) unawaited(_record());
    super.dispose();
  }

  Future<ReviewState> _record() {
    _recorded = true;
    _clock.stop();
    return _progress.record(
      cardId: _session.puzzle.cardId,
      correctFirstTry: _session.mistakes == 0 && _session.solved,
      hintsUsed: _session.hintsUsed,
      duration: _clock.elapsed,
      puzzleRating: switch (_session.puzzle.source) {
        // Imagining the moves is harder than the rating says.
        PuzzleSource.catalogue when !widget.calculate => _session.puzzle.rating,
        _ => null,
      },
    );
  }

  void _onMove(Move move) {
    final outcome = _session.play(move);
    setState(() => _outcome = outcome);
    switch (outcome) {
      case MoveOutcome.wrong:
        ref.read(soundsProvider.notifier).effect(SoundEffect.wrong);
      case MoveOutcome.correct:
        if (_blind) {
          setState(_session.playReply);
        } else {
          _timer = Timer(_moveDelay, () => setState(_session.playReply));
        }
      case MoveOutcome.solved:
        unawaited(_onSolved());
    }
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        _message(AppLocalizations.of(context)),
        Directionality.of(context),
      ),
    );
  }

  Future<void> _onSolved() async {
    final session = _session;
    if (!_isRepeat) {
      if (session.unaided) {
        _unaided++;
      } else {
        _queue.add(session.puzzle);
      }
    }
    final review = await _record();
    if (mounted && identical(session, _session)) {
      setState(() => _review = review);
    }
  }

  void _next() => setState(() {
    if (_index + 1 == _queue.length) {
      _finished = true;
    } else {
      _index++;
      _start();
    }
  });

  String _message(AppLocalizations l10n) {
    if (_session.solved) {
      if (_isRepeat) return l10n.solvedPractice;
      return _session.unaided ? l10n.solvedUnaided : l10n.solvedAided;
    }
    return switch (_outcome) {
      MoveOutcome.wrong => l10n.notBest,
      MoveOutcome.correct when _blind => l10n.calculateNext,
      MoveOutcome.correct => l10n.goodKeepGoing,
      _ when _blind => l10n.calculateTask,
      _ => switch (_session.puzzle.topic) {
        PuzzleTopic.mateIn1 => l10n.findMateIn(1),
        PuzzleTopic.mateIn2 => l10n.findMateIn(2),
        _ => l10n.findBestMove,
      },
    };
  }

  String _patternName(AppLocalizations l10n) => switch (_session.puzzle.topic) {
    null => l10n.ownMistake,
    final topic => l10n.topicName(topic.name),
  };

  String _patternRule(AppLocalizations l10n) => switch (_session.puzzle.topic) {
    null => l10n.careShort,
    final topic => l10n.topicRule(topic.name),
  };

  Set<Shape> _shapes() {
    final move = _session.solution;
    if (move == null || !_setupShown) return const {};
    return switch (_session.hint) {
      HintLevel.none || HintLevel.idea => const {},
      HintLevel.piece => {Circle(color: AppColors.gold, orig: move.from)},
      HintLevel.move => {
        Arrow(color: AppColors.gold, orig: move.from, dest: move.to),
      },
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_finished) return _result(l10n);
    final session = _session;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.puzzleProgress(_index + 1, _queue.length)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: ExcludeSemantics(
            child: LinearProgressIndicator(value: _index / _queue.length),
          ),
        ),
      ),
      body: SafeArea(
        child: BoardLayout(
          board: (size) => GameBoard(
            position: _blind
                ? session.startPosition
                : _setupShown
                ? session.position
                : session.setupPosition,
            playFrom: _blind ? session.position : null,
            lastMove: _setupShown && !_blind ? session.lastMove : null,
            orientation: session.playerSide,
            size: size,
            shapes: _shapes(),
            onMove: _setupShown && session.playerToMove ? _onMove : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              ..._actions(l10n),
              CoachCard(
                title: session.solved
                    ? _patternName(l10n)
                    : session.playerSide == Side.white
                    ? l10n.whiteToMove
                    : l10n.blackToMove,
                children: [
                  Text(_message(l10n)),
                  if (widget.calculate && session.line.isNotEmpty)
                    Text(
                      session.line,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  if (session.solved || session.hint != HintLevel.none)
                    Text(_patternRule(l10n)),
                  if (session.puzzle.topic case final topic?
                      when session.solved)
                    IconLine(
                      Icons.psychology,
                      l10n.topicMemory(topic.name),
                      color: AppColors.sky,
                    ),
                  if (session.puzzle.playedInstead case final move?
                      when session.solved)
                    Text(l10n.youPlayedInstead(move)),
                  if (session.solved)
                    MoveReasons(
                      start: session.startPosition,
                      line: session.puzzle.moves.sublist(1),
                    ),
                  if (_review case final review? when !_isRepeat)
                    Text(l10n.nextReview(review.intervalDays)),
                ],
              ),
              if (!session.solved) _reminder(l10n),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _actions(AppLocalizations l10n) {
    if (_session.solved) {
      return [
        FilledButton(
          // Wait for the result to be saved before moving on.
          onPressed: _review == null ? null : _next,
          child: Text(_index + 1 == _queue.length ? l10n.finish : l10n.next),
        ),
      ];
    }
    final canHint =
        _setupShown && _session.playerToMove && _session.hint != HintLevel.move;
    return [
      OutlinedButton.icon(
        onPressed: canHint ? () => setState(_session.showHint) : null,
        icon: const Icon(Icons.lightbulb_outline),
        label: Text(switch (_session.hint) {
          HintLevel.none => l10n.hint,
          HintLevel.idea => l10n.hintPiece,
          HintLevel.piece || HintLevel.move => l10n.hintMove,
        }),
      ),
      if (_blind)
        OutlinedButton.icon(
          onPressed: () => setState(() {
            _shown = true;
            _session.addHelp();
          }),
          icon: const Icon(Icons.visibility),
          label: Text(l10n.showPieces),
        ),
    ];
  }

  Widget _reminder(AppLocalizations l10n) => _fullReminder
      ? CoachCard(
          title: l10n.careTitle,
          children: [
            Text(l10n.careChecks),
            Text(l10n.careAttacks),
            Text(l10n.careReplies),
            Text(l10n.careEvaluate),
          ],
        )
      : Text(l10n.careShort, textAlign: TextAlign.center);

  Widget _result(AppLocalizations l10n) => Scaffold(
    appBar: AppBar(title: Text(widget.title)),
    body: SessionResult(l10n.sessionResult(_unaided, widget.puzzles.length)),
  );
}
