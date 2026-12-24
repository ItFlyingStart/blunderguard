import 'dart:math';

import 'package:blunderguard/domain/puzzle.dart';
import 'package:blunderguard/domain/woodpecker.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support.dart';

Puzzle _numbered(PuzzleTopic topic, int i) => Puzzle(
  id: '${topic.name}$i',
  topic: topic,
  setupFen: forkPuzzle.setupFen,
  moves: forkPuzzle.moves,
  rating: 700 + i,
  themes: const ['x'],
);

WoodpeckerRound _round({required int days, int size = 50, int done = 0}) =>
    WoodpeckerRound(
      number: 1,
      days: days,
      start: DateTime(2026, 3, 27, 23),
      size: size,
      results: {
        for (var i = 0; i < done; i++)
          '$i': (correct: i.isEven, time: const Duration(seconds: 10)),
      },
    );

void main() {
  test('a set mixes the patterns, easiest first', () {
    final set = woodpeckerSet(
      {
        PuzzleTopic.fork: [
          for (var i = 0; i < 40; i++) _numbered(PuzzleTopic.fork, i),
        ],
        PuzzleTopic.pin: [
          for (var i = 0; i < 5; i++) _numbered(PuzzleTopic.pin, i),
        ],
      },
      20,
      Random(1),
    );
    expect({for (final p in set) p.id}, hasLength(20));
    expect(set.where((p) => p.topic == PuzzleTopic.pin), hasLength(5));
    final ratings = [for (final p in set) p.rating];
    expect(ratings, [...ratings]..sort());
  });

  test('suggests a difficulty for every training rating', () {
    expect([400, 800, 1000, 1500, 1900, 2600].map(WoodpeckerLevel.forRating), [
      WoodpeckerLevel.easy,
      WoodpeckerLevel.easy,
      WoodpeckerLevel.medium,
      WoodpeckerLevel.hard,
      WoodpeckerLevel.expert,
      WoodpeckerLevel.master,
    ]);
  });

  test('every round has at most as many days as the one before', () {
    for (final days in woodpeckerDays.values) {
      expect(days, [...days]..sort((a, b) => b.compareTo(a)));
      expect(days.last, 1);
    }
  });

  test('counts calendar days, also when the clock changes', () {
    final round = _round(days: 4, done: 10);
    // The clocks go forward on 29 March 2026 in much of Europe.
    expect(round.daysLeft(DateTime(2026, 3, 27, 23, 30)), 4);
    expect(round.daysLeft(DateTime(2026, 3, 28)), 3);
    expect(round.daysLeft(DateTime(2026, 3, 30)), 1);
    expect(round.daysLeft(DateTime(2026, 4, 2)), -2);
    expect(round.perDay(DateTime(2026, 3, 28)), 14);
    expect(round.perDay(DateTime(2026, 4, 2)), 40);
  });

  test('sums up a round', () {
    final round = _round(days: 1, size: 4, done: 4);
    expect((round.finished, round.correct, round.secondsEach), (true, 2, 10));
    expect(_round(days: 1).secondsEach, 0);
  });

  test('a plan survives saving, and damage is noticed', () {
    final plan = WoodpeckerPlan(
      id: 5,
      puzzles: const ['a', 'b'],
      days: const [2, 1],
      starts: [DateTime(2026, 5)],
    ).nextRound(DateTime(2026, 5, 3));
    final read = WoodpeckerPlan.tryParse(plan.toJson())!;
    expect(read.toJson(), plan.toJson());
    expect(read.starts.last, DateTime(2026, 5, 3));
    for (final text in ['', '{}', '[]', '{"id":1,"puzzles":[],"days":[1]}']) {
      expect(WoodpeckerPlan.tryParse(text), isNull, reason: text);
    }
  });
}
