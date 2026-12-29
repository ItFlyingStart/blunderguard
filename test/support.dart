import 'dart:async';
import 'dart:io';

import 'package:blunderguard/app/app.dart';
import 'package:blunderguard/app/providers.dart';
import 'package:blunderguard/data/catalogue.dart';
import 'package:blunderguard/data/database.dart';
import 'package:blunderguard/domain/lesson.dart' show legalMoves;
import 'package:blunderguard/domain/puzzle.dart';
import 'package:blunderguard/engine/engine_service.dart';
import 'package:blunderguard/engine/uci_transport.dart';
import 'package:blunderguard/features/sound/sound_output.dart';
import 'package:blunderguard/features/sound/sounds.dart';
import 'package:dartchess/dartchess.dart' hide File;
import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Drift otherwise keeps a timer alive after a widget test ends.
DatabaseConnection memoryDatabase() => DatabaseConnection(
  NativeDatabase.memory(),
  closeStreamsSynchronously: true,
);

const forkPuzzle = Puzzle(
  id: 'fork',
  topic: PuzzleTopic.fork,
  setupFen: '1q4k1/5ppp/8/3N4/8/8/5PPP/6K1 b - - 0 1',
  moves: ['b8c8', 'd5e7', 'g8f8', 'e7c8'],
  rating: 800,
  themes: ['fork'],
);

/// Black to move, so the board is turned around.
const blackMatePuzzle = Puzzle(
  id: 'mate',
  topic: PuzzleTopic.mateIn1,
  setupFen: '4r1k1/5ppp/8/8/8/8/R4PPP/6K1 w - - 0 1',
  moves: ['a2a7', 'e8e1'],
  rating: 820,
  themes: ['mate', 'mateIn1'],
);

/// With these [puzzles], and the bundled [trainer] lessons with these ids.
Future<Catalogue> memoryCatalogue(
  List<Puzzle> puzzles, {
  List<String> trainer = const [],
}) async {
  final catalogue = Catalogue(memoryDatabase());
  await catalogue.batch(
    (batch) => batch.insertAll(catalogue.puzzles, [
      for (final p in puzzles)
        PuzzlesCompanion.insert(
          id: p.id,
          topic: p.topic!,
          setupFen: p.setupFen,
          moves: p.moves.join(' '),
          rating: p.rating,
          themes: p.themes.join(' '),
        ),
    ]),
  );
  if (trainer.isNotEmpty) {
    final bundled = Catalogue(
      DatabaseConnection(
        NativeDatabase(File('assets/content/catalogue.db')),
        closeStreamsSynchronously: true,
      ),
    );
    final lessons = await (bundled.select(
      bundled.trainerLessons,
    )..where((lesson) => lesson.id.isIn(trainer))).get();
    await bundled.close();
    await catalogue.batch(
      (batch) => batch.insertAll(catalogue.trainerLessons, lessons),
    );
  }
  return catalogue;
}

/// The whole app with in-memory data and a clock the test controls.
class TestApp {
  TestApp({
    this.puzzles = const [forkPuzzle, blackMatePuzzle],
    this.newcomer = false,
    this.trainer = const [],
  });

  /// The ids of the bundled trainer lessons to use.
  final List<String> trainer;

  /// Whether the tour of the app was not seen yet.
  final bool newcomer;

  final List<Puzzle> puzzles;
  final db = AppDatabase(memoryDatabase());
  final sound = SilentSound();
  DateTime now = DateTime(2026, 5, 1, 12);
  List<String> Function(Position position)? engineReply;

  /// Replaces the scripted engine altogether.
  EngineService? engine;

  Future<void> pump(
    WidgetTester tester, {
    List<Override> overrides = const [],
  }) async {
    if (!newcomer) await db.setSetting(SettingKey.tour, 'seen');
    // A load cached by an earlier test would never finish in this one.
    rootBundle.clear();
    final catalogue = await memoryCatalogue(puzzles, trainer: trainer);
    addTearDown(catalogue.close);
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          catalogueProvider.overrideWith((ref) => catalogue),
          clockProvider.overrideWithValue(() => now),
          engineProvider.overrideWith((ref) {
            final service =
                engine ?? ScriptedEngine.service(reply: engineReply);
            ref.onDispose(service.dispose);
            return service;
          }),
          soundOutputProvider.overrideWithValue(sound),
          ...overrides,
        ],
        child: const BlunderGuardApp(),
      ),
    );
    await tester.pumpAndSettle();
  }
}

/// Remembers what would be heard.
class SilentSound implements SoundOutput {
  final effects = <String>[];
  String? place;
  String? track;
  double volume = 0;
  bool paused = false;
  bool others = false;
  void Function()? musicEnds;

  @override
  void effect(String asset, double volume) =>
      effects.add(asset.split('/').last.split('.').first);
  @override
  void surroundings(String? asset, double volume) => place = asset;
  @override
  void music(String? asset, double volume) {
    track = asset;
    this.volume = volume;
  }

  @override
  void replayMusic() {}
  @override
  set onMusicEnd(void Function() listener) => musicEnds = listener;
  @override
  void pause() => paused = true;
  @override
  void resume() => paused = false;
  @override
  Future<bool> othersPlay() async => others;
  @override
  void dispose() {}
}

/// Scrolls to [text] on the current screen and taps it.
Future<void> tapText(WidgetTester tester, String text) async {
  if (find.text(text).evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      find.text(text),
      200,
      scrollable: find.byType(Scrollable).hitTestable().first,
    );
  }
  await tester.ensureVisible(find.text(text));
  await tester.pumpAndSettle();
  await tester.tap(find.text(text));
}

/// Taps [square] on the only board on screen.
Future<void> tapSquare(
  WidgetTester tester,
  String square, {
  Side orientation = Side.white,
}) async {
  final board = tester.getRect(find.byKey(const ValueKey('board')));
  final Square(:file, :rank) = Square.fromName(square);
  final white = orientation == Side.white;
  final column = white ? file.value : 7 - file.value;
  final row = white ? 7 - rank.value : rank.value;
  final cell = board.width / 8;
  await tester.tapAt(
    board.topLeft + Offset((column + 0.5) * cell, (row + 0.5) * cell),
  );
  await tester.pump();
}

Future<void> playMove(
  WidgetTester tester,
  String uci, {
  Side orientation = Side.white,
}) async {
  await tapSquare(tester, uci.substring(0, 2), orientation: orientation);
  await tapSquare(tester, uci.substring(2, 4), orientation: orientation);
  await tester.pumpAndSettle(const Duration(milliseconds: 700));
}

Finder navigation(int index) => find.byType(NavigationDestination).at(index);

/// Answers every search at once with [reply], or with the first legal move.
class ScriptedEngine implements UciTransport {
  ScriptedEngine({this.reply, this.silent = false});

  /// Receives the position to search and returns full UCI output lines.
  final List<String> Function(Position position)? reply;

  /// Never answers a search until it is told to stop.
  bool silent;
  final sent = <String>[];
  final _lines = StreamController<String>();
  Position _position = Chess.initial;

  static EngineService service({
    List<String> Function(Position position)? reply,
  }) => EngineService(() async => ScriptedEngine(reply: reply));

  @override
  Stream<String> get lines => _lines.stream;

  @override
  void send(String command) {
    sent.add(command);
    final words = command.split(' ');
    switch (words.first) {
      case 'position':
        final moves = words.indexOf('moves');
        _position = Chess.fromSetup(
          Setup.parseFen(words.sublist(2, moves < 0 ? null : moves).join(' ')),
        );
        for (final uci in moves < 0 ? <String>[] : words.sublist(moves + 1)) {
          _position = _position.play(Move.parse(uci)!);
        }
      case 'go' when !silent:
        (reply ?? firstLegalMove)(_position).forEach(_lines.add);
      case 'stop' when silent:
        _lines.add('bestmove (none)');
    }
  }

  static List<String> firstLegalMove(Position position) {
    final move = legalMoves(position).firstOrNull?.uci;
    return [
      if (move != null) 'info depth 1 multipv 1 score cp 0 pv $move',
      'bestmove ${move ?? '(none)'}',
    ];
  }

  @override
  Future<void> dispose() async => unawaited(_lines.close());
}
