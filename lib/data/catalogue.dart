import 'dart:convert';

import 'package:drift/drift.dart';

import '../domain/puzzle.dart';
import '../domain/trainer_lesson.dart';

part 'catalogue.g.dart';

@DataClassName('PuzzleRecord')
@TableIndex(name: 'puzzles_by_topic', columns: {#topic, #rating})
class Puzzles extends Table {
  TextColumn get id => text()();
  TextColumn get topic => textEnum<PuzzleTopic>()();
  TextColumn get setupFen => text()();

  /// Space-separated, as in the Lichess database.
  TextColumn get moves => text()();
  IntColumn get rating => integer()();
  TextColumn get themes => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('TrainerRecord')
class TrainerLessons extends Table {
  TextColumn get id => text()();
  TextColumn get stage => textEnum<TrainerStage>()();
  TextColumn get type => textEnum<TrainerType>()();
  IntColumn get difficulty => integer()();

  /// The rest of the lesson as JSON; see [TrainerLesson.fromJson].
  TextColumn get content => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// The bundled puzzles and trainer lessons. The app only reads it;
/// tool/content/build_catalogue.dart writes it. A new build replaces the whole
/// file, so it needs no migrations.
@DriftDatabase(tables: [Puzzles, TrainerLessons])
class Catalogue extends _$Catalogue {
  Catalogue(super.e);

  @override
  int get schemaVersion => 1;

  Future<Puzzle?> puzzle(String id) async {
    final row = await (select(
      puzzles,
    )..where((p) => p.id.equals(id))).getSingleOrNull();
    return row == null ? null : _toPuzzle(row);
  }

  /// Puzzles on [topic] rated from [minRating] up to [maxRating], easiest first.
  Future<List<Puzzle>> byTopic(
    PuzzleTopic topic, {
    int minRating = 0,
    int maxRating = 4000,
    int? limit,
  }) async {
    final query = select(puzzles)
      ..where(
        (p) =>
            p.topic.equalsValue(topic) &
            p.rating.isBetweenValues(minRating, maxRating),
      )
      ..orderBy([
        (p) => OrderingTerm(expression: p.rating),
        (p) => OrderingTerm(expression: p.id),
      ]);
    if (limit != null) query.limit(limit);
    return (await query.get()).map(_toPuzzle).toList();
  }

  /// Puzzles in which the player has to find [moves] moves.
  Future<List<Puzzle>> byLength(int moves) async {
    final spaces = CustomExpression<int>(
      "length(moves) - length(replace(moves, ' ', ''))",
    );
    final query = select(puzzles)
      ..where((p) => spaces.equals(2 * moves - 1))
      ..orderBy([(p) => OrderingTerm(expression: p.id)]);
    return (await query.get()).map(_toPuzzle).toList();
  }

  Future<Map<String, PuzzleTopic>> topicsById() async {
    final query = selectOnly(puzzles)..addColumns([puzzles.id, puzzles.topic]);
    return {
      for (final row in await query.get())
        row.read(puzzles.id)!: row.readWithConverter(puzzles.topic)!,
    };
  }

  Future<Map<String, int>> ratingsById() async {
    final query = selectOnly(puzzles)..addColumns([puzzles.id, puzzles.rating]);
    return {
      for (final row in await query.get())
        row.read(puzzles.id)!: row.read(puzzles.rating)!,
    };
  }

  Future<Map<PuzzleTopic, int>> countByTopic() async {
    final count = countAll();
    final query = selectOnly(puzzles)
      ..addColumns([puzzles.topic, count])
      ..groupBy([puzzles.topic]);
    return {
      for (final row in await query.get())
        row.readWithConverter(puzzles.topic)!: row.read(count)!,
    };
  }

  /// What there is to choose from in the calculation trainer.
  Future<List<TrainerEntry>> trainerEntries() async {
    final t = trainerLessons;
    final query = selectOnly(t)
      ..addColumns([t.id, t.stage, t.type, t.difficulty])
      ..orderBy([OrderingTerm(expression: t.id)]);
    return [
      for (final row in await query.get())
        (
          id: row.read(t.id)!,
          stage: row.readWithConverter(t.stage)!,
          type: row.readWithConverter(t.type)!,
          difficulty: row.read(t.difficulty)!,
        ),
    ];
  }

  /// The lessons called [ids], in that order.
  Future<List<TrainerLesson>> trainer(List<String> ids) async {
    final rows = await (select(
      trainerLessons,
    )..where((t) => t.id.isIn(ids))).get();
    final found = {for (final row in rows) row.id: row};
    return [
      for (final id in ids)
        if (found[id] case final row?)
          TrainerLesson.fromJson((
            id: row.id,
            stage: row.stage,
            type: row.type,
            difficulty: row.difficulty,
          ), jsonDecode(row.content) as Map<String, dynamic>),
    ];
  }

  static Puzzle _toPuzzle(PuzzleRecord row) => Puzzle(
    id: row.id,
    topic: row.topic,
    setupFen: row.setupFen,
    moves: row.moves.split(' '),
    rating: row.rating,
    themes: row.themes.split(' '),
  );
}
