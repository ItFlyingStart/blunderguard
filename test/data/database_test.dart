import 'package:blunderguard/data/database.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('settings can be stored, replaced and cleared', () async {
    Future<String?> read() => db.watchSetting(SettingKey.language).first;
    expect(await read(), isNull);
    await db.setSetting(SettingKey.language, 'en');
    await db.setSetting(SettingKey.language, 'nl');
    expect(await read(), 'nl');
    await db.setSetting(SettingKey.language, null);
    expect(await read(), isNull);
  });

  MistakesCompanion mistake(int game) => MistakesCompanion.insert(
    gameId: game,
    ply: 12,
    fen: 'fen',
    playedMove: 'e2e4',
    bestMove: 'd2d4',
    winChanceLoss: 0.3,
  );

  test('deleting a game deletes its mistakes', () async {
    final game = await db
        .into(db.games)
        .insert(
          GamesCompanion.insert(
            pgn: '1. e4',
            addedAt: DateTime(2026),
            playedInApp: false,
          ),
        );
    await db.into(db.mistakes).insert(mistake(game));
    await db.delete(db.games).go();
    expect(await db.select(db.mistakes).get(), isEmpty);
  });

  test('a mistake needs an existing game', () async {
    await expectLater(
      db.into(db.mistakes).insert(mistake(99)),
      throwsA(isA<SqliteException>()),
    );
  });

  test('a failed transaction leaves nothing behind', () async {
    await expectLater(
      db.transaction(() async {
        await db
            .into(db.skills)
            .insert(
              const SkillsCompanion(
                tag: Value('fork'),
                evidenceCount: Value(1),
                score: Value(0.5),
              ),
            );
        throw StateError('stop');
      }),
      throwsStateError,
    );
    expect(await db.select(db.skills).get(), isEmpty);
  });
}
