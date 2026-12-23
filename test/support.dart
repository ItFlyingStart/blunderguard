import 'package:blunderguard/app/app.dart';
import 'package:blunderguard/app/providers.dart';
import 'package:blunderguard/data/catalogue.dart';
import 'package:blunderguard/data/database.dart';
import 'package:blunderguard/domain/puzzle.dart';
import 'package:dartchess/dartchess.dart' show Side, Square;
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

Future<Catalogue> memoryCatalogue(List<Puzzle> puzzles) async {
  final catalogue = Catalogue(memoryDatabase());
  await catalogue.batch(
    (batch) => batch.insertAll(catalogue.puzzles, [
      for (final p in puzzles)
        PuzzlesCompanion.insert(
          id: p.id,
          topic: p.topic,
          setupFen: p.setupFen,
          moves: p.moves.join(' '),
          rating: p.rating,
          themes: p.themes.join(' '),
        ),
    ]),
  );
  return catalogue;
}

/// The whole app with in-memory data and a clock the test controls.
class TestApp {
  TestApp({this.puzzles = const [forkPuzzle, blackMatePuzzle]});

  final List<Puzzle> puzzles;
  final db = AppDatabase(memoryDatabase());
  DateTime now = DateTime(2026, 5, 1, 12);

  Future<void> pump(
    WidgetTester tester, {
    List<Override> overrides = const [],
  }) async {
    // A load cached by an earlier test would never finish in this one.
    rootBundle.clear();
    final catalogue = await memoryCatalogue(puzzles);
    addTearDown(catalogue.close);
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          catalogueProvider.overrideWith((ref) => catalogue),
          clockProvider.overrideWithValue(() => now),
          ...overrides,
        ],
        child: const BlunderGuardApp(),
      ),
    );
    await tester.pumpAndSettle();
  }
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
