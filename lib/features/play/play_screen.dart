import 'dart:async';

import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/artwork.dart';
import '../../app/async_view.dart';
import '../../app/providers.dart';
import '../../app/router.dart';
import '../../domain/game.dart';
import '../../domain/move_facts.dart';
import '../../domain/opponent.dart';
import '../../l10n/app_localizations.dart';
import '../board/game_board.dart';
import '../board/move_record.dart';
import '../board/position_board.dart';
import '../board3d/board3d_settings.dart';
import '../board3d/board_camera.dart';
import 'play_controller.dart';

class PlayScreen extends ConsumerWidget {
  const PlayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncView(
    value: ref.watch(playProvider),
    onRetry: () => ref.invalidate(playProvider),
    builder: (state) => switch (state.game) {
      final game? => _GameView(state: state, game: game),
      null => const _NewGame(),
    },
  );
}

class _NewGame extends ConsumerStatefulWidget {
  const _NewGame();

  @override
  ConsumerState<_NewGame> createState() => _NewGameState();
}

class _NewGameState extends ConsumerState<_NewGame> {
  /// Null means random.
  Side? _side = Side.white;
  OpponentLevel _level = OpponentLevel.level1;

  void _start() {
    final side =
        _side ??
        (ref.read(randomProvider).nextBool() ? Side.white : Side.black);
    unawaited(ref.read(playProvider.notifier).start(side, _level));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        PictureBanner(Artwork.play, l10n.playHeading),
        const SizedBox(height: 16),
        Text(l10n.playIntro),
        const SizedBox(height: 16),
        CoachCard(
          title: l10n.yourColour,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (side, label) in [
                  (Side.white, l10n.white),
                  (Side.black, l10n.black),
                  (null, l10n.random),
                ])
                  ChoiceChip(
                    label: Text(label),
                    selected: _side == side,
                    onSelected: (_) => setState(() => _side = side),
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        CoachCard(
          title: l10n.opponentLevel(_level.number),
          children: [
            Text(l10n.levelHint(_level.name)),
            Slider(
              value: _level.index.toDouble(),
              max: OpponentLevel.values.length - 1,
              divisions: OpponentLevel.values.length - 1,
              semanticFormatterCallback: (value) =>
                  l10n.opponentLevel(value.round() + 1),
              onChanged: (value) =>
                  setState(() => _level = OpponentLevel.values[value.round()]),
            ),
          ],
        ),
        const SizedBox(height: 16),
        FilledButton(onPressed: _start, child: Text(l10n.startGame)),
      ],
    );
  }
}

class _ZoomButtons extends ConsumerWidget {
  const _ZoomButtons();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final zoom = ref.watch(boardZoomProvider);
    void by(double factor) =>
        ref.read(boardZoomProvider.notifier).to(zoom * factor);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        IconButton.outlined(
          tooltip: l10n.zoomOut,
          onPressed: zoom <= BoardCamera.minZoom
              ? null
              : () => by(1 / BoardZoom.step),
          icon: const Icon(Icons.zoom_out),
        ),
        IconButton.outlined(
          tooltip: l10n.zoomIn,
          onPressed: zoom >= BoardCamera.maxZoom
              ? null
              : () => by(BoardZoom.step),
          icon: const Icon(Icons.zoom_in),
        ),
      ],
    );
  }
}

class _GameView extends ConsumerWidget {
  const _GameView({required this.state, required this.game});

  final PlayState state;
  final ComputerGame game;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(playProvider.notifier);
    final board3d = ref.read(board3dProvider.notifier);
    final in3d = ref.watch(board3dProvider).value ?? false;
    final onMove = game.playerToMove
        ? (Move move) => unawaited(controller.play(move))
        : null;
    return BoardLayout(
      board: (size) => GameBoard(
        position: game.position,
        lastMove: game.moves.lastOrNull,
        orientation: game.playerSide,
        size: size,
        onMove: onMove,
        training: false,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Semantics(
            liveRegion: true,
            child: CoachCard(
              title: l10n.opponentLevel(game.level.number),
              children: [
                Text(_status(l10n)),
                if (game.end case final end?) Text(l10n.endReason(end.name)),
                // A short game is shown below as a whole.
                if (game.moves.length > 6) Text(_lastMoves()),
              ],
            ),
          ),
          if (state.engineFailed)
            FilledButton(
              onPressed: () => unawaited(controller.retryEngine()),
              child: Text(l10n.tryAgain),
            ),
          if (game.end == null)
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: game.canUndo
                      ? () => unawaited(controller.undo())
                      : null,
                  icon: const Icon(Icons.undo),
                  label: Text(l10n.undo),
                ),
                OutlinedButton.icon(
                  onPressed: () => unawaited(_confirmResign(context, ref)),
                  icon: const Icon(Icons.flag_outlined),
                  label: Text(l10n.resign),
                ),
                OutlinedButton.icon(
                  onPressed: () => unawaited(board3d.choose(on: !in3d)),
                  icon: Icon(in3d ? Icons.grid_on : Icons.view_in_ar),
                  label: Text(in3d ? l10n.board2d : l10n.board3d),
                ),
                if (in3d)
                  OutlinedButton.icon(
                    onPressed: ref.read(boardViewProvider.notifier).next,
                    icon: const Icon(Icons.cameraswitch_outlined),
                    label: Text(l10n.changeView),
                  ),
                if (in3d)
                  OutlinedButton.icon(
                    onPressed: () => unawaited(context.push(Routes.look)),
                    icon: const Icon(Icons.palette_outlined),
                    label: Text(l10n.lookTitle),
                  ),
                if (in3d) const _ZoomButtons(),
              ],
            )
          else ...[
            if (state.savedGameId case final id?)
              FilledButton(
                onPressed: () => unawaited(context.push(Routes.game(id))),
                child: Text(l10n.reviewGame),
              ),
            OutlinedButton(
              onPressed: () => unawaited(controller.close()),
              child: Text(l10n.newGame),
            ),
          ],
          if (game.moves.isNotEmpty)
            MoveRecord(
              moves: numberedMoves(game.positions.first, game.sans),
              pgn: () => game.toPgn(ref.read(clockProvider)()),
            ),
        ],
      ),
    );
  }

  String _status(AppLocalizations l10n) {
    if (state.engineFailed) return l10n.engineFailed;
    if (game.end == null) {
      return game.playerToMove ? l10n.yourMove : l10n.thinking;
    }
    return switch (game.winner) {
      null => l10n.draw,
      final side => side == game.playerSide ? l10n.youWon : l10n.youLost,
    };
  }

  /// The last few moves in normal notation, such as `12. Nf3 Nc6 13. O-O`.
  String _lastMoves() {
    final buffer = StringBuffer();
    var first = game.moves.length - 6;
    if (first.isOdd) first++;
    for (var ply = first; ply < game.moves.length; ply++) {
      if (ply.isEven) buffer.write('${ply ~/ 2 + 1}. ');
      buffer.write('${game.sans[ply]} ');
    }
    return buffer.toString().trimRight();
  }

  Future<void> _confirmResign(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l10n.resignConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.resign),
          ),
        ],
      ),
    );
    if (confirmed ?? false) await ref.read(playProvider.notifier).resign();
  }
}
