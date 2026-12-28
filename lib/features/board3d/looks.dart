import 'dart:convert';
import 'dart:math';

import 'package:dartchess/dartchess.dart' show Side;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart' show Color, Locale;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vector_math/vector_math.dart' as vm;

import '../../app/providers.dart';
import '../../data/database.dart';

typedef Json = Map<String, dynamic>;

Color _colour(Object? hex) =>
    Color(0xff000000 | int.parse(hex! as String, radix: 16));

Map<String, Color> _colours(Object? json) => {
  for (final MapEntry(:key, :value) in ((json as Json?) ?? {}).entries)
    key: _colour(value),
};

sealed class Theme3D {
  Theme3D(Json json)
    : id = json['id'] as String,
      _names = (json['name'] as Json).cast();

  final String id;
  final Map<String, String> _names;

  String name(Locale locale) => _names[locale.languageCode] ?? _names['en']!;

  String get model;

  /// What shows behind the picture, from top to bottom.
  List<Color> get sky;
}

double _number(Object? value, [double otherwise = 0]) =>
    (value as num?)?.toDouble() ?? otherwise;

/// What the squares and the frame are made of, in the order of board.fmat.
enum BoardKind { plain, wood, marble, stone, ice, cracked }

/// How the squares look: each colour has a second one in its veins.
class BoardStyle {
  BoardStyle(Json json)
    : kind = BoardKind.values.byName(json['kind'] as String),
      light = _colour(json['light']),
      dark = _colour(json['dark']),
      roughness = _number(json['rough'], 0.5);

  final BoardKind kind;
  final Color light;
  final Color dark;
  final double roughness;
}

class FrameStyle {
  FrameStyle(Json json)
    : kind = BoardKind.values.byName(json['kind'] as String),
      colour = _colour(json['colour']),
      vein = _colour(json['vein']),
      trim = _colour(json['trim']);

  final BoardKind kind;
  final Color colour;
  final Color vein;

  /// Its edges and ornaments.
  final Color trim;
}

class Water {
  Water(Json json)
    : shallow = _colour(json['shallow']),
      deep = _colour(json['deep']),
      foam = _colour(json['foam']),
      waves = _number(json['waves']);

  final Color shallow;
  final Color deep;
  final Color foam;

  /// 1 for the sea, and 0 for ice.
  final double waves;
}

/// Something that shines by itself.
class Glow {
  Glow(Json json)
    : colour = _colour(json['colour'] ?? 'ffffff'),
      strength = _number(json['strength'], 1);

  final Color colour;
  final double strength;
}

/// Waterfalls, smoke, sunbeams and northern lights.
class Veil {
  Veil(Json json)
    : colour = _colour(json['colour']),
      speed = _number(json['speed']),
      streaks = (
        _number((json['streaks'] as List).first),
        _number((json['streaks'] as List).last),
      ),
      light = _number(json['light']),
      opacity = _number(json['opacity'], 1),
      night = _number(json['night'], 1);

  final Color colour;
  final double speed;

  /// How narrow its streaks are, across and along.
  final (double, double) streaks;
  final double light;
  final double opacity;

  /// How much stronger it is at night.
  final double night;
}

/// What floats in the air, such as petals, snow or sparks.
class Air {
  Air(Json json)
    : count = json['count'] as int,
      size = _number(json['size']),
      colour = _colour(json['colour']),
      other = _colour(json['other'] ?? json['colour']),
      speed = _number(json['speed']),
      swing = _number(json['swing']),
      flutter = _number(json['flutter']),
      twinkle = _number(json['twinkle']),
      leaf = _number(json['leaf']),
      height = _number(json['height']),
      light = _number(json['light']);

  final int count;
  final double size;
  final Color colour;
  final Color other;

  /// How fast it falls; less than 0 rises.
  final double speed;
  final double swing;
  final double flutter;
  final double twinkle;

  /// 1 for the shape of a leaf instead of a soft dot.
  final double leaf;
  final double height;
  final double light;
}

/// How far a place is from the edge of the board.
double beyond(double x, double z) =>
    sqrt(pow(max(0, x.abs() - 4.35), 2) + pow(max(0, z.abs() - 4.35), 2));

/// Anything around the board stays below this, so that it never comes between
/// the player and the board. The models keep to the same rule.
double sightLimit(double x, double z) => beyond(x, z) * 0.5;

/// Animals, ships and clouds that move around.
class Mover {
  Mover(Json json)
    : model = json['model'] as String,
      count = json['count'] as int,
      middle = switch (json['at']) {
        [final num x, final num z] => vm.Vector3(x.toDouble(), 0, z.toDouble()),
        _ => null,
      },
      radius = _number(json['radius']),
      height = _number(json['height']),
      speed = _number(json['speed']),
      size = _number(json['size'], 1),
      bob = _number(json['bob']),
      roll = _number(json['roll']),
      flap = _number(json['flap']),
      wander = _number(json['wander']),
      paces = json['way'] == 'pace',
      school = json['school'] == true;

  final String model;
  final int count;

  /// What they go around, half of them on the other side of the board; null
  /// for the board itself.
  final vm.Vector3? middle;
  final double radius;
  final double height;

  /// In turns for each second, times 2 pi.
  final double speed;
  final double size;

  /// How far they go up and down, tilt, and leave their circle.
  final double bob;
  final double roll;
  final double wander;
  final double flap;

  /// Goes to and fro sideways, like a crab.
  final bool paces;

  /// Swims in two groups.
  final bool school;

  /// Where number [i] is at time [t], and which way it faces.
  vm.Matrix4 at(int i, double t) {
    final luck = i * 2.399963;
    final spread = middle == null || count < 3 ? count : (count + 1) ~/ 2;
    var a = school
        ? (i % 2) * pi + 0.5 * sin(luck * 3) + t * speed
        : (middle == null ? i : i ~/ 2) * 2 * pi / spread + t * speed;
    if (paces) a = luck + 0.55 * sin(t * speed + luck);
    final r = radius + wander * sin(t * speed * 2.3 + luck * 1.7);
    final centre = switch (middle) {
      final at? => i.isEven ? at : -at,
      null => vm.Vector3.zero(),
    };
    final (x, z) = (centre.x + r * cos(a), centre.z + r * sin(a));
    final place = vm.Vector3(
      x,
      min(
        height + bob * sin(t * (0.6 + speed) + luck * 2.1),
        sightLimit(x, z) - 0.12 * size,
      ),
      z,
    );
    // Models face +x; going round, that is a quarter turn from outwards.
    final facing = paces ? -a : -a - (speed < 0 ? -pi / 2 : pi / 2);
    return vm.Matrix4.compose(
      place,
      vm.Quaternion.axisAngle(vm.Vector3(0, 1, 0), facing) *
          vm.Quaternion.axisAngle(
            vm.Vector3(1, 0, 0),
            roll * sin(t * 0.9 + luck),
          ),
      vm.Vector3.all(size),
    );
  }
}

/// A board and its surroundings.
class Place extends Theme3D {
  Place(super.json)
    : light = _colour(json['light']),
      dark = _colour(json['dark']),
      last = _colour(json['last']),
      mark = _colour(json['mark']),
      sky = [for (final c in json['sky'] as List) _colour(c)],
      lamp = _colour((json['lamp'] as Json)['colour']),
      strength = _number((json['lamp'] as Json)['strength']),
      ambient = _number((json['lamp'] as Json)['ambient']),
      board = BoardStyle(json['board'] as Json),
      frame = FrameStyle(json['frame'] as Json),
      water = _maybe(json['water'], Water.new),
      molten = _maybe(json['molten'], Glow.new),
      veil = _maybe(json['veil'], Veil.new),
      air = Air(json['air'] as Json),
      glow = Glow(json['glow'] as Json),
      movers = [
        for (final m in json['movers'] as List? ?? const []) Mover(m as Json),
      ],
      quiet = json['quiet'] == true;

  static T? _maybe<T>(Object? json, T Function(Json) make) =>
      json == null ? null : make(json as Json);

  final Color light;
  final Color dark;

  /// The squares of the last move, and the dots on squares to move to.
  final Color last;
  final Color mark;

  @override
  final List<Color> sky;
  final Color lamp;
  final double strength;
  final double ambient;
  final BoardStyle board;
  final FrameStyle frame;
  final Water? water;
  final Glow? molten;
  final Veil? veil;
  final Air air;
  final Glow glow;
  final List<Mover> movers;

  /// Without sounds of its own.
  final bool quiet;

  @override
  String get model => 'assets/board3d/place_$id.glb';

  String get picture => 'assets/images/board3d/place_$id.webp';
}

/// Six models that both sides can use. Whatever the army, White is light and
/// Black is dark.
class Army extends Theme3D {
  Army(super.json)
    : colours = {
        for (final side in Side.values)
          side: {'side': _sides[side]!, ..._colours(json[side.name])},
      },
      sculpted = json['sculpted'] == true;

  static const _sides = {
    Side.white: Color(0xffead9b0),
    Side.black: Color(0xff2b3f55),
  };

  final Map<Side, Map<String, Color>> colours;

  /// Made by art/sculpt.py: its colours and fine details are in pictures.
  final bool sculpted;

  /// One of those pictures: normal, surface, glow, white or black.
  String skin(String kind) => 'assets/board3d/skins/${id}_$kind.webp';

  @override
  List<Color> get sky => const [Color(0xff8fadc4), Color(0xff4b6b85)];

  @override
  String get model => 'assets/board3d/army_$id.glb';

  String picture(Side side) =>
      'assets/images/board3d/army_${id}_${side.name}.webp';
}

/// Everything there is to choose from; the first of each list is the default.
class Looks {
  Looks(Json json)
    : places = [for (final p in json['places'] as List) Place(p as Json)],
      armies = [for (final a in json['armies'] as List) Army(a as Json)];

  final List<Place> places;
  final List<Army> armies;

  /// Reads what [Look.toString] wrote. Anything unknown becomes the default.
  Look parse(String? saved) {
    final ids = saved?.split(',') ?? const [];
    T find<T extends Theme3D>(List<T> all, int at) => all.firstWhere(
      (theme) => theme.id == ids.elementAtOrNull(at),
      orElse: () => all.first,
    );
    return Look(
      find(places, 0),
      find(armies, 1),
      find(armies, 2),
      spare: armies.first,
    );
  }

  /// What everybody starts with.
  Look get standard => parse(null);
}

/// The chosen board and armies.
class Look {
  const Look(this.place, this.white, this.black, {required this.spare});

  final Place place;
  final Army white;
  final Army black;

  /// The pieces for when others cannot be loaded.
  final Army spare;

  Look copyWith({Place? place, Army? white, Army? black}) => Look(
    place ?? this.place,
    white ?? this.white,
    black ?? this.black,
    spare: spare,
  );

  Army army(Side side) => side == Side.white ? white : black;

  Look withArmy(Side side, Army army) =>
      side == Side.white ? copyWith(white: army) : copyWith(black: army);

  @override
  String toString() => '${place.id},${white.id},${black.id}';

  @override
  bool operator ==(Object other) =>
      other is Look && other.toString() == toString();

  @override
  int get hashCode => toString().hashCode;
}

final looksProvider = FutureProvider<Looks>(
  (ref) async => Looks(
    jsonDecode(await rootBundle.loadString('assets/board3d/looks.json'))
        as Json,
  ),
);

final lookProvider = StreamProvider<Look>((ref) async* {
  final looks = await ref.watch(looksProvider.future);
  yield* ref
      .watch(databaseProvider)
      .watchSetting(SettingKey.boardLook)
      .map(looks.parse);
});
