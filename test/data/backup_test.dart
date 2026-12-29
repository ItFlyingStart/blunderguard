import 'dart:convert';
import 'dart:typed_data';

import 'package:blunderguard/data/backup.dart';
import 'package:blunderguard/data/database.dart';
import 'package:blunderguard/data/game_repository.dart';
import 'package:blunderguard/data/progress_repository.dart';
import 'package:blunderguard/domain/pgn_import.dart';
import 'package:blunderguard/engine/search.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 5, 1, 12);

  Future<AppDatabase> filled() async {
    final db = AppDatabase(NativeDatabase.memory());
    final games = GameRepository(db, () => now);
    final parsed = ParsedGame.fromPgn(
      '[White "Zoë"]\n[Black "Bram"]\n\n1. e4 e5 2. Qh5 Nc6 3. Bc4 Nf6 *',
    );
    await games.add([parsed], playerName: 'Bram');
    final game = await db.select(db.games).getSingle();
    await games.saveEvaluation(
      game.id,
      6,
      const EngineLine(rank: 1, depth: 9, moves: ['h5f7'], mateIn: 1),
    );
    await games.finishAnalysis(game, parsed, [
      (
        ply: 5,
        loss: 0.5,
        bestMove: 'g7g6',
        acceptable: ['g7g6'],
        category: 'allowed:mateIn1',
      ),
    ]);
    await ProgressRepository(db, () => now).record(
      cardId: 'puzzle:x',
      correctFirstTry: true,
      hintsUsed: 0,
      duration: const Duration(seconds: 3),
      puzzleRating: 900,
    );
    return db;
  }

  Future<Object?> contents(AppDatabase db) async =>
      (jsonDecode(utf8.decode(await createBackup(db, now)))
          as Map<String, dynamic>)['tables'];

  test('restores exactly what was saved', () async {
    final source = await filled();
    addTearDown(source.close);
    final backup = await createBackup(source, now);
    final target = AppDatabase(NativeDatabase.memory());
    addTearDown(target.close);
    await target.setSetting(SettingKey.language, 'nl');
    await restoreBackup(target, backup);
    expect(await contents(target), await contents(source));
    expect(await target.readSetting(SettingKey.language), isNull);
    // New rows must not collide with restored ones.
    final id = await target
        .into(target.games)
        .insert(
          GamesCompanion.insert(pgn: 'x', addedAt: now, playedInApp: true),
        );
    expect(id, 2);
  });

  test('restores a backup from before the trainer', () async {
    final source = await filled();
    addTearDown(source.close);
    final old = jsonDecode(
      utf8.decode(await createBackup(source, now)),
    ) as Map<String, dynamic>;
    old['schema'] = 2;
    final tables = old['tables'] as Map<String, dynamic>;
    for (final row in tables['attempts'] as List<dynamic>) {
      (row as Map<String, dynamic>).remove('wrong_move');
    }
    final target = AppDatabase(NativeDatabase.memory());
    addTearDown(target.close);
    await restoreBackup(target, utf8.encode(jsonEncode(old)));
    expect(await contents(target), await contents(source));
  });

  test('refuses a bad backup and keeps the existing data', () async {
    final db = await filled();
    addTearDown(db.close);
    final before = await contents(db);
    final good = utf8.decode(await createBackup(db, now));
    Map<String, dynamic> copy() => jsonDecode(good) as Map<String, dynamic>;
    Map<String, dynamic> tables(Map<String, dynamic> backup) =>
        backup['tables'] as Map<String, dynamic>;

    final wrongType = copy();
    ((tables(wrongType)['games'] as List<dynamic>).first
            as Map<String, dynamic>)['pgn'] =
        null;
    final injected = copy();
    ((tables(injected)['settings'] as List<dynamic>).first
            as Map<String, dynamic>)['key") VALUES (1); --'] =
        1;
    final orphan = copy();
    tables(orphan)['games'] = <dynamic>[];
    final missing = copy();
    tables(missing).remove('reviews');

    for (final (name, bad) in [
      ('empty', ''),
      ('not JSON', 'hello'),
      ('other JSON', '[]'),
      ('cut off', good.substring(0, good.length ~/ 2)),
      ('newer version', jsonEncode(copy()..['schema'] = 99)),
      ('wrong type', jsonEncode(wrongType)),
      ('unknown column', jsonEncode(injected)),
      ('missing game', jsonEncode(orphan)),
      ('missing table', jsonEncode(missing)),
    ]) {
      await expectLater(
        restoreBackup(db, utf8.encode(bad)),
        throwsFormatException,
        reason: name,
      );
      expect(await contents(db), before, reason: name);
    }
    await expectLater(
      restoreBackup(db, Uint8List.fromList([0xff, 0xfe, 0])),
      throwsFormatException,
    );
  });
}
