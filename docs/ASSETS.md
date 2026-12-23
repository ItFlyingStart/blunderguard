# Asset register

Everything in the app that is not our own code.

| Asset | Source | Licence | Where |
|---|---|---|---|
| App icon | Drawn for BlunderGuard: `art/icon.svg` | GPL-3.0 | `android/app/src/main/res`, `store/` |
| Home screen picture | Modelled and rendered for BlunderGuard in Blender 5.3: `art/render_hero.py` | GPL-3.0 | `assets/images/home_hero.webp` |
| Chess pieces (`cburnett`) | Colin M.L. Burnett, by way of chessground 11.1.2 | GPL-2.0 or later | Package asset |
| Icons | Material Icons, by way of Flutter | Apache-2.0 | Package asset |
| Puzzles | [Lichess puzzle database](https://database.lichess.org/#puzzles), selected and checked by `tool/content` | CC0-1.0 | `assets/content/catalogue.db` |
| Lessons | Written for BlunderGuard, checked by `tool/content/verify_lessons.dart` | GPL-3.0 | `assets/content/lessons.json` |
| Stockfish, light build | multistockfish 0.7.1 | GPL-3.0 | Native library |

The other 40 piece sets and the board pictures in chessground are removed when
the app is built (`android/app/build.gradle.kts`, checked by
`tool/release/check_apk.dart`), because the app does not use
them and one of the sets has a licence of its own.

The licences of all Dart and Flutter packages are shown in the app under
Settings > Open-source licences.
