import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/painting.dart' show Color;
import 'package:flutter_scene/scene.dart' as s3;
import 'package:vector_math/vector_math.dart' as vm;

import 'daylight.dart';
import 'looks.dart';

const _shaders = 'assets/board3d/shaders';
final _solid = s3.FmatMaterial.define(
  const s3.FmatSource('$_shaders/solid.fmat'),
);
final _leaves = s3.FmatMaterial.define(
  const s3.FmatSource('$_shaders/leaves.fmat'),
);
final _water = s3.FmatMaterial.define(
  const s3.FmatSource('$_shaders/water.fmat'),
);
final _molten = s3.FmatMaterial.define(
  const s3.FmatSource('$_shaders/molten.fmat'),
);
final _veil = s3.FmatMaterial.define(
  const s3.FmatSource('$_shaders/veil.fmat'),
);
final _drift = s3.FmatMaterial.define(
  const s3.FmatSource('$_shaders/drift.fmat'),
);
final _board = s3.FmatMaterial.define(
  const s3.FmatSource('$_shaders/board.fmat'),
);

/// A colour as the shaders want it.
vm.Vector4 linear(Color colour, [double alpha = 1]) {
  final rgb = colour.toRgba().toLinearRgb();
  return vm.Vector4(rgb.x, rgb.y, rgb.z, alpha);
}

/// The material of the squares and of the frame around them.
s3.FmatMaterial boardMaterial(
  Color colour, {
  Color? vein,
  BoardKind kind = BoardKind.plain,
  double roughness = 0.5,
  double glow = 0,
  bool tile = true,
}) => s3.FmatMaterial(_board)
  ..parameters.setVec4('colour', linear(colour))
  ..parameters.setVec4('vein', linear(vein ?? colour, 0.55))
  ..parameters.setFloat('kind', kind.index.toDouble())
  ..parameters.setFloat('roughness', roughness)
  ..parameters.setFloat('glow', glow)
  ..parameters.setFloat('tile', tile ? 1 : 0);

/// Everything around the squares: the land, its plants and animals, and what
/// is in the air. [tick] brings it to life.
class World {
  World._(this.place, DayLight light) {
    for (final kind in ['solid', 'shine', 'glow', 'trim']) {
      _materials[kind] = switch (kind) {
        'shine' => _painted(roughness: 0.28, metal: 0.35, grain: 0),
        'trim' => _painted(
          roughness: 0.3,
          metal: 0.55,
          grain: 0.05,
        )..parameters.setVec4('colour', linear(place.frame.trim)),
        'glow' => _glowing(light),
        _ => _painted(),
      };
    }
    _materials['frame'] = boardMaterial(
      place.frame.colour,
      vein: place.frame.vein,
      kind: place.frame.kind,
      roughness: 0.42,
      tile: false,
    );
    _materials['leaf'] = _moves(s3.FmatMaterial(_leaves));
    if (place.water case final water?) {
      _materials['water'] = _moves(s3.FmatMaterial(_water))
        ..parameters.setVec4('shallow', linear(water.shallow))
        ..parameters.setVec4('deep', linear(water.deep))
        ..parameters.setVec4('foam', linear(water.foam))
        ..parameters.setFloat('waves', water.waves);
    }
    if (place.molten case final molten?) {
      _materials['molten'] = _moves(s3.FmatMaterial(_molten))
        ..parameters.setVec4('colour', linear(molten.colour))
        ..parameters.setFloat('strength', molten.strength * light.glow);
    }
    if (place.veil case final veil?) {
      final opacity = light.time == DayTime.night
          ? veil.opacity * veil.night
          : veil.opacity;
      _materials['veil'] = _moves(s3.FmatMaterial(_veil))
        ..parameters.setVec4('colour', linear(veil.colour, min(1, opacity)))
        ..parameters.setFloat('speed', veil.speed)
        ..parameters.setFloat('light', veil.light)
        ..parameters.setVec2(
          'streaks',
          vm.Vector2(veil.streaks.$1, veil.streaks.$2),
        );
    }
    _fillAir(place.air);
  }

  static Future<World> load(Place place, DayLight light) async {
    final world = World._(place, light)
      .._build((await s3.loadScene(place.model)).children);
    return world;
  }

  final Place place;
  final node = s3.Node();
  final _materials = <String, s3.Material>{};

  /// The materials that move in time.
  final _moving = <s3.FmatMaterial>[];
  final _movers = <_Moving>[];
  late final s3.Node _burst;
  late final s3.FmatMaterial _thrown;

  s3.FmatMaterial _moves(s3.FmatMaterial material) {
    _moving.add(material);
    return material;
  }

  static s3.FmatMaterial _painted({
    double roughness = 0.9,
    double metal = 0,
    double grain = 0.14,
  }) => s3.FmatMaterial(_solid)
    ..parameters.setFloat('roughness', roughness)
    ..parameters.setFloat('metal', metal)
    ..parameters.setFloat('grain', grain);

  s3.FmatMaterial _glowing(DayLight light) => _painted(grain: 0)
    ..parameters.setVec4('colour', linear(place.glow.colour))
    ..parameters.setFloat('glow', place.glow.strength * light.glow);

  /// Everything that has the same shape is drawn in one go.
  void _build(List<s3.Node> things) {
    final shapes = <String, List<s3.Node>>{};
    for (final thing in things) {
      (shapes[thing.name.split('.').first] ??= []).add(thing);
    }
    final movers = {for (final mover in place.movers) mover.model: mover};
    for (final MapEntry(key: name, value: copies) in shapes.entries) {
      final [model, kind] = name.split('_');
      final geometry = copies.first.mesh!.primitives.first.geometry;
      final mover = movers[model];
      final flaps = mover != null && mover.flap > 0 && kind == 'leaf';
      final mesh = s3.InstancedMesh(
        geometry: geometry,
        material: flaps
            ? (_moves(s3.FmatMaterial(_leaves))
                ..parameters.setFloat('wind', 0)
                ..parameters.setFloat('flap', mover.flap))
            : _materials[kind]!,
      );
      final clear = const {'water', 'veil', 'glow', 'molten'}.contains(kind);
      if (mover == null) {
        for (final copy in copies) {
          mesh.addInstance(copy.localTransform);
        }
      } else {
        for (var i = 0; i < mover.count; i++) {
          mesh.addInstance(mover.at(i, 0));
        }
        _movers.add((mesh: mesh, mover: mover));
      }
      node.add(
        s3.Node()
          ..addComponent(s3.InstancedMeshComponent(mesh))
          ..shadowStatic = mover == null
          // What moves far away needs no shadow that is drawn again each time.
          ..shadowCastingMode = clear || mover != null
              ? s3.ShadowCastingMode.off
              : s3.ShadowCastingMode.on
          ..frustumCulled = mover == null,
      );
    }
  }

  void _fillAir(Air air) {
    final luck = Random(5);
    final homes = <(vm.Vector3, double, double)>[];
    while (homes.length < air.count) {
      final a = luck.nextDouble() * 2 * pi;
      final far = 5 + 9.5 * sqrt(luck.nextDouble());
      final (x, z) = (far * cos(a), far * sin(a));
      // Nothing may drift in front of the board.
      if (beyond(x, z) < air.swing + 0.4) continue;
      final limit = sightLimit(x.abs() - air.swing, z.abs() - air.swing);
      homes.add((
        vm.Vector3(x, min(air.height, limit) * _between(luck, 0.6, 1), z),
        luck.nextDouble(),
        air.size * _between(luck, 0.6, 1.2),
      ));
    }
    node.add(
      s3.Node(mesh: s3.Mesh(_flakes(homes), _flake(air)))
        ..shadowCastingMode = s3.ShadowCastingMode.off
        ..frustumCulled = false,
    );
    _thrown = _flake(air)..parameters.setFloat('burst', 1);
    _burst =
        s3.Node(
            mesh: s3.Mesh(
              _flakes([
                for (var i = 0; i < 34; i++)
                  (
                    _thrownTo(luck),
                    luck.nextDouble(),
                    max(0.045, air.size * 0.8) * _between(luck, 0.6, 1.3),
                  ),
              ]),
              _thrown,
            ),
          )
          ..shadowCastingMode = s3.ShadowCastingMode.off
          ..frustumCulled = false
          ..visible = false;
    node.add(_burst);
  }

  static double _between(Random luck, double low, double high) =>
      low + (high - low) * luck.nextDouble();

  static vm.Vector3 _thrownTo(Random luck) {
    final a = luck.nextDouble() * 2 * pi;
    final far = _between(luck, 0.3, 1.05);
    return vm.Vector3(far * cos(a), _between(luck, 0.5, 1.7), far * sin(a));
  }

  s3.FmatMaterial _flake(Air air) => _moves(s3.FmatMaterial(_drift))
    ..parameters.setVec4('colour', linear(air.colour) * (1 + air.light))
    ..parameters.setVec4('other', linear(air.other) * (1 + air.light))
    ..parameters.setFloat('speed', air.speed)
    ..parameters.setFloat('swing', air.swing)
    ..parameters.setFloat('flutter', air.flutter)
    ..parameters.setFloat('twinkle', air.twinkle)
    ..parameters.setFloat('leaf', air.leaf);

  /// Small squares that the shader moves and turns towards the camera, so that
  /// they cost nothing here.
  static s3.Geometry _flakes(List<(vm.Vector3, double, double)> homes) {
    const corners = [(-1.0, -1.0), (1.0, -1.0), (1.0, 1.0), (-1.0, 1.0)];
    return s3.MeshGeometry.fromArrays(
      positions: Float32List.fromList([
        for (final (at, _, _) in homes)
          for (var i = 0; i < 4; i++) ...[at.x, at.y, at.z],
      ]),
      normals: Float32List.fromList([
        for (var i = 0; i < homes.length * 4; i++) ...[0, 1, 0],
      ]),
      texCoords: Float32List.fromList([
        for (final _ in homes)
          for (final (x, y) in corners) ...[x, y],
      ]),
      texCoords1: Float32List.fromList([
        for (final (_, luck, size) in homes)
          for (var i = 0; i < 4; i++) ...[luck, size],
      ]),
      indices: [
        for (var i = 0; i < homes.length; i++)
          for (final k in const [0, 1, 2, 0, 2, 3]) i * 4 + k,
      ],
    );
  }

  /// Shows the world [seconds] after the start.
  void tick(double seconds) {
    for (final material in _moving) {
      material.parameters.setFloat('time', seconds);
    }
    for (final (:mesh, :mover) in _movers) {
      for (var i = 0; i < mover.count; i++) {
        mesh.setInstanceTransform(i, mover.at(i, seconds));
      }
    }
  }

  /// What this world throws up when a piece is taken at [at]; [t] runs from 0
  /// to 1. Null puts it away.
  void burst(vm.Vector3 at, double? t) {
    _burst.visible = t != null && t > 0 && t < 1;
    if (!_burst.visible) return;
    _burst.position = at + vm.Vector3(0, 0.25, 0);
    _thrown.parameters.setFloat('burst', t!);
  }
}

typedef _Moving = ({s3.InstancedMesh mesh, Mover mover});
