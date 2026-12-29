import 'dart:async';

import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../domain/trainer_lesson.dart';
import '../../domain/trainer_solver.dart';
import '../../engine/endgame_opponent.dart';
import '../../engine/search.dart';
import '../../l10n/app_localizations.dart';
import '../board/game_board.dart';
import '../board/position_board.dart';
import 'trainer_question.dart';

/// Replaced in tests.
final endgameOpponentProvider = Provider<EndgameOpponent>(
  (ref) => EngineOpponent(ref.watch(engineProvider)),
);

/// Plays an endgame out against the computer, on a board that moves.
class TrainerEndgame extends ConsumerStatefulWidget {
  const TrainerEndgame({
    required this.lesson,
    required this.prompt,
    required this.hint,
    required this.onDone,
    super.key,
  });

  final TrainerLesson lesson;
  final String prompt;
  final Widget hint;
  final void Function(TrainerOutcome outcome) onDone;

  @override
  ConsumerState<TrainerEndgame> createState() => _TrainerEndgameState();
}

class _TrainerEndgameState extends ConsumerState<TrainerEndgame> {
  late final _play = EndgamePlay(widget.lesson);
  bool _failed = false;

  void _onMove(Move move) {
    setState(() => _play.play(move));
    if (!_finished()) unawaited(_reply());
  }

  bool _finished() {
    final end = _play.end;
    if (end == null) return false;
    widget.onDone(
      TrainerOutcome(
        right: end.passed,
        end: end,
        moves: _play.moves,
        wrongMove: end.passed ? null : _play.ownMoves - 1,
      ),
    );
    return true;
  }

  Future<void> _reply() async {
    setState(() => _failed = false);
    // Lets the player see their own move first.
    final pause = Future<void>.delayed(const Duration(milliseconds: 450));
    try {
      final answer = await ref
          .read(endgameOpponentProvider)
          .reply(_play.positions.first, _play.moves);
      await pause;
      if (!mounted || _play.end != null) return;
      setState(() => _play.reply(answer.move, score: answer.score));
      _finished();
    } on EngineFailure {
      if (mounted) setState(() => _failed = true);
    } on SearchCancelled {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final par = _play.answer.parMoves;
    return BoardLayout(
      board: (size) => GameBoard(
        position: _play.position,
        lastMove: _play.moves.lastOrNull,
        orientation: widget.lesson.side,
        size: size,
        onMove: _play.playerToMove ? _onMove : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(
            widget.prompt,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Semantics(
            liveRegion: true,
            child: Text(
              _failed
                  ? l10n.engineFailed
                  : _play.playerToMove
                  ? l10n.yourMove
                  : l10n.thinking,
              textAlign: TextAlign.center,
            ),
          ),
          Text(
            par == null
                ? l10n.trainerOwnMoves(_play.ownMoves)
                : l10n.trainerMoves(_play.ownMoves, par),
            textAlign: TextAlign.center,
          ),
          if (_failed)
            FilledButton(
              onPressed: () => unawaited(_reply()),
              child: Text(l10n.tryAgain),
            ),
          widget.hint,
          TextButton(
            onPressed: () {
              _play.giveUp();
              _finished();
            },
            child: Text(l10n.trainerGiveUp),
          ),
        ],
      ),
    );
  }
}
