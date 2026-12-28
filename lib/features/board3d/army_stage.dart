import 'dart:async';
import 'dart:math';

import 'package:dartchess/dartchess.dart' show Role, Side;
import 'package:flutter_scene/scene.dart' as s3;
import 'package:material_ui/material_ui.dart';
import 'package:vector_math/vector_math.dart' as vm;

import 'armies.dart';
import 'looks.dart';
import 'world.dart' show linear;

/// All six pieces of an army on a turning stand. Drag to turn it. A device
/// without 3D shows the picture of the army.
class ArmyStage extends StatefulWidget {
  const ArmyStage({
    required this.army,
    required this.side,
    required this.spare,
    super.key,
  });

  final Army army;
  final Side side;
  final Army spare;

  @override
  State<ArmyStage> createState() => ArmyStageState();
}

class ArmyStageState extends State<ArmyStage> with TickerProviderStateMixin {
  /// Clockwise, with the king in front.
  static const _order = [
    Role.king,
    Role.queen,
    Role.bishop,
    Role.knight,
    Role.rook,
    Role.pawn,
  ];
  static const _turnTime = Duration(seconds: 24);

  final _view = s3.SceneViewController();
  late final _turning = AnimationController(vsync: this, duration: _turnTime)
    ..addListener(_draw);
  late final _showing = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3600),
  )..addListener(_draw);
  final _pieces = <Role, s3.Node>{};
  final _stand = s3.Node();
  Map<Role, Figure>? _figures;
  s3.Scene? _scene;
  bool _failed = false;
  double _dragged = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _turn();
  }

  void _turn() {
    if (_scene == null || MediaQuery.disableAnimationsOf(context)) {
      _turning.stop();
    } else if (!_turning.isAnimating) {
      unawaited(_turning.repeat());
    }
  }

  Future<void> _load() async {
    try {
      await s3.Scene.initializeStaticResources();
      final figures = await ArmyLoader().load(
        widget.army,
        widget.side,
        spare: widget.spare,
      );
      if (!mounted) return;
      final scene = _lit();
      for (final (i, role) in _order.indexed) {
        final node = _pieces[role] = s3.Node(
          mesh: figures[role]!.stands.clone(),
        );
        _place(node, i, 0);
        _stand.add(node);
      }
      scene.add(_stand);
      setState(() {
        _figures = figures;
        _scene = scene;
      });
      _turn();
    } on Object {
      if (mounted) setState(() => _failed = true);
    }
  }

  s3.Scene _lit() {
    final sky = widget.army.sky.map(linear).toList();
    final scene = s3.Scene()
      ..environmentIntensity = 0.95
      ..skyEnvironment = s3.SkyEnvironment(
        s3.GradientSkySource(
          zenithColor: sky.first.xyz,
          horizonColor: vm.Vector3.all(0.85),
          groundColor: sky.last.xyz * 0.3,
          sunDirection: vm.Vector3(0.6, 1, 0.5),
          sunColor: vm.Vector3.all(1),
          sunSharpness: 60,
        ),
        faceResolution: 64,
        equirectWidth: 256,
      )
      ..directionalLight = s3.DirectionalLight(
        direction: vm.Vector3(-0.55, -1, -0.6),
        intensity: 3,
        castsShadow: true,
        shadowCascadeCount: 1,
        shadowMaxDistance: 14,
        shadowMapResolution: 1024,
        shadowSoftness: 0.04,
        shadowFilter: s3.DirectionalShadowFilter.bilinearPcf,
      );
    scene.add(
      s3.Node(
        mesh: s3.Mesh(
          s3.CylinderGeometry(
            topRadius: 1.75,
            bottomRadius: 1.85,
            height: 0.1,
            radialSegments: 96,
          ),
          paint(const Color(0xff24384a), roughness: 0.35),
        ),
      )..position = vm.Vector3(0, -0.05, 0),
    );
    return scene;
  }

  /// Every piece looks outwards; [up] is how far it is in its jump.
  void _place(s3.Node node, int i, double up) {
    final angle = i * 2 * pi / _order.length;
    node
      ..position = vm.Vector3(
        1.16 * sin(angle),
        0.55 * sin(pi * up),
        1.16 * cos(angle),
      )
      ..rotation = vm.Quaternion.axisAngle(
        vm.Vector3(0, 1, 0),
        angle + pi + 2 * pi * Curves.easeInOut.transform(up),
      );
  }

  void _draw() {
    _stand.rotation = vm.Quaternion.axisAngle(
      vm.Vector3(0, 1, 0),
      _dragged - _turning.value * 2 * pi,
    );
    if (_figures case final figures?) {
      final count = _order.length;
      for (final (i, role) in _order.indexed) {
        final up = (_showing.value * (count + 1) / 2 - i / 2).clamp(0.0, 1.0);
        final node = _pieces[role]!;
        _place(node, i, up);
        if (figures[role]!.moves case final moves?) {
          // This one changes shape while it moves.
          final changed = up > 0.15 && up < 0.85;
          node.mesh = (changed ? moves : figures[role]!.stands).clone();
        }
      }
    }
    _view.requestFrame();
  }

  /// Lets the pieces move, one after the other.
  void showMove() => unawaited(_showing.forward(from: 0));

  @override
  void dispose() {
    _turning.dispose();
    _showing.dispose();
    _scene?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) {
      return Image.asset(widget.army.picture(widget.side), fit: BoxFit.contain);
    }
    final scene = _scene;
    if (scene == null) return const Center(child: CircularProgressIndicator());
    return GestureDetector(
      excludeFromSemantics: true,
      onHorizontalDragUpdate: (details) {
        _turning.stop();
        _dragged += details.delta.dx * 0.012;
        _draw();
      },
      child: ExcludeSemantics(
        child: s3.SceneView(
          scene,
          controller: _view,
          camera: s3.PerspectiveCamera(
            fovRadiansY: 0.42,
            position: vm.Vector3(0, 3.9, 7.6),
            target: vm.Vector3(0, 0.42, 0),
          ),
          renderMode: s3.SceneRenderMode.onDemand,
          settleFrames: 3,
        ),
      ),
    );
  }
}
