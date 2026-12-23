import 'package:blunderguard/app/providers.dart';
import 'package:blunderguard/data/database.dart';
import 'package:blunderguard/domain/pgn_import.dart';
import 'package:blunderguard/features/review/analysis_controller.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

/// Games whose blunders are beyond doubt, with the half-moves at fault.
const _games = [
  // 3... Nf6 allows mate.
  ('1. e4 e5 2. Qh5 Nc6 3. Bc4 Nf6 4. Qxf7# 1-0', {5}),
  // 5. Nxf7 loses to Qxg2.
  (
    '1. e4 e5 2. Nf3 Nc6 3. Bc4 Nd4 4. Nxe5 Qg5 5. Nxf7 Qxg2 6. Rf1 Qxe4+ '
        '7. Be2 Nf3# 0-1',
    {8},
  ),
  // 2... g5 allows mate.
  ('1. e4 f6 2. d4 g5 3. Qh5# 1-0', {3}),
  // The main line of the Ruy Lopez has none.
  (
    '1. e4 e5 2. Nf3 Nc6 3. Bb5 a6 4. Ba4 Nf6 5. O-O Be7 6. Re1 b5 7. Bb3 d6 '
        '8. c3 O-O 9. h3 *',
    <int>{},
  ),
];

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('finds the known blunders with the real engine', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        // The engine is about twenty times slower in debug builds.
        analysisEffortProvider.overrideWithValue((
          normal: 15000,
          closer: 40000,
        )),
      ],
    );
    addTearDown(db.close);
    addTearDown(container.dispose);
    final watch = Stopwatch()..start();
    var positions = 0;
    for (final (moves, blunders) in _games) {
      final parsed = ParsedGame.fromPgn(moves);
      positions += parsed.positions.length;
      await container.read(gamesProvider).add([parsed]);
      final game = (await db.select(db.games).get()).last;
      await container.read(analysisProvider.notifier).start(game);
      expect(container.read(analysisProvider), isNull, reason: moves);
      final mistakes = await (db.select(
        db.mistakes,
      )..where((m) => m.gameId.equals(game.id))).get();
      final found = {
        for (final mistake in mistakes)
          if (mistake.winChanceLoss >= 0.15) mistake.ply,
      };
      expect(found, containsAll(blunders), reason: moves);
      if (blunders.isEmpty) expect(found, isEmpty, reason: moves);
    }
    debugPrint('$positions positions in ${watch.elapsedMilliseconds} ms');
  });
}
