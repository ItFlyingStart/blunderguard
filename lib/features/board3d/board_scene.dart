import 'dart:math';

import 'package:dartchess/dartchess.dart';
import 'package:flutter/painting.dart' show Color;
import 'package:flutter_scene/scene.dart' as s3;
import 'package:vector_math/vector_math.dart' as vm;

import '../../app/theme.dart';
import '../board/board_changes.dart';
import 'board_camera.dart';
import 'daylight.dart';
import 'looks.dart';
import 'world.dart';

/// The geometry of a model for each slot, which is a part with its own colour.
typedef _Parts = Map<String, s3.Geometry>;

/// A piece, and the shape it may take while it moves.
typedef _Figure = ({s3.Mesh stands, s3.Mesh? moves});

/// The build leaves out the lighting code for everything else.
final _features = s3.SceneFeatures.define(const {s3.SceneFeature.shadows});

/// Everything on the 3D board. It only shows positions and knows no rules.
class BoardScene {
  BoardScene._(this.look, this.light, this._armies, this._world) {
    for (final (material, light) in [(_light, true), (_dark, false)]) {
      final tiles = s3.InstancedMesh(geometry: _tile, material: material);
      for (final square in Square.values) {
        if ((square.file + square.rank).isOdd == light) {
          tiles.addInstance(vm.Matrix4.translation(squareCentre(square)));
        }
      }
      _level(tiles);
    }
    for (var i = 0; i < 32; i++) {
      _shades.addInstance(_nowhere);
    }
    _level(_shades);
    scene
      ..features = _features
      ..add(_world.node)
      ..environmentIntensity = light.ambient
      ..skyEnvironment = s3.SkyEnvironment(
        s3.GradientSkySource(
          zenithColor: linear(light.sky.first).xyz * 0.8,
          horizonColor: linear(light.sky.last).xyz * 0.75,
          groundColor: linear(light.sky.last).xyz * 0.3,
          sunDirection: -light.direction,
          sunColor: linear(light.lamp).xyz,
          sunSharpness: 60,
        ),
        faceResolution: 64,
        equirectWidth: 256,
      )
      ..directionalLight = s3.DirectionalLight(
        direction: light.direction,
        intensity: light.strength,
        castsShadow: true,
        shadowCascadeCount: 1,
        shadowMaxDistance: 34,
        shadowMapResolution: 2048,
        shadowSoftness: 0.05,
        // Only the pieces move their shadows; see [_follow].
        shadowRefreshMode: s3.ShadowRefreshMode.onDemand,
        shadowFilter: s3.DirectionalShadowFilter.bilinearPcf,
      );
    scene.directionalLight!.setColor(light.lamp.toRgba());
    // Lamps, lava and magic shine a little beyond their edges.
    scene.postProcess.bloom
      ..enabled = true
      ..threshold = 1.1
      ..intensity = 0.12;
  }

  /// Throws when this device cannot draw in 3D.
  static Future<BoardScene> load(Look look, DayTime time) async {
    await s3.Scene.initializeStaticResources();
    final armies = {
      for (final army in {look.white, look.black})
        army.id: await _parts(army.model),
    };
    final light = DayLight(look.place, time);
    return BoardScene._(look, light, {
      Side.white: _army(armies[look.white.id]!, look.white, Side.white),
      Side.black: _army(armies[look.black.id]!, look.black, Side.black),
    }, await World.load(look.place, light));
  }

  /// A square with a sloping edge, whose top is at height 0.
  static s3.Geometry _bevelled() {
    const edge = 0.028;
    final builder = s3.GeometryBuilder(deduplicate: false);
    void face(vm.Vector3 normal, List<vm.Vector3> corners) {
      builder.normal(normal.normalized());
      final [a, b, c, d] = [for (final p in corners) builder.addVertex(p)];
      builder
        ..addTriangle(a, b, c)
        ..addTriangle(a, c, d);
    }

    const inner = 0.5 - edge;
    face(vm.Vector3(0, 1, 0), [
      vm.Vector3(-inner, 0, inner),
      vm.Vector3(inner, 0, inner),
      vm.Vector3(inner, 0, -inner),
      vm.Vector3(-inner, 0, -inner),
    ]);
    for (var i = 0; i < 4; i++) {
      final turn = vm.Matrix4.rotationY(i * pi / 2);
      vm.Vector3 at(double x, double y, double z) =>
          turn.transformed3(vm.Vector3(x, y, z));
      face(at(0, 1, 1), [
        at(-0.5, -edge, 0.5),
        at(0.5, -edge, 0.5),
        at(inner, 0, inner),
        at(-inner, 0, inner),
      ]);
    }
    return builder.build();
  }

  /// The parts of every model in a file, whose nodes are named model_slot.
  static Future<Map<String, _Parts>> _parts(String asset) async {
    final models = <String, _Parts>{};
    for (final node in (await s3.loadScene(asset)).children) {
      final [model, ...slot] = node.name.split('_');
      (models[model] ??= {})[slot.firstOrNull ?? 'side'] =
          node.mesh!.primitives.first.geometry;
    }
    return models;
  }

  static Map<Role, _Figure> _army(
    Map<String, _Parts> models,
    Army army,
    Side side,
  ) => {
    for (final role in Role.values)
      role: (
        stands: _mesh(models[role.name]!, army.colours[side]!, shiny: true),
        moves: switch (models['${role.name}move']) {
          final parts? => _mesh(parts, army.colours[side]!, shiny: true),
          null => null,
        },
      ),
  };

  static s3.Mesh _mesh(
    _Parts parts,
    Map<String, Color> colours, {
    bool shiny = false,
  }) => s3.Mesh.primitives(
    primitives: [
      for (final MapEntry(key: slot, value: geometry) in parts.entries)
        s3.MeshPrimitive(geometry, _slot(slot, colours[slot]!, shiny)),
    ],
  );

  static s3.Material _slot(String slot, Color colour, bool shiny) =>
      switch (slot) {
        'glow' =>
          _paint(colour)
            ..setEmissiveColor(colour.toRgba())
            ..emissiveStrength = 1.2,
        'metal' => _paint(colour, roughness: 0.35, metal: 0.6),
        'ice' || 'water' => _paint(colour, roughness: 0.15),
        _ => _paint(colour, roughness: shiny ? 0.36 : 0.9),
      };

  final Look look;
  final DayLight light;
  final World _world;
  final scene = s3.Scene();
  final Map<Side, Map<Role, _Figure>> _armies;
  final s3.Geometry _tile = _bevelled();

  /// Squares with another colour lie just over the normal ones.
  final _coloured = <s3.Node>[];
  final _pieces = <Square, s3.Node>{};

  /// The soft shade under each piece, which stays on the board.
  late final _shades = s3.InstancedMesh(geometry: _shade, material: _dim);
  final _shaded = <s3.Node, int>{};
  final _marks = <s3.Node>[];

  /// The chosen piece, which floats a little.
  Square? _lifted;
  s3.Node? _flash;

  static s3.PhysicallyBasedMaterial _paint(
    Color colour, {
    double roughness = 0.55,
    double metal = 0,
  }) => s3.PhysicallyBasedMaterial()
    ..setBaseColor(colour.toRgba())
    ..roughnessFactor = roughness
    ..metallicFactor = metal;

  s3.FmatMaterial _square(Color colour, Color vein, [double glow = 0]) =>
      boardMaterial(
        colour,
        vein: vein,
        kind: look.place.board.kind,
        roughness: look.place.board.roughness,
        glow: glow,
      );

  late final _light = _square(look.place.light, look.place.board.light);
  late final _dark = _square(look.place.dark, look.place.board.dark);
  late final _last = _square(look.place.last, look.place.last, 0.06);
  late final _selected = _square(AppColors.gold, AppColors.gold, 0.22);
  late final _check = _square(AppColors.mistake, AppColors.mistake, 0.3);
  late final _mark = _paint(look.place.mark)
    ..setEmissiveColor(look.place.mark.toRgba())
    ..emissiveStrength = 0.25;
  late final _light3d = _slot('glow', AppColors.gold, false);
  final _dot = s3.CylinderGeometry(
    topRadius: 0.15,
    bottomRadius: 0.15,
    height: 0.03,
  );
  final _ring = s3.TorusGeometry(radius: 0.44, tubeRadius: 0.035);

  /// Adds many things in one go that lie flat, so that they throw no shadow.
  void _level(s3.InstancedMesh mesh) => scene.add(
    s3.Node()
      ..addComponent(s3.InstancedMeshComponent(mesh))
      ..shadowCastingMode = s3.ShadowCastingMode.off
      ..frustumCulled = false,
  );
  static final _nowhere = vm.Matrix4.compose(
    vm.Vector3(0, -1, 0),
    vm.Quaternion.identity(),
    vm.Vector3.all(0.001),
  );

  static vm.Quaternion _turned(double angle) =>
      vm.Quaternion.axisAngle(vm.Vector3(0, 1, 0), angle);

  // Everyone faces the opponent, turned a little to show more than a back.
  static vm.Quaternion _facing(Side side) =>
      _turned(side == Side.white ? -0.45 : pi - 0.45);

  s3.Node _piece(Piece piece, Square square) =>
      s3.Node(mesh: _armies[piece.color]![piece.role]!.stands.clone())
        ..position = squareCentre(square)
        ..rotation = _facing(piece.color);

  void _put(Square square, Piece piece) {
    final node = _pieces[square] = _piece(piece, square);
    _shaded[node] = _shaded.length;
    scene.add(node);
    _follow(node);
  }

  static final s3.Geometry _shade = () {
    const n = 20;
    final builder = s3.GeometryBuilder(deduplicate: false)
      ..normal(vm.Vector3(0, 1, 0))
      ..color(vm.Vector4(1, 1, 1, 1));
    final middle = builder.addVertex(vm.Vector3.zero());
    for (final (r, a) in [(0.26, 0.85), (0.46, 0.0)]) {
      builder.color(vm.Vector4(1, 1, 1, a));
      for (var i = 0; i < n; i++) {
        final turn = i * 2 * pi / n;
        builder.addVertex(vm.Vector3(r * cos(turn), 0, -r * sin(turn)));
      }
    }
    for (var i = 0; i < n; i++) {
      final (a, b) = (middle + 1 + i, middle + 1 + (i + 1) % n);
      builder
        ..addTriangle(middle, a, b)
        ..addTriangle(a, a + n, b + n)
        ..addTriangle(a, b + n, b);
    }
    return builder.build();
  }();
  final _dim = s3.UnlitMaterial()
    ..baseColorFactor = vm.Vector4(0.02, 0.02, 0.05, 0.42)
    ..alphaMode = s3.AlphaMode.blend
    ..depthLayer = 1;

  /// Puts the shade under a piece; the higher it is, the fainter that gets.
  void _follow(s3.Node node) {
    scene.directionalLight?.invalidateShadow();
    final number = _shaded[node];
    if (number == null || number >= _shades.instanceCount) return;
    final at = node.position;
    _shades.setInstanceTransform(
      number,
      vm.Matrix4.compose(
        vm.Vector3(at.x, 0.008, at.z),
        vm.Quaternion.identity(),
        vm.Vector3.all(
          max(0.001, min(1, node.scale.x) * (1 - 0.45 * at.y.clamp(0, 1.3))),
        ),
      ),
    );
  }

  /// Shows [board] at once, with the king on [fallen] lying down.
  void show(Board board, {Square? fallen}) {
    _pieces.values.forEach(scene.remove);
    for (var i = 0; i < _shades.instanceCount; i++) {
      _shades.setInstanceTransform(i, _nowhere);
    }
    scene.directionalLight?.invalidateShadow();
    _pieces.clear();
    _shaded.clear();
    _world.burst(vm.Vector3.zero(), null);
    _lifted = null;
    if (_flash case final flash?) scene.remove(flash);
    _flash = null;
    for (final (square, piece) in board.pieces) {
      _put(square, piece);
    }
    if (_pieces[fallen] case final king?) {
      king
        ..position = squareCentre(fallen!) + vm.Vector3(-0.35, 0.36, 0)
        ..rotation = vm.Quaternion.axisAngle(vm.Vector3(0, 0, 1), -pi / 2);
      _follow(king);
    }
  }

  static double _ease(double t) =>
      t < 0.5 ? 4 * t * t * t : 1 - pow(-2 * t + 2, 3) / 2;

  /// How far [t] is between [from] and [to].
  static double _part(double t, double from, double to) =>
      ((t - from) / (to - from)).clamp(0.0, 1.0);

  /// Shows [changes] at time [t], from 0 to 1, starting from the position
  /// before the move. Afterwards, [show] the position it leads to.
  void move(BoardChanges changes, double t) {
    final taken = changes.taken;
    for (final (:from, :to, :piece, :arrives) in changes.travels) {
      final node = _pieces[from];
      if (node == null) continue;
      final start = squareCentre(from);
      final way = squareCentre(to) - start;
      final long = way.length;
      final jumps = piece.role == Role.knight || changes.travels.length > 1;
      final promotes = arrives != piece;
      final arrived = promotes ? 0.75 : 1.0;
      var along = _ease(_part(t, 0, arrived));
      var lean = 0.0;
      if (taken != null) {
        // It stops in front of the other piece, pushes it away and moves in.
        final stop = max(0, 1 - 0.95 / long);
        along =
            stop * _ease(_part(t, 0, 0.5)) +
            (1 - stop) * _ease(_part(t, 0.55, arrived));
        lean =
            0.3 * sin(pi * _part(t, 0.42, 0.72)) -
            0.12 * sin(pi * _part(t, 0.3, 0.45));
      }
      final height = jumps
          ? sin(pi * along) * 1.3
          : switch (piece.role) {
              // Pawns and kings take steps; the others glide, and a rook is
              // too heavy to leave the ground.
              Role.pawn ||
              Role.king => sin(pi * along * long.roundToDouble()).abs() * 0.1,
              Role.rook => 0.0,
              _ => sin(pi * along) * 0.08,
            };
      node.position = start + way * along + vm.Vector3(0, height, 0);
      final figure = _armies[piece.color]![piece.role]!;
      var facing = _facing(piece.color);
      if (figure.moves case final moves?) {
        // It changes shape, drives or flies there, and changes back.
        final changed = along > 0.08 && along < 0.92;
        node.mesh = (changed ? moves : figure.stands).clone();
        if (changed) facing = _turned(atan2(-way.x, -way.z));
      }
      node.rotation = _leaning(way, lean) * facing;
      if (promotes && t > arrived) {
        _promote(node, arrives, to, _part(t, arrived, 1));
      }
      _follow(node);
    }
    if (taken != null) {
      final travel = changes.travels.first;
      final way = squareCentre(travel.to) - squareCentre(travel.from);
      final pushed = _part(t, 0.52, 0.78);
      _pieces[taken]
        ?..position =
            squareCentre(taken) +
            way.normalized() * (0.4 * pushed) +
            vm.Vector3(0, 0.25 * sin(pi * pushed), 0)
        ..rotation =
            _leaning(way, 0.9 * pushed) * _facing(travel.piece.color.opposite)
        ..scale = vm.Vector3.all(max(0.001, 1 - pushed * pushed));
      if (_pieces[taken] case final piece?) _follow(piece);
      _world.burst(squareCentre(taken), _part(t, 0.52, 1));
    }
  }

  /// Tips something over in the direction of [way].
  static vm.Quaternion _leaning(vm.Vector3 way, double angle) =>
      vm.Quaternion.axisAngle(
        vm.Vector3(0, 1, 0).cross(way).normalized(),
        angle,
      );

  /// The pawn makes room for the piece it becomes, in a ring of light.
  void _promote(s3.Node pawn, Piece arrives, Square square, double t) {
    final flash = _flash ??= () {
      final node = s3.Node(mesh: s3.Mesh(_ring, _light3d));
      scene.add(node);
      return node;
    }();
    flash
      ..position = squareCentre(square) + vm.Vector3(0, 0.05 + 1.3 * t, 0)
      ..scale = vm.Vector3.all(max(0.001, 1 - 0.6 * t));
    if (t < 0.4) {
      pawn.scale = vm.Vector3.all(1 - t / 0.4 * 0.9);
    } else {
      // Grows a little too large and settles back.
      final grown = _part(t, 0.4, 1);
      pawn
        ..mesh = _armies[arrives.color]![arrives.role]!.stands.clone()
        ..scale = vm.Vector3.all(
          max(0.1, sin(grown * pi * 0.62) / sin(pi * 0.62)),
        );
    }
  }

  void highlight({
    required Move? lastMove,
    required Square? selected,
    required Square? check,
    required Iterable<Square> targets,
    required Board board,
  }) {
    final coloured = {
      if (lastMove != null)
        for (final square in lastMove.squares) square: _last,
      ?check: _check,
      ?selected: _selected,
    };
    _coloured
      ..forEach(scene.remove)
      ..clear();
    for (final MapEntry(key: square, value: material) in coloured.entries) {
      final node = s3.Node(mesh: s3.Mesh(_tile, material))
        ..position = squareCentre(square) + vm.Vector3(0, 0.005, 0)
        ..shadowCastingMode = s3.ShadowCastingMode.off;
      _coloured.add(node);
      scene.add(node);
    }
    if (_lifted case final square? when square != selected) {
      if (_pieces[square] case final piece?) {
        _follow(piece..position = squareCentre(square));
      }
    }
    _lifted = selected;
    if (_pieces[selected] case final piece?) {
      _follow(
        piece..position = squareCentre(selected!) + vm.Vector3(0, 0.16, 0),
      );
    }
    _marks
      ..forEach(scene.remove)
      ..clear();
    for (final square in targets) {
      final taken = board.pieceAt(square) != null;
      final mark = s3.Node(mesh: s3.Mesh(taken ? _ring : _dot, _mark))
        ..position = squareCentre(square) + vm.Vector3(0, 0.02, 0);
      _marks.add(mark);
      scene.add(mark);
    }
  }

  /// Moves the world to [seconds] after the start.
  void tick(double seconds) {
    _world.tick(seconds);
    for (final material in [_selected, _check]) {
      material.parameters.setFloat('time', seconds);
    }
    for (final (i, mark) in _marks.indexed) {
      mark.scale = vm.Vector3.all(1 + 0.09 * sin(seconds * 3 - i * 0.35));
    }
  }

  /// The square of the piece that [ray] hits first.
  Square? pieceAt(vm.Ray ray) {
    final hit = scene.raycast(ray, where: _pieces.containsValue);
    if (hit == null) return null;
    return _pieces.entries.where((e) => e.value == hit.node).firstOrNull?.key;
  }

  void dispose() => scene.dispose();
}
