# Blunder Guard

An offline chess coach for Android that helps casual and intermediate players
stop repeating the same blunders. Learn • Remember • Win.

Play or import a game, let Stockfish find your mistakes, see the reason behind
them, and practise those positions until they stick. Everything works offline,
without an account.

More: [implementation plan](plan/IMPLEMENTATION_PLAN.md) · [Google Play](GooglePlay/README.md) ·
[assets and licences](docs/ASSETS.md) · [privacy](docs/PRIVACY.md)

## Develop

You need Flutter stable and the Android SDK.

```sh
flutter pub get
flutter run
```

Run the checks:

```sh
flutter analyze
flutter test
flutter test integration_test -d <android device>
```

Stockfish and the 3D board run only on Android, so their tests need a device or
emulator. All other tests run on your computer.

The 3D pieces come from Blender. To make them again:

```sh
blender -b --factory-startup -P art/export_board3d.py -- vikings assets/board3d/army_vikings.glb
blender -b --factory-startup -P art/export_board3d.py -- place_summer assets/board3d/place_summer.glb
```

The sounds and the music are calculated, with the numpy that comes with Blender
and with ffmpeg:

```sh
blender -b --factory-startup -P art/sounds.py -- effects
blender -b --factory-startup -P art/sounds.py -- places
blender -b --factory-startup -P art/sounds.py -- music
```

After changing a database table or a text in `lib/l10n`, regenerate the code:

```sh
dart run build_runner build
flutter gen-l10n
```

A database change also needs a higher `schemaVersion` and
`dart run drift_dev make-migrations`.

## Licence

Blunder Guard is free software under the [GNU GPL, version 3](LICENSE). It uses
Stockfish, dartchess and chessground, which are also GPL-3.0.
