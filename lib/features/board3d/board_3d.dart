import 'dart:async';
import 'dart:math';

import 'package:chessground/chessground.dart' show Arrow, Circle, Shape;
import 'package:dartchess/dartchess.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_scene/scene.dart' as s3;
import 'package:intl/intl.dart' show toBeginningOfSentenceCase;
import 'package:material_ui/material_ui.dart';
import 'package:vector_math/vector_math.dart' as vm;

import '../../app/theme.dart';
import '../../l10n/app_localizations.dart';
import '../board/board_changes.dart';
import '../board/square_labels.dart';
import '../sound/sounds.dart';
import 'board3d_settings.dart';
import 'board_camera.dart';
import 'board_scene.dart';
import 'daylight.dart';
import 'looks.dart';

/// A board in 3D. Tap a piece and then its destination; drag to look around,
/// and pinch to zoom. Calls [onUnavailable] when this device cannot show it.
class Board3D extends ConsumerStatefulWidget {
  const Board3D({
    required this.position,
    required this.orientation,
    required this.size,
    required this.onUnavailable,
    this.lastMove,
    this.onMove,
    this.shapes = const {},
    super.key,
  });

  final Position position;
  final Side orientation;
  final double size;
  final Move? lastMove;
  final void Function(Move move)? onMove;

  /// Arrows and circles that explain something.
  final Set<Shape> shapes;
  final VoidCallback onUnavailable;

  @override
  ConsumerState<Board3D> createState() => _Board3DState();
}

class _Board3DState extends ConsumerState<Board3D>
    with TickerProviderStateMixin {
  late final _setting = ref.read(board3dProvider.notifier);
  late final _sounds = ref.read(soundsProvider.notifier);
  late final _motion = AnimationController(vsync: this)
    ..addListener(_onMotion)
    ..addStatusListener((status) {
      if (status.isCompleted) _finish();
    });
  final _view = s3.SceneViewController();
  Look? _look;
  DayTime? _time;

  /// Drives the world around the board, slowly enough to spare the battery.
  Timer? _life;
  bool _living = false;
  final _clock = Stopwatch()..start();
  Duration _touched = Duration.zero;
  static const _beat = Duration(milliseconds: 50);
  static const _rest = Duration(minutes: 3);

  BoardScene? _scene;
  BoardChanges? _changes;

  /// A move that waits until the one before it has been shown.
  (Board, BoardChanges)? _next;
  Square? _selected;
  Timer? _proven;

  late double _degrees = ref.read(boardViewProvider).degrees;
  double _turned = 0;
  double _zoom = 1;
  vm.Vector3 _shift = vm.Vector3.zero();

  /// The zoom and the place on the board where two fingers started.
  (double, vm.Vector3)? _pinch;
  late BoardCamera _camera;

  /// The same camera, but nearer to a capture for a moment.
  BoardCamera? _closeUp;
  BoardMotion _speed = BoardMotion.standard;

  /// Flies from the whole world to the board when it opens.
  late final _opening =
      AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 2600),
        )
        ..value = 1
        ..addListener(() => setState(() {}));

  void _open() {
    final motion = ref.read(boardMotionProvider).value;
    if (motion != BoardMotion.standard && motion != BoardMotion.cinematic ||
        MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    unawaited(_opening.forward(from: 0));
  }

  /// What the player sees. Taps use [_camera], but a touch ends the flight.
  BoardCamera get _shown {
    if (_opening.isCompleted) return _closeUp ?? _camera;
    final away = 1 - Curves.easeInOutCubic.transform(_opening.value);
    return BoardCamera(
      side: widget.orientation,
      degrees: _degrees + (32 - _degrees) * away,
      turned: _turned + 38 * away,
    ).zoomed(_zoom + (0.62 - _zoom) * away, _shift).$1;
  }

  @override
  void initState() {
    super.initState();
    _aim();
    ref
      ..listenManual(
        lookProvider,
        fireImmediately: true,
        (_, look) => look.whenOrNull(
          data: (_) => unawaited(_load()),
          error: (_, _) => widget.onUnavailable(),
        ),
      )
      ..listenManual(
        dayTimeProvider,
        fireImmediately: true,
        (_, _) => unawaited(_load()),
      )
      ..listenManual(livingWorldProvider, fireImmediately: true, (_, living) {
        _living = living.value ?? false;
        _wake();
      });
  }

  /// Lets the world move until nobody has touched the board for a while.
  void _wake() {
    _touched = _clock.elapsed;
    final lives =
        _living &&
        _scene != null &&
        TickerMode.valuesOf(context).enabled &&
        !MediaQuery.disableAnimationsOf(context);
    if (!lives) {
      _life?.cancel();
      _life = null;
    } else {
      _life ??= Timer.periodic(_beat, (_) => _tick());
    }
  }

  void _tick() {
    if (!SchedulerBinding.instance.framesEnabled) return;
    if (_clock.elapsed - _touched > _rest) {
      _life?.cancel();
      _life = null;
      return;
    }
    _scene?.tick(_clock.elapsedMicroseconds / 1e6);
    _view.requestFrame(settleFrames: 1);
  }

  Future<void> _load() async {
    final look = ref.read(lookProvider).value;
    final chosen = ref.read(dayTimeProvider);
    if (look == null || !chosen.hasValue) return;
    final time = chosen.value ?? DayTime.at(DateTime.now());
    if (look == _look && time == _time) return;
    _look = look;
    _time = time;
    await _setting.starting();
    try {
      final scene = await BoardScene.load(look, time);
      // The player may have left, or chosen something else by now.
      if (!mounted || look != _look || time != _time) return scene.dispose();
      _motion.stop();
      _scene?.dispose();
      setState(() => _scene = scene);
      _hear();
      _settle();
      _wake();
      _open();
      _proven?.cancel();
      _proven = Timer(const Duration(seconds: 3), _setting.started);
    } on Object {
      // Anything that goes wrong here means the same: no 3D on this device.
      if (mounted) widget.onUnavailable();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _hear();
    _wake();
  }

  /// The surroundings are only heard while this board is on screen.
  void _hear() {
    final look = _scene == null ? null : _look;
    final visible = TickerMode.valuesOf(context).enabled;
    _sounds.surroundings(
      this,
      visible && look?.place.quiet == false ? look!.place.id : null,
    );
  }

  @override
  void didUpdateWidget(Board3D old) {
    super.didUpdateWidget(old);
    _wake();
    if (old.orientation != widget.orientation) _aim();
    if (old.position.fen == widget.position.fen) return;
    _selected = null;
    final motion = MediaQuery.disableAnimationsOf(context)
        ? BoardMotion.off
        : ref.read(boardMotionProvider).value ?? BoardMotion.standard;
    _speed = motion;
    final changes = motion == BoardMotion.off
        ? null
        : BoardChanges.between(old.position, widget.position, widget.lastMove);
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
    _motion.duration = _speed.duration(long: changes.busy);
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
    _life?.cancel();
    _sounds.surroundings(this, null);
    _motion.dispose();
    _opening.dispose();
    _scene?.dispose();
    super.dispose();
  }

  void _onMotion() {
    final t = _motion.value;
    if (_changes case final changes?) {
      _scene?.move(changes, t);
      if (changes.taken case final square?
          when _speed == BoardMotion.cinematic) {
        // Nearer during the first part, and back once the piece has gone.
        final amount =
            Curves.easeInOut.transform(min(1, t / 0.35)) *
            (1 - Curves.easeInOut.transform(max(0, (t - 0.75) / 0.25)));
        setState(
          () => _closeUp = _camera.towards(squareCentre(square), amount),
        );
      }
    }
    _view.requestFrame();
  }

  /// Whatever the motion showed, the position decides.
  void _settle() {
    _changes = null;
    _next = null;
    if (_closeUp != null) setState(() => _closeUp = null);
    final position = widget.position;
    _scene?.show(
      position.board,
      fallen: position.isCheckmate
          ? position.board.kingOf(position.turn)
          : null,
    );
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
    final (camera, shift) = BoardCamera(
      side: widget.orientation,
      degrees: _degrees,
      turned: _turned,
    ).zoomed(_zoom, _shift);
    _camera = camera;
    _shift = shift;
    _view.requestFrame();
  }

  void _onScaleStart(ScaleStartDetails details) {
    _wake();
    _opening.value = 1;
    final at = details.pointerCount < 2
        ? null
        : _camera.groundAt(details.localFocalPoint, widget.size);
    _pinch = at == null ? null : (_zoom, at);
  }

  /// One finger looks around; two fingers zoom and move over the board.
  void _onScale(ScaleUpdateDetails details) {
    if (_pinch case (final zoom, final start)?) {
      setState(() {
        ref.read(boardZoomProvider.notifier).to(zoom * details.scale);
        // The place between the fingers stays between the fingers.
        final now = _camera.groundAt(details.localFocalPoint, widget.size);
        if (now != null) _shift += start - now;
        _aim();
      });
    } else if (details.pointerCount == 1) {
      _drag(details.focalPointDelta);
    }
  }

  void _drag(Offset delta) => setState(() {
    _turned = (_turned - delta.dx * 0.3).clamp(
      -BoardCamera.maxTurn,
      BoardCamera.maxTurn,
    );
    _degrees = (_degrees + delta.dy * 0.2).clamp(
      BoardCamera.minDegrees,
      BoardCamera.maxDegrees,
    );
    _aim();
  });

  /// Choosing a fixed place also undoes any dragging and zooming.
  void _lookFrom(BoardView view) => setState(() {
    _turned = 0;
    ref.read(boardZoomProvider.notifier).to(1);
    _degrees = view.degrees;
    _aim();
  });

  void _onTap(TapUpDetails details) {
    _wake();
    _opening.value = 1;
    // Nobody has to wait for a piece that is still on its way.
    if (_motion.isAnimating) {
      _motion.stop();
      _settle();
    }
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
        if (_selected != null) _sounds.effect(SoundEffect.select);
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
    ref
      ..listen(boardViewProvider, (_, view) => _lookFrom(view))
      ..listen(boardZoomProvider, (_, zoom) {
        setState(() {
          _zoom = zoom;
          _aim();
        });
      });
    final scene = _scene;
    final camera = _shown;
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
                        colors: scene.light.sky,
                      ),
                    ),
                  ),
                ),
                GestureDetector(
                  excludeFromSemantics: true,
                  onTapUp: _onTap,
                  onScaleStart: _onScaleStart,
                  onScaleUpdate: _onScale,
                  child: ExcludeSemantics(
                    child: s3.SceneView(
                      scene.scene,
                      controller: _view,
                      camera: camera.camera,
                      renderMode: s3.SceneRenderMode.onDemand,
                      settleFrames: 3,
                    ),
                  ),
                ),
                IgnorePointer(
                  child: ExcludeSemantics(
                    child: CustomPaint(
                      size: Size.square(widget.size),
                      painter: _Coordinates(
                        camera,
                        widget.orientation,
                        scene.look.place.frame.colour.computeLuminance() > 0.35
                            ? AppColors.background
                            : AppColors.lightSquare,
                      ),
                      foregroundPainter: _Shapes(camera, widget.shapes),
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
                if (_zoom != 1)
                  Positioned(
                    top: 4,
                    right: 4,
                    child: IconButton.filledTonal(
                      tooltip: AppLocalizations.of(context).wholeBoard,
                      onPressed: () =>
                          ref.read(boardZoomProvider.notifier).to(1),
                      icon: const Icon(Icons.zoom_out_map),
                    ),
                  ),
              ],
            ),
    );
  }
}

/// The letters and numbers on the edge, wherever the camera shows it.
class _Coordinates extends CustomPainter {
  const _Coordinates(this.camera, this.side, this.colour);

  final BoardCamera camera;
  final Side side;
  final Color colour;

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
          color: colour,
          fontSize: max(9, size.width / 38),
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final at = camera.visible(vm.Vector3(x, 0, z), size.width);
    if (at != null) {
      painter.paint(canvas, at - painter.size.center(Offset.zero));
    }
    painter.dispose();
  }

  @override
  bool shouldRepaint(_Coordinates old) =>
      old.camera != camera || old.side != side || old.colour != colour;
}

/// Arrows and circles that lie on the squares.
class _Shapes extends CustomPainter {
  const _Shapes(this.camera, this.shapes);

  final BoardCamera camera;
  final Set<Shape> shapes;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    Offset at(vm.Vector3 point) => camera.screen(point, size.width);
    for (final shape in shapes) {
      switch (shape) {
        case Arrow(:final color, :final orig, :final dest):
          var start = squareCentre(orig);
          final end = squareCentre(dest);
          final way = (end - start).normalized();
          final long = start.distanceTo(end);
          // From nearby, part of the arrow can be behind the camera.
          bool seen(vm.Vector3 p) => camera.visible(p, size.width) != null;
          if (!seen(end - way)) continue;
          for (var i = 0.0; i < long - 1 && !seen(start - way); i += 0.5) {
            start += way * 0.5;
          }
          final side = vm.Vector3(way.z, 0, -way.x);
          final neck = end - way * 0.5;
          // The outline is drawn on the board, so nearer parts are wider.
          canvas.drawPath(
            Path()..addPolygon([
              at(start + way * 0.25 + side * 0.09),
              at(neck + side * 0.09),
              at(neck + side * 0.27),
              at(end),
              at(neck - side * 0.27),
              at(neck - side * 0.09),
              at(start + way * 0.25 - side * 0.09),
            ], true),
            Paint()..color = color.withValues(alpha: 0.85),
          );
        case Circle(:final color, :final orig):
          final centre = squareCentre(orig);
          if (camera.visible(centre, size.width) == null) continue;
          canvas.drawPath(
            Path()..addPolygon([
              for (var a = 0.0; a < 2 * pi; a += pi / 24)
                at(centre + vm.Vector3(cos(a), 0, sin(a)) * 0.46),
            ], true),
            Paint()
              ..color = color
              ..style = PaintingStyle.stroke
              ..strokeWidth = size.width / 90,
          );
        default:
          break;
      }
    }
  }

  @override
  bool shouldRepaint(_Shapes old) =>
      old.camera != camera || old.shapes != shapes;
}
