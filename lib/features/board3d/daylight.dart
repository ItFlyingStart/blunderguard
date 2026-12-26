import 'package:flutter/painting.dart' show Color;
import 'package:vector_math/vector_math.dart' as vm;

import 'looks.dart';

/// Times of day, each with its own light.
enum DayTime {
  morning,
  afternoon,
  sunset,
  night;

  static DayTime at(DateTime now) => switch (now.hour) {
    >= 6 && < 11 => morning,
    >= 11 && < 18 => afternoon,
    >= 18 && < 21 => sunset,
    _ => night,
  };
}

/// The light in one place at one time of day.
class DayLight {
  DayLight(Place place, this.time)
    : direction = switch (time) {
        DayTime.morning => vm.Vector3(-0.95, -0.85, 0.12),
        DayTime.afternoon => vm.Vector3(0.72, -1, 0.16),
        DayTime.sunset => vm.Vector3(1.05, -0.8, 0.1),
        DayTime.night => vm.Vector3(-0.6, -1, 0.2),
      },
      lamp = switch (time) {
        DayTime.morning => _mix(place.lamp, const Color(0xffffd2a8), 0.5),
        DayTime.afternoon => place.lamp,
        DayTime.sunset => _mix(place.lamp, const Color(0xffffa468), 0.6),
        DayTime.night => _mix(place.lamp, const Color(0xff8fb0ff), 0.85),
      },
      strength =
          place.strength *
          switch (time) {
            DayTime.morning || DayTime.sunset => 0.95,
            DayTime.afternoon => 1,
            DayTime.night => 0.78,
          },
      ambient =
          place.ambient *
          switch (time) {
            DayTime.morning => 0.9,
            DayTime.afternoon => 1,
            DayTime.sunset => 0.95,
            DayTime.night => 1.05,
          },
      glow = switch (time) {
        DayTime.afternoon => 1,
        DayTime.morning => 1.1,
        DayTime.sunset => 1.6,
        DayTime.night => 2.2,
      },
      sky = switch (time) {
        DayTime.morning => [
          _mix(place.sky.first, const Color(0xffb9cdea), 0.3),
          _mix(place.sky.last, const Color(0xffffd9b8), 0.6),
        ],
        DayTime.afternoon => place.sky,
        DayTime.sunset => [
          _mix(place.sky.first, const Color(0xff8a78b8), 0.6),
          _mix(place.sky.last, const Color(0xffffb48a), 0.6),
        ],
        DayTime.night => [
          _mix(place.sky.first, const Color(0xff1b2b58), 0.8),
          _mix(place.sky.last, const Color(0xff45629c), 0.75),
        ],
      };

  final DayTime time;

  /// Where the light of the sun or the moon goes.
  final vm.Vector3 direction;
  final Color lamp;
  final double strength;

  /// The light from the sky.
  final double ambient;

  /// How much lamps, lava and other lights stand out.
  final double glow;

  /// From top to bottom.
  final List<Color> sky;

  static Color _mix(Color a, Color b, double t) => Color.lerp(a, b, t)!;
}
