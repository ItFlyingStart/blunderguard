import 'package:drift/drift.dart';

part 'database.g.dart';

/// One try at a puzzle or a mistake from the player's own games.
class Attempts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get cardId => text()();
  DateTimeColumn get attemptedAt => dateTime()();
  BoolColumn get correctFirstTry => boolean()();
  IntColumn get hintsUsed => integer().withDefault(const Constant(0))();
  IntColumn get durationMs => integer()();

  /// Whether the card was due, as opposed to extra practice.
  BoolColumn get scheduled => boolean()();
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

  /// Loss of winning chances, from 0 to 1.
  RealColumn get winChanceLoss => real()();

  /// Null when no pattern detector could name a reason.
  TextColumn get category => text().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {gameId, ply},
  ];
}

class Skills extends Table {
  TextColumn get tag => text()();
  IntColumn get evidenceCount => integer()();
  RealColumn get score => real()();

  @override
  Set<Column> get primaryKey => {tag};
}

class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

enum SettingKey { language, trainingRating, currentGame }

@DriftDatabase(tables: [Attempts, Reviews, Games, Mistakes, Skills, Settings])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// After changing a table, raise this, run `dart run drift_dev
  /// make-migrations` and add the upgrade step.
  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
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
