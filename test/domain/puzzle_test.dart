import 'package:blunderguard/domain/puzzle.dart';
import 'package:flutter_test/flutter_test.dart';

Puzzle puzzle(
  String moves, {
  String fen = '6k1/5ppp/8/8/8/8/r4PPP/4R1K1 b - - 0 1',
  List<String> themes = const ['mate', 'mateIn1'],
}) => Puzzle(
  id: 'test',
  topic: PuzzleTopic.mateIn1,
  setupFen: fen,
  moves: moves.split(' '),
  rating: 800,
  themes: themes,
);

void main() {
  test('replays the setup move and the solution', () {
    final positions = puzzle('a2a7 e1e8').replay();
    expect(positions, hasLength(3));
    expect(positions.last.isCheckmate, isTrue);
  });

  final broken = {
    'an illegal move': puzzle('a2b3 e1e8'),
    'an unreadable move': puzzle('a2a7 zz'),
    'a missing player move': puzzle('a2a7'),
    'an invalid position': puzzle(
      'a2a7 e1e8',
      fen: '8/8/8/8/8/8/8/8 w - - 0 1',
    ),
    'a mate that is not mate': puzzle('a2a8 e1e8'),
    'the wrong mate length': puzzle('a2a7 e1e8', themes: ['mateIn2']),
  };
  for (final MapEntry(key: name, value: puzzle) in broken.entries) {
    test('rejects $name', () {
      expect(puzzle.replay, throwsFormatException);
    });
  }
}
