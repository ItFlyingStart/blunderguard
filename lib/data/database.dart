import 'package:drift/drift.dart';

import 'database.steps.dart';

part 'database.g.dart';

/// One try at a puzzle, a mistake from the player's own games, a lesson, a
/// key moment of a title game, a level of the notation course, a puzzle in a
/// Woodpecker round or a lesson of the calculation trainer.
class Attempts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get cardId => text()();
  DateTimeColumn get attemptedAt => dateTime()();
  BoolColumn get correctFirstTry => boolean()();
  IntColumn get hintsUsed => integer().withDefault(const Constant(0))();
  IntColumn get durationMs => integer()();

  /// Whether the card was due, as opposed to extra practice.
  BoolColumn get scheduled => boolean()();

  /// Which of the player's own moves went wrong first, counting from 0. Null
  /// when none did, or when the exercise has no moves.
  IntColumn get wrongMove => integer().nullable()();
}

/// The memory schedule for one card.
class Reviews extends Table {
  /// `puzzle:<id>` or `mistake:<id>`.
  TextColumn get cardId => text()();
  DateTimeColumn get dueAt => dateTime()();
  DateTimeColumn get lastReviewedAt => dateTime()();
  IntColumn get intervalDays => integer()();
  IntColumn get streak => integer()();

  @override
  Set<Column> get primaryKey => {cardId};
}

class Games extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get pgn => text()();
  DateTimeColumn get addedAt => dateTime()();
  DateTimeColumn get playedAt => dateTime().nullable()();

  /// True for games played in the app, false for imported ones.
  BoolColumn get playedInApp => boolean()();

  /// `white` or `black`. Null when the player is unknown.
  TextColumn get playerSide => text().nullable()();
  DateTimeColumn get analysedAt => dateTime().nullable()();
}

/// The engine's opinion of each position in a game, so that an interrupted
/// analysis can continue where it stopped.
class Evaluations extends Table {
  IntColumn get gameId =>
      integer().references(Games, #id, onDelete: KeyAction.cascade)();
  IntColumn get ply => integer()();

  /// For the side to move, like [mateIn]. One of the two is set.
  IntColumn get centipawns => integer().nullable()();
  IntColumn get mateIn => integer().nullable()();

  /// Space-separated best line.
  TextColumn get line => text()();

  @override
  Set<Column> get primaryKey => {gameId, ply};
}

class Mistakes extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get gameId =>
      integer().references(Games, #id, onDelete: KeyAction.cascade)();
  IntColumn get ply => integer()();

  /// The position before the mistake.
  TextColumn get fen => text()();
  TextColumn get playedMove => text()();
  TextColumn get bestMove => text()();

  /// Space-separated moves that are about as good, including [bestMove].
  TextColumn get acceptable => text().withDefault(const Constant(''))();

  /// Loss of winning chances, from 0 to 1.
  RealColumn get winChanceLoss => real()();

  /// See `MistakeReason.category`. Null when no reason could be proved.
  TextColumn get category => text().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {gameId, ply},
  ];
}

class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

enum SettingKey {
  language,
  trainingRating,
  startRating,
  currentGame,
  playerName,
  woodpecker,
  board3d,
  boardMotion,
  boardLook,
  training3d,
  sound,
  plan,
  tour,
  dayTime,
  livingWorld,
  trainerStart,
  trainerReported,
}

@DriftDatabase(
  tables: [Attempts, Reviews, Games, Evaluations, Mistakes, Settings],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// After changing a table, raise this, run `dart run drift_dev
  /// make-migrations` and add the upgrade step.
  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: stepByStep(
      from1To2: (m, schema) async {
        await m.addColumn(schema.games, schema.games.playerSide);
        await m.addColumn(schema.games, schema.games.analysedAt);
        await m.createTable(schema.evaluations);
        await m.addColumn(schema.mistakes, schema.mistakes.acceptable);
        // Skill scores are worked out from the attempts instead.
        await m.deleteTable('skills');
      },
      from2To3: (m, schema) async {
        await m.addColumn(schema.attempts, schema.attempts.wrongMove);
      },
    ),
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  Stream<String?> watchSetting(SettingKey key) =>
      (select(settings)..where((s) => s.key.equals(key.name)))
          .watchSingleOrNull()
          .map((s) => s?.value);

  Future<String?> readSetting(SettingKey key) async => (await (select(
    settings,
  )..where((s) => s.key.equals(key.name))).getSingleOrNull())?.value;

  /// Stores [value], or clears the setting when it is null.
  Future<void> setSetting(SettingKey key, String? value) async {
    if (value == null) {
      await (delete(settings)..where((s) => s.key.equals(key.name))).go();
    } else {
      await into(settings).insertOnConflictUpdate(
        SettingsCompanion.insert(key: key.name, value: value),
      );
    }
  }
}
