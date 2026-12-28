import 'dart:convert';
import 'dart:io' as io;
import 'dart:typed_data';

import 'package:blunderguard/app/app.dart';
import 'package:blunderguard/app/router.dart';
import 'package:blunderguard/data/database.dart';
import 'package:blunderguard/features/board/board_changes.dart';
import 'package:blunderguard/features/board/position_board.dart';
import 'package:blunderguard/features/board3d/army_stage.dart';
import 'package:blunderguard/features/board3d/board3d_settings.dart';
import 'package:blunderguard/features/board3d/board_3d.dart';
import 'package:blunderguard/features/board3d/board_camera.dart';
import 'package:blunderguard/features/board3d/daylight.dart';
import 'package:blunderguard/features/board3d/looks.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vector_math/vector_math.dart' as vm;

import '../support.dart';

void main() {
  group('changes', () {
    (Position, Position, Move) after(String fen, String uci) {
      final before = Chess.fromSetup(Setup.parseFen(fen));
      final move = Move.parse(uci)!;
      return (before, before.play(move), move);
    }

    String describe(String fen, String uci) {
      final (before, next, move) = after(fen, uci);
      final changes = BoardChanges.between(before, next, move)!;
      final travels = [
        for (final t in changes.travels)
          '${t.piece.role.name} ${t.from.name}${t.to.name}'
              '${t.arrives == t.piece ? '' : ' ${t.arrives.role.name}'}',
      ]..sort();
      return [
        ...travels,
        if (changes.taken case final square?) 'takes ${square.name}',
      ].join(', ');
    }

    test('describe every kind of move', () {
      const castle = 'r3k2r/8/8/8/8/8/8/R3K2R w KQkq - 0 1';
      expect(describe(kInitialFEN, 'g1f3'), 'knight g1f3');
      expect(describe(castle, 'e1g1'), 'king e1g1, rook h1f1');
      expect(describe(castle, 'e1c1'), 'king e1c1, rook a1d1');
      expect(describe(castle, 'h1h8'), 'rook h1h8, takes h8');
      expect(
        describe('4k3/8/8/3pP3/8/8/8/4K3 w - d6 0 1', 'e5d6'),
        'pawn e5d6, takes d5',
      );
      expect(
        describe('1n2k3/P7/8/8/8/8/8/4K3 w - - 0 1', 'a7b8n'),
        'pawn a7b8 knight, takes b8',
      );
      expect(
        describe('4k3/8/8/8/8/8/p7/4K3 b - - 0 1', 'a2a1q'),
        'pawn a2a1 queen',
      );
    });

    test('take longer when more happens', () {
      BoardChanges of(String fen, String uci) {
        final before = Chess.fromSetup(Setup.parseFen(fen));
        final move = Move.parse(uci)!;
        return BoardChanges.between(before, before.play(move), move)!;
      }

      const castle = 'r3k2r/8/8/8/8/8/8/R3K2R w KQkq - 0 1';
      expect(of(castle, 'h1h2').busy, isFalse);
      expect(of(castle, 'h1h8').busy, isTrue);
      expect(of(castle, 'e1g1').busy, isTrue);
      expect(of('7k/P7/8/8/8/8/8/K7 w - - 0 1', 'a7a8q').busy, isTrue);
      for (final motion in BoardMotion.values.skip(1)) {
        expect(
          motion.duration(long: true),
          greaterThan(motion.duration(long: false)),
        );
      }
    });

    test('are none for undo, loading or an unrelated position', () {
      final (before, next, move) = after(kInitialFEN, 'e2e4');
      expect(BoardChanges.between(next, before, move), isNull);
      expect(BoardChanges.between(before, next, null), isNull);
      expect(BoardChanges.between(before, before, move), isNull);
    });
  });

  test('every square can be tapped from every side and angle', () {
    const size = 400.0;
    for (final side in Side.values) {
      for (final degrees in [
        30.0,
        for (final v in BoardView.values) v.degrees,
      ]) {
        for (final turned in [-BoardCamera.maxTurn, 0.0, BoardCamera.maxTurn]) {
          final camera = BoardCamera(
            side: side,
            degrees: degrees,
            turned: turned,
          );
          final reason = '$side $degrees $turned';
          for (final square in Square.values) {
            final at = camera.screen(squareCentre(square), size);
            expect(camera.squareAt(at, size), square, reason: reason);
          }
          for (final x in [-4.35, 4.35]) {
            for (final z in [-4.35, 4.35]) {
              final corner = camera.screen(vm.Vector3(x, 0, z), size);
              expect(
                const Rect.fromLTWH(0, 0, size, size).contains(corner),
                isTrue,
                reason: '$reason corner $corner',
              );
            }
          }
          expect(camera.squareAt(const Offset(-900, 200), size), isNull);
        }
      }
      // The player's own first rank is at the bottom, with a1 on White's left.
      final camera = BoardCamera(side: side, degrees: 54);
      final a1 = camera.screen(squareCentre(Square.a1), size);
      final h8 = camera.screen(squareCentre(Square.h8), size);
      expect(a1.dy > h8.dy, side == Side.white);
      expect(a1.dx < h8.dx, side == Side.white);
    }
  });

  test('zooming keeps every square within reach', () {
    const size = 400.0;
    final whole = BoardCamera(side: Side.white, degrees: 38);
    final (same, _) = whole.zoomed(1, vm.Vector3(3, 0, 3));
    expect(same.camera.position, whole.camera.position);
    // Further away, the board gets smaller but stays in the middle.
    final (far, _) = whole.zoomed(BoardCamera.minZoom, vm.Vector3(3, 0, 3));
    final a1 = far.screen(squareCentre(Square.a1), size);
    expect(a1.dx, greaterThan(size * 0.15));
    expect(far.squareAt(a1, size), Square.a1);
    // From nearby, every corner can be brought into view and tapped.
    for (final square in [Square.a1, Square.h1, Square.a8, Square.h8]) {
      final (near, shift) = whole.zoomed(
        BoardCamera.maxZoom,
        squareCentre(square) * 9,
      );
      expect(shift.x.abs(), lessThanOrEqualTo(4));
      final at = near.screen(squareCentre(square), size);
      expect(
        const Rect.fromLTWH(0, 0, size, size).contains(at),
        isTrue,
        reason: '$square $at',
      );
      expect(near.squareAt(at, size), square);
    }
    // The other side of the board is behind the camera then.
    final (near, _) = whole.zoomed(BoardCamera.maxZoom, vm.Vector3(0, 0, -9));
    expect(near.visible(vm.Vector3(0, 0, 9), size), isNull);
  });

  test('every theme has its files, both names and all its colours', () {
    final looks = Looks(
      jsonDecode(io.File('assets/board3d/looks.json').readAsStringSync())
          as Map<String, dynamic>,
    );
    Set<String> nodes(String path) {
      final bytes = io.File(path).readAsBytesSync();
      final length = ByteData.sublistView(
        bytes,
        12,
      ).getUint32(0, Endian.little);
      final json = jsonDecode(
        utf8.decode(bytes.sublist(20, 20 + length)),
      ) as Map<String, dynamic>;
      return {
        for (final node in json['nodes'] as List)
          (node as Map<String, dynamic>)['name'] as String,
      };
    }

    for (final theme in [...looks.places, ...looks.armies]) {
      for (final picture in switch (theme) {
        final Army army => Side.values.map(army.picture),
        final Place place => [place.picture],
      }) {
        expect(io.File(picture).existsSync(), isTrue, reason: picture);
      }
      expect(theme.name(const Locale('en')), isNotEmpty);
      expect(theme.name(const Locale('nl')), isNotEmpty);
    }
    for (final place in looks.places) {
      final parts = [
        for (final name in nodes(place.model)) name.split('.').first.split('_'),
      ];
      // The app has a material for each of these.
      expect(
        {
          'solid', 'shine', 'glow', 'trim', 'frame', 'leaf', //
          if (place.water != null) 'water',
          if (place.molten != null) 'molten',
          if (place.veil != null) 'veil',
        },
        containsAll({for (final [_, kind] in parts) kind}),
        reason: place.id,
      );
      expect(
        {for (final [model, _] in parts) model},
        containsAll({for (final mover in place.movers) mover.model}),
        reason: place.id,
      );
    }
    for (final army in looks.armies) {
      final parts = [for (final name in nodes(army.model)) name.split('_')];
      expect(
        // Some armies also have a shape for moving.
        {for (final part in parts) part.first.replaceFirst('move', '')},
        {for (final role in Role.values) role.name},
        reason: army.id,
      );
      for (final side in Side.values) {
        expect(
          army.colours[side]!.keys,
          containsAll({
            for (final part in parts) part.elementAtOrNull(1) ?? 'side',
          }),
          reason: '${army.id} $side',
        );
      }
      for (final kind in ['normal', 'surface', 'glow', 'white', 'black']) {
        expect(
          io.File(army.skin(kind)).existsSync(),
          army.sculpted,
          reason: '${army.id} $kind',
        );
      }
    }
    expect({
      for (final p in looks.places) p.id,
    }, hasLength(looks.places.length));
    expect({
      for (final a in looks.armies) a.id,
    }, hasLength(looks.armies.length));

    final look = looks.parse('winter,vikings,robots');
    expect('$look', 'winter,vikings,robots');
    expect('${looks.parse('gone,vikings')}', 'classic,vikings,classic');
    expect('${looks.parse(null)}', 'classic,classic,classic');
  });

  testWidgets('a board and an army for each side can be chosen', (
    tester,
  ) async {
    final app = TestApp();
    await app.pump(tester);
    ProviderScope.containerOf(tester.element(find.byType(BlunderGuardApp)))
        .read(routerProvider)
        .go(Routes.look);
    await tester.pumpAndSettle();
    await tapText(tester, 'Sunset');
    await tester.pumpAndSettle();
    expect(await app.db.readSetting(SettingKey.dayTime), 'sunset');
    await tapText(tester, 'Winter kingdom');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(Tab, 'White'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Vikings');
    await tester.pumpAndSettle();
    expect(
      await app.db.readSetting(SettingKey.boardLook),
      'winter,vikings,classic',
    );

    // From close by first. Without 3D there is a picture instead.
    await tester.tap(find.widgetWithText(Tab, 'Black'));
    await tester.pumpAndSettle();
    final closer = find.byTooltip('Look closer: Robots');
    await tester.ensureVisible(closer);
    await tester.pumpAndSettle();
    await tester.tap(closer);
    await tester.pumpAndSettle();
    expect(find.byType(ArmyStage), findsOneWidget);
    await tapText(tester, 'Show a move');
    await tester.pumpAndSettle();
    await tapText(tester, 'Use these pieces');
    await tester.pumpAndSettle();
    expect(find.byType(ArmyStage), findsNothing);
    expect(
      await app.db.readSetting(SettingKey.boardLook),
      'winter,vikings,robots',
    );

    await tester.tap(find.byTooltip('Back to the standard board and pieces'));
    await tester.pumpAndSettle();
    expect(
      await app.db.readSetting(SettingKey.boardLook),
      'classic,classic,classic',
    );
    expect(
      find.byTooltip('Back to the standard board and pieces'),
      findsNothing,
    );
  });

  test('nothing that moves comes between the player and the board', () {
    final looks = Looks(
      jsonDecode(io.File('assets/board3d/looks.json').readAsStringSync())
          as Map<String, dynamic>,
    );
    for (final place in looks.places) {
      for (final mover in place.movers) {
        for (var i = 0; i < mover.count; i++) {
          for (var t = 0.0; t < 900; t += 0.7) {
            final at = mover.at(i, t).getTranslation();
            expect(
              at.y,
              lessThan(sightLimit(at.x, at.z)),
              reason: '${place.id} ${mover.model} at $t',
            );
          }
        }
      }
    }
  });

  test('the light follows the clock', () {
    DayTime at(int hour) => DayTime.at(DateTime(2026, 6, 1, hour));
    expect(at(7), DayTime.morning);
    expect(at(13), DayTime.afternoon);
    expect(at(19), DayTime.sunset);
    expect(at(23), DayTime.night);
    expect(at(2), DayTime.night);
  });

  group('without 3D graphics', () {
    late TestApp app;
    setUp(() => app = TestApp());

    Future<void> startGame(WidgetTester tester) async {
      await app.pump(tester);
      await tester.tap(navigation(2));
      await tester.pumpAndSettle();
      await tapText(tester, 'Start game');
      await tester.pumpAndSettle();
    }

    testWidgets('the normal board comes back and still works', (tester) async {
      await startGame(tester);
      await tapText(tester, '3D board');
      await tester.pumpAndSettle();
      expect(find.textContaining('cannot show the 3D board'), findsOneWidget);
      expect(find.byType(Board3D), findsNothing);
      expect(await app.db.readSetting(SettingKey.board3d), isNull);
      await playMove(tester, 'e2e4');
      expect(find.textContaining('1. e4'), findsOneWidget);
    });

    testWidgets('a start that never finished is not tried again', (
      tester,
    ) async {
      await app.db.setSetting(SettingKey.board3d, 'starting');
      await startGame(tester);
      expect(find.byType(PositionBoard), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
      expect(await app.db.readSetting(SettingKey.board3d), isNull);
    });
  });
}
