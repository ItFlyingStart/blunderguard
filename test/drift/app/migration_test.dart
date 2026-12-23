import 'package:blunderguard/data/database.dart';
import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';
import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final verifier = SchemaVerifier(GeneratedHelper());

  const versions = GeneratedHelper.versions;
  for (final (i, from) in versions.indexed) {
    for (final to in versions.skip(i + 1)) {
      test('upgrades from $from to $to', () async {
        final schema = await verifier.schemaAt(from);
        final db = AppDatabase(schema.newConnection());
        await verifier.migrateAndValidate(db, to);
        await db.close();
      });
    }
  }

  test('version 2 keeps games, mistakes and reviews', () async {
    await verifier.testWithDataIntegrity(
      oldVersion: 1,
      newVersion: 2,
      createOld: v1.DatabaseAtV1.new,
      createNew: v2.DatabaseAtV2.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, old) => batch
        ..insert(
          old.games,
          v1.GamesCompanion.insert(pgn: '1. e4 *', addedAt: 5, playedInApp: 1),
        )
        ..insert(
          old.mistakes,
          v1.MistakesCompanion.insert(
            gameId: 1,
            ply: 3,
            fen: 'fen',
            playedMove: 'a2a3',
            bestMove: 'b2b3',
            winChanceLoss: 0.2,
          ),
        )
        ..insert(
          old.reviews,
          v1.ReviewsCompanion.insert(
            cardId: 'puzzle:x',
            dueAt: 1,
            lastReviewedAt: 1,
            intervalDays: 3,
            streak: 2,
          ),
        ),
      validateItems: (db) async {
        final game = await db.select(db.games).getSingle();
        expect((game.pgn, game.playerSide), ('1. e4 *', null));
        final mistake = await db.select(db.mistakes).getSingle();
        expect((mistake.bestMove, mistake.acceptable), ('b2b3', ''));
        expect((await db.select(db.reviews).getSingle()).streak, 2);
      },
    );
  });
}
