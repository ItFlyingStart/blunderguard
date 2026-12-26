import 'dart:async';
import 'dart:math';

import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_scene/scene.dart' as s3;
import 'package:intl/intl.dart' show toBeginningOfSentenceCase;
import 'package:material_ui/material_ui.dart';
import 'package:vector_math/vector_math.dart' as vm;

import '../../app/theme.dart';
import '../../l10n/app_localizations.dart';
import '../board/square_labels.dart';
import 'board3d_settings.dart';
import 'board_camera.dart';
import 'board_changes.dart';
import 'board_scene.dart';
import 'looks.dart';

/// A board in 3D. Tap a piece and then its destination; drag to look around.
/// Calls [onUnavailable] when this device cannot show it.
class Board3D extends ConsumerStatefulWidget {
  const Board3D({
    required this.position,
    required this.orientation,
    required this.size,
    required this.onUnavailable,
    this.lastMove,
    this.onMove,
    super.key,
  });

  final Position position;
  final Side orientation;
  final double size;
  final Move? lastMove;
  final void Function(Move move)? onMove;
  final VoidCallback onUnavailable;

  @override
  ConsumerState<Board3D> createState() => _Board3DState();
}

class _Board3DState extends ConsumerState<Board3D>
    with SingleTickerProviderStateMixin {
  late final _setting = ref.read(board3dProvider.notifier);
  late final _motion = AnimationController(vsync: this)
    ..addListener(_onMotion)
    ..addStatusListener((status) {
      if (status.isCompleted) _finish();
    });
  final _view = s3.SceneViewController();
  Look? _look;
  BoardScene? _scene;
  BoardChanges? _changes;

  /// A move that waits until the one before it has been shown.
  (Board, BoardChanges)? _next;
  Square? _selected;
  Timer? _proven;

  late double _degrees = ref.read(boardViewProvider).degrees;
  double _turned = 0;
  late BoardCamera _camera;

  @override
  void initState() {
    super.initState();
    _aim();
    ref.listenManual(
      lookProvider,
      fireImmediately: true,
      (_, look) => look.whenOrNull(
        data: (look) => unawaited(_load(look)),
        error: (_, _) => widget.onUnavailable(),
      ),
    );
  }

  Future<void> _load(Look look) async {
    if (look == _look) return;
    _look = look;
    await _setting.starting();
    try {
      final scene = await BoardScene.load(look);
      // The player may have left, or chosen something else by now.
      if (!mounted || look != _look) return scene.dispose();
      _motion.stop();
      _scene?.dispose();
      setState(() => _scene = scene);
      _settle();
      _proven?.cancel();
      _proven = Timer(const Duration(seconds: 3), _setting.started);
    } on Object {
      // Anything that goes wrong here means the same: no 3D on this device.
      if (mounted) widget.onUnavailable();
    }
  }

  @override
  void didUpdateWidget(Board3D old) {
    super.didUpdateWidget(old);
    if (old.orientation != widget.orientation) _aim();
    if (old.position.fen == widget.position.fen) return;
    _selected = null;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : (ref.read(boardMotionProvider).value ?? BoardMotion.standard)
              .duration;
    final changes = duration == Duration.zero
        ? null
        : BoardChanges.between(old.position, widget.position, widget.lastMove);
    _motion.duration = duration;
    if (changes == null) {
      _motion.stop();
      _settle();
    } else if (_motion.isAnimating) {
      _next = (old.position.board, changes);
    } else {
      _start(old.position.board, changes);
    }
  }

  void _start(Board before, BoardChanges changes) {
    _scene?.show(before);
    _changes = changes;
    _highlight();
    unawaited(_motion.forward(from: 0));
  }

  void _finish() {
    if (_next case (final before, final changes)?) {
      _next = null;
      _start(before, changes);
    } else {
      _settle();
    }
  }

  @override
  void dispose() {
    // Leaving the board is not a failure to start.
    if (_proven?.isActive ?? false) unawaited(_setting.started());
    _proven?.cancel();
    _motion.dispose();
    _scene?.dispose();
    super.dispose();
  }

  void _onMotion() {
    if (_changes case final changes?) _scene?.move(changes, _motion.value);
    _view.requestFrame();
  }

  /// Whatever the motion showed, the position decides.
  void _settle() {
    _changes = null;
    _next = null;
    _scene?.show(widget.position.board);
    _highlight();
  }

  void _highlight() {
    final position = widget.position;
    _scene?.highlight(
      board: position.board,
      lastMove: widget.lastMove,
      selected: _selected,
      check: position.isCheck ? position.board.kingOf(position.turn) : null,
      targets: _targets(_selected),
    );
    _view.requestFrame(settleFrames: 3);
  }

  Iterable<Square> _targets(Square? from) => from == null
      ? const []
      : makeLegalMoves(widget.position)[from] ?? const <Square>[];

  void _aim() {
    _camera = BoardCamera(
      side: widget.orientation,
      degrees: _degrees,
      turned: _turned,
    );
    _view.requestFrame();
  }

  void _drag(DragUpdateDetails details) => setState(() {
    _turned = (_turned - details.delta.dx * 0.3).clamp(
      -BoardCamera.maxTurn,
      BoardCamera.maxTurn,
    );
    _degrees = (_degrees + details.delta.dy * 0.2).clamp(
      BoardCamera.minDegrees,
      BoardCamera.maxDegrees,
    );
    _aim();
  });

  /// Choosing a fixed place also undoes any dragging.
  void _lookFrom(BoardView view) => setState(() {
    _turned = 0;
    _degrees = view.degrees;
    _aim();
  });

  void _onTap(TapUpDetails details) {
    final ray = _camera.rayAt(details.localPosition, widget.size);
    // A tall piece can hide the square behind it, so consider both.
    _choose([
      ?_scene?.pieceAt(ray),
      ?_camera.squareAt(details.localPosition, widget.size),
    ]);
  }

  void _choose(List<Square> squares) {
    if (widget.onMove == null) return;
    for (final square in squares) {
      if (_targets(_selected).contains(square)) {
        unawaited(_play(_selected!, square));
        return;
      }
      if (widget.position.board.pieceAt(square)?.color ==
          widget.position.turn) {
        setState(() => _selected = square == _selected ? null : square);
        return _highlight();
      }
    }
    setState(() => _selected = null);
    _highlight();
  }

  Future<void> _play(Square from, Square to) async {
    final position = widget.position;
    final promotes =
        position.board.roleAt(from) == Role.pawn &&
        (to.rank == Rank.first || to.rank == Rank.eighth);
    final role = promotes ? await _askPromotion(position.turn) : null;
    if (!mounted || position.fen != widget.position.fen) return;
    if (!promotes || role != null) {
      widget.onMove?.call(NormalMove(from: from, to: to, promotion: role));
    }
    setState(() => _selected = null);
    _highlight();
  }

  Future<Role?> _askPromotion(Side side) => showDialog<Role>(
    context: context,
    builder: (context) {
      final l10n = AppLocalizations.of(context);
      return SimpleDialog(
        title: Text(l10n.promoteTo),
        children: [
          for (final role in [Role.queen, Role.rook, Role.bishop, Role.knight])
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, role),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              child: Text(
                toBeginningOfSentenceCase(l10n.pieceName(side.name, role.name)),
              ),
            ),
        ],
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    ref.listen(boardViewProvider, (_, view) => _lookFrom(view));
    final scene = _scene;
    return SizedBox.square(
      key: const ValueKey('board3d'),
      dimension: widget.size,
      child: scene == null
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                // Lighter than the screen, so that the black pieces stand out.
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: scene.look.place.sky,
                      ),
                    ),
                  ),
                ),
                GestureDetector(
                  excludeFromSemantics: true,
                  onTapUp: _onTap,
                  onPanUpdate: _drag,
                  child: ExcludeSemantics(
                    child: s3.SceneView(
                      scene.scene,
                      controller: _view,
                      camera: _camera.camera,
                      renderMode: s3.SceneRenderMode.onDemand,
                      settleFrames: 3,
                    ),
                  ),
                ),
                IgnorePointer(
                  child: ExcludeSemantics(
                    child: CustomPaint(
                      size: Size.square(widget.size),
                      painter: _Coordinates(_camera, widget.orientation),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: SquareLabels(
                    board: widget.position.board,
                    orientation: widget.orientation,
                    selected: _selected,
                    onTap: widget.onMove == null
                        ? null
                        : (square) => _choose([square]),
                  ),
                ),
              ],
            ),
    );
  }
}

/// The letters and numbers on the edge, wherever the camera shows it.
class _Coordinates extends CustomPainter {
  const _Coordinates(this.camera, this.side);

  final BoardCamera camera;
  final Side side;

  @override
  void paint(Canvas canvas, Size size) {
    final near = side == Side.white ? 4.18 : -4.18;
    for (var i = 0; i < 8; i++) {
      _write(canvas, size, String.fromCharCode(97 + i), i - 3.5, near);
      _write(canvas, size, '${i + 1}', -near, 3.5 - i);
    }
  }

  void _write(Canvas canvas, Size size, String text, double x, double z) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: AppColors.lightSquare,
          fontSize: max(9, size.width / 38),
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final at = camera.screen(vm.Vector3(x, 0, z), size.width);
    painter.paint(canvas, at - painter.size.center(Offset.zero));
    painter.dispose();
  }

  @override
  bool shouldRepaint(_Coordinates old) =>
      old.camera != camera || old.side != side;
}
