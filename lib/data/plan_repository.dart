import 'package:drift/drift.dart';

import '../domain/notation.dart';
import '../domain/puzzle.dart';
import '../domain/training_plan.dart';
import 'catalogue.dart';
import 'database.dart';
import 'progress_repository.dart';

/// The training plan and how today's part of it is going.
class PlanProgress {
  const PlanProgress({
    required this.plan,
    required this.work,
    required this.rating,
    required this.now,
  });

  final TrainingPlan plan;
  final DayWork work;
  final int rating;
  final DateTime now;

  /// Today's steps, or none on a day without a session.
  List<PlanStep> get steps => plan.hasStepsFor(now) ? plan.steps : const [];
}

class PlanRepository {
  PlanRepository(this._db, this._progress, this._now);

  final AppDatabase _db;
  final ProgressRepository _progress;
  final DateTime Function() _now;

  Future<void> _save(TrainingPlan? plan) =>
      _db.setSetting(SettingKey.plan, plan?.toJson());

  /// Null when the player has no plan. Makes today's steps when it is time,
  /// and writes down when they are all finished.
  Future<PlanProgress?> today(Catalogue catalogue, int lessons) async {
    var plan = TrainingPlan.tryParse(await _db.readSetting(SettingKey.plan));
    if (plan == null) return null;
    final now = _now();
    if (plan.wantsSteps(now)) {
      plan = plan.withSteps(await player(catalogue, lessons), now);
      await _save(plan);
    }
    final work = await _work(catalogue, now);
    if (plan.hasStepsFor(now) &&
        plan.status(now, now) != PlanDay.done &&
        plan.steps.every(work.finished)) {
      plan = plan.finishedToday(now);
      await _save(plan);
    }
    return PlanProgress(
      plan: plan,
      work: work,
      rating: await _progress.trainingRating(),
      now: now,
    );
  }

  Future<void> start(PlanChoices choices) async {
    final now = _now();
    await _save(
      TrainingPlan(
        choices: choices,
        start: DateTime(now.year, now.month, now.day),
        startRating: await _progress.trainingRating(),
      ),
    );
  }

  Future<void> stop() => _save(null);

  /// A session on a day that was meant for rest.
  Future<void> trainToday(Catalogue catalogue, int lessons) async {
    final plan = TrainingPlan.tryParse(await _db.readSetting(SettingKey.plan));
    if (plan == null || plan.hasStepsFor(_now())) return;
    await _save(plan.withSteps(await player(catalogue, lessons), _now()));
  }

  Future<PlayerState> player(Catalogue catalogue, int lessons) async {
    final finished = {
      for (final row
          in await (_db.select(_db.attempts)..where(
                (a) => a.cardId.like('lesson:%') | a.cardId.like('notation:%'),
              ))
              .get())
        row.cardId,
    };
    int count(String kind) =>
        finished.where((card) => card.startsWith('$kind:')).length;
    final game = await (_db.select(_db.games)..limit(1)).getSingleOrNull();
    return PlayerState(
      rating: await _progress.trainingRating(),
      skills: await _progress.skills(catalogue),
      lessonsLeft: lessons - count('lesson'),
      notationLeft: count('notation') < NotationLevel.values.length,
      hasGames: game != null,
    );
  }

  Future<DayWork> _work(Catalogue catalogue, DateTime now) async {
    final from = DateTime(now.year, now.month, now.day);
    final to = DateTime(now.year, now.month, now.day + 1);
    final rows =
        await (_db.select(_db.attempts)..where(
              (a) =>
                  a.attemptedAt.isBiggerOrEqualValue(from) &
                  a.attemptedAt.isSmallerThanValue(to),
            ))
            .get();
    final cards = {for (final row in rows) row.cardId};
    int count(String kind) =>
        cards.where((card) => card.startsWith('$kind:')).length;
    final topics = <PuzzleTopic, int>{};
    final lengths = <int>[];
    for (final card in cards.where((card) => card.startsWith('puzzle:'))) {
      final puzzle = await _progress.puzzleFor(card, catalogue);
      if (puzzle == null) continue;
      lengths.add(puzzle.moves.length ~/ 2);
      if (puzzle.topic case final topic?) {
        topics.update(topic, (n) => n + 1, ifAbsent: () => 1);
      }
    }
    final games =
        await (_db.select(_db.games)..where(
              (g) => g.addedAt.isBiggerOrEqualValue(from) & g.playedInApp,
            ))
            .get();
    final analysed = await (_db.select(
      _db.games,
    )..where((g) => g.analysedAt.isBiggerOrEqualValue(from))).get();
    return DayWork(
      dailyFinished: (await _progress.dailyPuzzles(catalogue)).isEmpty,
      topics: topics,
      lengths: lengths,
      lessons: count('lesson'),
      notation: count('notation'),
      woodpecker: count('woodpecker'),
      moments: count('champion'),
      games: games.length,
      reviews: analysed.length + count('mistake'),
    );
  }
}
