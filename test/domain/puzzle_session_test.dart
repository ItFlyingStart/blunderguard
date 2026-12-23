import 'package:blunderguard/domain/puzzle.dart';
import 'package:blunderguard/domain/puzzle_session.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';

Puzzle puzzle(String fen, String moves) => Puzzle(
  id: 'x',
  topic: PuzzleTopic.fork,
  setupFen: fen,
  moves: moves.split(' '),
  rating: 900,
  themes: const [],
);
Move uci(String move) => Move.parse(move)!;

/// White forks king and queen, then takes the queen.
Puzzle fork() =>
    puzzle('1q4k1/5ppp/8/3N4/8/8/5PPP/6K1 b - - 0 1', 'b8c8 d5e7 g8f8 e7c8');

void main() {
  test('plays a line with the opponent answering', () {
    final session = PuzzleSession(fork());
    expect(session.playerSide, Side.white);
    expect(session.play(uci('d5e7')), MoveOutcome.correct);
    expect(session.replyPending, isTrue);
    expect(session.play(uci('e7c8')), MoveOutcome.wrong);
    session.playReply();
    expect(session.play(uci('e7c8')), MoveOutcome.solved);
    expect(session.unaided, isTrue);
    expect(session.playerToMove, isFalse);
  });

  test('accepts every checkmate, not only the listed one', () {
    final base = puzzle('7k/p4Q2/6K1/8/8/8/8/8 b - - 0 1', 'a7a6 f7f8');
    for (final mate in ['f7f8', 'f7e8', 'f7g7', 'f7h7']) {
      final session = PuzzleSession(base);
      expect(session.play(uci(mate)), MoveOutcome.solved, reason: mate);
      expect(session.position.isCheckmate, isTrue);
      expect(session.lastMove, uci(mate));
    }
  });

  test('a mistake or a hint means the solve was not unaided', () {
    final wrong = PuzzleSession(fork())..play(uci('d5b6'));
    expect(wrong.mistakes, 1);
    expect(wrong.position.fen, PuzzleSession(fork()).position.fen);
    wrong
      ..play(uci('d5e7'))
      ..playReply()
      ..play(uci('e7c8'));
    expect(wrong.solved, isTrue);
    expect(wrong.unaided, isFalse);

    final hinted = PuzzleSession(fork())..showHint();
    expect(hinted.unaided, isFalse);
  });

  test('an illegal move is refused but is no mistake', () {
    final session = PuzzleSession(fork());
    expect(session.play(uci('d5d6')), MoveOutcome.wrong);
    expect(session.mistakes, 0);
  });

  test('hints grow stronger and restart for the next move', () {
    final session = PuzzleSession(fork());
    final levels = <HintLevel>[];
    for (var i = 0; i < 4; i++) {
      session.showHint();
      levels.add(session.hint);
    }
    expect(levels, [
      HintLevel.idea,
      HintLevel.piece,
      HintLevel.move,
      HintLevel.move,
    ]);
    expect(session.hintsUsed, 3);
    session
      ..play(uci('d5e7'))
      ..playReply();
    expect(session.hint, HintLevel.none);
  });

  test('castling counts however it is written', () {
    final castle = puzzle('4k3/7p/8/8/8/8/8/4K2R b K - 0 1', 'h7h6 e1g1');
    for (final move in ['e1g1', 'e1h1']) {
      expect(PuzzleSession(castle).play(uci(move)), MoveOutcome.solved);
    }
  });
}
