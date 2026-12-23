import 'package:blunderguard/data/database.dart';
import 'package:blunderguard/data/game_repository.dart';
import 'package:blunderguard/data/progress_repository.dart';
import 'package:blunderguard/domain/pgn_import.dart';
import 'package:blunderguard/domain/puzzle.dart';
import 'package:blunderguard/engine/search.dart';
import 'package:dartchess/dartchess.dart' show Side;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support.dart';

const _pgn = '''
[White "Anna"]
[Black "Bram"]
[Result "1-0"]

1. e4 e5 2. Qh5 Nc6 3. Bc4 Nf6 4. Qxf7# 1-0
''';

const FoundMistake _blunder = (
  ply: 5,
  loss: 0.5,
  bestMove: 'g7g6',
  acceptable: ['g7g6', 'd8e7'],
  category: null,
);
const FoundMistake _whiteMistake = (
  ply: 2,
  loss: 0.12,
  bestMove: 'g1f3',
  acceptable: ['g1f3'],
  category: null,
);

void main() {
  late AppDatabase db;
  late GameRepository games;
  final parsed = ParsedGame.fromPgn(_pgn);
  final now = DateTime(2026, 5);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    games = GameRepository(db, () => now);
  });
  tearDown(() => db.close());

  Future<Game> add({String? player}) async {
    await games.add([parsed], playerName: player);
    return db.select(db.games).getSingle();
  }

  Future<List<String>> cards() =>
      db.select(db.reviews).map((r) => r.cardId).get();

  test('adds each game once', () async {
    expect(await games.add([parsed, parsed], playerName: 'Bram'), 1);
    expect(await games.add([ParsedGame.fromPgn(_pgn)]), 0);
    expect((await db.select(db.games).getSingle()).playerSide, 'black');
  });

  test('only the player’s own mistakes become cards', () async {
    final game = await add(player: 'Bram');
    await games.finishAnalysis(game, parsed, [_whiteMistake, _blunder]);
    expect(await db.select(db.mistakes).get(), hasLength(2));
    final card = (await cards()).single;
    final catalogue = await memoryCatalogue(const []);
    addTearDown(catalogue.close);
    final puzzle = (await ProgressRepository(
      db,
      () => now,
    ).dailyPuzzles(catalogue)).single;
    expect(puzzle.cardId, card);
    expect(puzzle.source, PuzzleSource.mistake);
    expect(puzzle.playedInstead, 'Nf6');
    expect(puzzle.acceptable, ['g7g6', 'd8e7']);
    expect(puzzle.replay()[1].turn, Side.black);
  });

  test('choosing the side later moves the cards', () async {
    final game = await add();
    await games.finishAnalysis(game, parsed, [_whiteMistake, _blunder]);
    expect(await cards(), isEmpty);
    await games.setPlayerSide(game.id, Side.white);
    final white = await cards();
    await games.setPlayerSide(game.id, Side.black);
    expect(white, hasLength(1));
    expect(await cards(), allOf(hasLength(1), isNot(white)));
  });

  test('analysing again replaces mistakes and their cards', () async {
    final game = await add(player: 'Bram');
    await games.finishAnalysis(game, parsed, [_blunder]);
    await games.finishAnalysis(game, parsed, [_whiteMistake]);
    expect(await cards(), isEmpty);
    expect(await db.select(db.mistakes).get(), hasLength(1));
  });

  test('deleting a game removes everything made from it', () async {
    final game = await add(player: 'Bram');
    const line = EngineLine(rank: 1, depth: 9, moves: ['e2e4'], centipawns: 20);
    await games.saveEvaluation(game.id, 0, line);
    await games.finishAnalysis(game, parsed, [_blunder]);
    await games.delete(game.id);
    expect(await db.select(db.games).get(), isEmpty);
    expect(await db.select(db.mistakes).get(), isEmpty);
    expect(await db.select(db.evaluations).get(), isEmpty);
    expect(await cards(), isEmpty);
    expect(await games.mistakePuzzle(1), isNull);
  });

  test('stores evaluations, including mates', () async {
    final game = await add();
    await games.saveEvaluation(
      game.id,
      6,
      const EngineLine(rank: 1, depth: 9, moves: ['h5f7'], mateIn: 1),
    );
    final stored = (await games.evaluations(game.id))[6]!;
    expect((stored.mateIn, stored.centipawns), (1, null));
    expect(stored.moves, ['h5f7']);
  });
}
