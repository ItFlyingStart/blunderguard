import 'package:dartchess/dartchess.dart';

import '../domain/engine_rules.dart';

/// Lower index runs first.
enum SearchPriority { play, analysis }

/// One position to search. At least one of [depth], [moveTime] or [nodes] is
/// required, so a search can never run forever.
class SearchRequest {
  SearchRequest({
    required this.fen,
    List<String> moves = const [],
    this.depth,
    this.moveTime,
    this.nodes,
    this.multiPv = 1,
    this.elo,
    this.priority = SearchPriority.analysis,
  }) : moves = _checked(fen, moves) {
    if (depth == null && moveTime == null && nodes == null) {
      throw ArgumentError('A search needs a depth, time or node limit.');
    }
    if (multiPv < 1) throw ArgumentError.value(multiPv, 'multiPv');
  }

  /// Throws an [ArgumentError] for anything Stockfish would refuse, because a
  /// refusal closes the app.
  static List<String> _checked(String fen, List<String> moves) {
    if (fen.contains(RegExp(r'[\r\n]'))) {
      throw ArgumentError.value(fen, 'fen', 'must be a single line');
    }
    Position position;
    try {
      position = Chess.fromSetup(Setup.parseFen(fen));
    } on Exception catch (e) {
      throw ArgumentError.value(fen, 'fen', '$e');
    }
    if (!engineAccepts(position)) {
      throw ArgumentError.value(fen, 'fen', 'not supported by the engine');
    }
    final result = <String>[];
    for (final uci in moves) {
      final move = Move.parse(uci);
      if (move == null || !position.isLegal(move)) {
        throw ArgumentError.value(uci, 'moves', 'illegal move');
      }
      result.add(standardMove(position, move).uci);
      position = position.play(move);
    }
    return result;
  }

  final String fen;

  /// UCI moves played from [fen].
  final List<String> moves;
  final int? depth;
  final Duration? moveTime;
  final int? nodes;
  final int multiPv;

  /// Limits playing strength when set. Stockfish clamps the supported range.
  final int? elo;
  final SearchPriority priority;

  String get positionCommand => [
    'position fen $fen',
    if (moves.isNotEmpty) 'moves ${moves.join(' ')}',
  ].join(' ');

  String get goCommand => [
    'go',
    if (depth != null) 'depth $depth',
    if (moveTime != null) 'movetime ${moveTime!.inMilliseconds}',
    if (nodes != null) 'nodes $nodes',
  ].join(' ');
}

/// One candidate line. Scores are from the side to move's point of view.
class EngineLine {
  const EngineLine({
    required this.rank,
    required this.depth,
    required this.moves,
    this.centipawns,
    this.mateIn,
  });

  /// 1 is the best line.
  final int rank;
  final int depth;
  final List<String> moves;
  final int? centipawns;

  /// Moves to mate; negative when the side to move is being mated.
  final int? mateIn;

  /// Parses a UCI `info` line, or returns null if it carries no exact score.
  static EngineLine? tryParse(String line) {
    final words = line.trim().split(RegExp(r'\s+'));
    if (words.first != 'info') return null;
    int? intAfter(String key) {
      final i = words.indexOf(key);
      return i < 0 || i + 1 >= words.length ? null : int.tryParse(words[i + 1]);
    }

    final score = words.indexOf('score');
    if (score < 0 || score + 2 >= words.length) return null;
    if (words.contains('lowerbound') || words.contains('upperbound')) {
      return null;
    }
    final value = int.tryParse(words[score + 2]);
    final kind = words[score + 1];
    if (value == null || (kind != 'cp' && kind != 'mate')) return null;
    final pv = words.indexOf('pv');
    return EngineLine(
      rank: intAfter('multipv') ?? 1,
      depth: intAfter('depth') ?? 0,
      moves: pv < 0 ? const [] : words.sublist(pv + 1),
      centipawns: kind == 'cp' ? value : null,
      mateIn: kind == 'mate' ? value : null,
    );
  }
}

class SearchResult {
  const SearchResult({required this.bestMove, required this.lines});

  /// Null when the side to move has no legal move.
  final String? bestMove;

  /// Latest line for each rank, best first.
  final List<EngineLine> lines;
}

class SearchCancelled implements Exception {
  const SearchCancelled();
  @override
  String toString() => 'The search was cancelled.';
}

class EngineFailure implements Exception {
  const EngineFailure(this.message);
  final String message;
  @override
  String toString() => 'EngineFailure: $message';
}
