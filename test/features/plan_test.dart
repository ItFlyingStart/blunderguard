import 'package:blunderguard/data/database.dart';
import 'package:blunderguard/data/progress_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support.dart';

void main() {
  testWidgets('proposes a plan and guides through it', (tester) async {
    final app = TestApp(puzzles: [forkPuzzle]);
    await app.pump(tester);
    await tapText(tester, 'Make my plan');
    await tester.pumpAndSettle();
    await tapText(tester, 'I am learning the rules');
    await tapText(tester, 'Better endgames');
    await tapText(tester, '10 minutes');
    await tester.pumpAndSettle();
    await tapText(tester, 'Start this plan');
    await tester.pumpAndSettle();
    expect(find.text('Training plan: week 1 of 4'), findsOneWidget);
    expect(await app.db.readSetting(SettingKey.trainingRating), '500');

    // Friday the 1st of May: the daily practice of one puzzle.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).last, const Offset(0, 2000));
    await tester.pumpAndSettle();
    expect(find.text('Today: 0 of 1 done'), findsOneWidget);
    await tapText(tester, 'Daily practice');
    await tester.pumpAndSettle(const Duration(milliseconds: 700));
    await playMove(tester, 'd5e7');
    await playMove(tester, 'e7c8');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Next training: Monday'), findsOneWidget);
    expect(
      find.text("Well done! Today's training is finished."),
      findsOneWidget,
    );

    await tapText(tester, 'Show the plan');
    await tester.pumpAndSettle();
    expect(find.text('Friday: finished'), findsOneWidget);
    expect(find.text('Monday: planned'), findsOneWidget);
    await tapText(tester, 'Stop the plan');
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Stop the plan'),
      ),
    );
    await tester.pumpAndSettle();
    expect(await app.db.readSetting(SettingKey.plan), isNull);
    expect(find.byType(ChoiceChip), findsAny);
  });

  testWidgets('a rest day can be used too', (tester) async {
    final app = TestApp()..now = DateTime(2026, 5, 2, 12);
    await app.db.setSetting(
      SettingKey.plan,
      '{"goal":"tactics","days":[1],"minutes":20,"start":"2026-05-01",'
      '"startRating":800,"done":[],"day":null,"steps":[]}',
    );
    await app.pump(tester);
    expect(find.text('Today is a rest day.'), findsOneWidget);
    await tapText(tester, 'Train today anyway');
    await tester.pumpAndSettle();
    expect(find.textContaining('Today: 0 of'), findsOneWidget);
  });

  testWidgets('shows the result after four weeks', (tester) async {
    final later = TestApp()..now = DateTime(2026, 6, 2);
    await later.db.setSetting(
      SettingKey.plan,
      '{"goal":"tactics","days":[1],"minutes":20,"start":"2026-05-01",'
      '"startRating":800,"done":["2026-05-04"],"day":null,"steps":[]}',
    );
    await later.pump(tester);
    expect(find.text('Your four weeks are over'), findsOneWidget);
    expect(find.textContaining('1 of 4 sessions'), findsOneWidget);
  });

  testWidgets('results count for more than a guess', (tester) async {
    final app = TestApp();
    final progress = ProgressRepository(app.db, () => app.now);
    for (var i = 0; i < 10; i++) {
      await progress.record(
        cardId: 'puzzle:$i',
        correctFirstTry: true,
        hintsUsed: 0,
        duration: Duration.zero,
        puzzleRating: 900,
      );
    }
    final rating = await progress.trainingRating();
    await app.pump(tester);
    await tapText(tester, 'Make my plan');
    await tester.pumpAndSettle();
    expect(find.text('How well do you play?'), findsNothing);
    expect(find.textContaining('rating is $rating'), findsOneWidget);
    await tapText(tester, 'Start this plan');
    await tester.pumpAndSettle();
    expect(await progress.trainingRating(), rating);
  });

  testWidgets('the tour shows everything and is offered once', (tester) async {
    final app = TestApp(newcomer: true);
    await app.pump(tester);
    await tapText(tester, 'Take the tour');
    await tester.pumpAndSettle();
    await tapText(tester, 'Next');
    await tester.pumpAndSettle();
    await playMove(tester, 'a1a7');
    expect(find.textContaining('not checkmate'), findsOneWidget);
    // Dragging the piece must not scroll the page instead.
    final board = tester.getRect(find.byKey(const ValueKey('board')));
    final cell = board.width / 8;
    await tester.timedDragFrom(
      board.bottomLeft + Offset(cell / 2, -cell / 2),
      Offset(0, -7 * cell),
      const Duration(milliseconds: 400),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Checkmate!'), findsOneWidget);
    expect(app.sound.effects, ['wrong', 'mate']);
    for (var page = 3; page <= 7; page++) {
      await tapText(tester, 'Next');
      await tester.pumpAndSettle();
      expect(find.text('$page of 7'), findsOneWidget);
    }
    await tapText(tester, 'Finish');
    await tester.pumpAndSettle();
    expect(find.text('Take the tour'), findsNothing);
    expect(find.text('Make my plan'), findsOneWidget);
  });

  testWidgets('the tour can be refused', (tester) async {
    final app = TestApp(newcomer: true);
    await app.pump(tester);
    await tapText(tester, 'No, thanks');
    await tester.pumpAndSettle();
    expect(find.text('New here?'), findsNothing);
    expect(await app.db.readSetting(SettingKey.tour), 'seen');
  });
}
