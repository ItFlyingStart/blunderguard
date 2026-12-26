import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/database.dart';

/// Music to choose from. Each has its own mood.
enum Playlist {
  quiet(['Lamp by the Board', 'Slow Rain']),
  zen(['Stone Garden', 'Bamboo Breath']),
  nordic(['Long Fjord', 'Northern Light']),
  olympus(['Marble Steps', 'Above the Clouds']),
  desert(['Caravan at Dusk', 'Dune Song']),
  jungle(['Hidden Temple', 'Green Canopy']),
  future(['Quiet Circuit', 'Glass City']),
  animals(['Forest Parade', 'Little Paws']);

  const Playlist(this._titles);

  final List<String> _titles;

  List<Track> get tracks => [
    for (var i = 0; i < _titles.length; i++) Track(this, i),
  ];
}

/// A piece of music that comes with the app.
class Track {
  const Track(this.playlist, this.index);

  final Playlist playlist;
  final int index;

  /// Titles are names, so they are the same in every language.
  String get title => playlist._titles[index];

  String get asset => 'sounds/music/${playlist.name}${index + 1}.ogg';

  static final all = [for (final list in Playlist.values) ...list.tracks];

  @override
  bool operator ==(Object other) =>
      other is Track && other.playlist == playlist && other.index == index;

  @override
  int get hashCode => Object.hash(playlist, index);
}

enum MusicChoice {
  none,
  everything,
  quiet,
  zen,
  nordic,
  olympus,
  desert,
  jungle,
  future,
  animals;

  List<Track> get tracks => switch (this) {
    none => const [],
    everything => Track.all,
    _ => Playlist.values.byName(name).tracks,
  };
}

/// Moves can be heard from the start. Music and the sounds of the surroundings
/// wait until the player asks for them.
class SoundSettings {
  const SoundSettings({
    this.on = true,
    this.effects = 0.7,
    this.surroundings = 0,
    this.music = 0.5,
    this.choice = MusicChoice.none,
    this.shuffle = false,
    this.repeat = false,
  });

  /// Reads what [toString] wrote. Anything unreadable becomes the default.
  factory SoundSettings.parse(String? saved) {
    const standard = SoundSettings();
    try {
      final json = jsonDecode(saved ?? '{}') as Map<String, dynamic>;
      double volume(String key, double other) =>
          ((json[key] as num?)?.toDouble() ?? other).clamp(0, 1);
      return SoundSettings(
        on: json['on'] as bool? ?? true,
        effects: volume('effects', standard.effects),
        surroundings: volume('surroundings', standard.surroundings),
        music: volume('music', standard.music),
        choice:
            MusicChoice.values.asNameMap()[json['choice']] ?? standard.choice,
        shuffle: json['shuffle'] as bool? ?? false,
        repeat: json['repeat'] as bool? ?? false,
      );
    } on Object {
      return standard;
    }
  }

  /// Turns every sound off without forgetting the rest.
  final bool on;

  /// Volumes, from 0 to 1.
  final double effects;
  final double surroundings;
  final double music;

  final MusicChoice choice;
  final bool shuffle;

  /// Plays the same track again and again.
  final bool repeat;

  SoundSettings copyWith({
    bool? on,
    double? effects,
    double? surroundings,
    double? music,
    MusicChoice? choice,
    bool? shuffle,
    bool? repeat,
  }) => SoundSettings(
    on: on ?? this.on,
    effects: effects ?? this.effects,
    surroundings: surroundings ?? this.surroundings,
    music: music ?? this.music,
    choice: choice ?? this.choice,
    shuffle: shuffle ?? this.shuffle,
    repeat: repeat ?? this.repeat,
  );

  @override
  String toString() => jsonEncode({
    'on': on,
    'effects': effects,
    'surroundings': surroundings,
    'music': music,
    'choice': choice.name,
    'shuffle': shuffle,
    'repeat': repeat,
  });
}

final soundSettingsProvider = StreamProvider<SoundSettings>(
  (ref) => ref
      .watch(databaseProvider)
      .watchSetting(SettingKey.sound)
      .map(SoundSettings.parse),
);
