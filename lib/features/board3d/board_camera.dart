import 'dart:math';
import 'dart:ui';

import 'package:dartchess/dartchess.dart';
import 'package:flutter_scene/scene.dart' as s3;
import 'package:vector_math/vector_math.dart' as vm;

/// One square is one unit; the board's middle is the origin and White sits on
/// the +Z side.
vm.Vector3 squareCentre(Square square) =>
    vm.Vector3(square.file - 3.5, 0, 3.5 - square.rank);

/// Looks at the board from [side], far enough away to see all of it.
class BoardCamera {
  BoardCamera({required Side side, required double degrees, double turned = 0})
    : camera = _fitted(
        degrees * vm.degrees2Radians,
        turned * vm.degrees2Radians + (side == Side.white ? 0 : pi),
      );

  static const minZoom = 0.55;
  static const maxZoom = 3.0;

  /// How far the camera may move from the middle: just enough to bring every
  /// corner of the board to the middle of the picture.
  static vm.Vector3 _within(vm.Vector3 shift, double zoom) {
    final far = 4 * (1 - 1 / max(1, zoom)) * maxZoom / (maxZoom - 1);
    return vm.Vector3(shift.x.clamp(-far, far), 0, shift.z.clamp(-far, far));
  }

  /// This camera [zoom] times as near, moved over the board by [shift].
  /// Returns the shift too, which stays within the board.
  (BoardCamera, vm.Vector3) zoomed(double zoom, vm.Vector3 shift) {
    final moved = _within(shift, zoom);
    final target = camera.target + moved;
    return (
      BoardCamera._(
        s3.PerspectiveCamera(
          fovRadiansY: camera.fovRadiansY,
          position: target + (camera.position - camera.target) / zoom,
          target: target,
          up: camera.up,
        ),
      ),
      moved,
    );
  }

  const BoardCamera._(this.camera);

  /// Moves from this camera towards [point]; [amount] runs from 0 to 1.
  BoardCamera towards(vm.Vector3 point, double amount) {
    final shift = (point - camera.target) * (0.7 * amount);
    final target = camera.target + shift;
    final away = camera.position - camera.target;
    return BoardCamera._(
      s3.PerspectiveCamera(
        fovRadiansY: camera.fovRadiansY,
        position: target + away * (1 - 0.4 * amount),
        target: target,
        up: camera.up,
      ),
    );
  }

  /// The player keeps their own side in front, whatever they drag.
  static const maxTurn = 50.0;
  static const minDegrees = 30.0;
  static const maxDegrees = 89.5;

  final s3.PerspectiveCamera camera;

  static s3.PerspectiveCamera _fitted(double pitch, double yaw) {
    final direction = vm.Vector3(
      sin(yaw) * cos(pitch),
      sin(pitch),
      cos(yaw) * cos(pitch),
    );
    // Straight from above, "up" on the screen is away from the player.
    final up = vm.Vector3(
      -sin(yaw) * sin(pitch),
      cos(pitch),
      -cos(yaw) * sin(pitch),
    );
    s3.PerspectiveCamera at(double distance, [vm.Vector3? target]) {
      final centre = target ?? vm.Vector3.zero();
      return s3.PerspectiveCamera(
        fovRadiansY: 30 * vm.degrees2Radians,
        position: centre + direction * distance,
        target: centre,
        up: up,
      );
    }

    final corners = [
      for (final x in [-4.35, 4.35])
        for (final z in [-4.35, 4.35])
          for (final y in [0.0, 1.0]) vm.Vector3(x, y, z),
    ];
    const view = s3.Size2D(1, 1);
    var target = vm.Vector3.zero();
    var near = 8.0, far = 60.0;
    for (var i = 0; i < 24; i++) {
      final distance = (near + far) / 2;
      final camera = at(distance, target);
      var left = 1.0, right = 0.0, top = 1.0, bottom = 0.0;
      for (final corner in corners) {
        final point = camera.worldToScreen(corner, view)!;
        left = min(left, point.x);
        right = max(right, point.x);
        top = min(top, point.y);
        bottom = max(bottom, point.y);
      }
      // Perspective makes the near edge larger, so aim at the middle of what
      // is seen instead of the middle of the board.
      final shift = ((top + bottom) / 2 - 0.5) * distance * 0.53;
      target -= up * shift;
      if (max(right - left, bottom - top) > 0.98) {
        near = distance;
      } else {
        far = distance;
      }
    }
    return at(far, target);
  }

  vm.Ray _ray(Offset point, double size) => camera.screenPointToRay(
    vm.Vector2(point.dx, point.dy),
    s3.Size2D(size, size),
  );

  vm.Ray rayAt(Offset point, double size) => _ray(point, size);

  /// Where the board, or the ground around it, is under [point].
  vm.Vector3? groundAt(Offset point, double size) {
    final ray = _ray(point, size);
    if (ray.direction.y >= 0) return null;
    return ray.origin + ray.direction * (-ray.origin.y / ray.direction.y);
  }

  /// The square under [point], ignoring the pieces.
  Square? squareAt(Offset point, double size) {
    final hit = groundAt(point, size);
    if (hit == null) return null;
    final file = (hit.x + 4).floor();
    final rank = (4 - hit.z).floor();
    if (file < 0 || file > 7 || rank < 0 || rank > 7) return null;
    return Square.fromCoords(File(file), Rank(rank));
  }

  Offset screen(vm.Vector3 point, double size) => visible(point, size)!;

  /// Null for a point behind the camera, which can happen from nearby.
  Offset? visible(vm.Vector3 point, double size) {
    final at = camera.worldToScreen(point, s3.Size2D(size, size));
    return at == null ? null : Offset(at.x, at.y);
  }
}
