import 'dart:math';

import 'puzzle.dart';

/// Patterns that can be recognised by looking at the moves.
const quizTopics = [
  PuzzleTopic.hangingPiece,
  PuzzleTopic.trappedPiece,
  PuzzleTopic.backRankMate,
  PuzzleTopic.fork,
  PuzzleTopic.pin,
  PuzzleTopic.skewer,
  PuzzleTopic.discoveredAttack,
  PuzzleTopic.capturingDefender,
  PuzzleTopic.deflection,
  PuzzleTopic.attraction,
  PuzzleTopic.promotion,
];

class PatternQuestion {
  const PatternQuestion(this.puzzle, this.options);

  final Puzzle puzzle;

  /// Includes the right answer. No other option also fits the puzzle.
  final List<PuzzleTopic> options;

  PuzzleTopic get answer => puzzle.topic!;
}

/// Up to [count] questions, each about another topic, from [pools].
List<PatternQuestion> patternQuiz(
  Map<PuzzleTopic, List<Puzzle>> pools,
  Random random, {
  required int count,
}) {
  final topics = pools.keys.where((t) => pools[t]!.isNotEmpty).toList()
    ..shuffle(random);
  return [
    for (final topic in topics.take(count))
      _question(pools[topic]![random.nextInt(pools[topic]!.length)], random),
  ];
}

PatternQuestion _question(Puzzle puzzle, Random random) {
  final wrong =
      quizTopics
          .where((t) => t != puzzle.topic && !puzzle.themes.contains(t.name))
          .toList()
        ..shuffle(random);
  return PatternQuestion(
    puzzle,
    [puzzle.topic!, ...wrong.take(3)]..shuffle(random),
  );
}
