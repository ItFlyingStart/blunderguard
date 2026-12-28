import 'package:blunderguard/domain/move_facts.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';

Position _fen(String fen) => Chess.fromSetup(Setup.parseFen(fen));

String _name(MoveFact fact) => [
  fact.kind.name,
  if (fact.square != null) '${fact.role.name} ${fact.square!.name}',
].join(' ');

List<String> _good(String fen, String uci) => [
  for (final fact in goodFacts(_fen(fen), NormalMove.fromUci(uci))) _name(fact),
];

List<String> _bad(String fen, String uci, [String? reply]) => [
  for (final fact in badFacts(_fen(fen), NormalMove.fromUci(uci), reply))
    _name(fact),
];

void main() {
  group('good facts', () {
    test('of the opening', () {
      expect(_good(kInitialFEN, 'e2e4'), ['centre']);
      expect(_good(kInitialFEN, 'g1f3'), ['develops']);
      expect(_good(kInitialFEN, 'a2a3'), isEmpty);
    });

    test('castling, however it is written', () {
      const fen = '4k3/pppppppp/8/8/8/8/PPPPPPPP/4K2R w K - 0 1';
      expect(_good(fen, 'e1g1'), ['castles']);
      expect(_good(fen, 'e1h1'), ['castles']);
    });

    test('a piece that goes out of danger, or is protected', () {
      // The pawn on d5 attacks the knight on e4.
      const saved = '4k3/8/8/3p4/4N3/8/8/4K3 w - - 0 30';
      expect(_good(saved, 'e4g3'), contains('saves knight e4'));
      // The rook on e8 attacks the bishop on e4, and the pawn protects it.
      const covered = '4r1k1/8/8/8/4B3/8/3P1P2/6K1 w - - 0 30';
      expect(_good(covered, 'd2d3'), contains('protects bishop e4'));
      expect(_good(covered, 'g1g2'), isNot(contains('protects bishop e4')));
    });

    test('a pawn counts as well', () {
      // Black attacks the pawn on e4 with a knight.
      const fen =
          'r1bqk2r/pppp1ppp/2n2n2/2b1p3/2B1P3/5N1P/PPPP1PP1/RNBQK2R w KQkq - 0 5';
      expect(_good(fen, 'd2d3'), ['protects pawn e4']);
      expect(_bad(fen, 'a2a4', 'f6e4'), ['loses pawn e4']);
    });

    test('a pinned piece is no danger', () {
      // The knight on e7 is pinned, so it does not attack the rook on d5.
      const fen = '4k3/4n3/8/3R4/8/8/4R3/4K3 w - - 0 30';
      expect(_good(fen, 'd5d1'), isNot(contains('saves rook d5')));
    });

    test('a new threat', () {
      const fen = '3r2k1/8/8/8/8/8/6B1/6K1 w - - 0 30';
      expect(_good(fen, 'g2f3'), isEmpty);
      const bishop = '3r2k1/6pp/8/8/8/8/3B4/6K1 w - - 0 30';
      expect(_good(bishop, 'd2g5'), contains('threatens rook d8'));
    });

    test('files, passed pawns and kings in the endgame', () {
      const rook = '4k3/p7/8/8/8/8/P7/R3K3 w - - 0 30';
      expect(_good(rook, 'a1d1'), contains('openFile'));
      const pawn = '4k3/p7/8/8/4P3/8/8/4K3 w - - 0 30';
      expect(_good(pawn, 'e4e5'), contains('passedPawn'));
      expect(_good(pawn, 'e1e2'), contains('activeKing'));
      const stopped = '4k3/3p4/8/8/4P3/8/8/4K3 w - - 0 30';
      expect(_good(stopped, 'e4e5'), isNot(contains('passedPawn')));
    });
  });

  group('bad facts', () {
    test('a piece is only lost when it is really taken', () {
      const fen = '4k3/8/8/2p5/8/5N2/8/4K3 w - - 0 30';
      expect(_bad(fen, 'f3d4', 'c5d4'), ['loses knight d4']);
      expect(_bad(fen, 'f3d4', 'e8e7'), isEmpty);
    });

    test('castling is given up by the king, not by castling itself', () {
      const fen = '4k3/8/8/8/8/8/8/4K2R w K - 0 1';
      expect(_bad(fen, 'e1e2'), ['noCastling']);
      expect(_bad(fen, 'e1g1'), isEmpty);
    });
  });

  group('a line', () {
    test('counts what the first side wins', () {
      final line = followLine(_fen('4k3/8/8/4n3/8/5N2/8/4K3 w - - 0 12'), [
        'f3e5',
        'e8e7',
        'e1e2',
      ]);
      expect(line.points, 3);
      expect(line.text, '12. Nxe5 Ke7 13. Ke2');
      expect(line.mate, isFalse);
    });

    test('does not count halfway a trade', () {
      // White takes a protected knight; the line ends before Black takes back.
      final line = followLine(_fen('4k3/8/3p4/4n3/8/5N2/8/4K3 w - - 0 1'), [
        'e1e2',
        'e8e7',
        'f3e5',
      ]);
      expect(line.points, isNull);
      expect(line.sans, ['Ke2', 'Ke7', 'Nxe5']);
    });

    test('makes no promise while a piece can still be taken', () {
      // Black has taken a knight, but the pawn on d4 takes back next.
      final line = followLine(
        _fen(
          'r1bqk2r/ppp2pp1/2n2n1p/2bpp1N1/P7/1B5P/1PPP1PP1/RNBQ1RK1 w kq - 0 9',
        ),
        ['g5f3', 'e5e4', 'f3e5', 'c6e5', 'd2d4', 'c5d6'],
      );
      expect(line.points, isNull);
      // One move earlier, the pawn attacks two pieces at once.
      final fork = [for (final move in line.moves.take(5)) move.uci];
      expect(followLine(line.start, fork).points, isNull);
      expect(followLine(line.start, ['g5f3']).points, isNull);
    });

    test('waits for a piece that can be taken back', () {
      // The queen behind the knight takes back on d4.
      final line = followLine(_fen(kInitialFEN), [
        'e2e4', 'c7c5', 'g1f3', 'b8c6', 'd2d4', 'c5d4', //
      ]);
      expect(line.points, isNull);
    });

    test('ends in checkmate, and leaves out illegal moves', () {
      final mate = followLine(_fen('6k1/5ppp/8/8/8/8/8/R5K1 w - - 0 1'), [
        'a1a8',
      ]);
      expect(mate.mate, isTrue);
      expect(followLine(Chess.initial, ['e2e5']).moves, isEmpty);
    });

    test('is numbered from the side to move', () {
      final start = _fen('4k3/8/8/8/8/8/8/4K3 b - - 0 12');
      expect(numberedMoves(start, ['Kd7', 'Kd2']), '12… Kd7 13. Kd2');
    });
  });
}
