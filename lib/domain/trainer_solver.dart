import 'package:dartchess/dartchess.dart';

import 'game.dart';
import 'trainer_lesson.dart';

enum LineStep {
  /// Not possible in the imagined position. This costs nothing.
  illegal,
  wrong,
  right,
  solved,

  /// The reply was foreseen.
  foreseen,

  /// A possible reply, but not the one in the lesson. This is no mistake.
  otherReply,
}

/// Solving a line on a frozen board: a move, the reply to expect, the next
/// move, and so on. Ends at the first wrong move.
class LineSolver {
  LineSolver(this.shown, this.answer) : actual = shown;

  /// What the board shows. It never changes.
  final Position shown;
  final LineAnswer answer;

  /// Where the game stands in the player's head.
  Position actual;

  /// The moves entered so far, with the replies.
  final moves = <Move>[];

  /// Which of the player's own moves was wrong, from 0.
  int? wrongMove;
  Move? wrongAnswer;

  bool get predicting => !finished && moves.length.isOdd;
  bool get solved => moves.length == answer.moves.length;
  bool get finished => solved || wrongMove != null;

  Move get _expected => Move.parse(answer.moves[moves.length])!;

  /// The reply that comes now, in normal notation.
  String get reply => actual.makeSan(_expected).$2;

  LineStep enter(Move move) {
    if (finished || !actual.isLegal(move)) return LineStep.illegal;
    final uci = trainerUci(actual, move);
    final expected = uci == trainerUci(actual, _expected);
    if (predicting) {
      playReply();
      return expected ? LineStep.foreseen : LineStep.otherReply;
    }
    final last = moves.length == answer.moves.length - 1;
    final right =
        expected ||
        last &&
            (answer.finalAccept.contains(uci) || actual.play(move).isCheckmate);
    if (!right) {
      wrongMove = moves.length ~/ 2;
      wrongAnswer = move;
      return LineStep.wrong;
    }
    _play(move);
    return solved ? LineStep.solved : LineStep.right;
  }

  void playReply() {
    if (predicting) _play(_expected);
  }

  void _play(Move move) {
    moves.add(move);
    actual = actual.play(move);
  }
}

/// How playing out an endgame ended.
enum EndgameEnd {
  checkmate(passed: true),
  promoted(passed: true),
  wonRook(passed: true),

  /// The pawn did not get through in [EndgamePlay.movesToHold] moves.
  held(passed: true),
  draw(passed: true),

  wrongStart(passed: false),
  winGone(passed: false),
  drawGone(passed: false),
  drawnInstead(passed: false),
  mated(passed: false),
  pawnThrough(passed: false),
  gaveUp(passed: false);

  const EndgameEnd({required this.passed});

  final bool passed;
}

/// An endgame against the computer, on a board that moves.
class EndgamePlay {
  EndgamePlay(TrainerLesson lesson)
    : type = lesson.type,
      side = lesson.side,
      answer = lesson.answer as PlayAnswer,
      positions = [lesson.position!];

  /// Own moves after which a draw counts as held.
  static const movesToHold = 20;

  /// In centipawns. Won positions score far above this and drawn ones far
  /// below, in every endgame of the trainer.
  static const _clearlyWon = 200;

  final TrainerType type;
  final Side side;
  final PlayAnswer answer;
  final List<Position> positions;
  final moves = <Move>[];
  EndgameEnd? end;

  Position get position => positions.last;
  bool get playerToMove => end == null && position.turn == side;

  int get ownMoves => (moves.length + 1) ~/ 2;

  void play(Move move) {
    if (!playerToMove || !position.isLegal(move)) return;
    final first = moves.isEmpty;
    final uci = trainerUci(position, move);
    _add(move);
    if (first &&
        answer.firstMovesComplete &&
        !answer.firstMoves.contains(uci)) {
      end = EndgameEnd.wrongStart;
      return;
    }
    end = _byRule();
    if (end != null) return;
    if (answer.win) {
      if (_newPieceIsSafe(move)) end = EndgameEnd.promoted;
    } else if (ownMoves >= movesToHold) {
      end = EndgameEnd.held;
    }
  }

  /// Plays the computer's [move]. Its [score] in centipawns, or a number
  /// beyond any score for a forced mate, tells whether the result still stands.
  void reply(Move move, {required int score}) {
    if (end != null || playerToMove || !position.isLegal(move)) return;
    if (answer.win ? score > -_clearlyWon : score > _clearlyWon) {
      end = answer.win ? EndgameEnd.winGone : EndgameEnd.drawGone;
      return;
    }
    _add(move);
    end = _byRule();
    if (end != null) return;
    if (!answer.win) {
      if (_newPieceIsSafe(move)) end = EndgameEnd.pawnThrough;
    } else if (type == TrainerType.lucena) {
      int rooks(Side side) => position.board.piecesOf(side, Role.rook).size;
      if (rooks(side) > 0 && rooks(side.opposite) == 0) {
        end = EndgameEnd.wonRook;
      }
    }
  }

  void giveUp() => end ??= EndgameEnd.gaveUp;

  void _add(Move move) {
    moves.add(move);
    positions.add(position.play(move));
  }

  EndgameEnd? _byRule() => switch (endOfGame(positions)) {
    null => null,
    GameEnd.checkmate =>
      position.turn == side ? EndgameEnd.mated : EndgameEnd.checkmate,
    _ => answer.win ? EndgameEnd.drawnInstead : EndgameEnd.draw,
  };

  /// Whether [move] just promoted a pawn that cannot be taken at once.
  bool _newPieceIsSafe(Move move) =>
      move is NormalMove &&
      move.promotion != null &&
      !position.legalMoves.values.any((targets) => targets.has(move.to));
}
