import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:blunderguard/app/providers.dart';
import 'package:blunderguard/app/theme.dart';
import 'package:blunderguard/data/database.dart';
import 'package:blunderguard/domain/pgn_import.dart';
import 'package:blunderguard/features/board3d/board3d_settings.dart';
import 'package:blunderguard/features/board3d/board_3d.dart';
import 'package:blunderguard/features/board3d/board_camera.dart';
import 'package:blunderguard/features/board3d/daylight.dart';
import 'package:blunderguard/features/board3d/look_screen.dart';
import 'package:blunderguard/features/board3d/looks.dart';
import 'package:blunderguard/features/review/analysis_controller.dart';
import 'package:blunderguard/features/review/game_screen.dart';
import 'package:blunderguard/features/review/move_explanation.dart';
import 'package:blunderguard/features/settings/settings_screen.dart';
import 'package:blunderguard/l10n/app_localizations.dart';
import 'package:dartchess/dartchess.dart';
import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vector_math/vector_math.dart' as vm;

/// Not a test: makes pictures of the real 3D board. Each one is
/// `board:white army:black army`, and optionally `:time of day`, `:view`,
/// `:side` and `:position`. `picker` is the screen to choose them, and
/// `contrast` measures the colours of every board into a table.
/// See docs/visual-upgrade/NOTES.md.
const _wanted = String.fromEnvironment('PICTURES');
const _size = 400.0;

const _reviewed = '''
[White "Anna"]
[Black "Bram"]
[Result "0-1"]

1. e4 e5 2. Nf3 Nc6 3. Bc4 Bc5 4. h3 Nf6 5. a4 Nxe4 6. O-O Nf6 7. Ng5 d5
8. Bb3 h6 9. Nxf7 Kxf7 10. Qf3 Nd4 11. Qc3 Nxb3 12. Qxe5 Nxa1 13. b4 Re8
14. Qf4 Bd6 15. Qd4 c5 0-1
''';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('pictures', timeout: const Timeout(Duration(minutes: 9)), (
    tester,
  ) async {
    Future<void> frames(int milliseconds) async {
      for (var t = 0; t < milliseconds; t += 50) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    final db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(db.close);
    await db.setSetting(SettingKey.board3d, 'on');
    await db.setSetting(SettingKey.livingWorld, 'off');
    await db.setSetting(SettingKey.boardMotion, BoardMotion.off.name);
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        analysisEffortProvider.overrideWithValue((
          normal: 15000,
          closer: 40000,
        )),
      ],
    );
    addTearDown(container.dispose);
    final looks = await container.read(looksProvider.future);
    final picture = GlobalKey();
    final shown = ValueNotifier<Widget>(const SizedBox());
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildTheme(),
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: RepaintBoundary(
            key: picture,
            child: ValueListenableBuilder(
              valueListenable: shown,
              builder: (_, child, _) => child,
            ),
          ),
        ),
      ),
    );

    final wanted = _wanted.isNotEmpty
        ? _wanted.split(',')
        : [
            for (final army in looks.armies) 'winter:${army.id}:${army.id}',
            for (final place in looks.places) '${place.id}:classic:classic',
            'picker',
          ];
    final done = <String, String>{};
    for (final name in wanted) {
      if (name == 'contrast') {
        final table = StringBuffer(_Contrast.header);
        for (final place in looks.places) {
          for (final time in DayTime.values) {
            await db.setSetting(SettingKey.dayTime, time.name);
            await db.setSetting(
              SettingKey.boardLook,
              '${place.id},classic,classic',
            );
            shown.value = Center(
              child: SizedBox.square(
                dimension: _size,
                child: Board3D(
                  key: ValueKey('$place $time'),
                  position: Chess.fromSetup(Setup.parseFen(_Contrast.fen)),
                  lastMove: Move.parse('a3a4'),
                  orientation: Side.white,
                  size: _size,
                  onUnavailable: () => fail('no 3D on this device'),
                ),
              ),
            );
            await frames(1300);
            final image = await _image(picture, const Size.square(_size));
            final data = await image.toByteData();
            table.writeln(
              '| ${place.id} | ${time.name} | '
              '${_Contrast(data!, image.width).row()} |',
            );
            image.dispose();
          }
        }
        done['contrast.md'] = base64Encode(utf8.encode('$table'));
        continue;
      }
      if (name == 'picker') {
        shown.value = const LookScreen();
        await frames(1500);
        for (final (page, tab) in ['Board', 'White', 'Black'].indexed) {
          await tester.tap(find.widgetWithText(Tab, tab));
          await frames(900);
          done['picker-$page'] = await _shot(picture);
        }
        continue;
      }
      if (name == 'settings') {
        shown.value = const SettingsScreen();
        await frames(1500);
        done[name] = await _shot(picture);
        continue;
      }
      if (name == 'review') {
        // A game with quiet and with sharp mistakes, explained move by move.
        final game = ParsedGame.fromPgn(_reviewed);
        await container.read(gamesProvider).add([game], playerName: 'Anna');
        final row = await db.select(db.games).getSingle();
        await tester.runAsync(
          () => container.read(analysisProvider.notifier).start(row),
        );
        shown.value = GameScreen(id: row.id);
        await frames(1500);
        final all = StringBuffer();
        final explain = find.text('Explain this move');
        for (var ply = 0; ply < game.moves.length; ply++) {
          await tester.tap(find.byTooltip('Next move'));
          await frames(400);
          if (ply == 8) done['review-1'] = await _shot(picture);
          await tester.ensureVisible(explain);
          await tester.tap(explain);
          await frames(200);
          all.writeln('\n## ${game.moveLabel(ply)}');
          for (final text in tester.widgetList<Text>(
            find.descendant(
              of: find.byType(MoveExplanation),
              matching: find.byType(Text),
            ),
          )) {
            all.writeln('- ${text.data}');
          }
          if (ply == 8) done['review-2'] = await _shot(picture);
          await tester.ensureVisible(find.byTooltip('Next move'));
          await frames(100);
        }
        done['explanations.md'] = base64Encode(utf8.encode('$all'));
        continue;
      }
      if (name.split(':') case ['stage', final id, final side]) {
        shown.value = Material(
          child: ArmyDetails(
            key: ValueKey(name),
            army: looks.armies.firstWhere((a) => a.id == id),
            side: Side.values.byName(side),
            spare: looks.armies.first,
            chosen: false,
            onChosen: () {},
          ),
        );
        await frames(2500);
        done[name.replaceAll(':', '-')] = await _shot(picture);
        continue;
      }
      final [place, white, black, ...more] = name.split(':');
      String option(int i, String otherwise) =>
          more.length > i && more[i].isNotEmpty ? more[i] : otherwise;
      await db.setSetting(SettingKey.dayTime, option(0, 'afternoon'));
      await db.setSetting(SettingKey.boardLook, '$place,$white,$black');
      final view = BoardView.values.byName(option(1, 'angled'));
      while (container.read(boardViewProvider) != view) {
        container.read(boardViewProvider.notifier).next();
      }
      final fen = option(3, kInitialFEN).replaceAll('_', ' ');
      shown.value = Center(
        child: SizedBox(
          width: _size,
          height: _size,
          child: Board3D(
            key: ValueKey(name),
            position: Chess.fromSetup(Setup.parseFen(fen)),
            orientation: Side.values.byName(option(2, 'white')),
            size: _size,
            onUnavailable: () => fail('no 3D on this device'),
          ),
        ),
      );
      await frames(1700);
      done[name.replaceAll(':', '-').split('/').first] = await _shot(
        picture,
        const Size.square(_size),
      );
    }
    binding.reportData = done;
    shown.value = const SizedBox();
    await frames(200);
  });
}

/// Reads the colours, after lighting, of pieces and squares in a picture.
class _Contrast {
  const _Contrast(this.pixels, this.width);

  static const fen = '4k3/8/8/1B1Pp3/3Pp3/8/8/4K3 b - - 0 1';
  static const header = '''
| Board | Time | White piece on light square | Black piece on dark square | White on dark | Black on light | Light and dark square | Shading of white | Last move, light | Last move, dark | Check |
|---|---|---|---|---|---|---|---|---|---|---|
''';

  final ByteData pixels;
  final int width;
  static final _camera = BoardCamera(
    side: Side.white,
    degrees: BoardView.angled.degrees,
  );

  /// The average colour around a place on the board, from 0 to 1 and linear.
  List<double> _at(vm.Vector3 point, {int reach = 5}) {
    final at = _camera.screen(point, width.toDouble());
    final sum = [0.0, 0.0, 0.0];
    for (var y = -reach; y <= reach; y++) {
      for (var x = -reach; x <= reach; x++) {
        final i = ((at.dy.round() + y) * width + at.dx.round() + x) * 4;
        for (var c = 0; c < 3; c++) {
          final v = pixels.getUint8(i + c) / 255;
          sum[c] += v <= 0.04045
              ? v / 12.92
              : pow((v + 0.055) / 1.055, 2.4).toDouble();
        }
      }
    }
    return [for (final v in sum) v / pow(2 * reach + 1, 2)];
  }

  List<double> _square(String name) =>
      _at(squareCentre(Square.fromName(name)), reach: 12);

  /// The parts of a pawn or bishop from low to high.
  List<List<double>> _piece(String name) => [
    for (final (x, y) in [
      (0.0, 0.76), (0.0, 0.6), (-0.1, 0.62), (0.1, 0.62), //
      (0.0, 0.3), (-0.12, 0.2), (0.12, 0.2), (0.28, 0.12), (-0.28, 0.12),
    ])
      _at(squareCentre(Square.fromName(name)) + vm.Vector3(x, y, 0.1)),
  ];

  static double _light(List<double> c) =>
      0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2];
  static double _average(List<List<double>> all) =>
      all.map(_light).reduce((a, b) => a + b) / all.length;
  static String _ratio(double a, double b) =>
      ((max(a, b) + 0.05) / (min(a, b) + 0.05)).toStringAsFixed(2);

  /// How different two colours look; about 10 can be seen at a glance.
  static String _apart(List<double> a, List<double> b) {
    List<double> lab(List<double> c) {
      double f(double t) =>
          t > 0.008856 ? pow(t, 1 / 3).toDouble() : 7.787 * t + 16 / 116;
      final x = f((0.4124 * c[0] + 0.3576 * c[1] + 0.1805 * c[2]) / 0.9505);
      final y = f(_light(c));
      final z = f((0.0193 * c[0] + 0.1192 * c[1] + 0.9505 * c[2]) / 1.089);
      return [116 * y - 16, 500 * (x - y), 200 * (y - z)];
    }

    final (p, q) = (lab(a), lab(b));
    return sqrt(
      [for (var i = 0; i < 3; i++) pow(p[i] - q[i], 2)].reduce((a, b) => a + b),
    ).toStringAsFixed(0);
  }

  String row() {
    // c4 and f5 are light, c5 and f4 dark, and all four are empty.
    final light = (_light(_square('c4')) + _light(_square('f5'))) / 2;
    final dark = (_light(_square('c5')) + _light(_square('f4'))) / 2;
    final white = _piece('d5');
    final parts = white.map(_light).toList()..sort();
    final king = squareCentre(Square.e8);
    return [
      _ratio(_average(white), light),
      _ratio(_average(_piece('e5')), dark),
      _ratio(_average(_piece('d4')), dark),
      _ratio(_average(_piece('e4')), light),
      _ratio(light, dark),
      _ratio(parts.last, parts.first),
      _apart(_square('a4'), _square('c4')),
      _apart(_square('a3'), _square('c5')),
      _apart(_at(king + vm.Vector3(-0.41, 0, 0.41), reach: 2), _square('c4')),
    ].join(' | ');
  }
}

/// The middle [part] of what is on screen, as a PNG file in text.
Future<String> _shot(GlobalKey key, [Size? part]) async {
  final image = await _image(key, part);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return base64Encode(data!.buffer.asUint8List());
}

Future<ui.Image> _image(GlobalKey key, [Size? part]) {
  final box = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final layer = box.debugLayer! as OffsetLayer;
  final area = part == null
      ? Offset.zero & box.size
      : Rect.fromCenter(
          center: box.size.center(Offset.zero),
          width: part.width,
          height: part.height,
        );
  return layer.toImage(area, pixelRatio: 2);
}
