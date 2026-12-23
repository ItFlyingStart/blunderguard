import 'dart:math';

import 'package:blunderguard/domain/game.dart';
import 'package:blunderguard/domain/opponent.dart';
import 'package:blunderguard/engine/search.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';

ComputerGame game(String moves, {Side side = Side.white}) => ComputerGame(
  playerSide: side,
  level: OpponentLevel.level3,
  moves: [
    for (final uci in moves.split(' ').where((m) => m.isNotEmpty))
      Move.parse(uci)!,
  ],
);

void main() {
  test('recognises checkmate and who won', () {
    final mate = game('f2f3 e7e5 g2g4 d8h4');
    expect(mate.end, GameEnd.checkmate);
    expect(mate.winner, Side.black);
    expect(mate.result, '0-1');
    expect(mate.playerToMove || mate.computerToMove, isFalse);
  });

  test('recognises stalemate', () {
    final stale = game(
      'e2e3 a7a5 d1h5 a8a6 h5a5 h7h5 h2h4 a6h6 a5c7 f7f6 c7d7 e8f7 d7b7 '
      'd8d3 b7b8 d3h7 b8c8 f7g6 c8e6',
    );
    expect(stale.end, GameEnd.stalemate);
    expect(stale.result, '1/2-1/2');
  });

  test('draws on the third repetition, not the second', () {
    const shuffle = 'g1f3 g8f6 f3g1 f6g8';
    expect(game(shuffle).end, isNull);
    expect(game('$shuffle $shuffle').end, GameEnd.repetition);
  });

  test('draws after fifty quiet moves each', () {
    // Move pieces around without a capture or a third repetition.
    var current = game('e2e4 e7e5 d2d3 d7d6');
    final random = Random(1);
    while (current.end == null && current.moves.length < 400) {
      final quiet = [
        for (final MapEntry(key: from, value: targets)
            in current.position.legalMoves.entries)
          if (current.position.board.roleAt(from) != Role.pawn)
            for (final to in targets.squares)
              if (current.position.board.pieceAt(to) == null)
                NormalMove(from: from, to: to),
      ]..shuffle(random);
      final next = quiet
          .map(current.play)
          .firstWhere((g) => g.end == null || g.end == GameEnd.fiftyMoves);
      current = next;
    }
    expect(current.end, GameEnd.fiftyMoves);
    expect(current.position.halfmoves, 100);
  });

  test('undo returns to the player’s own turn', () {
    expect(game('e2e4 e7e5').undo().moves, isEmpty);
    // The computer is still thinking: only the player's move goes.
    expect(game('e2e4 e7e5 g1f3').undo().moves, hasLength(2));
    // As Black, the computer's opening move cannot be taken back.
    expect(game('e2e4', side: Side.black).canUndo, isFalse);
    expect(game('e2e4 e7e5 g1f3', side: Side.black).undo().moves, hasLength(1));
    expect(game('f2f3 e7e5 g2g4 d8h4').canUndo, isFalse);
  });

  test('castling by moving the king onto the rook is the same move', () {
    final before = game('e2e4 e7e5 g1f3 b8c6 f1c4 g8f6');
    final castled = before.play(Move.parse('e1h1')!);
    expect(castled.moves.last.uci, 'e1g1');
    expect(castled.position.fen, before.play(Move.parse('e1g1')!).position.fen);
  });

  test('resigning loses', () {
    final resigned = game('e2e4 e7e5').resign();
    expect(resigned.end, GameEnd.resignation);
    expect(resigned.winner, Side.black);
  });

  test('saves and restores, and refuses damaged data', () {
    final original = game('e2e4 e7e5 g1f3', side: Side.black);
    final restored = ComputerGame.fromJson(original.toJson());
    expect(restored.position.fen, original.position.fen);
    expect(restored.playerSide, Side.black);
    for (final bad in [
      <String, dynamic>{},
      {...original.toJson(), 'level': 'level99'},
      {...original.toJson(), 'moves': 'e2e5'},
      {...original.toJson(), 'moves': 'zz'},
    ]) {
      expect(() => ComputerGame.fromJson(bad), throwsFormatException);
    }
  });

  test('writes a PGN that reads back the same', () {
    final played = game('e2e4 e7e5 g1f3 b8c6 f1b5 g8f6 e1g1');
    final pgn = PgnGame.parsePgn(played.toPgn(DateTime(2026, 5)));
    expect(pgn.headers['White'], 'Player');
    expect(pgn.headers['Date'], '2026.05.01');
    var position = PgnGame.startingPosition(pgn.headers);
    for (final node in pgn.moves.mainline()) {
      position = position.play(position.parseSan(node.san)!);
    }
    expect(position.fen, played.position.fen);
  });

  group('opponent', () {
    const result = SearchResult(
      bestMove: 'a2a3',
      lines: [
        EngineLine(rank: 1, depth: 5, moves: ['a2a3'], centipawns: 50),
        EngineLine(rank: 2, depth: 5, moves: ['b2b3'], centipawns: -100),
        EngineLine(rank: 3, depth: 5, moves: ['c2c3'], centipawns: -900),
      ],
    );

    Map<String, int> sample(OpponentLevel level) {
      final random = Random(7);
      final counts = <String, int>{};
      for (var i = 0; i < 2000; i++) {
        counts.update(
          level.choose(result, random)!,
          (n) => n + 1,
          ifAbsent: () => 1,
        );
      }
      return counts;
    }

    test('lower levels go wrong more often', () {
      final best = [
        for (final level in OpponentLevel.values) sample(level)['a2a3']!,
      ];
      expect(best[1], greaterThan(best[0]));
      expect(best.skip(2), everyElement(2000));
      final weakest = sample(OpponentLevel.level1);
      expect(weakest['c2c3'], inInclusiveRange(1, weakest['b2b3']!));
    });

    test('only the highest level plays without a limit', () {
      final limits = [
        for (final level in OpponentLevel.values.skip(2))
          level.request(Chess.initial.fen, const []).elo,
      ];
      expect(limits.last, isNull);
      final others = limits.sublist(0, limits.length - 1).cast<int>();
      expect(others, [...others]..sort());
    });

    test('has no move when the game is over', () {
      const over = SearchResult(bestMove: null, lines: []);
      for (final level in OpponentLevel.values) {
        expect(level.choose(over, Random()), isNull);
      }
    });
  });
}
