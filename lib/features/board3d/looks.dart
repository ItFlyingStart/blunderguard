import 'dart:convert';

import 'package:dartchess/dartchess.dart' show Side;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart' show Color, Locale;
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

  /// Null when the app draws it without a model.
  String? get model;

  String get picture;

  /// What shows behind the picture, from top to bottom.
  List<Color> get sky;
}

/// A board and its surroundings.
class Place extends Theme3D {
  Place(super.json)
    : light = _colour(json['light']),
      dark = _colour(json['dark']),
      frame = _colour(json['frame']),
      last = _colour(json['last']),
      mark = _colour(json['mark']),
      sky = [for (final c in json['sky'] as List) _colour(c)],
      lamp = _colour((json['lamp'] as Json)['colour']),
      strength = ((json['lamp'] as Json)['strength'] as num).toDouble(),
      ambient = ((json['lamp'] as Json)['ambient'] as num).toDouble(),
      colours = _colours(json['colours']);

  final Color light;
  final Color dark;
  final Color frame;

  /// The squares of the last move, and the dots on squares to move to.
  final Color last;
  final Color mark;

  /// Also shows on the board where the scenery does not reach.
  @override
  final List<Color> sky;
  final Color lamp;
  final double strength;
  final double ambient;

  /// What each part of the model is painted with.
  final Map<String, Color> colours;

  @override
  String? get model => colours.isEmpty ? null : 'assets/board3d/place_$id.glb';

  @override
  String get picture => 'assets/images/board3d/place_$id.webp';
}

/// Six models that both sides can use. Whatever the army, White is light and
/// Black is dark.
class Army extends Theme3D {
  Army(super.json)
    : colours = {
        for (final side in Side.values)
          side: {'side': _sides[side]!, ..._colours(json[side.name])},
      };

  static const _sides = {
    Side.white: Color(0xffead9b0),
    Side.black: Color(0xff2b3f55),
  };

  final Map<Side, Map<String, Color>> colours;

  @override
  List<Color> get sky => const [Color(0xff8fadc4), Color(0xff4b6b85)];

  @override
  String get model => 'assets/board3d/army_$id.glb';

  @override
  String get picture => 'assets/images/board3d/army_$id.webp';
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
    return Look(find(places, 0), find(armies, 1), find(armies, 2));
  }
}

/// The chosen board and armies.
class Look {
  const Look(this.place, this.white, this.black);

  final Place place;
  final Army white;
  final Army black;

  Look copyWith({Place? place, Army? white, Army? black}) =>
      Look(place ?? this.place, white ?? this.white, black ?? this.black);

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
