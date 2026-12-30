import 'dart:convert';

import 'package:blunderguard/app/app.dart';
import 'package:blunderguard/app/providers.dart';
import 'package:blunderguard/app/router.dart';
import 'package:blunderguard/data/database.dart';
import 'package:blunderguard/data/trainer_repository.dart';
import 'package:blunderguard/domain/opponent.dart';
import 'package:blunderguard/domain/pgn_import.dart';
import 'package:blunderguard/domain/trainer_lesson.dart';
import 'package:blunderguard/features/board3d/board3d_settings.dart';
import 'package:blunderguard/features/review/analysis_controller.dart';
import 'package:dartchess/dartchess.dart' show Side;
import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/support.dart' show playMove;

/// Not a test: shows the screens for the store page, one after another.
/// tool/release/store_pictures.py photographs each at its `SHOT` line.
const _language = String.fromEnvironment('LANGUAGE', defaultValue: 'en');

const _game = '''
[White "Anna"]
[Black "Bram"]
[Result "0-1"]

1. e4 e5 2. Nf3 Nc6 3. Bc4 Bc5 4. h3 Nf6 5. a4 Nxe4 6. O-O Nf6 7. Ng5 d5
8. Bb3 h6 9. Nxf7 Kxf7 10. Qf3 Nd4 11. Qc3 Nxb3 12. Qxe5 Nxa1 13. b4 Re8
14. Qf4 Bd6 15. Qd4 c5 0-1
''';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('store pictures', timeout: const Timeout(Duration(minutes: 9)), (
    tester,
  ) async {
    Future<void> frames(int milliseconds) async {
      for (var t = 0; t < milliseconds; t += 50) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    Future<void> shot(String name) async {
      await frames(1500);
      debugPrint('SHOT:$name');
      await frames(3500);
    }

    final db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(db.close);
    final now = DateTime.now();
    for (final (key, value) in [
      (SettingKey.language, _language),
      (SettingKey.tour, 'seen'),
      (SettingKey.livingWorld, 'off'),
      (SettingKey.trainerStart, TrainerStage.run.name),
      (SettingKey.boardLook, 'summer,rome,vikings'),
      (
        SettingKey.currentGame,
        jsonEncode({
          'side': Side.white.name,
          'level': OpponentLevel.values[4].name,
          'moves':
              'e2e4 e7e5 g1f3 b8c6 f1c4 f8c5 c2c3 g8f6 d2d3 d7d6 e1g1 e8g8',
        }),
      ),
    ]) {
      await db.setSetting(key, value);
    }
    // Five weeks of training that goes better and better.
    for (var day = 35; day >= 0; day--) {
      for (var i = 0; i < 6; i++) {
        await db
            .into(db.attempts)
            .insert(
              AttemptsCompanion.insert(
                cardId: 'puzzle:p${(day + i) % 14}',
                attemptedAt: now.subtract(Duration(days: day, minutes: i)),
                correctFirstTry: (day * 7 + i * 3) % 36 > day * 0.6,
                durationMs: 9000 + day * 300,
                scheduled: true,
              ),
            );
      }
    }
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        analysisEffortProvider.overrideWithValue((
          normal: 15000,
          closer: 40000,
        )),
        trainerSessionProvider(const StageSession(TrainerStage.run))
            .overrideWith(
              (ref) async =>
                  (await ref.read(catalogueProvider.future))
                      .trainer([for (var i = 117; i < 127; i++) 'S3-0$i']),
            ),
      ],
    );
    addTearDown(container.dispose);
    final parsed = ParsedGame.fromPgn(_game);
    await container.read(gamesProvider).add([parsed], playerName: 'Anna');
    final row = await db.select(db.games).getSingle();
    await tester.runAsync(
      () => container.read(analysisProvider.notifier).start(row),
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const BlunderGuardApp(),
      ),
    );
    await frames(2000);
    final router = container.read(routerProvider);
    Future<void> open(String route) async {
      router.go(route);
      await frames(1500);
    }

    await open(Routes.game(row.id));
    for (var ply = 0; ply < 9; ply++) {
      await tester.tap(
        find.byTooltip(_language == 'nl' ? 'Volgende zet' : 'Next move'),
      );
      await frames(300);
    }
    final explain = find.text(
      _language == 'nl' ? 'Leg deze zet uit' : 'Explain this move',
    );
    await tester.ensureVisible(explain);
    await frames(300);
    await tester.tap(explain);
    await shot('1-review');

    await open(Routes.trainerStage(TrainerStage.run));
    await playMove(tester, 'd2c3');
    await playMove(tester, 'g7h7');
    await shot('2-trainer');

    await open(Routes.home);
    await shot('4-home');
    await open(Routes.train);
    await shot('5-train');
    await open(Routes.progress);
    await shot('6-progress');

    await container.read(board3dProvider.notifier).choose(on: true);
    await open(Routes.play);
    await frames(12000);
    await shot('3-play');
    await open(Routes.look);
    await frames(1500);
    await shot('7-look');
  });
}
