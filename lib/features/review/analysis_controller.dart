import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show AppLifecycleListener;

import '../../app/providers.dart';
import '../../data/database.dart';
import '../../data/game_repository.dart';
import '../../domain/coach.dart';
import '../../domain/game_review.dart';
import '../../domain/pgn_import.dart';
import '../../engine/engine_service.dart';
import '../../engine/search.dart';

class AnalysisState {
  const AnalysisState({
    required this.gameId,
    this.progress = 0,
    this.failed = false,
  });

  final int gameId;

  /// From 0 to 1.
  final double progress;
  final bool failed;
}

/// Nodes to search per position. Fixed work keeps battery use predictable on any
/// phone. Possible mistakes get a second, closer look with alternatives.
final analysisEffortProvider = Provider<({int normal, int closer})>(
  (ref) => (normal: 200000, closer: 500000),
);

/// Null when nothing is being analysed.
final analysisProvider = NotifierProvider<AnalysisController, AnalysisState?>(
  AnalysisController.new,
);

/// Analyses one game at a time, and only while the app is on screen. Finished
/// positions are stored, so stopping never loses work.
class AnalysisController extends Notifier<AnalysisState?> {
  /// Identifies the current analysis, so that a stopped one can tell.
  Object? _run;
  Game? _game;
  SearchHandle? _search;

  /// Set while the app is in the background.
  Game? _paused;

  GameRepository get _repository => ref.read(gamesProvider);

  @override
  AnalysisState? build() {
    final lifecycle = AppLifecycleListener(
      onHide: () {
        final game = _game;
        if (game == null) return;
        stop();
        _paused = game;
      },
      onShow: () {
        final paused = _paused;
        if (paused != null) unawaited(start(paused));
      },
    );
    ref.onDispose(() {
      lifecycle.dispose();
      _run = null;
      _search?.cancel();
    });
    return null;
  }

  void stop() {
    _run = null;
    _game = null;
    _paused = null;
    _search?.cancel();
    _search = null;
    state = null;
  }

  Future<void> start(Game game) async {
    stop();
    final run = _run = Object();
    _game = game;
    state = AnalysisState(gameId: game.id);
    try {
      await _analyse(game, run);
      if (identical(_run, run)) stop();
    } on SearchCancelled {
      // Stopped, or replaced by another game.
    } on Exception {
      if (!identical(_run, run)) return;
      stop();
      state = AnalysisState(gameId: game.id, failed: true);
    }
  }

  void _check(Object run) {
    if (!identical(_run, run)) throw const SearchCancelled();
  }

  Future<List<EngineLine>> _evaluate(
    ParsedGame game,
    int ply,
    Object run, {
    required int nodes,
    int multiPv = 1,
  }) async {
    final search = _search = ref
        .read(engineProvider)
        .search(
          SearchRequest(
            fen: game.positions.first.fen,
            moves: [for (final move in game.moves.take(ply)) move.uci],
            nodes: nodes,
            multiPv: multiPv,
          ),
        );
    final result = await search.result;
    _check(run);
    if (result.lines.isEmpty || result.lines.first.moves.isEmpty) {
      throw const EngineFailure('no evaluation');
    }
    return result.lines;
  }

  Future<void> _analyse(Game game, Object run) async {
    final effort = ref.read(analysisEffortProvider);
    final parsed = ParsedGame.fromPgn(game.pgn);
    final evaluations = await _repository.evaluations(game.id);
    _check(run);
    final count = parsed.positions.length;
    for (var ply = 0; ply < count; ply++) {
      if (!evaluations.containsKey(ply)) {
        final line =
            knownEvaluation(parsed.positions[ply]) ??
            (await _evaluate(parsed, ply, run, nodes: effort.normal)).first;
        evaluations[ply] = line;
        await _repository.saveEvaluation(game.id, ply, line);
        _check(run);
      }
      state = AnalysisState(gameId: game.id, progress: (ply + 1) / (count + 1));
    }

    final found = <FoundMistake>[];
    // Backwards, so that the position after a move has already had its closer
    // look when the move itself is judged.
    for (var ply = parsed.moves.length - 1; ply >= 0; ply--) {
      final played = parsed.moves[ply].uci;
      final after = evaluations[ply + 1]!;
      final before = evaluations[ply]!;
      final firstLoss = lossOf(played: played, before: before, after: after);
      if (Severity.of(firstLoss) == null) continue;
      final lines = await _evaluate(
        parsed,
        ply,
        run,
        nodes: effort.closer,
        multiPv: 4,
      );
      final good = acceptableMoves(lines);
      final loss = lossOf(played: played, before: lines.first, after: after);
      evaluations[ply] = lines.first;
      await _repository.saveEvaluation(game.id, ply, lines.first);
      _check(run);
      if (good.contains(played) || Severity.of(loss) == null) continue;
      found.add((
        ply: ply,
        loss: loss,
        bestMove: lines.first.moves.first,
        acceptable: good,
        category: explainMistake(
          positions: parsed.positions,
          moves: parsed.moves,
          ply: ply,
          before: lines.first,
          after: after,
        )?.category,
      ));
    }
    await _repository.finishAnalysis(game, parsed, found);
  }
}
