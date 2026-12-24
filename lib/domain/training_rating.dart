import 'dart:math';

const initialTrainingRating = 800;

/// Elo update after the first encounter with a puzzle.
int updateTrainingRating(int current, int puzzleRating, {required bool won}) {
  final expected = 1 / (1 + pow(10, (puzzleRating - current) / 400));
  final next = current + 40 * ((won ? 1 : 0) - expected);
  return next.round().clamp(400, 2600);
}
