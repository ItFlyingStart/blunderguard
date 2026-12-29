import 'package:chessground/chessground.dart' show Arrow, Circle, Shape;
import 'package:dartchess/dartchess.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/artwork.dart';
import '../../app/async_view.dart';
import '../../app/theme.dart';
import '../../domain/trainer_lesson.dart';
import '../../l10n/app_localizations.dart';
import '../board/game_board.dart';
import '../board/position_board.dart';
import '../board/replay_controls.dart';
import '../review/move_explanation.dart';
import 'trainer_question.dart';
import 'trainer_visuals.dart';

/// Whether the answer was right, why, and the moves to play over.
class TrainerFeedback extends StatefulWidget {
  const TrainerFeedback({
    required this.lesson,
    required this.outcome,
    required this.hintUsed,
    required this.next,
    this.onReport,
    super.key,
  });

  final TrainerLesson lesson;
  final TrainerOutcome outcome;
  final bool hintUsed;
  final Widget next;
  final VoidCallback? onReport;

  @override
  State<TrainerFeedback> createState() => _TrainerFeedbackState();
}

class _TrainerFeedbackState extends State<TrainerFeedback> {
  TrainerLesson get _lesson => widget.lesson;
  TrainerOutcome get _outcome => widget.outcome;
  AppLocalizations get _l10n => AppLocalizations.of(context);

  late final _chosen = switch (_outcome) {
    TrainerOutcome(:final choice?) => choice,
    TrainerOutcome(:final moves) when _lesson.answer is LineAnswer =>
      moves.isEmpty ? null : trainerUci(_lesson.position!, moves.first),
    _ => null,
  };

  /// The player's own choice first, then from good to bad.
  late final _candidates = [
    for (final candidate in _lesson.candidates)
      if (candidate.move == _chosen) candidate,
    for (final candidate in _lesson.candidates)
      if (candidate.move != _chosen) candidate,
  ];

  /// The candidate whose line is on the board.
  late TrainerCandidate? _shown = _candidates.firstOrNull;
  late List<Move> _line = _movesOf(_shown);
  late List<Position> _positions = _replay(_line);
  int _ply = 0;

  List<Move> _movesOf(TrainerCandidate? candidate) {
    if (candidate != null) return candidate.movesFrom(_lesson.position!);
    final moves = switch (_lesson.answer) {
      LineAnswer(:final moves) => moves,
      PlayAnswer(:final sample) => sample,
      _ => _lesson.hiddenMoves,
    };
    return [for (final uci in moves) Move.parse(uci)!];
  }

  List<Position> _replay(List<Move> moves) {
    // Without a board there is an empty one, to point at the squares.
    final positions = [
      _lesson.position ?? trainerPosition('8/8/8/8/8/8/8/8 w - - 0 1'),
    ];
    for (final move in moves) {
      positions.add(positions.last.play(move));
    }
    return positions;
  }

  void _show(TrainerCandidate candidate) => setState(() {
    _shown = candidate;
    _line = _movesOf(candidate);
    _positions = _replay(_line);
    _ply = 0;
  });

  Set<Shape> _shapes() {
    final position = _positions[_ply];
    if (_ply > 0) {
      return {
        ?trail(_positions[_ply - 1], _line[_ply - 1]),
        ...egg(position),
        if (_ply == _line.length) ..._marks(),
      };
    }
    return _line.isEmpty ? _marks() : const {};
  }

  /// The right answer, and what was wrong in the player's own.
  Set<Shape> _marks() {
    Set<Shape> hops(List<Square> squares, Color colour) => {
      for (var i = 1; i < squares.length; i++)
        if (squares[i - 1] != squares[i])
          Arrow(color: colour, orig: squares[i - 1], dest: squares[i]),
    };
    switch (_lesson.answer) {
      case SquaresAnswer(:final accept):
        return {
          for (final square in accept) Circle(color: right, orig: square),
          for (final square in _outcome.squares.difference(accept))
            Circle(color: wrong, orig: square),
        };
      case RouteAnswer(:final example, :final from):
        return hops(
          _outcome.right ? [from, ..._outcome.route] : example,
          right,
        );
      case MovesAnswer(:final accept):
        final position = _lesson.position!;
        return {
          for (final uci in accept) ?_arrow(Move.parse(uci)!, right),
          for (final move in _outcome.moves)
            if (!accept.contains(trainerUci(position, move)))
              ?_arrow(move, wrong),
        };
      case ChoiceAnswer() when _lesson.position == null:
        return {
          for (final match in RegExp('[a-h][1-8]').allMatches(_lesson.prompt))
            Circle(color: AppColors.gold, orig: Square.fromName(match[0]!)),
        };
      default:
        return const {};
    }
  }

  static Shape? _arrow(Move move, Color colour) => move is NormalMove
      ? Arrow(color: colour, orig: move.from, dest: move.to)
      : null;

  @override
  Widget build(BuildContext context) {
    final position = _positions[_ply];
    final lastMove = _ply == 0 ? null : _line[_ply - 1];
    // The smallest exercises have no kings, which a real game cannot do.
    final playable = position.board.kings.size == 2;
    return BoardLayout(
      board: (size) => playable && _line.isNotEmpty
          ? GameBoard(
              position: position,
              lastMove: lastMove,
              orientation: _lesson.side,
              size: size,
              shapes: _shapes(),
            )
          : PositionBoard(
              position: position,
              orientation: _lesson.side,
              size: size,
              shapes: _shapes(),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          if (_line.isNotEmpty)
            ReplayControls(
              ply: _ply,
              length: _line.length,
              onGo: (ply) => setState(() => _ply = ply),
            ),
          _verdict(),
          widget.next,
          for (final candidate in _candidates) _candidate(candidate),
          if (_lesson.explanation case final text?)
            Text(lessonText(context, text)),
          if (_lesson.puzzle case final puzzle?) ...[
            MoveReasons(
              start: _lesson.position!,
              line: puzzle.moves.sublist(1),
            ),
            if (puzzle.topic case final topic?)
              IconLine(
                Icons.psychology,
                _l10n.topicMemory(topic.name),
                color: AppColors.sky,
              ),
          ],
          if (_lesson.picture case final picture?)
            CoachCard(
              title: _l10n.trainerStory,
              children: [Text(lessonText(context, picture))],
            ),
          if (widget.onReport case final onReport?)
            TextButton.icon(
              onPressed: onReport,
              icon: const Icon(Icons.flag_outlined),
              label: Text(_l10n.trainerReport),
            ),
        ],
      ),
    );
  }

  Widget _verdict() {
    final good = _outcome.right;
    final detail = _detail();
    return Semantics(
      liveRegion: true,
      child: Column(
        spacing: 4,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 8,
            children: [
              Icon(
                good ? Icons.check_circle : Icons.cancel,
                color: good ? AppColors.emerald : AppColors.flame,
              ),
              Flexible(
                child: Text(
                  good
                      ? (widget.hintUsed
                            ? _l10n.trainerHalf
                            : _l10n.trainerRight)
                      : _outcome.timeUp
                      ? _l10n.trainerTimeUp
                      : _l10n.trainerWrong,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          if (detail != null) Text(detail, textAlign: TextAlign.center),
        ],
      ),
    );
  }

  String? _detail() {
    final TrainerOutcome(:end, :moves, :wrongMove) = _outcome;
    String lastMove() {
      final before = moves
          .take(moves.length - 1)
          .fold(_lesson.position!, (position, move) => position.play(move));
      return before.makeSan(moves.last).$2;
    }

    if (end != null) {
      final text = _l10n.trainerEnd(end.name, moves.isEmpty ? '' : lastMove());
      final par = (_lesson.answer as PlayAnswer).parMoves;
      return end.passed && par != null
          ? '$text ${_l10n.trainerMoves((moves.length + 1) ~/ 2, par)}'
          : text;
    }
    return wrongMove != null
        ? _l10n.trainerYourMove(wrongMove + 1, lastMove())
        : null;
  }

  Widget _candidate(TrainerCandidate candidate) {
    final (icon, color) = switch (candidate.grade) {
      CandidateGrade.green => (Icons.check_circle, AppColors.emerald),
      CandidateGrade.yellow => (Icons.change_history, AppColors.gold),
      CandidateGrade.red => (Icons.cancel, AppColors.mistake),
    };
    final shown = candidate == _shown;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: shown ? color : Colors.transparent, width: 2),
      ),
      child: ListTile(
        selected: shown,
        leading: Icon(icon, color: color),
        title: Text(
          [
            '${candidate.san}: ${_l10n.trainerGrade(candidate.grade.name)}',
            if (candidate.move == _chosen) _l10n.trainerYourChoice,
          ].join(', '),
          style: TextStyle(color: color, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          lessonText(context, candidate.because),
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
        ),
        trailing: shown
            ? null
            : IconButton(
                onPressed: () => _show(candidate),
                icon: const Icon(Icons.play_arrow),
                tooltip: _l10n.trainerReplay,
              ),
        onTap: shown ? null : () => _show(candidate),
      ),
    );
  }
}
