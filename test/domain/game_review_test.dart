import 'package:blunderguard/domain/game_review.dart';
import 'package:blunderguard/engine/search.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';

EngineLine line({int? cp, int? mate, String move = 'a2a3'}) =>
    EngineLine(rank: 1, depth: 10, moves: [move], centipawns: cp, mateIn: mate);

double loss(EngineLine before, EngineLine after, {String played = 'h2h3'}) =>
    lossOf(played: played, before: before, after: after);

void main() {
  test('the same centipawns cost less in a decided game', () {
    // Scores after the move are for the opponent.
    expect(Severity.of(loss(line(cp: 0), line(cp: 300))), Severity.blunder);
    expect(Severity.of(loss(line(cp: 1200), line(cp: -900))), isNull);
    expect(Severity.of(loss(line(cp: -900), line(cp: 1200))), isNull);
  });

  test('missing a mate only matters if the win is gone', () {
    expect(Severity.of(loss(line(mate: 2), line(cp: -1000))), isNull);
    expect(Severity.of(loss(line(mate: 2), line(cp: 0))), Severity.blunder);
    expect(Severity.of(loss(line(cp: 0), line(mate: 1))), Severity.blunder);
  });

  test('the best move and an improvement lose nothing', () {
    expect(loss(line(cp: 0), line(cp: 90), played: 'a2a3'), 0);
    expect(loss(line(cp: 0), line(cp: -90)), 0);
  });

  test('knows finished positions without an engine', () {
    Position at(String fen) => Chess.fromSetup(Setup.parseFen(fen));
    final mated = at('R5k1/5ppp/8/8/8/8/8/6K1 b - - 0 1');
    final chance = whiteChance(mated, knownEvaluation(mated)!);
    expect(chance, 1);
    final stalemate = at('7k/5Q2/6K1/8/8/8/8/8 b - - 0 1');
    expect(whiteChance(stalemate, knownEvaluation(stalemate)!), 0.5);
    expect(knownEvaluation(Chess.initial), isNull);
  });

  test('accepts moves that are nearly as good', () {
    expect(
      acceptableMoves([
        line(cp: 100),
        line(cp: 80, move: 'b2b3'),
        line(cp: -50, move: 'c2c3'),
      ]),
      ['a2a3', 'b2b3'],
    );
  });
}
