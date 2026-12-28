import 'package:dartchess/dartchess.dart' show Role, Side;
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/painting.dart' show Color;
import 'package:flutter_scene/scene.dart' as s3;

import 'looks.dart';

/// The geometry of a model for each slot, which is a part with its own colour.
typedef _Parts = Map<String, s3.Geometry>;

/// A piece, and the shape it may take while it moves.
typedef Figure = ({s3.Mesh stands, s3.Mesh? moves});

s3.PhysicallyBasedMaterial paint(
  Color colour, {
  double roughness = 0.55,
  double metal = 0,
}) => s3.PhysicallyBasedMaterial()
  ..setBaseColor(colour.toRgba())
  ..roughnessFactor = roughness
  ..metallicFactor = metal;

s3.Material slotMaterial(String slot, Color colour) => switch (slot) {
  'glow' =>
    paint(colour)
      ..setEmissiveColor(colour.toRgba())
      ..emissiveStrength = 1.2,
  'metal' => paint(colour, roughness: 0.35, metal: 0.6),
  'ice' || 'water' => paint(colour, roughness: 0.15),
  _ => paint(colour, roughness: 0.36),
};

/// Loads pieces, and everything that two sides share only once.
class ArmyLoader {
  final _models = <String, Future<Map<String, _Parts>>>{};
  final _pictures = <String, Future<s3.Texture2D>>{};

  /// The pieces of [army], or those of [spare] when they cannot be loaded.
  Future<Map<Role, Figure>> load(
    Army army,
    Side side, {
    required Army spare,
  }) async {
    try {
      return await _load(army, side);
    } on Object catch (error) {
      if (army == spare) rethrow;
      debugPrint('No ${army.id} pieces: $error');
      return _load(spare, side);
    }
  }

  Future<Map<Role, Figure>> _load(Army army, Side side) async {
    final parts = await (_models[army.id] ??= _parts(army.model));
    final skin = army.sculpted ? await _skin(army, side) : null;
    s3.Mesh mesh(_Parts parts) => s3.Mesh.primitives(
      primitives: [
        for (final MapEntry(key: slot, value: geometry) in parts.entries)
          s3.MeshPrimitive(
            geometry,
            skin ?? slotMaterial(slot, army.colours[side]![slot]!),
          ),
      ],
    );
    return {
      for (final role in Role.values)
        role: (
          stands: mesh(parts[role.name]!),
          moves: switch (parts['${role.name}move']) {
            final parts? => mesh(parts),
            null => null,
          },
        ),
    };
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

  /// One material for a whole sculpted army. Both sides share all pictures but
  /// the one with the colours.
  Future<s3.Material> _skin(Army army, Side side) async {
    Future<s3.Texture2D> picture(String kind, s3.TextureContent content) {
      final asset = army.skin(kind);
      return _pictures[asset] ??= s3.Texture2D.fromAsset(
        asset,
        content: content,
      );
    }

    final [colour, normal, surface, glow] = await Future.wait([
      picture(side.name, s3.TextureContent.color),
      picture('normal', s3.TextureContent.normal),
      picture('surface', s3.TextureContent.data),
      picture('glow', s3.TextureContent.data),
    ]);
    return s3.PhysicallyBasedMaterial()
      ..baseColorTexture = colour
      ..normalTexture = normal
      ..metallicRoughnessTexture = surface
      ..occlusionTexture = surface
      ..occlusionStrength = 0.5
      ..roughnessFactor = 1
      ..metallicFactor = 1
      ..emissiveTexture = glow
      ..setEmissiveColor(army.colours[side]!['glow']!.toRgba())
      ..emissiveStrength = 1.2;
  }
}
