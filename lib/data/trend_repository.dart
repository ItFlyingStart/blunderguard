import 'package:drift/drift.dart';

import '../domain/game_review.dart';
import '../domain/training_plan.dart';
import '../domain/training_rating.dart';
import '../domain/trend.dart';
import 'catalogue.dart';
import 'database.dart';
import 'game_repository.dart';
import 'progress_repository.dart';

/// Works out from saved results whether the player gets better.
class TrendRepository {
  TrendRepository(this._db, this._progress, this._games);

  final AppDatabase _db;
  final ProgressRepository _progress;
  final GameRepository _games;

  Future<List<Trend>> trends(Catalogue catalogue) async {
    final attempts =
        await (_db.select(_db.attempts)
              ..where(
                (a) => a.cardId.like('puzzle:%') | a.cardId.like('mistake:%'),
              )
              ..orderBy([(a) => OrderingTerm(expression: a.id)]))
            .get();
    final fresh = <Attempt>[];
    final recalled = <Attempt>[];
    final seen = <String>{};
    for (final attempt in attempts) {
      if (seen.add(attempt.cardId)) {
        fresh.add(attempt);
      } else if (attempt.scheduled) {
        recalled.add(attempt);
      }
    }
    return [
      Trend.of(Measure.games, await _mistakes()),
      Trend.of(Measure.puzzles, await _levels(fresh, catalogue)),
      Trend.of(Measure.memory, [
        for (final attempt in recalled)
          (
            day: attempt.attemptedAt,
            value: _unaided(attempt) ? 1 : 0,
            amount: 1,
          ),
      ]),
    ];
  }

  static bool _unaided(Attempt attempt) =>
      attempt.correctFirstTry && attempt.hintsUsed == 0;

  /// The training level after each new puzzle. Only the first and the latest
  /// level are stored, so the ones between are worked out again.
  Future<List<Result>> _levels(List<Attempt> fresh, Catalogue catalogue) async {
    final ratings = await catalogue.ratingsById();
    final puzzles = [
      for (final attempt in fresh)
        if (ratings[attempt.cardId.replaceFirst('puzzle:', '')]
            case final rating?)
          (attempt, rating),
    ];
    List<int> replay(int level) => [
      for (final (attempt, rating) in puzzles)
        level = updateTrainingRating(level, rating, won: _unaided(attempt)),
    ];
    if (puzzles.isEmpty) return const [];
    // Plans from before the level at the start was saved: see which one fits.
    final now = await _progress.trainingRating();
    final start =
        int.tryParse(await _db.readSetting(SettingKey.startRating) ?? '') ??
        [
          initialTrainingRating,
          for (final level in PlanLevel.values) level.rating,
        ].firstWhere(
          (level) => replay(level).last == now,
          orElse: () => initialTrainingRating,
        );
    return [
      for (final (i, level) in replay(start).indexed)
        (day: puzzles[i].$1.attemptedAt, value: level.toDouble(), amount: 1),
    ];
  }

  /// The player's serious mistakes and moves in each analysed game.
  Future<List<Result>> _mistakes() async {
    final last = _db.evaluations.ply.max();
    final lengths = _db.selectOnly(_db.evaluations)
      ..addColumns([_db.evaluations.gameId, last])
      ..groupBy([_db.evaluations.gameId]);
    final plies = {
      for (final row in await lengths.get())
        row.read(_db.evaluations.gameId)!: row.read(last)!,
    };
    final mistakes = <int, int>{};
    for (final (mistake, game) in await _games.ownMistakes()) {
      if (mistake.winChanceLoss < Severity.mistake.minimumLoss) continue;
      mistakes.update(game.id, (n) => n + 1, ifAbsent: () => 1);
    }
    final games = await (_db.select(
      _db.games,
    )..where((g) => g.analysedAt.isNotNull() & g.playerSide.isNotNull())).get();
    DateTime day(Game game) => game.playedAt ?? game.addedAt;
    games.sort((a, b) {
      final byDay = day(a).compareTo(day(b));
      return byDay != 0 ? byDay : a.id.compareTo(b.id);
    });
    return [
      for (final game in games)
        if ((plies[game.id] ?? 0) + (game.playerSide == 'white' ? 1 : 0)
            case final moves when moves > 1)
          (
            day: day(game),
            value: (mistakes[game.id] ?? 0).toDouble(),
            amount: (moves ~/ 2).toDouble(),
          ),
    ];
  }
}
