# Asset register

Everything in the app that is not our own code.

| Asset | Source | Licence | Where |
|---|---|---|---|
| App icon | Drawn for Blunder Guard: `art/icon.svg` | GPL-3.0 | `android/app/src/main/res`, `store/` |
| Pictures and badge | Modelled and rendered for Blunder Guard in Blender 5.3: `art/render_art.py` | GPL-3.0 | `assets/images/` |
| 3D boards and armies | Modelled for Blunder Guard in Blender 5.3: `art/export_board3d.py`, `nature.py` and `places.py`, and `sculpt.py` with `figures_*.py`, `organic.py`, `people.py`, `machines.py` and `toys.py` | GPL-3.0 | `assets/board3d/` |
| Shaders of the 3D board | Written for Blunder Guard | GPL-3.0 | `assets/board3d/shaders/` |
| Pictures of the boards and armies | Rendered from those models: `art/render_looks.py` | GPL-3.0 | `assets/images/board3d/` |
| Sounds, surroundings and music | Calculated for Blunder Guard, without recordings or samples: `art/sounds.py` | GPL-3.0 | `assets/sounds/` |
| Chess pieces (`cburnett`) | Colin M.L. Burnett, by way of chessground 11.1.2 | GPL-2.0 or later | Package asset |
| Icons | Material Icons, by way of Flutter | Apache-2.0 | Package asset |
| Puzzles | [Lichess puzzle database](https://database.lichess.org/#puzzles), selected and checked by `tool/content` | CC0-1.0 | `assets/content/catalogue.db` |
| Calculation trainer | Lesson package made for Blunder Guard and checked with Stockfish 16 and Syzygy tablebases: `plan/Trainer`; Dutch texts in `lib/domain/trainer_text.dart` | GPL-3.0 | `assets/content/catalogue.db` |
| Lessons | Written for Blunder Guard, checked by `tool/content/verify_lessons.dart` | GPL-3.0 | `assets/content/lessons.json` |
| Title match games | [Lichess broadcasts](https://lichess.org/broadcast) from 2021 and [studies](https://lichess.org/page/world-championships) before that. Comments and clocks removed; evaluations, key moments and notes added by `tool/content/build_champions.dart` | CC BY-SA 4.0 | `assets/content/champions.json` |
| Stockfish, light build | multistockfish 0.7.1 | GPL-3.0 | Native library |

The other 40 piece sets and the board pictures in chessground are removed when
the app is built (`android/app/build.gradle.kts`, checked by
`tool/release/check_apk.dart`), because the app does not use
them and one of the sets has a licence of its own.

Sound is played by audioplayers (MIT).

The 3D board is drawn by flutter_scene (MIT). Its sample background picture is left
out in the same way.

The licences of all Dart and Flutter packages are shown in the app under
Settings > Open-source licences.
