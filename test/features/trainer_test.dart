import 'package:blunderguard/app/router.dart';
import 'package:blunderguard/data/database.dart';
import 'package:blunderguard/domain/trainer_lesson.dart';
import 'package:blunderguard/features/board/position_board.dart';
import 'package:dartchess/dartchess.dart' show Side;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../support.dart';

void main() {
  late TestApp app;

  /// Opens the only [lesson] of its stage or type.
  Future<void> open(
    WidgetTester tester,
    String lesson,
    String route, {
    String language = 'en',
  }) async {
    app = TestApp(trainer: [lesson]);
    await app.db.setSetting(SettingKey.trainerStart, 'runFaster');
    await app.db.setSetting(SettingKey.language, language);
    await app.pump(tester);
    GoRouter.of(tester.element(find.byType(NavigationBar)))
        .push<void>(route)
        .ignore();
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tapText(tester, text);
    await tester.pumpAndSettle(const Duration(milliseconds: 700));
  }

  Future<Attempt> attempt() => app.db.select(app.db.attempts).getSingle();

  String shown(WidgetTester tester) =>
      tester.widget<PositionBoard>(find.byType(PositionBoard)).position.fen;

  testWidgets('a line is entered before the board moves', (tester) async {
    await open(tester, 'S3-0001', Routes.trainerStage(TrainerStage.run));
    final start = shown(tester);
    // Not possible, so nothing happens.
    await playMove(tester, 'h7g8');
    expect(find.textContaining('1.'), findsNothing);
    await playMove(tester, 'h7f7');
    expect(find.text('1.Rf7+'), findsOneWidget);
    expect(find.text('Right! And what will they reply?'), findsOneWidget);
    await playMove(tester, 'f6e5');
    expect(
      find.text('Possible, but this time they play Kxg6. Now your next move.'),
      findsOneWidget,
    );
    expect(shown(tester), start);
    await playMove(tester, 'f7f5');
    expect(find.text('Right!'), findsOneWidget);
    expect(find.textContaining('collects the prize'), findsOneWidget);
    final saved = await attempt();
    expect(
      (saved.cardId, saved.correctFirstTry, saved.wrongMove),
      ('trainer:S3-0001', true, null),
    );

    // Now the moves can be played over.
    await tester.tap(find.byTooltip('Next move'));
    await tester.pumpAndSettle();
    expect(shown(tester), isNot(start));

    await tap(tester, 'Report this lesson');
    expect(await app.db.readSetting(SettingKey.trainerReported), '["S3-0001"]');
    await tester.pumpAndSettle(const Duration(seconds: 5));
    await tap(tester, 'Finish');
    expect(find.text('1 of 1 solved without help'), findsOneWidget);
  });

  testWidgets('a wrong move ends the line and is remembered', (tester) async {
    await open(tester, 'S3-0001', Routes.trainerStage(TrainerStage.run));
    await playMove(tester, 'h7f7');
    await tap(tester, 'Tell me the reply');
    await playMove(tester, 'f7f8');
    expect(
      find.text('Not right. This lesson comes back tomorrow.'),
      findsOneWidget,
    );
    expect(find.text('Move 2: you played Rf8.'), findsOneWidget);
    expect((await attempt()).wrongMove, 1);
  });

  testWidgets('a promotion asks for the piece, and Black looks from below', (
    tester,
  ) async {
    await open(tester, 'S2-0001', Routes.trainerStage(TrainerStage.walk));
    await playMove(tester, 'h2h1', orientation: Side.black);
    await tap(tester, 'Black queen');
    expect(find.text('Right!'), findsOneWidget);
  });

  testWidgets('another promotion is another move', (tester) async {
    await open(tester, 'S2-0001', Routes.trainerStage(TrainerStage.walk));
    await playMove(tester, 'h2h1', orientation: Side.black);
    await tap(tester, 'Black knight');
    expect(find.text('Move 1: you played h1=N.'), findsOneWidget);
  });

  testWidgets('time runs out in the last stage', (tester) async {
    await open(tester, 'S6-0001', Routes.trainerStage(TrainerStage.runFaster));
    expect(find.textContaining('Time left: '), findsOneWidget);
    for (var i = 0; i < 61; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await tester.pumpAndSettle();
    expect(
      find.text('Time is up. This lesson comes back tomorrow.'),
      findsOneWidget,
    );
    expect((await attempt()).correctFirstTry, isFalse);
  });

  final crawl = Routes.trainerStage(TrainerStage.crawl);

  testWidgets('squares are answered without a board', (tester) async {
    await open(tester, 'S1-0001', crawl);
    expect(find.byType(PositionBoard), findsNothing);
    await tap(tester, 'Dark');
    expect(find.text('Right!'), findsOneWidget);
    expect(find.textContaining('an even number'), findsOneWidget);
  });

  testWidgets('every square counts', (tester) async {
    await open(tester, 'S1-0251', crawl);
    for (final square in ['c2', 'b3', 'b2', 'b2']) {
      await tapSquare(tester, square);
    }
    await tap(tester, 'Check my answer');
    expect(find.text('Right!'), findsOneWidget);
  });

  testWidgets('a missing square is a mistake', (tester) async {
    await open(tester, 'S1-0251', crawl);
    await tapSquare(tester, 'c2');
    await tap(tester, 'Check my answer');
    expect((await attempt()).correctFirstTry, isFalse);
  });

  testWidgets('the frog may take another way', (tester) async {
    await open(tester, 'S1-0665', crawl);
    await tapSquare(tester, 'd4');
    await tapSquare(tester, 'c2');
    await tester.pump();
    expect(find.text('d4 → c2'), findsOneWidget);
    await tap(tester, 'Check my answer');
    expect(find.text('Right!'), findsOneWidget);
  });

  testWidgets('pieces are followed in the head', (tester) async {
    await open(tester, 'S1-0965', crawl);
    await tapSquare(tester, 'e1');
    await tapSquare(tester, 'h2');
    await tap(tester, 'Check my answer');
    expect(find.text('Right!'), findsOneWidget);
    expect(find.byTooltip('Next move'), findsOneWidget);
  });

  testWidgets('all checks are collected', (tester) async {
    await open(tester, 'S2-0384', Routes.trainerStage(TrainerStage.walk));
    await playMove(tester, 'd1d6');
    await playMove(tester, 'd1d2');
    await playMove(tester, 'd1b1');
    await tap(tester, 'Rd2');
    await tap(tester, 'Check my answer');
    expect(find.text('Right!'), findsOneWidget);
  });

  testWidgets('a hint makes it half right', (tester) async {
    await open(tester, 'S1-0001', crawl);
    await tap(tester, 'Hint');
    await tap(tester, 'Dark');
    expect(
      find.text('Right, with a hint. That counts for half.'),
      findsOneWidget,
    );
    expect((await attempt()).hintsUsed, 1);
  });

  testWidgets('candidates are graded, the own choice first', (tester) async {
    await open(tester, 'S5-0001', Routes.trainerStage(TrainerStage.longRun));
    await tap(tester, 'f3+');
    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(top('f3+: Okay, your choice'), lessThan(top('Rxg5+: Best')));
    expect(find.text('Re5: Loses', skipOffstage: false), findsOneWidget);
    await tester.ensureVisible(find.byTooltip('Replay').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Replay').first);
    await tester.pumpAndSettle();
  });

  testWidgets('a mate among the candidates does not stand out', (tester) async {
    await open(tester, 'S5-0078', Routes.trainerStage(TrainerStage.longRun));
    expect(find.textContaining('#'), findsNothing);
    await tap(tester, 'R1h6+');
    expect(find.text('Right!'), findsOneWidget);
  });

  testWidgets('an endgame is played out', (tester) async {
    await open(tester, 'E-0301', Routes.trainerEndgame(TrainerType.kingRook));
    expect(find.text('You: 0, best: 2'), findsOneWidget);
    await playMove(tester, 'd3c3');
    // The scripted engine calls the position level, so the win is gone.
    expect(find.text('After Rc3 the win is gone.'), findsOneWidget);
    expect((await attempt()).wrongMove, 0);
  });

  testWidgets('a mate wins the endgame', (tester) async {
    await open(tester, 'E-0151', Routes.trainerEndgame(TrainerType.kingQueen));
    await playMove(tester, 'f2a2');
    expect(find.text('Checkmate! You: 1, best: 1'), findsOneWidget);
    expect((await attempt()).correctFirstTry, isTrue);
  });

  testWidgets('giving up is not right', (tester) async {
    await open(tester, 'E-0851', Routes.trainerEndgame(TrainerType.lucena));
    await tap(tester, 'Give up');
    expect(find.text('You gave up.'), findsOneWidget);
    expect((await attempt()).correctFirstTry, isFalse);
  });

  testWidgets('speaks Dutch', (tester) async {
    await open(tester, 'S1-0001', crawl, language: 'nl');
    expect(find.text('Ogen dicht. Is a1 licht of donker?'), findsOneWidget);
    await tap(tester, 'Donker');
    expect(find.textContaining('een even aantal'), findsOneWidget);
  });

  testWidgets('a locked stage can be opened by hand', (tester) async {
    app = TestApp(trainer: ['S1-0001', 'S3-0001', 'E-0151']);
    await app.pump(tester);
    await tester.tap(navigation(1));
    await tester.pumpAndSettle();
    await tap(tester, 'Calculation trainer');
    expect(find.text('You are here: Crawl'), findsOneWidget);
    await tap(tester, 'Run');
    expect(find.text('Start at "Run"?'), findsOneWidget);
    await tap(tester, 'Start here');
    await tester.scrollUntilVisible(
      find.text('You are here: Run'),
      -200,
      scrollable: find.byType(Scrollable).hitTestable().first,
    );
    expect(find.text('You are here: Run'), findsOneWidget);
    await tap(tester, 'Start 10 lessons');
    expect(find.textContaining('Puzzle 1 of '), findsOneWidget);
  });
}
