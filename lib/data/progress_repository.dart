import 'package:drift/drift.dart';

import '../domain/puzzle.dart';
import '../domain/scheduler.dart';
import '../domain/training_rating.dart';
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

  Future<void> _setTrainingRating(int value) =>
      _db.setSetting(SettingKey.trainingRating, '$value');

  /// Exercises finished today, not counting lessons.
  Future<int> doneToday() async {
    final now = _now();
    final rows = await _attemptsSince(DateTime(now.year, now.month, now.day));
    return rows.map((a) => a.cardId).toSet().length;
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
      result.addAll(
        await newPuzzles(catalogue, topics: PuzzleTopic.values, count: room),
      );
    }
    return result;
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

  /// Emits whenever something is practised.
  Stream<void> watchChanges() => _db.tableUpdates(
    TableUpdateQuery.onAllTables([_db.attempts, _db.reviews]),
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
