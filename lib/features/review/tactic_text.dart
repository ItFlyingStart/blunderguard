import '../../domain/tactics.dart';
import '../../l10n/app_localizations.dart';

extension TacticText on AppLocalizations {
  /// One sentence that says why the first move of the line works.
  String explain(Tactic tactic) {
    final actor = theRole(tactic.actor.role.name);
    final targets = [
      for (final target in tactic.targets)
        (name: theRole(target.role.name), square: target.square.name),
    ];
    return switch (tactic.pattern) {
      TacticPattern.backRankMate => whyBackRank,
      TacticPattern.checkmate => whyMate(tactic.mateIn!),
      TacticPattern.fork => whyFork(
        tactic.actor.square.name,
        actor,
        // Two targets make the point, even if there are more.
        listAnd(targets[0].name, targets[1].name),
      ),
      TacticPattern.skewer => whySkewer(targets[0].name, targets[1].name),
      TacticPattern.discoveredAttack => whyDiscovered(actor, targets[0].name),
      TacticPattern.capturingDefender => whyDefender(actor, targets[0].name),
      TacticPattern.trappedPiece => whyTrapped(
        targets[0].name,
        targets[0].square,
      ),
      TacticPattern.pin => whyPin(targets[0].name, targets[0].square),
      TacticPattern.hangingPiece => whyHanging(
        targets[0].name,
        targets[0].square,
      ),
    };
  }
}
