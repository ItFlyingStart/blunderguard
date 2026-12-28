import 'package:blunderguard/app/shared_pgn.dart';
import 'package:blunderguard/data/database.dart';
import 'package:blunderguard/data/game_repository.dart';
import 'package:blunderguard/domain/pgn_import.dart';
import 'package:blunderguard/engine/engine_service.dart';
import 'package:blunderguard/engine/search.dart';
import 'package:blunderguard/features/review/analysis_controller.dart';
import 'package:blunderguard/features/review/import_screen.dart';
import 'package:blunderguard/l10n/app_localizations.dart';
import 'package:dartchess/dartchess.dart' show Position, Side;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support.dart';

const _pgn = '''
[White "Anna"]
[Black "Bram"]
[Result "1-0"]

1. e4 e5 2. Qh5 Nc6 3. Bc4 Nf6 4. Qxf7# 1-0
''';

/// Finds everything equal until 3... Nf6 allows mate.
List<String> _engine(Position position) {
  final fen = position.fen;
  if (fen.startsWith('r1bqkb1r/pppp1ppp/2n2n2')) {
    return ['info depth 9 multipv 1 score mate 1 pv h5f7', 'bestmove h5f7'];
  }
  if (position.turn == Side.black && position.fullmoves == 3) {
    return [
      'info depth 9 multipv 1 score cp 0 pv g7g6',
      'info depth 9 multipv 2 score cp -10 pv d8e7',
      'info depth 9 multipv 3 score mate -1 pv g8f6',
      'bestmove g7g6',
    ];
  }
  return ScriptedEngine.firstLegalMove(position);
}

void main() {
  late TestApp app;
  setUp(() => app = TestApp()..engineReply = _engine);

  GameRepository games() => GameRepository(app.db, () => app.now);

  Future<void> openReview(WidgetTester tester) async {
    await tester.tap(navigation(3));
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  Future<void> openGame(WidgetTester tester, {String? player}) async {
    await games().add([ParsedGame.fromPgn(_pgn)], playerName: player);
    await app.pump(tester);
    await openReview(tester);
    await tapText(tester, 'Anna – Bram');
  }

  testWidgets('imports pasted games and remembers the player', (tester) async {
    await app.pump(tester);
    await openReview(tester);
    await tapText(tester, 'Import games');
    await tester.enterText(find.byType(TextField), 'hello');
    await tapText(tester, 'Read games');
    expect(find.textContaining('no complete, legal'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '$_pgn\n[White "X"]\n\n*');
    await tapText(tester, 'Read games');
    expect(find.text('1 game found'), findsOneWidget);
    expect(find.textContaining('1 game could not be read'), findsOneWidget);
    await tapText(tester, 'Bram');
    await tapText(tester, 'Import');
    expect(find.text('1 game added'), findsOneWidget);
    expect(find.text('Anna – Bram'), findsOneWidget);
    expect((await app.db.select(app.db.games).getSingle()).playerSide, 'black');
    expect(await app.db.readSetting(SettingKey.playerName), 'Bram');
  });

  testWidgets('imports a file, and copes with one it cannot open', (
    tester,
  ) async {
    var broken = true;
    await app.pump(
      tester,
      overrides: [
        pickPgnProvider.overrideWithValue(() async {
          if (broken) throw PlatformException(code: 'gone');
          return _pgn;
        }),
      ],
    );
    await openReview(tester);
    await tapText(tester, 'Import games');
    await tapText(tester, 'Open file');
    expect(find.text('This file could not be opened.'), findsOneWidget);
    broken = false;
    await tapText(tester, 'Open file');
    expect(find.text('1 game found'), findsOneWidget);
  });

  testWidgets('opens a game shared by another app', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SharedPgn.channel,
      (call) async => Uint8List.fromList(_pgn.codeUnits),
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SharedPgn.channel,
        null,
      ),
    );
    await app.pump(tester);
    expect(find.text('1 game found'), findsOneWidget);
  });

  testWidgets('finds a blunder, explains it and lets you retry', (
    tester,
  ) async {
    await openGame(tester, player: 'Bram');
    await tapText(tester, 'Find my mistakes');
    expect(find.text('3… Nf6 · Blunder'), findsOneWidget);
    expect(find.text('Winning chances fell from 50% to 0%.'), findsOneWidget);
    expect(
      find.text('Why Qxf7# is strong: It is checkmate at once.'),
      findsOneWidget,
    );
    // The answer stays hidden, so trying again is worth it.
    expect(find.textContaining('is better'), findsNothing);
    await tapText(tester, 'Try again');
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    await playMove(tester, 'g8f6', orientation: Side.black);
    expect(find.text('That is not the best move. Look again.'), findsOneWidget);
    // Not the first choice, but about as good.
    await playMove(tester, 'd8e7', orientation: Side.black);
    expect(find.text('In the game you played Nf6.'), findsOneWidget);
    final attempt = await app.db.select(app.db.attempts).getSingle();
    expect(attempt.cardId, startsWith('mistake:'));
    expect(await app.db.readSetting(SettingKey.trainingRating), isNull);
  });

  testWidgets('shows the better move on request', (tester) async {
    await openGame(tester, player: 'Bram');
    await tapText(tester, 'Find my mistakes');
    await tapText(tester, 'Show on the board');
    expect(find.text('Why g6 is better'), findsOneWidget);
    expect(find.text('3. Bc4'), findsOneWidget);
    expect(find.text('What goes wrong after Nf6'), findsOneWidget);
    expect(find.text('The line ends in checkmate.'), findsOneWidget);
    expect(
      find.text('Winning chances: 50% after g6, 0% after Nf6.'),
      findsOneWidget,
    );
    // Both lines can be played on the board.
    await tapText(tester, 'Play it from Nf6');
    expect(find.text('3… Nf6'), findsOneWidget);
    await tester.tap(find.byTooltip('Next move'));
    await tester.pumpAndSettle();
    expect(find.text('4. Qxf7#'), findsOneWidget);
    await tapText(tester, 'Back to the game');
    expect(find.text('3. Bc4'), findsOneWidget);
  });

  testWidgets('explains any move after the analysis', (tester) async {
    await openGame(tester, player: 'Bram');
    expect(find.text('Explain this move'), findsNothing);
    await tapText(tester, 'Find my mistakes');
    await tester.ensureVisible(find.byTooltip('Last position'));
    await tester.tap(find.byTooltip('Last position'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Explain this move');
    expect(find.text('Qxf7# was the best move'), findsOneWidget);
    expect(find.text('It is checkmate at once.'), findsOneWidget);
    expect(find.text('It takes the pawn on f7.'), findsOneWidget);
    // It names the piece and the square, in that order.
    expect(
      lookupAppLocalizations(const Locale('en')).factSaves('the knight', 'f3'),
      'On f3, the knight was in danger. This move gets it away from there.',
    );
  });

  testWidgets('steps through the moves', (tester) async {
    await openGame(tester, player: 'Anna');
    await tester.tap(find.byTooltip('Next move'));
    await tester.pumpAndSettle();
    expect(find.text('1. e4'), findsOneWidget);
    await tester.tap(find.byTooltip('Last position'));
    await tester.pumpAndSettle();
    expect(find.text('4. Qxf7#'), findsOneWidget);
  });

  testWidgets('asks for the side when it is unknown', (tester) async {
    await openGame(tester);
    await tapText(tester, 'Black');
    expect(find.text('Which side did you play?'), findsNothing);
  });

  testWidgets('deletes a game after asking', (tester) async {
    await openGame(tester);
    await tester.tap(find.byTooltip('Delete game'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Anna – Bram'), findsNothing);
    expect(await app.db.select(app.db.games).get(), isEmpty);
  });

  testWidgets('fits a small screen with large text', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 568)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await openGame(tester);
    await tapText(tester, 'Find my mistakes');
    expect(find.text('3… Nf6 · Blunder'), findsOneWidget);
  });

  group('analysis', () {
    late ScriptedEngine engine;
    late ProviderContainer container;

    Future<Game> prepare(WidgetTester tester) async {
      engine = ScriptedEngine(reply: _engine);
      app.engine = EngineService(() async => engine);
      await games().add([ParsedGame.fromPgn(_pgn)], playerName: 'Bram');
      await app.pump(tester);
      container = ProviderScope.containerOf(
        tester.element(find.byType(NavigationBar)),
      );
      return app.db.select(app.db.games).getSingle();
    }

    int searches() => engine.sent.where((c) => c.startsWith('go ')).length;

    testWidgets('continues after being stopped', (tester) async {
      final game = await prepare(tester);
      const known = EngineLine(
        rank: 1,
        depth: 9,
        moves: ['e2e4'],
        centipawns: 0,
      );
      for (var ply = 0; ply < 4; ply++) {
        await games().saveEvaluation(game.id, ply, known);
      }
      engine.silent = true;
      final controller = container.read(analysisProvider.notifier);
      final first = controller.start(game);
      await tester.pump();
      expect(searches(), 1);
      controller.stop();
      await tester.pumpAndSettle();
      await first;
      expect(container.read(analysisProvider), isNull);
      expect(await games().evaluations(game.id), hasLength(4));

      engine
        ..silent = false
        ..sent.clear();
      await controller.start(game);
      // Three open positions and one closer look; the mate needs no engine.
      expect(searches(), 4);
      expect(await app.db.select(app.db.mistakes).get(), hasLength(1));
    });

    testWidgets('pauses while the app is in the background', (tester) async {
      final game = await prepare(tester);
      engine.silent = true;
      final controller = container.read(analysisProvider.notifier);
      final first = controller.start(game);
      await tester.pump();
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pump();
      await first;
      expect(container.read(analysisProvider), isNull);
      engine.silent = false;
      for (final state in [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();
      expect(await app.db.select(app.db.mistakes).get(), hasLength(1));
    });

    testWidgets('reports an engine that keeps failing', (tester) async {
      await games().add([ParsedGame.fromPgn(_pgn)]);
      app.engine = EngineService(() async => throw StateError('no engine'));
      await app.pump(tester);
      await openReview(tester);
      await tapText(tester, 'Anna – Bram');
      await tapText(tester, 'Find my mistakes');
      expect(find.textContaining('stopped unexpectedly'), findsOneWidget);
      expect(find.text('Find my mistakes'), findsOneWidget);
    });
  });
}
