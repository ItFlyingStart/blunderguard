import 'package:blunderguard/app/artwork.dart';
import 'package:blunderguard/data/database.dart';
import 'package:blunderguard/data/game_repository.dart';
import 'package:blunderguard/domain/pgn_import.dart';
import 'package:blunderguard/domain/trainer_lesson.dart';
import 'package:blunderguard/features/sound/sound_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support.dart';

const _sizes = {
  'phone': Size(411, 890),
  'small phone': Size(320, 568),
  'landscape': Size(890, 411),
  'tablet': Size(1280, 800),
};

/// Opens every screen in turn and calls [check] on each.
Future<void> _visitAll(
  WidgetTester tester,
  TestApp app,
  Future<void> Function(String screen) check,
) async {
  final now = app.now;
  await GameRepository(app.db, () => now).add([
    ParsedGame.fromPgn('[White "Anna"]\n[Black "Bram"]\n\n1. e4 e5 *'),
  ], playerName: 'Anna');
  // Enough reviews to compare the first with the latest.
  for (var i = 0; i <= 24; i++) {
    await app.db
        .into(app.db.attempts)
        .insert(
          AttemptsCompanion.insert(
            cardId: 'puzzle:fork',
            attemptedAt: now.subtract(Duration(days: 30 - i)),
            correctFirstTry: i > 12,
            durationMs: 1000,
            scheduled: true,
          ),
        );
  }
  await app.pump(tester);
  Future<void> open(Finder finder) async {
    if (finder.evaluate().isEmpty) {
      // Further down a list that builds its rows on demand.
      await tester.scrollUntilVisible(
        finder,
        200,
        scrollable: find.byType(Scrollable).last,
      );
    }
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle(const Duration(milliseconds: 700));
  }

  Future<void> back() async {
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
  }

  const names = ['home', 'train', 'play', 'review', 'progress'];
  for (final (index, name) in names.indexed) {
    await open(navigation(index));
    await check(name);
  }
  await open(navigation(1));
  await open(find.byKey(const ValueKey(Artwork.notation)));
  await check('notation');
  // Finding squares, choosing a notation and writing one.
  for (final number in ['1', '5', '6']) {
    await open(find.text(number));
    await check('memory pictures');
    await open(find.byType(FilledButton));
    await check('puzzle');
    await back();
  }
  await back();
  for (final category in [Artwork.lessons, Artwork.topics]) {
    await open(find.byKey(ValueKey(category)));
    await check(category.name);
    await tester.drag(find.byType(ListView).last, const Offset(0, -600));
    await tester.pumpAndSettle();
    await check('${category.name}, further down');
    await back();
  }
  await open(find.byKey(const ValueKey(Artwork.woodpecker)));
  await check('new set');
  await open(find.byType(FilledButton));
  await check('rounds');
  await open(find.byType(FilledButton));
  await check('puzzle');
  await open(find.byType(OutlinedButton));
  await check('puzzle');
  await back();
  await back();
  await open(find.byKey(const ValueKey(Artwork.ahead)));
  await check('ahead');
  for (final stage in [
    TrainerStage.crawl,
    TrainerStage.walk,
    TrainerStage.run,
    TrainerStage.runFaster,
  ]) {
    await open(find.byKey(ValueKey(stage)));
    await check('puzzle');
    await back();
  }
  await open(find.byKey(const ValueKey(TrainerStage.longRun)));
  await check('puzzle');
  await open(find.byType(FilledButton).first);
  await check('feedback');
  await back();
  for (final finder in [
    find.byKey(const ValueKey(TrainerType.kingQueen)),
    find.byKey(const ValueKey(2)),
    find.byIcon(Icons.lightbulb),
  ]) {
    await open(finder);
    await check('puzzle');
    await back();
  }
  await back();
  await open(find.byKey(const ValueKey(Artwork.champions)));
  await check('matches');
  await open(find.text('Gukesh – Ding'));
  await check('match');
  await open(find.textContaining(' 1 ·'));
  await check('game');
  await open(find.byType(FilledButton));
  await check('puzzle');
  await open(find.byType(TextButton));
  await check('puzzle');
  for (var i = 0; i < 3; i++) {
    await back();
  }
  await open(find.byType(PopupMenuButton<void>));
  await check('menu');
  await open(find.byIcon(Icons.settings_outlined));
  await check('settings');
  await open(find.byKey(const ValueKey('privacy')));
  await check('privacy');
  await back();
  await back();
  await open(find.byType(PopupMenuButton<void>));
  await open(find.byIcon(Icons.explore_outlined).last);
  for (var page = 1; page <= 7; page++) {
    // The second page has a board on it.
    await check(page == 2 ? 'puzzle' : 'tour $page');
    await open(find.byType(FilledButton));
  }
  await open(find.byType(PopupMenuButton<void>));
  await open(find.byIcon(Icons.event_available_outlined));
  await check('plan proposal');
  await open(find.byType(FilledButton));
  await check('plan');
  await back();
  await open(navigation(0));
  await check('home with a plan');
  await open(find.byType(PopupMenuButton<void>));
  await open(find.byIcon(Icons.music_note_outlined));
  await check('sound');
  await open(
    find.byWidgetPredicate(
      (w) => w is RadioListTile && w.value == MusicChoice.everything,
    ),
  );
  await check('music');
  await back();
  await open(navigation(3));
  await open(find.text('Anna – Bram'));
  await check('game');
  await back();
  await open(find.byIcon(Icons.file_download_outlined));
  await check('import');
  await back();
  await open(navigation(2));
  await open(find.byType(FilledButton));
  await check('playing');
  await open(navigation(0));
  await open(find.byType(FilledButton));
  await check('puzzle');
}

void main() {
  for (final MapEntry(key: name, value: size) in _sizes.entries) {
    for (final (language, scale) in [('en', 1.0), ('nl', 2.0)]) {
      testWidgets('every screen works: $name, $language, text x$scale', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        tester.view
          ..physicalSize = size
          ..devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final app = TestApp(
          trainer: [
            'S1-0665',
            'S2-0384',
            'S3-0001',
            'S5-0001',
            'S6-0001',
            'E-0151',
          ],
        );
        await app.db.setSetting(SettingKey.trainerStart, 'runFaster');
        await app.db.setSetting(SettingKey.language, language);
        await _visitAll(tester, app, (screen) async {
          // Text that does not fit throws by itself.
          await expectLater(
            tester,
            meetsGuideline(labeledTapTargetGuideline),
            reason: screen,
          );
          if (screen != 'playing' && screen != 'puzzle' && screen != 'game') {
            // Board squares cannot be 48 pixels wide on a phone.
            await expectLater(
              tester,
              meetsGuideline(androidTapTargetGuideline),
              reason: screen,
            );
          }
          if (scale == 1) {
            await expectLater(
              tester,
              meetsGuideline(textContrastGuideline),
              reason: screen,
            );
          }
        });
        semantics.dispose();
      });
    }
  }
}
