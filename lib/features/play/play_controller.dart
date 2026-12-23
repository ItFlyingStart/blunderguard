import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:dartchess/dartchess.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/database.dart';
import '../../domain/game.dart';
import '../../domain/opponent.dart';
import '../../engine/engine_service.dart';
import '../../engine/search.dart';

class PlayState {
  const PlayState({this.game, this.savedGameId, this.engineFailed = false});

  /// Null when no game has been started.
  final ComputerGame? game;

  /// Set once the finished game is in the game list.
  final int? savedGameId;
  final bool engineFailed;
}

/// Replaced in tests.
final randomProvider = Provider<Random>((ref) => Random());

final playProvider = AsyncNotifierProvider<PlayController, PlayState>(
  PlayController.new,
);

class PlayController extends AsyncNotifier<PlayState> {
  SearchHandle? _search;

  AppDatabase get _db => ref.read(databaseProvider);
  ComputerGame? get _game => state.value?.game;

  @override
  Future<PlayState> build() async {
    ref.onDispose(() => _search?.cancel());
    final saved = await _db.readSetting(SettingKey.currentGame);
    if (saved == null) return const PlayState();
    final ComputerGame game;
    try {
      game = ComputerGame.fromJson(jsonDecode(saved) as Map<String, dynamic>);
    } on FormatException {
      await _db.setSetting(SettingKey.currentGame, null);
      return const PlayState();
    }
    // Start thinking once this state is in place.
    scheduleMicrotask(() => unawaited(_answer()));
    return PlayState(game: game);
  }

  Future<void> start(Side playerSide, OpponentLevel level) =>
      _change(ComputerGame(playerSide: playerSide, level: level));

  Future<void> play(Move move) async {
    final game = _game;
    if (game == null || !game.playerToMove || !game.position.isLegal(move)) {
      return;
    }
    await _change(game.play(move));
  }

  Future<void> undo() async {
    final game = _game;
    if (game != null && game.canUndo) await _change(game.undo());
  }

  Future<void> resign() async {
    final game = _game;
    if (game != null && game.end == null) await _change(game.resign());
  }

  /// Back to choosing a level and side.
  Future<void> close() async {
    _search?.cancel();
    await _db.setSetting(SettingKey.currentGame, null);
    state = const AsyncData(PlayState());
  }

  Future<void> retryEngine() async {
    final game = _game;
    if (game == null) return;
    state = AsyncData(PlayState(game: game));
    await _answer();
  }

  Future<void> _change(ComputerGame game) async {
    _search?.cancel();
    _search = null;
    state = AsyncData(PlayState(game: game));
    if (game.end == null) {
      await _db.setSetting(SettingKey.currentGame, jsonEncode(game.toJson()));
      await _answer();
      return;
    }
    final now = ref.read(clockProvider)();
    // Both or neither, so a game is never lost or listed twice.
    final id = await _db.transaction(() async {
      await _db.setSetting(SettingKey.currentGame, null);
      if (game.moves.isEmpty) return null;
      return _db
          .into(_db.games)
          .insert(
            GamesCompanion.insert(
              pgn: game.toPgn(now),
              addedAt: now,
              playedAt: Value(now),
              playedInApp: true,
              playerSide: Value(game.playerSide.name),
            ),
          );
    });
    if (identical(_game, game)) {
      state = AsyncData(PlayState(game: game, savedGameId: id));
    }
  }

  /// Lets the computer move if it is its turn.
  Future<void> _answer() async {
    final game = _game;
    if (game == null || !game.computerToMove || _search != null) return;
    final search = _search = ref
        .read(engineProvider)
        .search(
          game.level.request(Chess.initial.fen, [
            for (final move in game.moves) move.uci,
          ]),
        );
    try {
      final result = await search.result;
      if (!identical(_search, search)) return;
      _search = null;
      final uci = game.level.choose(result, ref.read(randomProvider));
      final move = uci == null ? null : Move.parse(uci);
      if (move == null || !game.position.isLegal(move)) {
        throw EngineFailure('unusable move $uci');
      }
      await _change(game.play(move));
    } on SearchCancelled {
      // Undo, resignation or a new game has taken over.
    } on EngineFailure {
      if (!identical(_game, game)) return;
      _search = null;
      state = AsyncData(PlayState(game: game, engineFailed: true));
    }
  }
}
