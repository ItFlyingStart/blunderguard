import 'dart:convert';
import 'dart:math' show max;

import 'package:blunderguard/app/providers.dart';
import 'package:blunderguard/data/database.dart';
import 'package:blunderguard/features/board3d/armies.dart';
import 'package:blunderguard/features/board3d/board3d_settings.dart';
import 'package:blunderguard/features/board3d/board_3d.dart';
import 'package:blunderguard/features/board3d/board_camera.dart';
import 'package:blunderguard/features/board3d/daylight.dart';
import 'package:blunderguard/features/board3d/looks.dart';
import 'package:blunderguard/l10n/app_localizations.dart';
import 'package:dartchess/dartchess.dart';
import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

/// Taps real places on the 3D board, which only a device can draw.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> frames(WidgetTester tester, int milliseconds) async {
    for (var t = 0; t < milliseconds; t += 50) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  testWidgets('plays every kind of move in 3D and takes them back', (
    tester,
  ) async {
    final db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(db.close);
    await db.setSetting(SettingKey.board3d, 'on');
    final shown = ValueNotifier<(Position, Move?, Side)>((
      Chess.initial,
      null,
      Side.white,
    ));
    var failed = false;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) =>
                  ref.watch(board3dProvider).value == null
                  ? const SizedBox()
                  : ValueListenableBuilder(
                      valueListenable: shown,
                      builder: (context, value, _) => Board3D(
                        position: value.$1,
                        lastMove: value.$2,
                        orientation: value.$3,
                        size: 340,
                        onMove: (move) =>
                            shown.value = (value.$1.play(move), move, value.$3),
                        onUnavailable: () => failed = true,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
    final board = find.byKey(const ValueKey('board3d'));
    for (var i = 0; i < 100; i++) {
      await frames(tester, 100);
      if (find.byType(CircularProgressIndicator).evaluate().isEmpty &&
          board.evaluate().isNotEmpty) {
        break;
      }
    }
    expect(failed, isFalse, reason: 'the 3D board did not start');

    Future<void> play(String fen, String uci, {String? promoteTo}) async {
      final before = Chess.fromSetup(Setup.parseFen(fen));
      shown.value = (before, null, before.turn);
      await frames(tester, 200);
      final camera = BoardCamera(
        side: before.turn,
        degrees: BoardView.angled.degrees,
      );
      for (final name in [uci.substring(0, 2), uci.substring(2, 4)]) {
        final at = camera.screen(squareCentre(Square.fromName(name)), 340);
        await tester.tapAt(tester.getTopLeft(board) + at);
        await frames(tester, 150);
      }
      if (promoteTo != null) {
        await tester.tap(find.text(promoteTo));
        await frames(tester, 400);
      }
      final move = Move.parse(uci)!;
      expect(shown.value.$1.fen, before.play(move).fen, reason: uci);
      // Undo while the pieces still move, and then let another move finish.
      shown.value = (before, null, before.turn);
      await frames(tester, 100);
      shown.value = (before.play(move), move, before.turn);
      await frames(tester, 900);
      expect(tester.takeException(), isNull, reason: uci);
    }

    const castle = 'r3k2r/8/8/8/8/8/8/R3K2R';
    await play(kInitialFEN, 'g1f3');
    await play('$castle w KQkq - 0 1', 'e1g1');
    await play('$castle b KQkq - 0 1', 'e8c8');
    await play('$castle w KQkq - 0 1', 'h1h8');
    await play('4k3/8/8/3pP3/8/8/8/4K3 w - d6 0 1', 'e5d6');
    await play(
      '1n2k3/P7/8/8/8/8/8/4K3 w - - 0 1',
      'a7b8n',
      promoteTo: 'White knight',
    );
    await play(
      '4k3/8/8/8/8/8/p7/4K3 b - - 0 1',
      'a2a1q',
      promoteTo: 'Black queen',
    );

    // Two fingers zoom in and out, and a button shows the whole board again.
    final container = ProviderScope.containerOf(tester.element(board));
    Future<void> pinch(double from, double to) async {
      final middle = tester.getCenter(board);
      final left = await tester.startGesture(middle - Offset(from, 0));
      final right = await tester.startGesture(middle + Offset(from, 0));
      for (var i = 1; i <= 8; i++) {
        final far = Offset(from + (to - from) * i / 8, 0);
        await left.moveTo(middle - far);
        await right.moveTo(middle + far);
        await frames(tester, 50);
      }
      await left.up();
      await right.up();
      await frames(tester, 200);
    }

    await pinch(40, 100);
    expect(container.read(boardZoomProvider), greaterThan(1.5));
    await tester.tap(find.byTooltip('Show the whole board'));
    await frames(tester, 200);
    expect(container.read(boardZoomProvider), 1);
    await pinch(100, 60);
    expect(container.read(boardZoomProvider), lessThan(0.9));
    await tester.tap(find.byTooltip('Show the whole board'));
    await frames(tester, 200);

    // Every time of day, with the world at rest and moving.
    for (final time in DayTime.values) {
      await db.setSetting(SettingKey.dayTime, time.name);
      await db.setSetting(
        SettingKey.livingWorld,
        time.index.isEven ? 'off' : null,
      );
      await frames(tester, 1200);
      expect(failed, isFalse, reason: time.name);
      expect(tester.takeException(), isNull, reason: time.name);
    }

    // Every board and army loads and is drawn.
    final looks = await container.read(looksProvider.future);
    final count = max(looks.places.length, looks.armies.length);
    for (var i = 1; i < count; i++) {
      final army = looks.armies[i % looks.armies.length];
      final place = looks.places[i % looks.places.length];
      await db.setSetting(
        SettingKey.boardLook,
        '${place.id},${army.id},${army.id}',
      );
      await frames(tester, 1500);
      expect(failed, isFalse, reason: '${place.id} ${army.id}');
      expect(tester.takeException(), isNull, reason: '${place.id} ${army.id}');
    }

    // The board would hide a broken army behind the classic one, so load each
    // of them without another to fall back on.
    final loader = ArmyLoader();
    for (final army in looks.armies) {
      for (final side in Side.values) {
        final pieces = await loader.load(army, side, spare: army);
        expect(pieces.keys, containsAll(Role.values), reason: army.id);
      }
    }

    // The classic pieces take over when a model or a picture is missing.
    final json = jsonDecode(
      await rootBundle.loadString('assets/board3d/looks.json'),
    ) as Map<String, dynamic>;
    final armies = (json['armies'] as List).cast<Map<String, dynamic>>();
    final classic = looks.armies.first;
    final expected = await loader.load(classic, Side.white, spare: classic);
    for (final broken in [
      Army({...armies.last, 'id': 'missing'}),
      Army({...armies.first, 'sculpted': true}),
    ]) {
      await expectLater(
        loader.load(broken, Side.white, spare: broken),
        throwsA(anything),
      );
      final pieces = await loader.load(broken, Side.white, spare: classic);
      expect(
        pieces[Role.king]!.stands.primitives.first.geometry,
        same(expected[Role.king]!.stands.primitives.first.geometry),
      );
    }

    // Drawn long enough without trouble, so the next start may use it again.
    await frames(tester, 3500);
    expect(await db.readSetting(SettingKey.board3d), 'on');
    expect(failed, isFalse);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });
}
