import 'dart:async';

import 'package:dartchess/dartchess.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../board/board_changes.dart';
import 'sound_output.dart';
import 'sound_settings.dart';

enum SoundEffect {
  select,
  move,
  heavy,
  capture,
  castle,
  promote,
  check,
  mate,
  draw,
  wrong;

  String get asset => 'sounds/effects/$name.ogg';

  /// What to hear when [move] leads from [before] to [after]. Null for
  /// anything else, such as taking back a move or jumping through a game.
  static SoundEffect? of(Position before, Position after, Move? move) {
    final changes = BoardChanges.between(before, after, move);
    if (changes == null) return null;
    if (after.isCheckmate) return mate;
    if (after.isStalemate || after.isInsufficientMaterial) return draw;
    if (after.isCheck) return check;
    if (changes.travels.length > 1) return castle;
    final (:piece, :arrives, from: _, to: _) = changes.travels.single;
    if (piece != arrives) return promote;
    if (changes.taken != null) return capture;
    return switch (piece.role) {
      Role.rook || Role.queen || Role.king => heavy,
      _ => SoundEffect.move,
    };
  }
}

final soundOutputProvider = Provider<SoundOutput>((ref) {
  final output = DeviceSound();
  ref.onDispose(output.dispose);
  return output;
});

/// Decides what is heard. Its state is the music that plays now.
final soundsProvider = NotifierProvider<Sounds, Track?>(Sounds.new);

class Sounds extends Notifier<Track?> {
  late SoundOutput _output;
  SoundSettings? _settings;

  /// The boards on screen and the places they show; the newest one is heard.
  final _places = <Object, String>{};

  @override
  Track? build() {
    _output = ref.watch(soundOutputProvider)..onMusicEnd = _onMusicEnd;
    final lifecycle = AppLifecycleListener(
      onHide: _output.pause,
      onShow: _output.resume,
    );
    ref
      ..onDispose(lifecycle.dispose)
      ..listen(
        soundSettingsProvider,
        fireImmediately: true,
        (_, settings) => settings.whenData(
          // The state cannot change yet while this provider is being built.
          (settings) => scheduleMicrotask(() {
            if (ref.mounted) unawaited(_apply(settings));
          }),
        ),
      );
    return null;
  }

  Future<void> _apply(SoundSettings settings) async {
    final first = _settings == null;
    _settings = settings;
    _playSurroundings();
    final tracks = settings.choice.tracks;
    if (!settings.on || settings.music == 0 || tracks.isEmpty) {
      state = null;
    } else if (!tracks.contains(state)) {
      // Opening the app never interrupts what someone is listening to.
      if (first && await _othersPlay()) return;
      if (!ref.mounted || _settings != settings) return;
      state = settings.shuffle ? _other(tracks) : tracks.first;
    }
    _output.music(state?.asset, settings.music);
  }

  Future<bool> _othersPlay() async {
    try {
      return await _output.othersPlay();
    } on Object {
      return false;
    }
  }

  /// Any track but the current one.
  Track _other(List<Track> tracks) {
    final others = [
      for (final track in tracks)
        if (track != state) track,
    ];
    return others[ref.read(randomProvider).nextInt(others.length)];
  }

  void _onMusicEnd() {
    if (_settings?.repeat ?? false) {
      _output.replayMusic();
    } else {
      next();
    }
  }

  void next() {
    final settings = _settings;
    if (settings == null || settings.choice.tracks.isEmpty) return;
    final tracks = settings.choice.tracks;
    final now = state;
    play(
      settings.shuffle
          ? _other(tracks)
          : tracks[now == null ? 0 : (tracks.indexOf(now) + 1) % tracks.length],
    );
  }

  /// Starts [track], which is one of the chosen music.
  void play(Track track) {
    final settings = _settings;
    if (settings == null || !settings.on || settings.music == 0) return;
    if (track == state) return _output.replayMusic();
    state = track;
    _output.music(track.asset, settings.music);
  }

  void effect(SoundEffect? effect) {
    final settings = _settings;
    if (effect == null || settings == null) return;
    if (settings.on && settings.effects > 0) {
      _output.effect(effect.asset, settings.effects);
    }
  }

  /// Tells which [place] a [board] shows, or null once it is out of sight.
  void surroundings(Object board, String? place) {
    if (_places[board] == place) return;
    _places.remove(board);
    if (place != null) _places[board] = place;
    _playSurroundings();
  }

  void _playSurroundings() {
    final settings = _settings;
    if (settings == null) return;
    final place = settings.on && settings.surroundings > 0
        ? _places.values.lastOrNull
        : null;
    _output.surroundings(
      place == null ? null : 'sounds/places/$place.ogg',
      settings.surroundings,
    );
  }
}
