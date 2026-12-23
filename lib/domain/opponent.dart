import 'dart:math';

import '../engine/search.dart';
import 'win_chance.dart';

/// Opponent strength, weakest first. The names are stored with saved games.
///
/// Stockfish can only limit itself down to about 1320 Elo. Below that, it rates
/// every move and a weaker one is picked at random: the higher [carelessness],
/// the more winning chances the opponent tends to give away.
enum OpponentLevel {
  level1(carelessness: 0.4),
  level2(carelessness: 0.2),
  level3(carelessness: 0.115),
  level4(carelessness: 0.068),
  level5(carelessness: 0.045),
  level6(elo: 2100),
  level7(elo: 2450),
  level8(elo: 2800);

  const OpponentLevel({this.carelessness, this.elo});

  final double? carelessness;
  final int? elo;

  int get number => index + 1;

  SearchRequest request(String fen, List<String> moves) => SearchRequest(
    fen: fen,
    moves: moves,
    nodes: carelessness == null ? null : 30000,
    moveTime: carelessness == null ? const Duration(milliseconds: 400) : null,
    // More than any position has, so that every legal move gets a score.
    multiPv: carelessness == null ? 1 : 250,
    elo: elo,
    priority: SearchPriority.play,
  );

  /// Null when there is no legal move.
  String? choose(SearchResult result, Random random) {
    final carelessness = this.carelessness;
    final lines = result.lines.where((l) => l.moves.isNotEmpty).toList();
    if (carelessness == null || result.bestMove == null || lines.isEmpty) {
      return result.bestMove;
    }
    final best = lines.map(winChance).reduce(max);
    final weights = [
      for (final line in lines) exp((winChance(line) - best) / carelessness),
    ];
    var ticket = random.nextDouble() * weights.reduce((a, b) => a + b);
    for (final (i, weight) in weights.indexed) {
      ticket -= weight;
      if (ticket <= 0) return lines[i].moves.first;
    }
    return lines.first.moves.first;
  }
}
