import 'package:blunderguard/data/database.dart';
import 'package:blunderguard/data/game_repository.dart';
import 'package:blunderguard/data/progress_repository.dart';
import 'package:blunderguard/data/trend_repository.dart';
import 'package:blunderguard/domain/puzzle.dart';
import 'package:blunderguard/domain/trend.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';

import '../support.dart';

void main() {
  late AppDatabase db;
  late ProgressRepository progress;
  var now = DateTime(2026, 5, 1, 12);

  final puzzles = [
    for (var i = 0; i < 80; i++)
      Puzzle(
        id: 'p$i',
        topic: PuzzleTopic.fork,
        setupFen: forkPuzzle.setupFen,
        moves: forkPuzzle.moves,
        rating: 900 + 5 * i,
        themes: const ['x'],
      ),
  ];

  setUp(() {
    now = DateTime(2026, 5, 1, 12);
    db = AppDatabase(memoryDatabase());
    progress = ProgressRepository(db, () => now);
  });
  tearDown(() => db.close());

  Future<Trend> trend(Measure measure) async {
    final catalogue = await memoryCatalogue(puzzles);
    addTearDown(catalogue.close);
    final trends = await TrendRepository(
      db,
      progress,
      GameRepository(db, () => now),
    ).trends(catalogue);
    return trends.singleWhere((t) => t.measure == measure);
  }

  Future<void> solve(Puzzle puzzle, {required bool right}) => progress.record(
    cardId: puzzle.cardId,
    correctFirstTry: right,
    hintsUsed: 0,
    duration: const Duration(seconds: 5),
    puzzleRating: puzzle.rating,
  );

  test('puzzle levels of the past are worked out again', () async {
    await progress.startAt(1100);
    final levels = <int>[];
    for (final (i, puzzle) in puzzles.indexed) {
      await solve(puzzle, right: i.isEven || i > 50);
      levels.add(await progress.trainingRating());
    }
    double average(Iterable<int> all) =>
        all.reduce((a, b) => a + b) / all.length;
    final found = await trend(Measure.puzzles);
    expect(found.points.last.value, average(levels.skip(60)));
    expect(found.points.first.value, average(levels.getRange(20, 40)));
    expect(found.direction, Direction.better);
  });

  test('only exercises that came back on time test the memory', () async {
    for (final puzzle in puzzles.take(20)) {
      await solve(puzzle, right: true);
      // At once is practice.
      await solve(puzzle, right: true);
    }
    expect((await trend(Measure.memory)).missing, 20);
    now = now.add(const Duration(days: 2));
    for (final (i, puzzle) in puzzles.take(20).indexed) {
      await solve(puzzle, right: i >= 10);
    }
    final found = await trend(Measure.memory);
    expect(found.direction, Direction.better);
    expect([found.points.first.value, found.points.last.value], [0, 100]);
  });

  test('games count the player’s own serious mistakes, by date', () async {
    // The newest game is stored first.
    for (var i = 5; i >= 0; i--) {
      final id = await db
          .into(db.games)
          .insert(
            GamesCompanion.insert(
              pgn: '$i',
              addedAt: now,
              playedAt: Value(DateTime(2026, 1, 1 + i)),
              playedInApp: false,
              playerSide: const Value('black'),
              analysedAt: Value(now),
            ),
          );
      await db
          .into(db.evaluations)
          .insert(
            EvaluationsCompanion.insert(
              gameId: id,
              ply: 80,
              centipawns: const Value(0),
              line: '',
            ),
          );
      Future<void> mistake(int ply, String side, double loss) => db
          .into(db.mistakes)
          .insert(
            MistakesCompanion.insert(
              gameId: id,
              ply: ply,
              fen: '8/8/8/8/8/8/8/8 $side - - 0 1',
              playedMove: 'e2e4',
              bestMove: 'd2d4',
              winChanceLoss: loss,
            ),
          );
      for (var n = 0; n < (i < 3 ? 6 : 1); n++) {
        await mistake(2 * n + 1, 'b', 0.2);
      }
      await mistake(20, 'w', 0.5);
      await mistake(21, 'b', 0.06);
    }
    final found = await trend(Measure.games);
    expect([found.points.first.value, found.points.last.value], [6, 1]);
    expect(found.direction, Direction.better);
  });
}
