import 'dart:io';

import 'package:blunderguard/data/database.dart';
import 'package:blunderguard/features/sound/sound_settings.dart';
import 'package:blunderguard/features/sound/sounds.dart';
import 'package:dartchess/dartchess.dart' hide File;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support.dart';

void main() {
  test('every sound has a file', () {
    for (final asset in [
      for (final effect in SoundEffect.values) effect.asset,
      for (final track in Track.all) track.asset,
    ]) {
      expect(File('assets/$asset').existsSync(), isTrue, reason: asset);
    }
    for (final file in Directory('assets/board3d').listSync()) {
      final name = file.uri.pathSegments.last;
      // The classic table is silent.
      if (!name.startsWith('place_') || name == 'place_classic.glb') continue;
      final place = name.substring(6, name.length - 4);
      expect(File('assets/sounds/places/$place.ogg').existsSync(), isTrue);
    }
    expect({for (final track in Track.all) track.title}, hasLength(16));
  });

  test('each kind of move has its own sound', () {
    for (final (fen, uci, effect) in [
      (kInitialFEN, 'e2e4', SoundEffect.move),
      ('4k3/8/8/8/8/8/8/R3K3 w Q - 0 1', 'a1b1', SoundEffect.heavy),
      ('4k3/8/8/8/8/8/8/R3K3 w Q - 0 1', 'a1a8', SoundEffect.check),
      ('4k3/8/8/8/8/8/8/R3K3 w Q - 0 1', 'e1c1', SoundEffect.castle),
      ('4k3/8/8/3p4/4P3/8/8/4K3 w - - 0 1', 'e4d5', SoundEffect.capture),
      ('8/P6k/8/8/8/8/8/4K3 w - - 0 1', 'a7a8q', SoundEffect.promote),
      ('6k1/5ppp/8/8/8/8/8/R3K3 w - - 0 1', 'a1a8', SoundEffect.mate),
      ('7k/8/5K2/6Q1/8/8/8/8 w - - 0 1', 'g5g6', SoundEffect.draw),
    ]) {
      final before = Chess.fromSetup(Setup.parseFen(fen));
      final move = Move.parse(uci)!;
      final after = before.play(move);
      expect(SoundEffect.of(before, after, move), effect, reason: uci);
      expect(SoundEffect.of(after, before, move), isNull, reason: 'undo');
    }
  });

  test('settings survive being saved, and nonsense becomes the default', () {
    const settings = SoundSettings(
      on: false,
      effects: 0.2,
      surroundings: 1,
      music: 0,
      choice: MusicChoice.zen,
      shuffle: true,
      repeat: true,
    );
    expect('${SoundSettings.parse('$settings')}', '$settings');
    for (final broken in [null, '', '[]', '{"on":3}', '{"choice":"x"}']) {
      expect('${SoundSettings.parse(broken)}', '${const SoundSettings()}');
    }
    expect(SoundSettings.parse('{"music":9}').music, 1);
  });

  testWidgets('plays the chosen music and is silent otherwise', (tester) async {
    final app = TestApp();
    await app.pump(tester);
    final sound = app.sound;
    expect(sound.track, isNull);
    expect(sound.place, isNull);

    Future<void> choose(SoundSettings settings) async {
      await app.db.setSetting(SettingKey.sound, '$settings');
      await tester.pumpAndSettle();
    }

    const zen = SoundSettings(choice: MusicChoice.zen);
    await choose(zen);
    expect(sound.track, 'sounds/music/zen1.ogg');
    sound.musicEnds!();
    expect(sound.track, 'sounds/music/zen2.ogg');
    await choose(zen.copyWith(repeat: true, music: 0.2));
    sound.musicEnds!();
    expect(sound.track, 'sounds/music/zen2.ogg');
    expect(sound.volume, 0.2);
    await choose(zen.copyWith(choice: MusicChoice.everything, shuffle: true));
    final before = sound.track;
    sound.musicEnds!();
    expect(sound.track, isNot(before));

    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    expect(sound.paused, isTrue);
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(sound.paused, isFalse);

    await choose(zen.copyWith(on: false));
    expect(sound.track, isNull);
  });

  testWidgets('does not interrupt music from another app', (tester) async {
    final app = TestApp()..sound.others = true;
    const zen = SoundSettings(choice: MusicChoice.zen);
    await app.db.setSetting(SettingKey.sound, '$zen');
    await app.pump(tester);
    expect(app.sound.track, isNull);
    // Until the player asks for it.
    await app.db.setSetting(
      SettingKey.sound,
      '${zen.copyWith(choice: MusicChoice.quiet)}',
    );
    await tester.pumpAndSettle();
    expect(app.sound.track, 'sounds/music/quiet1.ogg');
  });

  testWidgets('moves are heard, unless switched off', (tester) async {
    final app = TestApp(puzzles: [forkPuzzle]);
    await app.pump(tester);
    await tapText(tester, 'Start training');
    await tester.pumpAndSettle(const Duration(milliseconds: 700));
    app.sound.effects.clear();
    await playMove(tester, 'g1f1');
    expect(app.sound.effects, ['wrong']);
    app.sound.effects.clear();
    await playMove(tester, 'd5e7');
    expect(app.sound.effects.first, 'check');
    await app.db.setSetting(
      SettingKey.sound,
      '${const SoundSettings(effects: 0)}',
    );
    await tester.pumpAndSettle();
    app.sound.effects.clear();
    await playMove(tester, 'e7c8');
    expect(app.sound.effects, isEmpty);
  });
}
