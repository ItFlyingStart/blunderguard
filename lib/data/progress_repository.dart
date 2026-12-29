import 'dart:math' show Random, max;

import 'package:drift/drift.dart';

import '../domain/achievement.dart';
import '../domain/coach.dart';
import '../domain/notation.dart';
import '../domain/puzzle.dart';
import '../domain/scheduler.dart';
import '../domain/skill.dart';
import '../domain/training_rating.dart';
import '../domain/woodpecker.dart';
import 'catalogue.dart';
import 'database.dart';
import 'game_repository.dart';

/// Exercises that make up a normal day.
const dailyGoal = 10;

/// Reviews offered in one go, so a long break does not end in a wall of work.
const maxReviewsPerSession = 20;

class ProgressSummary {
  const ProgressSummary({
    required this.attempts,
    required this.unaided,
    required this.cards,
    required this.mastered,
    required this.dayStreak,
    required this.trainingRating,
  });

  final int attempts;
  final int unaided;
  final int cards;
  final int mastered;
  final int dayStreak;
  final int trainingRating;
}

class ProgressRepository {
  ProgressRepository(this._db, this._now) : _games = GameRepository(_db, _now);

  final AppDatabase _db;
  final GameRepository _games;
  final DateTime Function() _now;

  static const _puzzlePrefix = 'puzzle:';
  static const _mistakePrefix = 'mistake:';
  static const _lessonPrefix = 'lesson:';
  static const _momentPrefix = 'champion:';
  static const _notationPrefix = 'notation:';
  static const _woodpeckerPrefix = 'woodpecker:';
  static const _trainerPrefix = 'trainer:';

  /// Null if the card's puzzle or game no longer exists.
  Future<Puzzle?> puzzleFor(String cardId, Catalogue catalogue) async {
    if (cardId.startsWith(_puzzlePrefix)) {
      return catalogue.puzzle(cardId.substring(_puzzlePrefix.length));
    }
    final mistake = cardId.startsWith(_mistakePrefix)
        ? int.tryParse(cardId.substring(_mistakePrefix.length))
        : null;
    return mistake == null ? null : _games.mistakePuzzle(mistake);
  }

  /// Saves an attempt and moves the card's review date, or does neither.
  Future<ReviewState> record({
    required String cardId,
    required bool correctFirstTry,
    required int hintsUsed,
    required Duration duration,
    int? puzzleRating,
    int? wrongMove,
  }) => _db.transaction(() async {
    final now = _now();
    final previous = await review(cardId);
    final unaided = correctFirstTry && hintsUsed == 0;
    await _db
        .into(_db.attempts)
        .insert(
          AttemptsCompanion.insert(
            cardId: cardId,
            attemptedAt: now,
            correctFirstTry: correctFirstTry,
            hintsUsed: Value(hintsUsed),
            durationMs: duration.inMilliseconds,
            scheduled: previous?.isDue(now) ?? true,
            wrongMove: Value(wrongMove),
          ),
        );
    if (previous == null && puzzleRating != null) {
      await _setTrainingRating(
        updateTrainingRating(
          await trainingRating(),
          puzzleRating,
          won: unaided,
        ),
      );
    }
    final next = reviewAfter(previous, unaided: unaided, now: now);
    await _db
        .into(_db.reviews)
        .insertOnConflictUpdate(
          ReviewsCompanion.insert(
            cardId: cardId,
            dueAt: next.dueAt,
            lastReviewedAt: next.lastReviewedAt,
            intervalDays: next.intervalDays,
            streak: next.streak,
          ),
        );
    return next;
  });

  Future<ReviewState?> review(String cardId) async {
    final row = await (_db.select(
      _db.reviews,
    )..where((r) => r.cardId.equals(cardId))).getSingleOrNull();
    return row == null ? null : _toState(row);
  }

  static ReviewState _toState(Review row) => ReviewState(
    streak: row.streak,
    intervalDays: row.intervalDays,
    lastReviewedAt: row.lastReviewedAt,
    dueAt: row.dueAt,
  );

  /// Cards to review now, longest overdue first.
  Future<List<String>> dueCards() async {
    final now = _now();
    final rows = await (_db.select(
      _db.reviews,
    )..orderBy([(r) => OrderingTerm(expression: r.dueAt)])).get();
    return [
      for (final row in rows)
        if (_toState(row).isDue(now)) row.cardId,
    ];
  }

  Future<int> trainingRating() async =>
      int.tryParse(await _db.readSetting(SettingKey.trainingRating) ?? '') ??
      initialTrainingRating;

  /// Uses the player's own idea of their level, until there are results.
  Future<void> startAt(int rating) async {
    final tried =
        await (_db.select(_db.attempts)
              ..where((a) => a.cardId.like('$_puzzlePrefix%'))
              ..limit(1))
            .get();
    if (tried.isNotEmpty) return;
    await _setTrainingRating(rating);
    await _db.setSetting(SettingKey.startRating, '$rating');
  }

  Future<void> _setTrainingRating(int value) =>
      _db.setSetting(SettingKey.trainingRating, '$value');

  /// Exercises finished today, not counting lessons, Woodpecker rounds or the
  /// calculation trainer, which have a schedule of their own.
  Future<int> doneToday() async {
    final now = _now();
    final rows = await _attemptsSince(DateTime(now.year, now.month, now.day));
    return {
      for (final row in rows)
        if (!row.cardId.startsWith(_woodpeckerPrefix) &&
            !row.cardId.startsWith(_trainerPrefix))
          row.cardId,
    }.length;
  }

  Future<List<Attempt>> _attemptsSince(DateTime from) =>
      (_db.select(_db.attempts)..where(
            (a) =>
                a.attemptedAt.isBiggerOrEqualValue(from) &
                a.cardId.like('$_lessonPrefix%').not(),
          ))
          .get();

  Future<Set<String>> seenCards() async =>
      (await _db.select(_db.reviews).map((r) => r.cardId).get()).toSet();

  /// Due reviews first, then new puzzles near the player's level until the
  /// daily goal is met.
  Future<List<Puzzle>> dailyPuzzles(Catalogue catalogue) async {
    final result = <Puzzle>[];
    for (final card in await dueCards()) {
      if (result.length == maxReviewsPerSession) break;
      final puzzle = await puzzleFor(card, catalogue);
      if (puzzle != null) result.add(puzzle);
    }
    final room = dailyGoal - await doneToday() - result.length;
    if (room > 0) {
      result.addAll(await _weightedPuzzles(catalogue, room));
    }
    return result;
  }

  /// How well each pattern is recognised, from spaced attempts and from the
  /// player's own games.
  Future<Map<PuzzleTopic, Skill>> skills(Catalogue catalogue) async {
    final topics = await catalogue.topicsById();
    final results = <(DateTime, PuzzleTopic, bool)>[];
    final attempts = await (_db.select(
      _db.attempts,
    )..where((a) => a.scheduled.equals(true))).get();
    for (final attempt in attempts) {
      if (!attempt.cardId.startsWith(_puzzlePrefix)) continue;
      final topic = topics[attempt.cardId.substring(_puzzlePrefix.length)];
      if (topic == null) continue;
      final unaided = attempt.correctFirstTry && attempt.hintsUsed == 0;
      results.add((attempt.attemptedAt, topic, unaided));
    }
    for (final (mistake, game) in await _games.ownMistakes()) {
      final topic = MistakeReason.topicOf(mistake.category);
      if (topic != null) results.add((game.analysedAt!, topic, false));
    }
    results.sort((a, b) => a.$1.compareTo(b.$1));
    return {
      for (final topic in PuzzleTopic.values)
        topic: Skill.from([
          for (final (_, t, result) in results)
            if (t == topic) result,
        ]),
    };
  }

  /// New puzzles with extra ones for weak patterns.
  Future<List<Puzzle>> _weightedPuzzles(Catalogue catalogue, int count) async {
    final skills = await this.skills(catalogue);
    final result = <Puzzle>[];
    final amounts = <PuzzleTopic, int>{};
    for (final topic in planTopics(skills, count)) {
      amounts.update(topic, (n) => n + 1, ifAbsent: () => 1);
    }
    for (final MapEntry(key: topic, value: amount) in amounts.entries) {
      result.addAll(
        await newPuzzles(catalogue, topics: [topic], count: amount),
      );
    }
    if (result.length < count) {
      // Some topics have run out of unseen puzzles.
      final chosen = {for (final puzzle in result) puzzle.id};
      final others = await newPuzzles(
        catalogue,
        topics: PuzzleTopic.values,
        count: count + result.length,
      );
      result.addAll(
        others.where((p) => !chosen.contains(p.id)).take(count - result.length),
      );
    }
    return result;
  }

  Future<List<Achievement>> achievements(Catalogue catalogue) async {
    final attempts = await (_db.select(
      _db.attempts,
    )..orderBy([(a) => OrderingTerm(expression: a.id)])).get();
    final reviews = await _db.select(_db.reviews).get();
    final topics = await catalogue.topicsById();
    final lessons = <String>{};
    final triedTopics = <PuzzleTopic>{};
    final failed = <String>{};
    final recovered = <String>{};
    final days = <DateTime>{};
    for (final attempt in attempts) {
      final Attempt(:cardId, :attemptedAt) = attempt;
      if (cardId.startsWith(_lessonPrefix)) {
        lessons.add(cardId);
        continue;
      }
      days.add(DateTime(attemptedAt.year, attemptedAt.month, attemptedAt.day));
      if (cardId.startsWith(_puzzlePrefix)) {
        final topic = topics[cardId.substring(_puzzlePrefix.length)];
        if (topic != null) triedTopics.add(topic);
      }
      if (!attempt.correctFirstTry || attempt.hintsUsed > 0) {
        failed.add(cardId);
      } else if (attempt.scheduled && failed.contains(cardId)) {
        recovered.add(cardId);
      }
    }
    final mastered = reviews.where((r) => r.streak >= masteredStreak).length;
    final reviewed = await (_db.select(
      _db.games,
    )..where((g) => g.analysedAt.isNotNull())).get();
    return [
      for (final goal in AchievementGoal.values)
        Achievement(goal, switch (goal) {
          AchievementGoal.firstLesson ||
          AchievementGoal.allLessons => lessons.length,
          AchievementGoal.tenMastered ||
          AchievementGoal.hundredMastered => mastered,
          AchievementGoal.allTopics => triedTopics.length,
          AchievementGoal.ownMistakesFixed =>
            reviews
                .where((r) => r.cardId.startsWith(_mistakePrefix))
                .where((r) => r.streak > 0)
                .length,
          AchievementGoal.comeback => recovered.length,
          AchievementGoal.weekStreak => _longestStreak(days),
          AchievementGoal.gamesReviewed => reviewed.length,
        }),
    ];
  }

  static int _longestStreak(Set<DateTime> days) {
    var longest = 0;
    for (final day in days) {
      var length = 1;
      while (days.contains(DateTime(day.year, day.month, day.day - length))) {
        length++;
      }
      if (length > longest) longest = length;
    }
    return longest;
  }

  /// Unseen puzzles close to the training rating, spread over [topics] with
  /// the least practised ones first.
  Future<List<Puzzle>> newPuzzles(
    Catalogue catalogue, {
    required Iterable<PuzzleTopic> topics,
    required int count,
  }) async {
    final rating = await trainingRating();
    final seen = await seenCards();
    final pools = <PuzzleTopic, List<Puzzle>>{};
    final practised = <PuzzleTopic, int>{};
    for (final topic in topics) {
      final all = await catalogue.byTopic(topic);
      final fresh = all.where((p) => !seen.contains(p.cardId)).toList()
        ..sort(
          (a, b) =>
              (a.rating - rating).abs().compareTo((b.rating - rating).abs()),
        );
      pools[topic] = fresh;
      practised[topic] = all.length - fresh.length;
    }
    final order = topics.toList()
      ..sort((a, b) {
        final byPractice = practised[a]!.compareTo(practised[b]!);
        return byPractice != 0 ? byPractice : a.index.compareTo(b.index);
      });
    final result = <Puzzle>[];
    for (var round = 0; result.length < count; round++) {
      final before = result.length;
      for (final topic in order) {
        if (result.length < count && round < pools[topic]!.length) {
          result.add(pools[topic]![round]);
        }
      }
      if (result.length == before) break;
    }
    return result;
  }

  /// Unseen puzzles of [moves] moves, closest to the training rating first.
  Future<List<Puzzle>> calculationPuzzles(
    Catalogue catalogue, {
    required int moves,
    required int count,
  }) async {
    final rating = await trainingRating();
    final seen = await seenCards();
    final fresh =
        (await catalogue.byLength(moves))
            .where((p) => !seen.contains(p.cardId))
            .toList()
          ..sort(
            (a, b) =>
                (a.rating - rating).abs().compareTo((b.rating - rating).abs()),
          );
    return fresh.take(count).toList();
  }

  Future<void> completeLesson(String id) => _db
      .into(_db.attempts)
      .insert(
        AttemptsCompanion.insert(
          cardId: '$_lessonPrefix$id',
          attemptedAt: _now(),
          correctFirstTry: true,
          durationMs: 0,
          scheduled: false,
        ),
      );

  Stream<Set<String>> watchCompletedLessons() =>
      (_db.select(
        _db.attempts,
      )..where((a) => a.cardId.like('$_lessonPrefix%'))).watch().map(
        (rows) => {
          for (final row in rows) row.cardId.substring(_lessonPrefix.length),
        },
      );

  /// Saves the answer to a key moment of a title game. These do not come back
  /// as reviews.
  Future<void> recordMoment(
    String key, {
    required bool correctFirstTry,
    required bool shown,
    required Duration duration,
  }) => _db
      .into(_db.attempts)
      .insert(
        AttemptsCompanion.insert(
          cardId: '$_momentPrefix$key',
          attemptedAt: _now(),
          correctFirstTry: correctFirstTry,
          hintsUsed: Value(shown ? 1 : 0),
          durationMs: duration.inMilliseconds,
          scheduled: false,
        ),
      );

  /// The key moments tried so far, and whether the player ever found the move
  /// without help.
  Stream<Map<String, bool>> watchMoments() =>
      (_db.select(
        _db.attempts,
      )..where((a) => a.cardId.like('$_momentPrefix%'))).watch().map((rows) {
        final found = <String, bool>{};
        for (final row in rows) {
          final unaided = row.correctFirstTry && row.hintsUsed == 0;
          found.update(
            row.cardId.substring(_momentPrefix.length),
            (before) => before || unaided,
            ifAbsent: () => unaided,
          );
        }
        return found;
      });

  Future<void> completeNotation(NotationLevel level, {required int mistakes}) =>
      _db
          .into(_db.attempts)
          .insert(
            AttemptsCompanion.insert(
              cardId: '$_notationPrefix${level.name}',
              attemptedAt: _now(),
              correctFirstTry: mistakes == 0,
              hintsUsed: Value(mistakes),
              durationMs: 0,
              scheduled: false,
            ),
          );

  /// The most stars earned for each finished level.
  Stream<Map<NotationLevel, int>> watchNotationStars() =>
      (_db.select(
        _db.attempts,
      )..where((a) => a.cardId.like('$_notationPrefix%'))).watch().map((rows) {
        final stars = <NotationLevel, int>{};
        for (final row in rows) {
          final name = row.cardId.substring(_notationPrefix.length);
          final level = NotationLevel.values.asNameMap()[name];
          if (level == null) continue;
          stars[level] = max(stars[level] ?? 0, starsFor(row.hintsUsed));
        }
        return stars;
      });

  /// Chooses a new set and starts its first round, replacing any set before.
  Future<void> startWoodpecker(
    Catalogue catalogue, {
    required WoodpeckerLevel level,
    required int size,
    required Random random,
  }) async {
    final puzzles = woodpeckerSet(
      {
        for (final topic in PuzzleTopic.values)
          topic: await catalogue.byTopic(
            topic,
            minRating: level.minRating,
            maxRating: level.maxRating - 1,
          ),
      },
      size,
      random,
    );
    if (puzzles.isEmpty) return;
    final now = _now();
    await _saveWoodpecker(
      WoodpeckerPlan(
        id: now.millisecondsSinceEpoch,
        puzzles: [for (final puzzle in puzzles) puzzle.id],
        days: woodpeckerDays[size]!,
        starts: [now],
      ),
    );
  }

  Future<void> nextWoodpeckerRound(WoodpeckerProgress progress) async {
    if (!progress.current.finished || progress.complete) return;
    await _saveWoodpecker(progress.plan.nextRound(_now()));
  }

  Future<void> stopWoodpecker() => _saveWoodpecker(null);

  Future<void> _saveWoodpecker(WoodpeckerPlan? plan) =>
      _db.setSetting(SettingKey.woodpecker, plan?.toJson());

  Future<void> recordWoodpecker(
    WoodpeckerProgress progress,
    String puzzle, {
    required bool correct,
    required Duration time,
  }) => _db
      .into(_db.attempts)
      .insert(
        AttemptsCompanion.insert(
          cardId:
              '${_woodpeckerCards(progress.plan)}'
              '${progress.current.number}/$puzzle',
          attemptedAt: _now(),
          correctFirstTry: correct,
          durationMs: time.inMilliseconds,
          scheduled: false,
        ),
      );

  static String _woodpeckerCards(WoodpeckerPlan plan) =>
      '$_woodpeckerPrefix${plan.id}/';

  /// The current set, or null when none was started.
  Future<WoodpeckerProgress?> woodpecker(Catalogue catalogue) async {
    final text = await _db.readSetting(SettingKey.woodpecker);
    final saved = text == null ? null : WoodpeckerPlan.tryParse(text);
    if (saved == null) return null;
    final plan = saved.keeping((await catalogue.topicsById()).containsKey);
    if (plan.puzzles.isEmpty) return null;
    final prefix = _woodpeckerCards(plan);
    final rows =
        await (_db.select(_db.attempts)
              ..where((a) => a.cardId.like('$prefix%'))
              ..orderBy([(a) => OrderingTerm(expression: a.id)]))
            .get();
    final results = <(int, String), WoodpeckerResult>{};
    for (final row in rows) {
      final [round, puzzle] = row.cardId.substring(prefix.length).split('/');
      // Only the first try in a round counts.
      results.putIfAbsent(
        (int.parse(round), puzzle),
        () => (
          correct: row.correctFirstTry,
          time: Duration(milliseconds: row.durationMs),
        ),
      );
    }
    return WoodpeckerProgress(plan, results);
  }

  /// Emits whenever [woodpecker] may have changed.
  Stream<void> watchWoodpecker() => _db.tableUpdates(
    TableUpdateQuery.onAllTables([_db.attempts, _db.settings]),
  );

  /// Emits whenever something that [skills] or [achievements] use changes.
  Stream<void> watchChanges() => _db.tableUpdates(
    TableUpdateQuery.onAllTables([
      _db.attempts,
      _db.reviews,
      _db.mistakes,
      _db.games,
    ]),
  );

  Future<ProgressSummary> summary() async {
    final attempts = await _attemptsSince(DateTime(1970));
    final reviews = await _db.select(_db.reviews).get();
    return ProgressSummary(
      attempts: attempts.length,
      unaided: attempts
          .where((a) => a.correctFirstTry && a.hintsUsed == 0)
          .length,
      cards: reviews.length,
      mastered: reviews.where((r) => r.streak >= masteredStreak).length,
      dayStreak: _dayStreak(attempts),
      trainingRating: await trainingRating(),
    );
  }

  /// Days in a row with practice, ending today or yesterday.
  int _dayStreak(List<Attempt> attempts) {
    final days = {
      for (final a in attempts)
        DateTime(a.attemptedAt.year, a.attemptedAt.month, a.attemptedAt.day),
    };
    final now = _now();
    var offset = 0;
    DateTime day() => DateTime(now.year, now.month, now.day - offset);
    if (!days.contains(day())) offset = 1;
    var streak = 0;
    while (days.contains(day())) {
      streak++;
      offset++;
    }
    return streak;
  }
}
