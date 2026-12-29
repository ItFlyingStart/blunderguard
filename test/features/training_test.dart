import 'package:blunderguard/data/progress_repository.dart';
import 'package:blunderguard/features/board/position_board.dart';
import 'package:dartchess/dartchess.dart' show Side;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support.dart';

void main() {
  late TestApp app;
  setUp(() => app = TestApp());

  Future<void> openTopic(
    WidgetTester tester,
    String name, {
    String category = 'Puzzles by topic',
  }) async {
    await tester.tap(navigation(1));
    await tester.pumpAndSettle();
    await tapText(tester, category);
    await tester.pumpAndSettle();
    await tapText(tester, name);
    await tester.pumpAndSettle(const Duration(milliseconds: 700));
  }

  Future<int> streakOf(String cardId) async => (await (app.db.select(
    app.db.reviews,
  )..where((r) => r.cardId.equals(cardId))).getSingle()).streak;

  testWidgets('solving without help counts as unaided', (tester) async {
    await app.pump(tester);
    await openTopic(tester, 'Forks');
    expect(find.text('White to move'), findsOneWidget);
    await playMove(tester, 'd5e7');
    expect(find.text('Good move. Now find the next one.'), findsOneWidget);
    await playMove(tester, 'e7c8');
    expect(find.text('Correct, without any help!'), findsOneWidget);
    expect(find.text('Next review tomorrow.'), findsOneWidget);
    expect(await streakOf('puzzle:fork'), 1);
    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 1 solved without help'), findsOneWidget);
  });

  testWidgets('a mistake is not unaided, and the puzzle returns', (
    tester,
  ) async {
    await app.pump(tester);
    await openTopic(tester, 'Forks');
    await playMove(tester, 'd5b6');
    expect(find.text('That is not the best move. Look again.'), findsOneWidget);
    await playMove(tester, 'd5e7');
    await playMove(tester, 'e7c8');
    expect(await streakOf('puzzle:fork'), 0);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle(const Duration(milliseconds: 700));
    expect(find.text('Puzzle 2 of 2'), findsOneWidget);
    await playMove(tester, 'd5e7');
    await playMove(tester, 'e7c8');
    // Getting it right a minute later is practice, not recall.
    expect(await streakOf('puzzle:fork'), 0);
    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();
    expect(find.text('0 of 1 solved without help'), findsOneWidget);
  });

  testWidgets('hints get stronger and are recorded', (tester) async {
    await app.pump(tester);
    await openTopic(tester, 'Forks');
    for (final label in ['Hint', 'Hint: which piece?', 'Show the move']) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }
    await playMove(tester, 'd5e7');
    await playMove(tester, 'e7c8');
    final attempt = await app.db.select(app.db.attempts).getSingle();
    expect((attempt.hintsUsed, attempt.correctFirstTry), (3, true));
    expect(await streakOf('puzzle:fork'), 0);
  });

  testWidgets('leaving after a mistake is recorded as a failure', (
    tester,
  ) async {
    await app.pump(tester);
    await openTopic(tester, 'Forks');
    await playMove(tester, 'd5b6');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(await streakOf('puzzle:fork'), 0);
  });

  testWidgets('just looking at a puzzle records nothing', (tester) async {
    await app.pump(tester);
    await openTopic(tester, 'Forks');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(await app.db.select(app.db.attempts).get(), isEmpty);
  });

  testWidgets('Black puzzles are shown from the black side', (tester) async {
    await app.pump(tester);
    await openTopic(tester, 'Mate in one');
    expect(find.text('Black to move'), findsOneWidget);
    await playMove(tester, 'e8e1', orientation: Side.black);
    expect(find.text('Correct, without any help!'), findsOneWidget);
  });

  testWidgets('a puzzle can be solved with TalkBack', (tester) async {
    final semantics = tester.ensureSemantics();
    await app.pump(tester);
    await openTopic(tester, 'Mate in one');
    tester.semantics.tap(find.semantics.byLabel('e8, black rook'));
    await tester.pump();
    tester.semantics.tap(find.semantics.byLabel('e1, empty'));
    await tester.pumpAndSettle();
    expect(find.text('Correct, without any help!'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('daily training ends with nothing left to do today', (
    tester,
  ) async {
    await app.pump(tester);
    expect(find.text('2 new puzzles'), findsOneWidget);
    // Finish the daily goal another way.
    final progress = ProgressRepository(app.db, () => app.now);
    for (var i = 0; i < dailyGoal; i++) {
      await progress.record(
        cardId: 'puzzle:other$i',
        correctFirstTry: true,
        hintsUsed: 0,
        duration: Duration.zero,
      );
    }
    await tester.pumpAndSettle();
    expect(find.text("You have finished today's training."), findsOneWidget);
    expect(find.text('Practise more'), findsOneWidget);
  });

  testWidgets('a lesson runs from start to finish', (tester) async {
    await app.pump(tester);
    await tester.tap(navigation(1));
    await tester.pumpAndSettle();
    await tapText(tester, 'Lessons');
    await tester.pumpAndSettle();
    await tapText(tester, 'Philidor: hold the draw');
    await tester.pumpAndSettle();
    await playMove(tester, 'a3h3', orientation: Side.black);
    expect(find.text('Not this move. Try again.'), findsOneWidget);
    await playMove(tester, 'a3a1', orientation: Side.black);
    expect(find.textContaining('That move works too.'), findsOneWidget);
    await playMove(tester, 'a3a6', orientation: Side.black);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await playMove(tester, 'a6a1', orientation: Side.black);
    expect(find.text('Remember'), findsOneWidget);
    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.textContaining(RegExp(r'^1 of \d+ done$')), findsOneWidget);
  });

  testWidgets('the trainer fits small, wide and large-text screens', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    await app.pump(tester);
    await tester.ensureVisible(find.text('Start training'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start training'));
    await tester.pumpAndSettle(const Duration(milliseconds: 700));
    for (final size in const [
      Size(320, 568),
      Size(800, 360),
      Size(1280, 800),
    ]) {
      tester.view.physicalSize = size;
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$size');
    }
  });

  testWidgets('puzzles are also solved on a frozen board', (tester) async {
    await app.pump(tester);
    await openTopic(
      tester,
      'Calculate 2 moves ahead',
      category: 'Calculation trainer',
    );
    PositionBoard board() => tester.widget(find.byType(PositionBoard));
    final start = board().position.fen;
    await playMove(tester, 'd5e7');
    expect(board().position.fen, start);
    expect(find.text('Right! And what will they reply?'), findsOneWidget);
    await playMove(tester, 'g8f8');
    expect(find.text('1.Ne7+ Kf8'), findsOneWidget);
    // The knight is still drawn on d5, but has to be moved from e7.
    await playMove(tester, 'e7c8');
    expect(find.text('Right!'), findsOneWidget);
    expect(find.textContaining('dinner fork'), findsOneWidget);
    expect(await streakOf('puzzle:fork'), 1);
    expect((await app.db.select(app.db.attempts).get()), hasLength(1));
  });

  testWidgets('a hint while calculating counts as help', (tester) async {
    await app.pump(tester);
    await openTopic(
      tester,
      'Calculate 2 moves ahead',
      category: 'Calculation trainer',
    );
    await tapText(tester, 'Hint');
    await tester.pumpAndSettle();
    await playMove(tester, 'd5e7');
    await tapText(tester, 'Tell me the reply');
    await tester.pumpAndSettle();
    await playMove(tester, 'e7c8');
    expect(await streakOf('puzzle:fork'), 0);
  });

  testWidgets('calculating works with TalkBack', (tester) async {
    final semantics = tester.ensureSemantics();
    await app.pump(tester);
    await openTopic(
      tester,
      'Calculate 2 moves ahead',
      category: 'Calculation trainer',
    );
    for (final square in [
      'd5, white knight',
      'e7, empty',
      'g8, black king',
      'f8, empty',
      'e7, empty',
      'c8, black queen',
    ]) {
      tester.semantics.tap(find.semantics.byLabel(square));
      await tester.pumpAndSettle(const Duration(milliseconds: 700));
    }
    expect(await streakOf('puzzle:fork'), 1);
    semantics.dispose();
  });

  testWidgets('the pattern quiz explains the answer', (tester) async {
    await app.pump(tester);
    await openTopic(
      tester,
      'Recognise the pattern',
      category: 'Calculation trainer',
    );
    await tester.pumpAndSettle(const Duration(seconds: 1));
    await tapText(tester, 'Forks');
    await tester.pumpAndSettle();
    expect(find.text('Right!'), findsOneWidget);
    expect(find.textContaining('dinner fork'), findsOneWidget);
    await tapText(tester, 'Finish');
    await tester.pumpAndSettle();
    expect(find.text('You recognised 1 of 1.'), findsOneWidget);
  });
}
