import 'dart:math' show max;

import 'package:dartchess/dartchess.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/game_review.dart';
import '../../domain/move_facts.dart';
import '../../domain/tactics.dart';
import '../../domain/win_chance.dart';
import '../../engine/search.dart';
import '../../l10n/app_localizations.dart';
import 'tactic_text.dart';

extension FactText on AppLocalizations {
  String fact(MoveFact fact) {
    final piece = theRole(fact.role.name);
    final square = fact.square?.name ?? '';
    return switch (fact.kind) {
      FactKind.takes => factTakes(piece, square),
      FactKind.check => factCheck,
      FactKind.castles => factCastles,
      FactKind.saves => factSaves(piece, square),
      FactKind.protects => factProtects(piece, square),
      FactKind.threatens => factThreatens(piece, square),
      FactKind.develops => factDevelops(piece),
      FactKind.centre => factCentre,
      FactKind.openFile => factOpenFile,
      FactKind.passedPawn => factPassedPawn,
      FactKind.activeKing => factActiveKing,
      FactKind.room => factRoom(piece, fact.before, fact.after),
      FactKind.loses => factLoses(piece, square),
      FactKind.noCastling => factNoCastling,
    };
  }

  /// How the material ends up, or null when that is not clear.
  String? outcome(LineOutcome line, {required bool best}) =>
      switch (line.points) {
        _ when line.mate => outcomeMate,
        null => null,
        > 0 && final points => outcomeWins(points),
        // Often a pawn that is given for quick development, or won back later.
        -1 => null,
        < 0 && final points =>
          best ? outcomeCosts(-points) : outcomeLoses(-points),
        _ => outcomeEven,
      };
}

/// Everything that can be proved about why the first move of a line is good.
class MoveReasons extends StatelessWidget {
  const MoveReasons({
    required this.start,
    required this.line,
    this.best = true,
    super.key,
  });

  final Position start;
  final List<String> line;

  /// Whether the first move is the best one.
  final bool best;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final outcome = followLine(start, line);
    if (outcome.moves.isEmpty) return const SizedBox.shrink();
    final tactic = TacticFinder(start, line).find();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        if (tactic != null) _Point(l10n.explain(tactic)),
        for (final fact in goodFacts(start, outcome.moves.first))
          // Taking a piece that nothing protects has just been said.
          if (fact.kind != FactKind.takes ||
              tactic?.pattern != TacticPattern.hangingPiece)
            _Point(l10n.fact(fact)),
        if (l10n.outcome(outcome, best: best) case final text?
            when tactic?.mateIn == null)
          _Point(text, good: (outcome.points ?? 0) >= 0),
      ],
    );
  }
}

class _Point extends StatelessWidget {
  const _Point(this.text, {this.good = true});

  final String text;
  final bool good;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 8,
    children: [
      Icon(
        good ? Icons.add_circle_outline : Icons.remove_circle_outline,
        size: 20,
        color: good ? AppColors.gold : AppColors.mistake,
      ),
      Expanded(child: Text(text)),
    ],
  );
}

/// Compares the move that was played with the best one, in words.
class MoveExplanation extends StatelessWidget {
  const MoveExplanation({
    required this.start,
    required this.played,
    required this.before,
    required this.after,
    required this.onLine,
    super.key,
  });

  final Position start;
  final NormalMove played;

  /// The lines of the engine for the positions around the move.
  final EngineLine before;
  final EngineLine after;

  /// Shows a line on the board.
  final void Function(LineOutcome line) onLine;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final titles = Theme.of(context).textTheme.titleSmall;
    final best = followLine(start, before.moves);
    if (best.moves.isEmpty) return const SizedBox.shrink();
    final actual = followLine(start, [played.uci, ...after.moves]);
    final san = start.makeSan(played).$2;
    final isBest = before.moves.first == played.uci;
    final left = 1 - winChance(after);
    final had = max(winChance(before), left);
    final nearly =
        !isBest &&
        Severity.of(lossOf(played: played.uci, before: before, after: after)) ==
            null;
    final allowed = nearly
        ? null
        : TacticFinder(
            start.play(played),
            after.moves,
            previous: played,
            beforePrevious: start,
          ).find();
    final bad = [
      for (final fact in badFacts(start, played, after.moves.firstOrNull))
        if (fact.kind != FactKind.loses ||
            !(allowed?.targets.any((t) => t.square == fact.square) ?? false))
          fact,
    ];
    final lost = -(actual.points ?? 0);
    final missed = best.points ?? 0;
    final material = actual.mate
        ? l10n.outcomeMate
        : lost > 0
        ? l10n.outcomeLoses(lost)
        : missed > 0 && actual.points == 0
        ? l10n.outcomeMissed(missed)
        : null;
    // A good move deserves its own reasons, not those of another one.
    final shown = nearly ? actual : best;
    int percent(double chance) => (chance * 100).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(
          isBest
              ? l10n.whyBest(san)
              : nearly
              ? l10n.whyNearlyBest(san, best.sans.first)
              : l10n.whyBetter(best.sans.first),
          style: titles,
        ),
        MoveReasons(
          start: start,
          best: !nearly,
          line: nearly ? [played.uci, ...after.moves] : before.moves,
        ),
        Text(l10n.lineGoes(shown.text)),
        TextButton.icon(
          onPressed: () => onLine(shown),
          icon: const Icon(Icons.play_arrow),
          label: Text(l10n.playLine(shown.sans.first)),
        ),
        if (nearly)
          TextButton.icon(
            onPressed: () => onLine(best),
            icon: const Icon(Icons.play_arrow),
            label: Text(l10n.playLine(best.sans.first)),
          ),
        if (!isBest && !nearly) ...[
          Text(l10n.whyWorse(san), style: titles),
          if (allowed != null && actual.sans.length > 1)
            _Point(
              l10n.whyReply(actual.sans[1], l10n.explain(allowed)),
              good: false,
            ),
          for (final fact in bad) _Point(l10n.fact(fact), good: false),
          if (material != null) _Point(material, good: false),
          if (allowed == null && bad.isEmpty && material == null)
            Text(l10n.whyQuiet),
          Text(l10n.lineGoes(actual.text)),
          TextButton.icon(
            onPressed: () => onLine(actual),
            icon: const Icon(Icons.play_arrow),
            label: Text(l10n.playLine(san)),
          ),
          Text(
            l10n.chancesCompared(
              percent(had),
              best.sans.first,
              percent(left),
              san,
            ),
          ),
        ],
      ],
    );
  }
}
