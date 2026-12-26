import 'dart:math';

import 'package:dartchess/dartchess.dart';
import 'package:flutter/painting.dart' show Color;
import 'package:flutter_scene/scene.dart' as s3;
import 'package:vector_math/vector_math.dart' as vm;

import '../../app/theme.dart';
import '../board/board_changes.dart';
import 'board_camera.dart';
import 'looks.dart';

/// The geometry of a model for each slot, which is a part with its own colour.
typedef _Parts = Map<String, s3.Geometry>;

/// A piece, and the shape it may take while it moves.
typedef _Figure = ({s3.Mesh stands, s3.Mesh? moves});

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
  final scene = s3.Scene();
  final Map<Side, Map<Role, _Figure>> _armies;
  final _tiles = <Square, s3.Node>{};
  final _pieces = <Square, s3.Node>{};
  final _marks = <s3.Node>[];
  Map<Square, s3.Material> _coloured = const {};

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

  late final _light = _paint(look.place.light);
  late final _dark = _paint(look.place.dark);
  late final _last = _paint(look.place.last);
  final _selected = _paint(AppColors.gold);
  final _check = _paint(AppColors.mistake);
  late final _mark = _paint(look.place.mark);
  late final _light3d = _slot('glow', AppColors.gold, false);
  final _dot = s3.CylinderGeometry(
    topRadius: 0.15,
    bottomRadius: 0.15,
    height: 0.03,
  );
  final _ring = s3.TorusGeometry(radius: 0.44, tubeRadius: 0.035);

  s3.Material _tileMaterial(Square square) =>
      (square.file + square.rank).isOdd ? _light : _dark;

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
    scene.add(node);
  }

  /// Shows [board] at once, with the king on [fallen] lying down.
  void show(Board board, {Square? fallen}) {
    _pieces.values.forEach(scene.remove);
    _pieces.clear();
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
    for (final square in {..._coloured.keys, ...coloured.keys}) {
      final tile = _tiles[square]!;
      tile.mesh = s3.Mesh(
        tile.mesh!.primitives.first.geometry,
        coloured[square] ?? _tileMaterial(square),
      );
    }
    _coloured = coloured;
    if (_lifted case final square? when square != selected) {
      _pieces[square]?.position = squareCentre(square);
    }
    _lifted = selected;
    if (selected != null) {
      _pieces[selected]?.position =
          squareCentre(selected) + vm.Vector3(0, 0.16, 0);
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

  /// The square of the piece that [ray] hits first.
  Square? pieceAt(vm.Ray ray) {
    final hit = scene.raycast(ray, where: _pieces.containsValue);
    if (hit == null) return null;
    return _pieces.entries.where((e) => e.value == hit.node).firstOrNull?.key;
  }

  void dispose() => scene.dispose();
}
