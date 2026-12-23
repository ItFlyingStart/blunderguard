import 'package:dartchess/dartchess.dart' show Side;
import 'package:drift/drift.dart';

import '../domain/coach.dart';
import '../domain/game_review.dart';
import '../domain/pgn_import.dart';
import '../domain/puzzle.dart';
import '../engine/search.dart';
import 'database.dart';

const _mistakePrefix = 'mistake:';

/// A mistake found by analysis, before it is stored.
typedef FoundMistake = ({
  int ply,
  double loss,
  String bestMove,
  List<String> acceptable,
  String? category,
});

/// Games, their analysis, and the review cards made from their mistakes.
class GameRepository {
  GameRepository(this._db, this._now);

  final AppDatabase _db;
  final DateTime Function() _now;

  /// Adds [games] and returns how many were new. [playerName] decides which
  /// side the player had; games without that name keep an unknown side.
  Future<int> add(List<ParsedGame> games, {String? playerName}) =>
      _db.transaction(() async {
        final known = (await _db.select(_db.games).map((g) => g.pgn).get())
            .toSet();
        var added = 0;
        for (final game in games) {
          final pgn = game.toPgn();
          if (!known.add(pgn)) continue;
          await _db
              .into(_db.games)
              .insert(
                GamesCompanion.insert(
                  pgn: pgn,
                  addedAt: _now(),
                  playedAt: Value(game.date),
                  playedInApp: false,
                  playerSide: Value(
                    playerName == null ? null : game.sideOf(playerName)?.name,
                  ),
                ),
              );
          added++;
        }
        return added;
      });

  Stream<List<Game>> watchAll() =>
      (_db.select(_db.games)..orderBy([
            (g) => OrderingTerm.desc(g.addedAt),
            (g) => OrderingTerm.desc(g.id),
          ]))
          .watch();

  Stream<Game?> watch(int id) => (_db.select(
    _db.games,
  )..where((g) => g.id.equals(id))).watchSingleOrNull();

  Stream<List<Mistake>> watchMistakes(int gameId) =>
      (_db.select(_db.mistakes)
            ..where((m) => m.gameId.equals(gameId))
            ..orderBy([(m) => OrderingTerm(expression: m.ply)]))
          .watch();

  Future<void> delete(int id) => _db.transaction(() async {
    await _forgetMistakes(id);
    await (_db.delete(_db.games)..where((g) => g.id.equals(id))).go();
  });

  /// Removes the game's mistakes together with their review cards.
  Future<void> _forgetMistakes(int gameId) async {
    final old = await (_db.select(
      _db.mistakes,
    )..where((m) => m.gameId.equals(gameId))).get();
    await (_db.delete(_db.reviews)..where(
          (r) => r.cardId.isIn(old.map((m) => '$_mistakePrefix${m.id}')),
        ))
        .go();
    await (_db.delete(
      _db.mistakes,
    )..where((m) => m.gameId.equals(gameId))).go();
  }

  Future<Map<int, EngineLine>> evaluations(int gameId) async {
    final rows = await (_db.select(
      _db.evaluations,
    )..where((e) => e.gameId.equals(gameId))).get();
    return {
      for (final row in rows)
        row.ply: EngineLine(
          rank: 1,
          depth: 0,
          moves: row.line.isEmpty ? const [] : row.line.split(' '),
          centipawns: row.centipawns,
          mateIn: row.mateIn,
        ),
    };
  }

  Future<void> saveEvaluation(int gameId, int ply, EngineLine line) => _db
      .into(_db.evaluations)
      .insertOnConflictUpdate(
        EvaluationsCompanion.insert(
          gameId: gameId,
          ply: ply,
          centipawns: Value(line.centipawns),
          mateIn: Value(line.mateIn),
          // Enough to explain an idea; the rest is engine noise.
          line: line.moves.take(8).join(' '),
        ),
      );

  /// Stores the outcome of an analysis. The player's own mistakes become
  /// review cards that are due at once.
  Future<void> finishAnalysis(
    Game game,
    ParsedGame parsed,
    List<FoundMistake> found,
  ) => _db.transaction(() async {
    final now = _now();
    await _forgetMistakes(game.id);
    for (final mistake in found) {
      final position = parsed.positions[mistake.ply];
      await _db
          .into(_db.mistakes)
          .insert(
            MistakesCompanion.insert(
              gameId: game.id,
              ply: mistake.ply,
              fen: position.fen,
              playedMove: parsed.moves[mistake.ply].uci,
              bestMove: mistake.bestMove,
              winChanceLoss: mistake.loss,
              acceptable: Value(mistake.acceptable.join(' ')),
              category: Value(mistake.category),
            ),
          );
    }
    await (_db.update(_db.games)..where((g) => g.id.equals(game.id))).write(
      GamesCompanion(analysedAt: Value(now)),
    );
    // The side may have been chosen while the analysis was running.
    final side = await (_db.select(
      _db.games,
    )..where((g) => g.id.equals(game.id))).map((g) => g.playerSide).getSingle();
    await _syncCards(game.id, side);
  });

  Future<void> setPlayerSide(int gameId, Side side) =>
      _db.transaction(() async {
        await (_db.update(_db.games)..where((g) => g.id.equals(gameId))).write(
          GamesCompanion(playerSide: Value(side.name)),
        );
        await _syncCards(gameId, side.name);
      });

  /// Gives each of the player's own mistakes a card, and nobody else's.
  Future<void> _syncCards(int gameId, String? side) async {
    final mistakes = await (_db.select(
      _db.mistakes,
    )..where((m) => m.gameId.equals(gameId))).get();
    for (final mistake in mistakes) {
      final cardId = '$_mistakePrefix${mistake.id}';
      // A card starts with the opponent's previous move, so the very first
      // move of a game cannot become one.
      final wanted =
          moverOf(mistake).name == side &&
          mistake.ply > 0 &&
          mistake.winChanceLoss >= Severity.mistake.minimumLoss;
      if (wanted) {
        await _db
            .into(_db.reviews)
            .insert(
              ReviewsCompanion.insert(
                cardId: cardId,
                dueAt: _now(),
                lastReviewedAt: _now(),
                intervalDays: 0,
                streak: 0,
              ),
              mode: InsertMode.insertOrIgnore,
            );
      } else {
        await (_db.delete(
          _db.reviews,
        )..where((r) => r.cardId.equals(cardId))).go();
      }
    }
  }

  static Side moverOf(Mistake mistake) =>
      mistake.fen.split(' ')[1] == 'w' ? Side.white : Side.black;

  /// Every mistake the player made, with its analysed game.
  Future<List<(Mistake, Game)>> ownMistakes() async {
    final rows = await _db.select(_db.mistakes).join([
      innerJoin(_db.games, _db.games.id.equalsExp(_db.mistakes.gameId)),
    ]).get();
    return [
      for (final row in rows)
        if ((row.readTable(_db.mistakes), row.readTable(_db.games))
            case (final mistake, final game)
            when game.analysedAt != null &&
                moverOf(mistake).name == game.playerSide)
          (mistake, game),
    ];
  }

  /// The card's position as a puzzle, or null if it is gone or unusable.
  Future<Puzzle?> mistakePuzzle(int id) async {
    final row = await (_db.select(_db.mistakes).join([
      innerJoin(_db.games, _db.games.id.equalsExp(_db.mistakes.gameId)),
    ])..where(_db.mistakes.id.equals(id))).getSingleOrNull();
    if (row == null) return null;
    final mistake = row.readTable(_db.mistakes);
    if (mistake.ply == 0) return null;
    try {
      final game = ParsedGame.fromPgn(row.readTable(_db.games).pgn);
      return Puzzle(
        id: '$id',
        // What the opponent could do says nothing about the move to find.
        topic: MistakeReason.isMissed(mistake.category)
            ? MistakeReason.topicOf(mistake.category)
            : null,
        setupFen: game.positions[mistake.ply - 1].fen,
        moves: [game.moves[mistake.ply - 1].uci, mistake.bestMove],
        rating: 0,
        themes: const [],
        acceptable: mistake.acceptable
            .split(' ')
            .where((m) => m.isNotEmpty)
            .toList(),
        source: PuzzleSource.mistake,
        playedInstead: game.sans[mistake.ply],
      );
    } on FormatException {
      return null;
    }
  }

  static Side? sideOf(Game game) => Side.values.asNameMap()[game.playerSide];
}
