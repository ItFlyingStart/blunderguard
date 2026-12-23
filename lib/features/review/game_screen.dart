import 'dart:async';

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart' hide File;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/async_view.dart';
import '../../app/empty_state.dart';
import '../../app/providers.dart';
import '../../app/router.dart';
import '../../app/theme.dart';
import '../../data/database.dart';
import '../../data/game_repository.dart';
import '../../domain/coach.dart';
import '../../domain/game_review.dart';
import '../../domain/pgn_import.dart';
import '../../engine/search.dart';
import '../../l10n/app_localizations.dart';
import '../board/position_board.dart';
import 'analysis_controller.dart';
import 'tactic_text.dart';

/// Reloaded when the analysis of the game finishes.
final _evaluationsProvider = FutureProvider.autoDispose
    .family<Map<int, EngineLine>, int>((ref, id) {
      ref.watch(gameProvider(id).select((game) => game.value?.analysedAt));
      return ref.watch(gamesProvider).evaluations(id);
    });

/// Replays one game and shows where it went wrong.
class GameScreen extends ConsumerWidget {
  const GameScreen({required this.id, super.key});

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final game = ref.watch(gameProvider(id));
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navReview),
        actions: [
          IconButton(
            onPressed: () => unawaited(_delete(context, ref)),
            icon: const Icon(Icons.delete_outline),
            tooltip: l10n.deleteGame,
          ),
        ],
      ),
      body: SafeArea(
        child: AsyncView(
          value: game,
          onRetry: () => ref.invalidate(gameProvider(id)),
          builder: (game) => game == null
              ? EmptyState(icon: Icons.manage_search, message: l10n.gameGone)
              : _GameReview(key: ValueKey(game.pgn), game: game),
        ),
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l10n.deleteGameConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (!(confirmed ?? false) || !context.mounted) return;
    if (ref.read(analysisProvider)?.gameId == id) {
      ref.read(analysisProvider.notifier).stop();
    }
    final games = ref.read(gamesProvider);
    context.pop();
    await games.delete(id);
  }
}

class _GameReview extends ConsumerStatefulWidget {
  const _GameReview({required this.game, super.key});

  final Game game;

  @override
  ConsumerState<_GameReview> createState() => _GameReviewState();
}

class _GameReviewState extends ConsumerState<_GameReview> {
  late final ParsedGame _parsed = ParsedGame.fromPgn(widget.game.pgn);

  /// How many moves have been played on the board.
  int _ply = 0;

  /// The mistake whose arrows are shown.
  Mistake? _shown;

  void _go(int ply) => setState(() {
    _ply = ply.clamp(0, _parsed.moves.length);
    _shown = null;
  });

  void _show(Mistake mistake) => setState(() {
    _ply = mistake.ply;
    _shown = mistake;
  });

  Set<Shape> _shapes() {
    final shown = _shown;
    if (shown == null) return const {};
    Arrow? arrow(String uci, Color color) => switch (Move.parse(uci)) {
      NormalMove(:final from, :final to) => Arrow(
        color: color,
        orig: from,
        dest: to,
      ),
      _ => null,
    };
    return {
      ?arrow(shown.playedMove, AppColors.mistake),
      ?arrow(shown.bestMove, AppColors.gold),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final game = widget.game;
    final side = GameRepository.sideOf(game);
    final evaluations =
        ref.watch(_evaluationsProvider(game.id)).value ?? const {};
    final mistakes = ref.watch(mistakesProvider(game.id)).value ?? const [];
    final position = _parsed.positions[_ply];
    return BoardLayout(
      board: (size) => PositionBoard(
        position: position,
        lastMove: _ply == 0 ? null : _parsed.moves[_ply - 1],
        orientation: side ?? Side.white,
        size: size,
        shapes: _shapes(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          _controls(l10n),
          CoachCard(
            title: _ply == 0 ? l10n.startPosition : _parsed.moveLabel(_ply - 1),
            children: [
              if (evaluations[_ply] case final line?)
                Text(l10n.whiteChance(_percent(whiteChance(position, line)))),
              Text(
                '${l10n.gameTitle(_parsed.white, _parsed.black)} '
                '(${_parsed.result})',
              ),
            ],
          ),
          if (side == null) _sideChoice(l10n),
          _analysis(l10n),
          if (game.analysedAt != null)
            ..._mistakes(l10n, mistakes, evaluations, side),
        ],
      ),
    );
  }

  static int _percent(double chance) => (chance * 100).round();

  Widget _controls(AppLocalizations l10n) {
    final last = _parsed.moves.length;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        for (final (icon, label, target) in [
          (Icons.first_page, l10n.firstPosition, 0),
          (Icons.chevron_left, l10n.previousMove, _ply - 1),
          (Icons.chevron_right, l10n.nextMove, _ply + 1),
          (Icons.last_page, l10n.lastPosition, last),
        ])
          IconButton(
            onPressed: target < 0 || target > last || target == _ply
                ? null
                : () => _go(target),
            icon: Icon(icon),
            tooltip: label,
          ),
      ],
    );
  }

  Widget _sideChoice(AppLocalizations l10n) => CoachCard(
    title: l10n.youPlayed,
    children: [
      Wrap(
        spacing: 8,
        children: [
          for (final (side, label) in [
            (Side.white, l10n.white),
            (Side.black, l10n.black),
          ])
            OutlinedButton(
              onPressed: () => unawaited(
                ref.read(gamesProvider).setPlayerSide(widget.game.id, side),
              ),
              child: Text(label),
            ),
        ],
      ),
    ],
  );

  Widget _analysis(AppLocalizations l10n) {
    final running = ref.watch(analysisProvider);
    final controller = ref.read(analysisProvider.notifier);
    final mine = running?.gameId == widget.game.id ? running : null;
    if (mine != null && !mine.failed) {
      return CoachCard(
        title: l10n.analysing(_percent(mine.progress)),
        children: [
          ExcludeSemantics(
            child: LinearProgressIndicator(value: mine.progress),
          ),
          Text(l10n.analysisNote),
          OutlinedButton(onPressed: controller.stop, child: Text(l10n.stop)),
        ],
      );
    }
    if (widget.game.analysedAt != null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        if (mine != null) Text(l10n.analysisFailed),
        FilledButton(
          onPressed: () => unawaited(controller.start(widget.game)),
          child: Text(l10n.findMistakes),
        ),
      ],
    );
  }

  List<Widget> _mistakes(
    AppLocalizations l10n,
    List<Mistake> all,
    Map<int, EngineLine> evaluations,
    Side? side,
  ) {
    final own = [
      for (final mistake in all)
        if (side == null || GameRepository.moverOf(mistake) == side) mistake,
    ];
    if (own.isEmpty) return [Text(l10n.noMistakes)];
    return [
      Text(l10n.keyMistakes, style: Theme.of(context).textTheme.titleLarge),
      for (final mistake in own)
        _mistakeCard(l10n, mistake, evaluations, canRetry: side != null),
    ];
  }

  Widget _mistakeCard(
    AppLocalizations l10n,
    Mistake mistake,
    Map<int, EngineLine> evaluations, {
    required bool canRetry,
  }) {
    final ply = mistake.ply;
    String? san(int ply, String? uci) {
      final move = uci == null ? null : Move.parse(uci);
      final position = _parsed.positions[ply];
      return move == null || !position.isLegal(move)
          ? null
          : position.makeSan(move).$2;
    }

    final mover = _parsed.positions[ply].turn;
    double chance(int ply, EngineLine line) {
      final white = whiteChance(_parsed.positions[ply], line);
      return mover == Side.white ? white : 1 - white;
    }

    final after = evaluations[ply + 1];
    final reply = san(ply + 1, after?.moves.firstOrNull);
    final before = evaluations[ply];
    final reason = before == null || after == null
        ? null
        : explainMistake(
            positions: _parsed.positions,
            moves: _parsed.moves,
            ply: ply,
            before: before,
            after: after,
          );
    final shown = _shown?.id == mistake.id;
    final severity = Severity.of(mistake.winChanceLoss) ?? Severity.inaccuracy;
    return CoachCard(
      title: '${_parsed.moveLabel(ply)} · ${l10n.severity(severity.name)}',
      children: [
        if (after != null)
          Text(
            l10n.chanceDrop(
              _percent(chance(ply + 1, after) + mistake.winChanceLoss),
              _percent(chance(ply + 1, after)),
            ),
          ),
        ...switch (reason) {
          MistakeReason(kind: MistakeKind.allowed, :final tactic)
              when reply != null =>
            [Text(l10n.whyReply(reply, l10n.explain(tactic)))],
          MistakeReason(kind: MistakeKind.missed, :final tactic) => [
            // Details would give the answer away before trying again.
            Text(switch (tactic.topic) {
              final topic? => l10n.missedChance(l10n.topicName(topic.name)),
              null => l10n.missedMate,
            }),
            if (shown) Text(l10n.explain(tactic)),
          ],
          _ => [if (reply != null) Text(l10n.strongestReply(reply))],
        },
        if (reason?.tactic.topic case final topic?)
          Text(l10n.topicRule(topic.name)),
        if (shown)
          Text(l10n.betterMove(san(ply, mistake.bestMove) ?? mistake.bestMove)),
        Wrap(
          spacing: 8,
          children: [
            TextButton(
              onPressed: () => _show(mistake),
              child: Text(l10n.showOnBoard),
            ),
            if (canRetry && ply > 0)
              TextButton(
                onPressed: () =>
                    unawaited(context.push(Routes.mistake(mistake.id))),
                child: Text(l10n.tryAgain),
              ),
          ],
        ),
      ],
    );
  }
}
