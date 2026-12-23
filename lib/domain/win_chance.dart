import 'dart:math';

import '../engine/search.dart';

/// Probability of winning, from 0 to 1, for the side whose score this is.
///
/// Uses the curve Lichess fitted to real games, so that a pawn matters a lot
/// in an equal position and hardly at all in a won one.
double winChance(EngineLine line) {
  if (line.mateIn case final mate?) return mate > 0 ? 1 : 0;
  final centipawns = line.centipawns!.clamp(-1000, 1000);
  return 1 / (1 + exp(-0.00368208 * centipawns));
}
