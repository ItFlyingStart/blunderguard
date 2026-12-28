import 'package:blunderguard/data/database.dart';
import 'package:blunderguard/domain/pgn_import.dart';
import 'package:blunderguard/engine/engine_service.dart';
import 'package:dartchess/dartchess.dart' show Position, Side;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support.dart';

void main() {
  late TestApp app;
  setUp(() => app = TestApp());

  /// Plays Black's side of the fool's mate.
  List<String> foolsMate(Position position) {
    final move = position.fullmoves == 1 ? 'e7e5' : 'd8h4';
    return ['info depth 1 multipv 1 score cp 0 pv $move', 'bestmove $move'];
  }

  Future<void> start(WidgetTester tester, {String side = 'White'}) async {
    await tester.tap(navigation(2));
    await tester.pumpAndSettle();
    await tapText(tester, side);
    await tester.pumpAndSettle();
    await tapText(tester, 'Start game');
    await tester.pumpAndSettle();
  }

  testWidgets('plays a game to checkmate and saves it', (tester) async {
    app.engineReply = foolsMate;
    await app.pump(tester);
    await start(tester);
    await playMove(tester, 'f2f3');
    expect(find.text('Your move.'), findsOneWidget);
    expect(find.text('1. f3 e5'), findsOneWidget);
    // Everything so far can be copied during the game.
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    await tapText(tester, 'Copy the moves');
    await tester.pumpAndSettle();
    expect(copied, '1. f3 e5');
    expect(find.text('Copied. You can paste it anywhere.'), findsOneWidget);
    await tapText(tester, 'Copy the game (PGN)');
    await tester.pumpAndSettle();
    expect(ParsedGame.fromPgn(copied!).sans, ['f3', 'e5']);
    await playMove(tester, 'g2g4');
    expect(find.text('You lost.'), findsOneWidget);
    expect(find.text('By checkmate'), findsOneWidget);
    final saved = await app.db.select(app.db.games).getSingle();
    expect(saved.playedInApp, isTrue);
    expect(saved.pgn, contains('Qh4#'));
    expect(await app.db.readSetting(SettingKey.currentGame), isNull);
    await tester.tap(find.text('New game'));
    await tester.pumpAndSettle();
    expect(find.text('Your colour'), findsOneWidget);
  });

  testWidgets('the computer opens when you play Black', (tester) async {
    await app.pump(tester);
    await start(tester, side: 'Black');
    expect(find.text('Your move.'), findsOneWidget);
    await playMove(tester, 'e7e5', orientation: Side.black);
    expect(find.textContaining('e5'), findsOneWidget);
  });

  testWidgets('undo takes back both moves', (tester) async {
    app.engineReply = foolsMate;
    await app.pump(tester);
    await start(tester);
    await playMove(tester, 'f2f3');
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('1. f3 e5'), findsNothing);
    expect(find.text('Your move.'), findsOneWidget);
  });

  testWidgets('resigning asks first', (tester) async {
    app.engineReply = foolsMate;
    await app.pump(tester);
    await start(tester);
    await playMove(tester, 'f2f3');
    await tester.tap(find.text('Resign'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Your move.'), findsOneWidget);
    await tester.tap(find.text('Resign'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Resign'));
    await tester.pumpAndSettle();
    expect(find.text('By resignation'), findsOneWidget);
  });

  testWidgets('continues a game after the app was closed', (tester) async {
    // Closed while the computer was to move.
    await app.db.setSetting(
      SettingKey.currentGame,
      '{"side":"white","level":"level4","moves":"f2f3"}',
    );
    app.engineReply = foolsMate;
    await app.pump(tester);
    await tester.tap(navigation(2));
    await tester.pumpAndSettle();
    expect(find.text('1. f3 e5'), findsOneWidget);
    expect(find.text('Opponent: level 4 of 8'), findsOneWidget);
  });

  testWidgets('a damaged saved game is dropped', (tester) async {
    await app.db.setSetting(SettingKey.currentGame, '{"side":');
    await app.pump(tester);
    await tester.tap(navigation(2));
    await tester.pumpAndSettle();
    expect(find.text('Your colour'), findsOneWidget);
  });

  testWidgets('a broken engine can be retried', (tester) async {
    var broken = true;
    app.engine = EngineService(() async {
      if (broken) throw StateError('no engine');
      return ScriptedEngine(reply: foolsMate);
    });
    await app.pump(tester);
    await start(tester);
    await playMove(tester, 'f2f3');
    expect(find.text('The computer opponent stopped working.'), findsOneWidget);
    broken = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('1. f3 e5'), findsOneWidget);
  });
}
