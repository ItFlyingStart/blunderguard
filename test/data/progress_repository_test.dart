import 'dart:math';

import 'package:blunderguard/data/catalogue.dart';
import 'package:blunderguard/data/database.dart';
import 'package:blunderguard/data/progress_repository.dart';
import 'package:blunderguard/domain/achievement.dart';
import 'package:blunderguard/domain/notation.dart';
import 'package:blunderguard/domain/puzzle.dart';
import 'package:blunderguard/domain/woodpecker.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support.dart';

Puzzle numbered(int i, PuzzleTopic topic) => Puzzle(
  id: '${topic.name}$i',
  topic: topic,
  setupFen: forkPuzzle.setupFen,
  moves: forkPuzzle.moves,
  rating: 700 + 25 * i,
  themes: const ['x'],
);

void main() {
  late AppDatabase db;
  late Catalogue catalogue;
  late ProgressRepository progress;
  var now = DateTime(2026, 5, 1, 12);

  setUp(() async {
    now = DateTime(2026, 5, 1, 12);
    db = AppDatabase(memoryDatabase());
    catalogue = await memoryCatalogue([
      for (final topic in [PuzzleTopic.fork, PuzzleTopic.pin])
        for (var i = 0; i < 20; i++) numbered(i, topic),
    ]);
    progress = ProgressRepository(db, () => now);
  });
  tearDown(() async {
    await db.close();
    await catalogue.close();
  });

  Future<void> solve(Puzzle p, {bool clean = true, int hints = 0}) =>
      progress.record(
        cardId: p.cardId,
        correctFirstTry: clean,
        hintsUsed: hints,
        duration: const Duration(seconds: 5),
        puzzleRating: p.rating,
      );

  test(
    'a new player gets ten new puzzles, mixed and near their level',
    () async {
      final plan = await progress.dailyPuzzles(catalogue);
      expect(plan, hasLength(dailyGoal));
      expect(plan.map((p) => p.id).toSet(), hasLength(dailyGoal));
      expect(plan.where((p) => p.topic == PuzzleTopic.pin), hasLength(5));
      for (final puzzle in plan) {
        expect((puzzle.rating - 800).abs(), lessThanOrEqualTo(50));
      }
    },
  );

  test('the plan shrinks through the day and returns with reviews', () async {
    final plan = await progress.dailyPuzzles(catalogue);
    for (final puzzle in plan.take(4)) {
      await solve(puzzle);
    }
    expect(await progress.dailyPuzzles(catalogue), hasLength(6));
    for (final puzzle in plan.skip(4)) {
      await solve(puzzle);
    }
    expect(await progress.dailyPuzzles(catalogue), isEmpty);

    now = now.add(const Duration(days: 1));
    final tomorrow = await progress.dailyPuzzles(catalogue);
    expect(tomorrow.map((p) => p.id).toSet(), plan.map((p) => p.id).toSet());
  });

  test('ignores a review whose puzzle no longer exists', () async {
    await solve(numbered(999, PuzzleTopic.fork));
    now = now.add(const Duration(days: 2));
    expect(await progress.dailyPuzzles(catalogue), hasLength(dailyGoal));
  });

  test('hints and mistakes reset the streak and lower the level', () async {
    final card = numbered(3, PuzzleTopic.fork);
    await solve(card, hints: 1);
    expect((await progress.review(card.cardId))!.streak, 0);
    final other = numbered(4, PuzzleTopic.fork);
    await solve(other, clean: false);
    expect((await progress.review(other.cardId))!.streak, 0);
    expect(await progress.trainingRating(), lessThan(800));
  });

  test('only the first encounter changes the training level', () async {
    final card = numbered(3, PuzzleTopic.fork);
    await solve(card);
    final level = await progress.trainingRating();
    now = now.add(const Duration(days: 1));
    await solve(card);
    expect(await progress.trainingRating(), level);
    final attempts = await db.select(db.attempts).get();
    expect(attempts.map((a) => a.scheduled), [true, true]);
  });

  test('summarises results and counts days in a row', () async {
    final cards = [for (var i = 0; i < 3; i++) numbered(i, PuzzleTopic.pin)];
    await solve(cards[0]);
    now = now.add(const Duration(days: 1));
    await solve(cards[1], clean: false);
    now = now.add(const Duration(days: 1));
    var summary = await progress.summary();
    expect(summary.dayStreak, 2, reason: 'today is not over yet');
    expect((summary.attempts, summary.unaided), (2, 1));
    now = now.add(const Duration(days: 1));
    summary = await progress.summary();
    expect(summary.dayStreak, 0);
  });

  test('a lesson is remembered but is not an exercise', () async {
    await progress.completeLesson('fork');
    expect(await progress.watchCompletedLessons().first, {'fork'});
    expect((await progress.summary()).attempts, 0);
    expect(await progress.doneToday(), 0);
  });

  test('weak patterns get more puzzles', () async {
    for (var i = 0; i < 4; i++) {
      await solve(numbered(i, PuzzleTopic.pin), clean: false);
      await solve(numbered(i, PuzzleTopic.fork));
    }
    final skills = await progress.skills(catalogue);
    expect(skills[PuzzleTopic.pin]!.isWeak, isTrue);
    expect(skills[PuzzleTopic.fork]!.isStrong, isTrue);
    expect(skills[PuzzleTopic.skewer]!.evidence, 0);
    // Far enough ahead that today's goal is open again.
    now = now.add(const Duration(days: 1));
    final due = (await progress.dueCards()).length;
    final fresh = (await progress.dailyPuzzles(catalogue)).skip(due);
    final pins = fresh.where((p) => p.topic == PuzzleTopic.pin).length;
    expect(fresh, hasLength(dailyGoal - due));
    expect(pins, greaterThanOrEqualTo(fresh.length - pins));
  });

  test('achievements follow from what was learned', () async {
    Future<int> value(AchievementGoal goal) async =>
        (await progress.achievements(catalogue))
            .singleWhere((a) => a.goal == goal)
            .value;

    await progress.completeLesson('one');
    await progress.completeLesson('one');
    expect(await value(AchievementGoal.firstLesson), 1);

    final puzzle = numbered(0, PuzzleTopic.fork);
    await solve(puzzle, clean: false);
    // Straight away is practice, not recall.
    await solve(puzzle);
    expect(await value(AchievementGoal.comeback), 0);
    now = now.add(const Duration(days: 1));
    await solve(puzzle);
    expect(await value(AchievementGoal.comeback), 1);
    expect(await value(AchievementGoal.weekStreak), 2);
    expect(await value(AchievementGoal.allTopics), 1);
    // A streak that has ended still counts.
    now = now.add(const Duration(days: 9));
    await solve(puzzle);
    expect(await value(AchievementGoal.weekStreak), 2);
  });

  test('key moments keep the best result and count as practice', () async {
    Future<void> answer(String key, {bool right = true, bool shown = false}) =>
        progress.recordMoment(
          key,
          correctFirstTry: right,
          shown: shown,
          duration: const Duration(seconds: 5),
        );
    expect(await progress.watchMoments().first, isEmpty);
    await answer('m/0/20', right: false);
    await answer('m/0/30', right: false, shown: true);
    await answer('m/1/20');
    expect(await progress.watchMoments().first, {
      'm/0/20': false,
      'm/0/30': false,
      'm/1/20': true,
    });
    await answer('m/0/20');
    await answer('m/1/20', right: false);
    expect(await progress.watchMoments().first, {
      'm/0/20': true,
      'm/0/30': false,
      'm/1/20': true,
    });
    final summary = await progress.summary();
    expect((summary.attempts, summary.dayStreak), (5, 1));
    expect(await progress.dueCards(), isEmpty);
    expect(await progress.watchCompletedLessons().first, isEmpty);
  });

  test('notation levels keep the most stars', () async {
    expect(await progress.watchNotationStars().first, isEmpty);
    await progress.completeNotation(NotationLevel.signs, mistakes: 1);
    await progress.completeNotation(NotationLevel.signs, mistakes: 5);
    await progress.completeNotation(NotationLevel.write, mistakes: 0);
    expect(await progress.watchNotationStars().first, {
      NotationLevel.signs: 2,
      NotationLevel.write: 3,
    });
  });

  test('a Woodpecker set is repeated round after round', () async {
    expect(await progress.woodpecker(catalogue), isNull);
    await progress.startWoodpecker(
      catalogue,
      level: WoodpeckerLevel.easy,
      size: 50,
      random: Random(1),
    );
    var state = (await progress.woodpecker(catalogue))!;
    // Two topics with twelve puzzles below 1000 each.
    expect(state.remaining, hasLength(24));
    final first = state.remaining.first;
    for (final id in state.remaining) {
      await progress.recordWoodpecker(
        state,
        id,
        correct: id != first,
        time: const Duration(seconds: 20),
      );
    }
    // A second try in the same round changes nothing.
    await progress.recordWoodpecker(
      state,
      first,
      correct: true,
      time: Duration.zero,
    );
    state = (await progress.woodpecker(catalogue))!;
    expect((state.current.finished, state.current.correct), (true, 23));

    now = now.add(const Duration(days: 1));
    await progress.nextWoodpeckerRound(state);
    state = (await progress.woodpecker(catalogue))!;
    expect((state.current.number, state.current.done), (2, 0));
    expect(state.remaining, hasLength(24));
    expect(state.previous(first)!.correct, isFalse);
    // An unfinished round cannot be skipped.
    await progress.nextWoodpeckerRound(state);
    expect((await progress.woodpecker(catalogue))!.rounds, hasLength(2));

    // It has its own schedule, so the daily puzzles stay as they were.
    now = now.subtract(const Duration(days: 1));
    expect(await progress.doneToday(), 0);
    expect(await progress.dueCards(), isEmpty);
    expect((await progress.summary()).dayStreak, 1);
    await progress.stopWoodpecker();
    expect(await progress.woodpecker(catalogue), isNull);
  });
}
