import 'package:dartchess/dartchess.dart';

import '../engine/search.dart';
import 'puzzle.dart';
import 'tactics.dart';
import 'win_chance.dart';

enum MistakeKind {
  /// The player had something strong and did not play it.
  missed,

  /// The move gave the opponent something strong.
  allowed,
}

/// Why a move was a mistake.
class MistakeReason {
  const MistakeReason(this.kind, this.tactic);

  final MistakeKind kind;
  final Tactic tactic;

  /// How the reason is stored, such as `missed:fork`.
  String get category => '${kind.name}:${tactic.topic?.name ?? ''}';

  static PuzzleTopic? topicOf(String? category) =>
      PuzzleTopic.values.asNameMap()[category?.split(':').last];

  static bool isMissed(String? category) =>
      category?.startsWith('${MistakeKind.missed.name}:') ?? false;
}

/// Explains the move at [ply], or returns null when nothing can be proved: a
/// wrong reason teaches worse than no reason. [before] and [after] are the
/// engine's lines for the positions around the move.
MistakeReason? explainMistake({
  required List<Position> positions,
  required List<Move> moves,
  required int ply,
  required EngineLine before,
  required EngineLine after,
}) {
  final missed = TacticFinder(
    positions[ply],
    before.moves,
    previous: ply == 0 ? null : moves[ply - 1],
    beforePrevious: ply == 0 ? null : positions[ply - 1],
  ).find();
  final allowed = TacticFinder(
    positions[ply + 1],
    after.moves,
    previous: moves[ply],
    beforePrevious: positions[ply],
  ).find();
  final had = winChance(before);
  final left = 1 - winChance(after);
  // Losing a winning position is mostly a missed chance; ending up worse than
  // equal is mostly the opponent's chance.
  final missedFirst = had - 0.5 > 0.5 - left;
  return switch ((missed, allowed)) {
    (final tactic?, _) when missedFirst || allowed == null => MistakeReason(
      MistakeKind.missed,
      tactic,
    ),
    (_, final tactic?) => MistakeReason(MistakeKind.allowed, tactic),
    _ => null,
  };
}
