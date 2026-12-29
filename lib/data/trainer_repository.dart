import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';

import '../domain/trainer_lesson.dart';
import '../domain/trainer_progress.dart';
import 'catalogue.dart';
import 'database.dart';

/// What to train. Sessions with the same content are equal.
sealed class TrainerSession {
  const TrainerSession();
}

/// The normal mix for today.
class DailySession extends TrainerSession {
  const DailySession();
}

class StageSession extends TrainerSession {
  const StageSession(this.stage);
  final TrainerStage stage;

  @override
  bool operator ==(Object other) =>
      other is StageSession && other.stage == stage;
  @override
  int get hashCode => stage.hashCode;
}

class EndgameSession extends TrainerSession {
  const EndgameSession(this.type);
  final TrainerType type;

  @override
  bool operator ==(Object other) =>
      other is EndgameSession && other.type == type;
  @override
  int get hashCode => type.hashCode;
}

/// Puzzles from real games in which the player has to find [moves] moves.
class RealGames extends TrainerSession {
  const RealGames(this.moves);
  final int moves;

  @override
  bool operator ==(Object other) => other is RealGames && other.moves == moves;
  @override
  int get hashCode => moves.hashCode;
}

class TrainerRepository {
  TrainerRepository(this._db, this._now);

  final AppDatabase _db;
  final DateTime Function() _now;

  static const _prefix = 'trainer:';

  /// Endgames take longer than other lessons.
  static const _endgamesInSession = 3;

  Future<TrainerProgress> progress(Catalogue catalogue) async =>
      _progress(await catalogue.trainerEntries());

  Future<TrainerProgress> _progress(List<TrainerEntry> entries) async {
    final byId = {for (final entry in entries) entry.id: entry};
    final rows =
        await (_db.select(_db.attempts)
              ..where((a) => a.cardId.like('$_prefix%'))
              ..orderBy([(a) => OrderingTerm(expression: a.id)]))
            .get();
    final start = await _db.readSetting(SettingKey.trainerStart);
    return TrainerProgress(
      [
        for (final row in rows)
          if (byId[row.cardId.substring(_prefix.length)] case final entry?)
            TrainerResult(
              lesson: entry,
              at: row.attemptedAt,
              right: row.correctFirstTry,
              hint: row.hintsUsed > 0,
            ),
      ],
      start: TrainerStage.path.asNameMap()[start] ?? TrainerStage.crawl,
      reported: await _reported(),
    );
  }

  /// [session] is not for [RealGames], which are puzzles.
  Future<List<TrainerLesson>> lessons(
    Catalogue catalogue,
    TrainerSession session,
    Random random,
  ) async {
    final entries = await catalogue.trainerEntries();
    final picker = TrainerPicker(await _progress(entries), entries, random);
    return catalogue.trainer(switch (session) {
      DailySession() => picker.session(_now()),
      StageSession(:final stage) => picker.ofStage(stage, trainerSessionSize),
      EndgameSession(:final type) => picker.ofType(type, _endgamesInSession),
      RealGames() => throw ArgumentError.value(session),
    });
  }

  Future<void> record(
    String lesson, {
    required bool right,
    required bool hint,
    required Duration duration,
    int? wrongMove,
  }) => _db
      .into(_db.attempts)
      .insert(
        AttemptsCompanion.insert(
          cardId: '$_prefix$lesson',
          attemptedAt: _now(),
          correctFirstTry: right,
          hintsUsed: Value(hint ? 1 : 0),
          durationMs: duration.inMilliseconds,
          scheduled: false,
          wrongMove: Value(wrongMove),
        ),
      );

  /// Opens all stages up to [stage], for players who can do the others.
  Future<void> startAt(TrainerStage stage) =>
      _db.setSetting(SettingKey.trainerStart, stage.name);

  Future<Set<String>> _reported() async {
    final text = await _db.readSetting(SettingKey.trainerReported);
    try {
      return (jsonDecode(text ?? '[]') as List<dynamic>).cast<String>().toSet();
    } on Object {
      return const {};
    }
  }

  /// Keeps a strange lesson away from now on.
  Future<void> report(String lesson) => _db.transaction(
    () async => _db.setSetting(
      SettingKey.trainerReported,
      jsonEncode([
        ...{...await _reported(), lesson},
      ]),
    ),
  );

  Future<void> clearReports() =>
      _db.setSetting(SettingKey.trainerReported, null);

  /// Emits whenever [progress] may have changed.
  Stream<void> watchChanges() => _db.tableUpdates(
    TableUpdateQuery.onAllTables([_db.attempts, _db.settings]),
  );
}
