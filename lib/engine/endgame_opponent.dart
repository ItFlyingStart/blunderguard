import 'package:dartchess/dartchess.dart';

import 'engine_service.dart';
import 'search.dart';

/// A reply, and how good the position is for the one who plays it, in
/// centipawns. A forced mate scores beyond everything else.
typedef ScoredMove = ({Move move, int score});

/// Defends or attacks in the endgames of the calculation trainer.
abstract interface class EndgameOpponent {
  /// Throws an [EngineFailure] when there is no answer.
  Future<ScoredMove> reply(Position start, List<Move> moves);
}

/// Stockfish at full strength. It holds out as long as it can.
class EngineOpponent implements EndgameOpponent {
  const EngineOpponent(this._engine);

  final EngineService _engine;

  static const _mate = 100000;

  @override
  Future<ScoredMove> reply(Position start, List<Move> moves) async {
    final result = await _engine
        .search(
          SearchRequest(
            fen: start.fen,
            moves: [for (final move in moves) move.uci],
            // Enough to tell won from drawn in the lessons, also on a slow
            // phone. A fast one is ready sooner.
            nodes: 100000,
            moveTime: const Duration(milliseconds: 400),
            priority: SearchPriority.play,
          ),
        )
        .result;
    final move = Move.parse(result.bestMove ?? '');
    final line = result.lines.firstOrNull;
    if (move == null || line == null) {
      throw const EngineFailure('no reply');
    }
    final mateIn = line.mateIn;
    return (
      move: move,
      score: mateIn != null
          ? (mateIn > 0 ? _mate - mateIn : -_mate - mateIn)
          : line.centipawns ?? 0,
    );
  }
}
