import 'package:dartchess/dartchess.dart';

import '../engine/search.dart';
import 'win_chance.dart';

/// How bad a move was, by the winning chances it gave away. The limits are the
/// ones Lichess uses.
enum Severity {
  inaccuracy(0.05),
  mistake(0.10),
  blunder(0.15);

  const Severity(this.minimumLoss);

  final double minimumLoss;

  static Severity? of(double loss) =>
      values.where((s) => loss >= s.minimumLoss).lastOrNull;
}

/// The result of a finished position needs no engine.
EngineLine? knownEvaluation(Position position) {
  if (position.isCheckmate) {
    return const EngineLine(rank: 1, depth: 0, moves: [], mateIn: 0);
  }
  if (position.isStalemate || position.isInsufficientMaterial) {
    return const EngineLine(rank: 1, depth: 0, moves: [], centipawns: 0);
  }
  return null;
}

/// White's winning chances in [position], whose [line] is for the side to move.
double whiteChance(Position position, EngineLine line) =>
    position.turn == Side.white ? winChance(line) : 1 - winChance(line);

/// Winning chances the mover gave away by going from [before] to [after].
double lossOf({
  required String played,
  required EngineLine before,
  required EngineLine after,
}) {
  if (before.moves.firstOrNull == played) return 0;
  final loss = winChance(before) - (1 - winChance(after));
  return loss < 0 ? 0 : loss;
}

/// Moves about as good as the best one, so that finding any of them counts.
List<String> acceptableMoves(List<EngineLine> lines) => [
  for (final line in lines)
    if (line.moves.isNotEmpty &&
        winChance(line) >
            winChance(lines.first) - Severity.inaccuracy.minimumLoss)
      line.moves.first,
];
