import 'dart:async';

import 'package:chessground/chessground.dart' show Shape;
import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../board3d/board3d_settings.dart';
import '../board3d/board_3d.dart';
import '../sound/sounds.dart';
import 'board_changes.dart';
import 'position_board.dart';

/// The board that the player has chosen, flat or in 3D, with the sound of the
/// moves.
class GameBoard extends ConsumerStatefulWidget {
  const GameBoard({
    required this.position,
    required this.orientation,
    required this.size,
    this.lastMove,
    this.onMove,
    this.shapes = const {},
    this.playFrom,
    this.training = true,
    super.key,
  });

  final Position position;
  final Side orientation;
  final double size;
  final Move? lastMove;
  final void Function(Move move)? onMove;
  final Set<Shape> shapes;

  /// See [PositionBoard.playFrom]. Imagining a position needs the flat board.
  final Position? playFrom;

  /// Whether this is training or a replay instead of a game being played.
  final bool training;

  @override
  ConsumerState<GameBoard> createState() => _GameBoardState();
}

class _GameBoardState extends ConsumerState<GameBoard> {
  // Read here already, so that the first move has it.
  late final _sounds = ref.read(soundsProvider.notifier);
  Timer? _sound;
  bool _in3d = false;

  @override
  void didUpdateWidget(GameBoard old) {
    super.didUpdateWidget(old);
    if (old.position.fen == widget.position.fen) return;
    _sound?.cancel();
    final effect = SoundEffect.of(
      old.position,
      widget.position,
      widget.lastMove,
    );
    if (effect == null) return;
    // In 3D the piece is still on its way.
    final motion = !_in3d || MediaQuery.disableAnimationsOf(context)
        ? BoardMotion.off
        : ref.read(boardMotionProvider).value ?? BoardMotion.standard;
    final changes = BoardChanges.between(
      old.position,
      widget.position,
      widget.lastMove,
    );
    _sound = Timer(
      motion.duration(long: changes?.busy ?? false) *
          (changes?.taken == null ? 0.75 : 0.5),
      () => _sounds.effect(effect),
    );
  }

  @override
  void dispose() {
    _sound?.cancel();
    super.dispose();
  }

  void _unavailable() {
    unawaited(ref.read(board3dProvider.notifier).choose(on: false));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).board3dFailed)),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(boardMotionProvider);
    _in3d =
        (ref.watch(board3dProvider).value ?? false) &&
        widget.playFrom == null &&
        (!widget.training || (ref.watch(training3dProvider).value ?? true));
    return _in3d
        ? Board3D(
            position: widget.position,
            lastMove: widget.lastMove,
            orientation: widget.orientation,
            size: widget.size,
            shapes: widget.shapes,
            onMove: widget.onMove,
            onUnavailable: _unavailable,
          )
        : PositionBoard(
            position: widget.position,
            lastMove: widget.lastMove,
            orientation: widget.orientation,
            size: widget.size,
            shapes: widget.shapes,
            playFrom: widget.playFrom,
            onMove: widget.onMove,
          );
  }
}
