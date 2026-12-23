import 'dart:math';

import 'package:blunderguard/domain/pattern_quiz.dart';
import 'package:blunderguard/domain/puzzle.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('offers one right answer and no other that fits', () {
    const puzzle = Puzzle(
      id: 'x',
      topic: PuzzleTopic.fork,
      setupFen: '',
      moves: [],
      rating: 800,
      themes: ['fork', 'pin', 'hangingPiece'],
    );
    for (var seed = 0; seed < 200; seed++) {
      final question = patternQuiz(
        {
          PuzzleTopic.fork: [puzzle],
          PuzzleTopic.pin: [],
        },
        Random(seed),
        count: 8,
      ).single;
      expect(question.options.toSet(), hasLength(4));
      expect(question.options, contains(PuzzleTopic.fork));
      expect(question.options, isNot(contains(PuzzleTopic.pin)));
      expect(question.options, isNot(contains(PuzzleTopic.hangingPiece)));
    }
  });
}
