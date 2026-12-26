import 'dart:math';

import 'package:dartchess/dartchess.dart';
import 'package:flutter/painting.dart' show Color;
import 'package:flutter_scene/scene.dart' as s3;
import 'package:vector_math/vector_math.dart' as vm;

import '../../app/theme.dart';
import 'board_camera.dart';
import 'board_changes.dart';

/// The build leaves out the lighting code for everything else.
final _features = s3.SceneFeatures.define(const {s3.SceneFeature.shadows});

/// Everything on the 3D board. It only shows positions and knows no rules.
class BoardScene {
  BoardScene._(this._models) {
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
            _paint(const Color(0xff24405a), roughness: 0.4, metal: 0.2),
          ),
        )..position = vm.Vector3(0, -0.17, 0),
      )
      ..environmentIntensity = 0.75
      ..directionalLight = s3.DirectionalLight(
        direction: vm.Vector3(-0.5, -1, -0.4),
        intensity: 2.8,
        castsShadow: true,
        shadowCascadeCount: 1,
        shadowMaxDistance: 40,
      );
  }

  /// Throws when this device cannot draw in 3D.
  static Future<BoardScene> load() async {
    await s3.Scene.initializeStaticResources();
    final set = await s3.loadScene('assets/board3d/pieces.glb');
    return BoardScene._({
      for (final role in Role.values)
        role: set.getChildByName(role.name)!.mesh!.primitives.first.geometry,
    });
  }

  final scene = s3.Scene();
  final Map<Role, s3.Geometry> _models;
  final _tiles = <Square, s3.Node>{};
  final _pieces = <Square, s3.Node>{};
  final _marks = <s3.Node>[];
  Map<Square, s3.Material> _coloured = const {};

  static s3.Material _paint(
    Color colour, {
    double roughness = 0.55,
    double metal = 0,
  }) => s3.PhysicallyBasedMaterial()
    ..setBaseColor(colour.toRgba())
    ..roughnessFactor = roughness
    ..metallicFactor = metal;

  final _sides = {
    Side.white: _paint(const Color(0xffead9b0), roughness: 0.32),
    Side.black: _paint(const Color(0xff2b3f55), roughness: 0.28, metal: 0.35),
  };
  final _light = _paint(AppColors.lightSquare);
  final _dark = _paint(AppColors.darkSquare);
  final _last = _paint(const Color(0xff63b89f));
  final _selected = _paint(AppColors.gold);
  final _check = _paint(AppColors.mistake);
  final _mark = _paint(const Color(0xff1f8f79));
  final _dot = s3.CylinderGeometry(
    topRadius: 0.15,
    bottomRadius: 0.15,
    height: 0.03,
  );
  final _ring = s3.TorusGeometry(radius: 0.44, tubeRadius: 0.035);

  s3.Material _tileMaterial(Square square) =>
      (square.file + square.rank).isOdd ? _light : _dark;

  s3.Node _piece(Piece piece, Square square) {
    // Knights show their profile; the others look the same from all sides.
    final turn = switch (piece) {
      Piece(role: Role.knight, color: Side.white) => -0.45,
      Piece(role: Role.knight) => pi - 0.45,
      _ => 0.0,
    };
    return s3.Node(mesh: s3.Mesh(_models[piece.role]!, _sides[piece.color]!))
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
