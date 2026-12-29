import 'dart:async';

import 'package:chessground/chessground.dart' show Circle, Shape;
import 'package:dartchess/dartchess.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/trainer_lesson.dart';
import '../../domain/trainer_solver.dart';
import '../../l10n/app_localizations.dart';
import '../board/position_board.dart';
import 'trainer_visuals.dart';

/// What the player answered.
class TrainerOutcome {
  const TrainerOutcome({
    required this.right,
    this.choice,
    this.wrongMove,
    this.squares = const {},
    this.route = const [],
    this.moves = const [],
    this.end,
    this.timeUp = false,
  });

  final bool right;

  /// A word, or a first move in UCI notation.
  final String? choice;

  /// Which own move was wrong, from 0. In a line it is the last of [moves].
  final int? wrongMove;
  final Set<Square> squares;

  /// Where the frog landed, without the start.
  final List<Square> route;

  /// Everything that was entered or played.
  final List<Move> moves;
  final EndgameEnd? end;
  final bool timeUp;
}

/// Shows its hint when asked, and tells that it was used.
class HintButton extends StatelessWidget {
  const HintButton({
    required this.hint,
    required this.shown,
    required this.onShow,
    super.key,
  });

  final String hint;
  final bool shown;
  final VoidCallback onShow;

  @override
  Widget build(BuildContext context) => shown
      ? Semantics(
          liveRegion: true,
          child: Row(
            spacing: 12,
            children: [
              const Icon(Icons.lightbulb),
              Expanded(child: Text(hint)),
            ],
          ),
        )
      : OutlinedButton.icon(
          onPressed: onShow,
          icon: const Icon(Icons.lightbulb_outline),
          label: Text(AppLocalizations.of(context).hint),
        );
}

/// Asks one lesson. The pieces stay where they are; see [TrainerAid] for what
/// the board shows of the moves entered.
class TrainerQuestion extends StatefulWidget {
  const TrainerQuestion({
    required this.lesson,
    required this.prompt,
    required this.hint,
    required this.onDone,
    super.key,
  });

  final TrainerLesson lesson;
  final String prompt;
  final Widget hint;
  final void Function(TrainerOutcome outcome) onDone;

  @override
  State<TrainerQuestion> createState() => _TrainerQuestionState();
}

class _TrainerQuestionState extends State<TrainerQuestion> {
  late final _solver = switch (_lesson.answer) {
    final LineAnswer answer => LineSolver(_lesson.position!, answer),
    _ => null,
  };
  final _squares = <Square>{};
  final _route = <Square>[];
  final _moves = <Move>[];
  String? _message;
  Timer? _timer;
  late int _seconds = _lesson.timeLimit?.inSeconds ?? 0;

  TrainerLesson get _lesson => widget.lesson;
  AppLocalizations get _l10n => AppLocalizations.of(context);

  @override
  void initState() {
    super.initState();
    if (_seconds > 0) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        setState(() => _seconds--);
        if (_seconds == 0) _done(right: false, timeUp: true);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _done({required bool right, String? choice, bool timeUp = false}) {
    _timer?.cancel();
    final solver = _solver;
    widget.onDone(
      TrainerOutcome(
        right: right,
        choice: choice,
        timeUp: timeUp,
        wrongMove: solver?.wrongMove,
        squares: _squares,
        route: _route,
        moves: [...?solver?.moves, ?solver?.wrongAnswer, ..._moves],
      ),
    );
  }

  void _enter(Move move) {
    final solver = _solver!;
    final reply = solver.predicting ? solver.reply : '';
    switch (solver.enter(move)) {
      case LineStep.illegal:
        return;
      case LineStep.wrong:
        _done(right: false);
      case LineStep.solved:
        _done(right: true);
      case LineStep.right:
        setState(() => _message = _l10n.trainerPredict);
      case LineStep.foreseen:
        setState(() => _message = _l10n.trainerForeseen(reply));
      case LineStep.otherReply:
        setState(() => _message = _l10n.trainerOther(reply));
    }
  }

  void _tellReply() => setState(() {
    _message = _l10n.trainerReplyIs(_solver!.reply);
    _solver.playReply();
  });

  void _toggleMove(Move move) => setState(() {
    if (!_moves.remove(move)) _moves.add(move);
  });

  void _tapSquare(Square square) => setState(() {
    if (_lesson.answer case RouteAnswer(:final from)) {
      if (square != (_route.lastOrNull ?? from)) _route.add(square);
    } else if (!_squares.remove(square)) {
      _squares.add(square);
    }
  });

  void _check() => _done(
    right: switch (_lesson.answer) {
      final SquaresAnswer answer => answer.isRight(_squares),
      final RouteAnswer answer => answer.isRight(_route),
      final MovesAnswer answer => answer.isRight({
        for (final move in _moves) trainerUci(_lesson.position!, move),
      }),
      _ => false,
    },
  );

  Set<Shape> _shapes() {
    final aid = _lesson.aid;
    final slime = trailColours[Role.knight]!;
    final result = <Shape>{
      for (final square in _squares) Circle(color: slime, orig: square),
      for (final square in _route) Circle(color: slime, orig: square),
    };
    final position = _lesson.position!;
    final trails = aid == TrainerAid.trailsAndGhosts;
    if (_solver case final solver?) {
      if (trails) {
        var at = position;
        for (final move in solver.moves) {
          if (trail(at, move) case final shape?) result.add(shape);
          at = at.play(move);
        }
      }
      if (trails || aid == TrainerAid.ghosts) {
        result.addAll(ghosts(position, solver.actual));
      }
    } else if (trails) {
      for (final move in _moves) {
        if (trail(position, move) case final shape?) result.add(shape);
      }
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final position = _lesson.position;
    final panel = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        if (_lesson.timeLimit != null) _clock(),
        Text(
          widget.prompt,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        if (_message case final message?)
          Semantics(
            liveRegion: true,
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).colorScheme.primary),
            ),
          ),
        ..._controls(),
        widget.hint,
      ],
    );
    if (position == null) {
      return ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const ExcludeSemantics(child: Icon(Icons.visibility_off, size: 96)),
          Text(_l10n.trainerNoBoard, textAlign: TextAlign.center),
          const SizedBox(height: 24),
          panel,
        ],
      );
    }
    final answer = _lesson.answer;
    return BoardLayout(
      board: (size) => PositionBoard(
        position: position,
        orientation: _lesson.side,
        size: size,
        shapes: _shapes(),
        playFrom: switch (answer) {
          LineAnswer() => _solver!.actual,
          MovesAnswer() => position,
          _ => null,
        },
        onMove: switch (answer) {
          LineAnswer() => _enter,
          MovesAnswer() => _toggleMove,
          _ => null,
        },
        onSquare: answer is SquaresAnswer || answer is RouteAnswer
            ? _tapSquare
            : null,
      ),
      child: panel,
    );
  }

  Widget _clock() => Text(
    _l10n.trainerTime(
      '${_seconds ~/ 60}:${'${_seconds % 60}'.padLeft(2, '0')}',
    ),
    textAlign: TextAlign.center,
    style: Theme.of(context).textTheme.titleLarge,
  );

  /// The moves entered so far, as far as the help goes.
  Widget _entered(List<Move> moves) => Semantics(
    liveRegion: true,
    child: Text(
      _lesson.aid == TrainerAid.none || moves.isEmpty
          ? _l10n.trainerEntered(moves.length)
          : numberedLine(_lesson.position!, moves),
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.titleMedium,
    ),
  );

  List<Widget> _controls() {
    final help = Theme.of(context).textTheme.bodySmall;
    Widget check({required bool ready}) => FilledButton(
      onPressed: ready ? _check : null,
      child: Text(_l10n.trainerCheck),
    );
    switch (_lesson.answer) {
      case ChoiceAnswer():
        return [
          for (final choice in _lesson.choices)
            FilledButton.tonal(
              onPressed: () => _done(
                right: (_lesson.answer as ChoiceAnswer).isRight(choice),
                choice: choice,
              ),
              child: Text(
                _lesson.candidates
                        .where((candidate) => candidate.move == choice)
                        .firstOrNull
                        ?.san
                        // A mate sign would give the answer away.
                        .replaceAll('#', '+') ??
                    _l10n.trainerChoice(choice),
              ),
            ),
        ];
      case SquaresAnswer():
        return [
          Text(_l10n.trainerTapSquares, style: help),
          check(ready: _squares.isNotEmpty),
        ];
      case RouteAnswer():
        return [
          Text(_l10n.trainerTapRoute, style: help),
          if (_route.isNotEmpty)
            Text(
              [for (final square in _route) square.name].join(' → '),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _route.isEmpty
                      ? null
                      : () => setState(_route.removeLast),
                  child: Text(_l10n.trainerUndo),
                ),
              ),
              Expanded(child: check(ready: _route.isNotEmpty)),
            ],
          ),
        ];
      case MovesAnswer():
        return [
          Text(_l10n.trainerTapMoves, style: help),
          if (_lesson.aid == TrainerAid.none)
            _entered(_moves)
          else
            Wrap(
              spacing: 8,
              children: [
                for (final move in _moves)
                  InputChip(
                    label: Text(_lesson.position!.makeSan(move).$2),
                    onPressed: () => _toggleMove(move),
                    onDeleted: () => _toggleMove(move),
                  ),
              ],
            ),
          if (_lesson.aid == TrainerAid.none && _moves.isNotEmpty)
            OutlinedButton(
              onPressed: () => setState(_moves.removeLast),
              child: Text(_l10n.trainerUndo),
            ),
          check(ready: _moves.isNotEmpty),
        ];
      case LineAnswer():
        final solver = _solver!;
        return [
          if (solver.moves.isEmpty)
            Text(_l10n.calculateTask, style: help)
          else
            _entered(solver.moves),
          if (solver.predicting)
            OutlinedButton(
              onPressed: _tellReply,
              child: Text(_l10n.trainerShowReply),
            ),
        ];
      case PlayAnswer():
        return const [];
    }
  }
}
