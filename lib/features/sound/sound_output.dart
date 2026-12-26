import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

/// Plays files from the assets folder. Tests replace it by a silent one.
abstract interface class SoundOutput {
  /// Plays a short sound, on top of whatever else is playing.
  void effect(String asset, double volume);

  /// Keeps repeating the sound of a place, or stops it when [asset] is null.
  void surroundings(String? asset, double volume);

  /// Plays music once, or stops it when [asset] is null.
  void music(String? asset, double volume);

  /// Starts the current music again from its beginning.
  void replayMusic();

  /// Called when the music has come to its end.
  set onMusicEnd(void Function() listener);

  /// Holds everything while the app is out of sight.
  void pause();
  void resume();

  /// Whether another app is playing something.
  Future<bool> othersPlay();

  void dispose();
}

class DeviceSound implements SoundOutput {
  static const _channel = MethodChannel('blunderguard/audio');

  final _effects = <String, AudioPlayer>{};

  // Surroundings mix with other apps; music takes over from them.
  late final _surroundings = _Fader(
    AndroidAudioFocus.none,
    ReleaseMode.loop,
    () {},
  );
  late final _music = _Fader(
    AndroidAudioFocus.gain,
    ReleaseMode.stop,
    () => _onMusicEnd?.call(),
  );
  void Function()? _onMusicEnd;

  @override
  set onMusicEnd(void Function() listener) => _onMusicEnd = listener;

  @override
  void effect(String asset, double volume) => _quietly(() async {
    var player = _effects[asset];
    if (player == null) {
      player = _effects[asset] = newPlayer();
      await player.setPlayerMode(PlayerMode.lowLatency);
      await player.setAudioContext(_context(AndroidAudioFocus.none));
      await player.setReleaseMode(ReleaseMode.stop);
      await player.setSource(AssetSource(asset));
    }
    await player.stop();
    await player.setVolume(volume);
    await player.resume();
  });

  @override
  void surroundings(String? asset, double volume) =>
      _surroundings.play(asset, volume);

  @override
  void music(String? asset, double volume) => _music.play(asset, volume);

  @override
  void replayMusic() => _music.replay();

  @override
  void pause() {
    _surroundings.pause();
    _music.pause();
  }

  @override
  void resume() => _quietly(() async {
    // Whoever started something else meanwhile wants to hear that.
    final others = await othersPlay();
    _surroundings.resume();
    _music.resume(play: !others);
  });

  @override
  Future<bool> othersPlay() async =>
      await _channel.invokeMethod<bool>('othersPlay') ?? false;

  @override
  void dispose() {
    for (final player in _effects.values) {
      _quietly(player.dispose);
    }
    _surroundings.dispose();
    _music.dispose();
  }

  /// A player that does not follow its position. Doing so draws the screen again
  /// and again for as long as a sound plays, and for short sounds even longer:
  /// they never tell that they have ended.
  static AudioPlayer newPlayer() => AudioPlayer()..positionUpdater = null;

  static AudioContext _context(AndroidAudioFocus focus) => AudioContext(
    android: AudioContextAndroid(
      contentType: focus == AndroidAudioFocus.none
          ? AndroidContentType.sonification
          : AndroidContentType.music,
      usageType: AndroidUsageType.game,
      audioFocus: focus,
    ),
  );

  /// A chess app goes on without sound when the phone refuses to play it.
  static void _quietly(Future<void> Function() action) =>
      unawaited(action().catchError((Object _) {}));
}

/// One player that changes its volume little by little.
class _Fader {
  _Fader(this._focus, this._mode, this._onEnd);

  static const _step = Duration(milliseconds: 40);
  static const _change = 0.05;

  final AndroidAudioFocus _focus;
  final ReleaseMode _mode;
  final void Function() _onEnd;

  AudioPlayer? _player;
  String? _asset;
  double _target = 0;
  double _now = 0;
  Timer? _timer;
  bool _paused = false;

  /// What comes after the current sound has faded away.
  String? _next;

  void play(String? asset, double volume) {
    _target = volume;
    _next = asset;
    if (_asset == null) {
      if (asset != null) _start(asset);
    } else {
      _fade();
    }
  }

  void _start(String asset) {
    _asset = asset;
    _now = 0;
    DeviceSound._quietly(() async {
      var player = _player;
      if (player == null) {
        player = _player = DeviceSound.newPlayer();
        player.onPlayerComplete.listen((_) => _onEnd());
        await player.setAudioContext(DeviceSound._context(_focus));
        await player.setReleaseMode(_mode);
      }
      await player.setVolume(0);
      await player.setSource(AssetSource(asset));
      // Something may have changed while the file was opened.
      if (_asset == asset && !_paused) await player.resume();
    });
    _fade();
  }

  void _fade() {
    _timer ??= Timer.periodic(_step, (_) {
      final target = _next == _asset ? _target : 0.0;
      _now = _now < target
          ? (_now + _change).clamp(0, target)
          : (_now - _change).clamp(target, 1);
      DeviceSound._quietly(() async => _player?.setVolume(_now));
      if (_now != target) return;
      _timer?.cancel();
      _timer = null;
      if (_next == _asset) return;
      _asset = null;
      DeviceSound._quietly(() async => _player?.stop());
      if (_next case final next?) _start(next);
    });
  }

  void replay() => DeviceSound._quietly(() async {
    if (!_paused && _asset != null) await _player?.resume();
  });

  void pause() {
    _paused = true;
    DeviceSound._quietly(() async => _player?.pause());
  }

  void resume({bool play = true}) {
    if (!_paused) return;
    _paused = false;
    if (play && _asset != null) {
      DeviceSound._quietly(() async => _player?.resume());
    }
  }

  void dispose() {
    _timer?.cancel();
    DeviceSound._quietly(() async => _player?.dispose());
  }
}
