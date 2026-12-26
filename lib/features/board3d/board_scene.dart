import 'dart:math';

import 'package:dartchess/dartchess.dart';
import 'package:flutter/painting.dart' show Color;
import 'package:flutter_scene/scene.dart' as s3;
import 'package:vector_math/vector_math.dart' as vm;

import '../../app/theme.dart';
import 'board_camera.dart';
import 'board_changes.dart';
import 'looks.dart';

/// The geometry of a model for each slot, which is a part with its own colour.
typedef _Parts = Map<String, s3.Geometry>;

/// The build leaves out the lighting code for everything else.
final _features = s3.SceneFeatures.define(const {s3.SceneFeature.shadows});

/// Everything on the 3D board. It only shows positions and knows no rules.
class BoardScene {
  BoardScene._(this.look, this._armies, _Parts scenery) {
    final tile = s3.CuboidGeometry(vm.Vector3(1, 0.1, 1));
    for (final square in Square.values) {
      final node = _tiles[square] = s3.Node(
        mesh: s3.Mesh(tile, _tileMaterial(square)),
      )..position = squareCentre(square) + vm.Vector3(0, -0.05, 0);
      scene.add(node);
    }
    scene
      ..features = _features
      ..add(
        s3.Node(
          mesh: s3.Mesh(
            s3.CuboidGeometry(vm.Vector3(8.7, 0.3, 8.7)),
            _paint(look.place.frame, roughness: 0.4, metal: 0.2),
          ),
        )..position = vm.Vector3(0, -0.17, 0),
      )
      ..environmentIntensity = look.place.ambient
      ..directionalLight = s3.DirectionalLight(
        direction: vm.Vector3(-0.5, -1, -0.4),
        intensity: look.place.strength,
        castsShadow: true,
        shadowCascadeCount: 1,
        shadowMaxDistance: 40,
      );
    scene.directionalLight!.setColor(look.place.lamp.toRgba());
    if (scenery.isNotEmpty) {
      scene.add(s3.Node(mesh: _mesh(scenery, look.place.colours)));
    }
  }

  /// Throws when this device cannot draw in 3D.
  static Future<BoardScene> load(Look look) async {
    await s3.Scene.initializeStaticResources();
    final armies = {
      for (final army in {look.white, look.black})
        army.id: await _parts(army.model),
    };
    return BoardScene._(
      look,
      {
        Side.white: _army(armies[look.white.id]!, look.white, Side.white),
        Side.black: _army(armies[look.black.id]!, look.black, Side.black),
      },
      switch (look.place.model) {
        final model? => (await _parts(model)).values.single,
        null => const {},
      },
    );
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

  static Map<Role, s3.Mesh> _army(
    Map<String, _Parts> models,
    Army army,
    Side side,
  ) => {
    for (final role in Role.values)
      role: _mesh(models[role.name]!, army.colours[side]!, shiny: true),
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
  final scene = s3.Scene();
  final Map<Side, Map<Role, s3.Mesh>> _armies;
  final _tiles = <Square, s3.Node>{};
  final _pieces = <Square, s3.Node>{};
  final _marks = <s3.Node>[];
  Map<Square, s3.Material> _coloured = const {};

  static s3.PhysicallyBasedMaterial _paint(
    Color colour, {
    double roughness = 0.55,
    double metal = 0,
  }) => s3.PhysicallyBasedMaterial()
    ..setBaseColor(colour.toRgba())
    ..roughnessFactor = roughness
    ..metallicFactor = metal;

  late final _light = _paint(look.place.light);
  late final _dark = _paint(look.place.dark);
  late final _last = _paint(look.place.last);
  final _selected = _paint(AppColors.gold);
  final _check = _paint(AppColors.mistake);
  late final _mark = _paint(look.place.mark);
  final _dot = s3.CylinderGeometry(
    topRadius: 0.15,
    bottomRadius: 0.15,
    height: 0.03,
  );
  final _ring = s3.TorusGeometry(radius: 0.44, tubeRadius: 0.035);

  s3.Material _tileMaterial(Square square) =>
      (square.file + square.rank).isOdd ? _light : _dark;

  s3.Node _piece(Piece piece, Square square) {
    // Everyone faces the opponent, turned a little to show more than a back.
    final turn = piece.color == Side.white ? -0.45 : pi - 0.45;
    return s3.Node(mesh: _armies[piece.color]![piece.role]!.clone())
      ..position = squareCentre(square)
      ..rotation = vm.Quaternion.axisAngle(vm.Vector3(0, 1, 0), turn);
  }

  void _put(Square square, Piece piece) {
    final node = _pieces[square] = _piece(piece, square);
    scene.add(node);
  }

  /// Shows [board] at once.
  void show(Board board) {
    _pieces.values.forEach(scene.remove);
    _pieces.clear();
    for (final (square, piece) in board.pieces) {
      _put(square, piece);
    }
  }

  /// Shows [changes] at time [t], from 0 to 1, starting from the position
  /// before the move. Afterwards, [show] the position it leads to.
  void move(BoardChanges changes, double t) {
    final eased = t < 0.5 ? 4 * t * t * t : 1 - pow(-2 * t + 2, 3) / 2;
    for (final (:from, :to, :piece, arrives: _) in changes.travels) {
      final start = squareCentre(from);
      final jumps = piece.role == Role.knight || changes.travels.length > 1;
      final height = sin(pi * eased) * (jumps ? 1.3 : 0.12);
      _pieces[from]?.position =
          start + (squareCentre(to) - start) * eased + vm.Vector3(0, height, 0);
    }
    if (changes.taken case final square?) {
      // Shrinks away just before the other piece lands.
      final left = (1 - (eased - 0.45) / 0.4).clamp(0.001, 1.0);
      _pieces[square]?.scale = vm.Vector3.all(left);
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
    for (final square in {..._coloured.keys, ...coloured.keys}) {
      final tile = _tiles[square]!;
      tile.mesh = s3.Mesh(
        tile.mesh!.primitives.first.geometry,
        coloured[square] ?? _tileMaterial(square),
      );
    }
    _coloured = coloured;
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

  /// The square of the piece that [ray] hits first.
  Square? pieceAt(vm.Ray ray) {
    final hit = scene.raycast(ray, where: _pieces.containsValue);
    if (hit == null) return null;
    return _pieces.entries.where((e) => e.value == hit.node).firstOrNull?.key;
  }

  void dispose() => scene.dispose();
}
