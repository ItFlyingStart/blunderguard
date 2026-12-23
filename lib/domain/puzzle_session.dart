import 'package:dartchess/dartchess.dart';

import 'puzzle.dart';

enum MoveOutcome { wrong, correct, solved }

/// How much help has been given for the current move.
enum HintLevel { none, idea, piece, move }

/// One attempt at a puzzle. Holds no clock and no UI, so every rule about what
/// counts as solving is here.
class PuzzleSession {
  PuzzleSession(this.puzzle) : _positions = puzzle.replay();

  final Puzzle puzzle;
  final List<Position> _positions;

  /// Moves of the solution played so far, including the setup move.
  int _ply = 1;
  int mistakes = 0;
  int hintsUsed = 0;
  HintLevel hint = HintLevel.none;
  bool solved = false;

  /// Set when the player finished with a good move that is not in the solution.
  Position? _otherEnd;
  Move? _otherEndMove;

  /// Where the player starts to think.
  Position get startPosition => _positions[1];

  /// The moves since [startPosition], in normal notation.
  String get line {
    final buffer = StringBuffer();
    final moves = [
      for (final uci in puzzle.moves.sublist(1, _ply)) Move.parse(uci)!,
      ?_otherEndMove,
    ];
    var current = startPosition;
    for (final (i, move) in moves.indexed) {
      final (next, san) = current.makeSan(move);
      if (current.turn == Side.white) {
        buffer.write('${current.fullmoves}. ');
      } else if (i == 0) {
        buffer.write('${current.fullmoves}… ');
      }
      buffer.write('$san ');
      current = next;
    }
    return buffer.toString().trimRight();
  }

  Side get playerSide => _positions[1].turn;
  Position get setupPosition => _positions[0];
  Position get position => _otherEnd ?? _positions[_ply];
  Move get lastMove => _otherEndMove ?? Move.parse(puzzle.moves[_ply - 1])!;

  /// True while the opponent's answer still has to be shown.
  bool get replyPending => !solved && _ply.isEven;
  bool get playerToMove => !solved && _ply.isOdd;

  /// The move the player should find. Null when it is not their turn.
  NormalMove? get solution =>
      playerToMove ? Move.parse(puzzle.moves[_ply]) as NormalMove? : null;

  bool get unaided => mistakes == 0 && hintsUsed == 0;

  MoveOutcome play(Move move) {
    if (!playerToMove || !position.isLegal(move)) return MoveOutcome.wrong;
    final after = position.play(move);
    // Compare positions, since castling can be written in two ways.
    final expected = after.fen == _positions[_ply + 1].fen;
    final equallyGood =
        _ply + 1 == puzzle.moves.length &&
        puzzle.acceptable.any(
          (uci) => position.play(Move.parse(uci)!).fen == after.fen,
        );
    if (!expected && !equallyGood && !after.isCheckmate) {
      mistakes++;
      return MoveOutcome.wrong;
    }
    hint = HintLevel.none;
    if (!expected) {
      _otherEnd = after;
      _otherEndMove = move;
      solved = true;
      return MoveOutcome.solved;
    }
    _ply++;
    solved = _ply == _positions.length - 1;
    return solved ? MoveOutcome.solved : MoveOutcome.correct;
  }

  void playReply() {
    if (replyPending) _ply++;
  }

  /// Counts help that was given outside the hints.
  void addHelp() => hintsUsed++;

  /// Reveals the next, stronger hint.
  void showHint() {
    if (!playerToMove || hint == HintLevel.move) return;
    hint = HintLevel.values[hint.index + 1];
    hintsUsed++;
  }
}
