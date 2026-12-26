# Blunder Guard 1.0 implementation plan

Written 23 December 2026 from `plan/BlunderGuard`. This file replaces the milestones in that spec; its goal, curriculum and coaching rules still stand.

## 1. Decisions

| Topic | Decision | Decided by |
|---|---|---|
| Licence | GPL-3.0, source public | You |
| Release | Google Play | You |
| Play against the computer | In 1.0 | You |
| Rules and PGN | `dartchess`, replacing `chess` (last released October 2023) | Default |
| Board | `chessground`, replacing the hand-built grid | Default |
| Engine | `multistockfish`, `light` flavour: Stockfish 19 with a ~1 MB embedded net, no download | Default |
| State and storage | Riverpod and Drift (SQLite) | Default |
| Puzzles | About 7,400 Lichess puzzles (CC0), bundled | Default |
| Languages | English and Dutch in 1.0 | Default |
| Accounts, ads, analytics, network | None; no `INTERNET` permission | Default |
| Application ID | `com.itflyingstart.blunderguard`; fixed forever at the first Play upload | Default, confirm before M7 |

Not in 1.0: iOS, cloud sync, importing directly from Lichess or Chess.com accounts, chess clocks, variants, AI-written explanations.

## 2. What I checked

In a scratch copy, not in this repository:

- The prototype passes its 3 tests and builds with the installed Flutter 3.50.4.
- **Bug:** puzzle `mate2` has four mating moves (Qe8, Qf8, Qg7, Qh7), and the prototype accepts only Qf8.
- `dartchess`, `chessground`, `multistockfish`, Drift and Riverpod resolve together and build a release APK (arm64 target, minimum SDK 24, target SDK 36).
- All 64-bit native libraries are aligned for 16 KB pages, which Play requires.
- That APK is 47 MB. About 11 MB is chessground piece art, and it carries unused engine flavours and ABIs, so there is room to trim.
- 159,217 sampled Lichess puzzles contain 38,601 that pass a strict quality filter. Every tactic we need is well represented.

**Update from M0:** Stockfish runs on the Android 16 emulator, including cancelling, interrupting and restarting. It has not been run on a physical phone yet.

## 3. Structure

The app lives at the repository root; `plan/` stays as reference.

```text
lib/
  app/        theme, routing, localisation
  domain/     scheduler, mistake classifier, pattern detectors (pure Dart)
  data/       Drift database, puzzle catalogue, backup
  engine/     engine interface, Stockfish adapter, request queue
  features/   home, train, play, review, memory, progress, settings
assets/       puzzle database, lessons, pieces, art
tool/         content pipeline, art scripts, release checks
test/  integration_test/
```

Navigation is Home, Train, Play, Review, Progress. Memory review becomes part of the daily queue and is reachable from Home, which keeps the bar at five items.

### Rules that shape the code

- **One engine queue.** Only one `light` engine can be live at a time. Play and analysis share a queue; play has priority, and leaving a screen cancels its request.
- **The interface hides the engine.** Unit and widget tests use a scripted fake. Real-engine tests run on Android, since the package supports only Android and iOS.
- **The puzzle catalogue is read-only and separate from user data**, so content updates never touch progress.
- **No invented explanations.** If no pattern detector matches, show the better line and the material or mate result, and nothing more.

### Data model changes

- `Puzzle`: add rating, side to move, and the opponent's setup move. A Lichess FEN is the position *before* the opponent's move, so the first listed move must be played automatically.
- `Attempt`: record first-try result, hints used, and whether it was a scheduled review.
- `Review`: add last review date. Only the first attempt on or after the due date can raise the streak.
- `Mistake`: add position, played move, win-chance loss, and a link to its own review card.

## 4. Milestones

Each milestone is a branch and pull request, and is finished only when its checks pass.

### M0. Foundation
1. Prove Stockfish starts, answers, cancels and restarts on an emulator and on your phone.
2. Create the app at the root; add GPL licence, lints, theme, routing, English/Dutch string files.
3. Add the Drift schema with migration tests.
4. Add GitHub Actions: format, analyse, unit tests, debug build.

**Done when:** the shell runs on an emulator, CI is green, and engine start and cancel tests pass.
**If the engine fails:** try the `stockfish` package behind the same interface before continuing.

### M1. Puzzle content
1. Script the download, filtering and selection by theme and rating (roughly 600–1,800).
2. Verify every line with `dartchess`, and check solutions with desktop Stockfish.
3. Write the result to a compact SQLite asset with source and licence recorded.
4. Write short lessons for the curriculum. Verify every lesson position, including Lucena and Philidor, by engine or tablebase.

**Result:** 4,958 puzzles over 20 topics and 4 rating bands, and 17 lessons (now 21) in English and Dutch. Only easy trapped-piece puzzles (600–900) fell short: 21 instead of 63 met the quality limits.

**Done when:** 100% of bundled puzzles replay legally, claimed mates are mate, and a rebuild from the same input gives the same content.

### M2. Trainer and memory
1. Board with drag, tap, legal-move dots, promotion choice, and either side to move.
2. Multi-move puzzles with automatic replies. Any checkmate is accepted on a mating move; elsewhere the listed solution applies.
3. Staged hints, C.A.R.E. reminders that fade, retry, explanation.
4. 1/3/7/14/30-day scheduler, daily queue, home and progress screens.

**Done when:** all four `mate2` moves are accepted, hints and retries never count as unaided, and progress survives restart, damaged data and clock changes.

**Result:** daily training, lessons, staged hints, spaced reviews and progress all work with TalkBack. A damaged database is set aside instead of blocking the app.

### M3. Play against the computer
1. Levels from beginner to strong. Stockfish's own Elo limit has a floor of about 1320, so lower levels choose among weaker candidate moves.
2. Side choice, undo, resign, draw rules, resume after the app is closed.
3. Save games for review.

**Done when:** automated games finish legally at every level, stronger levels beat weaker ones over a test match, and a killed app resumes its game.

**Result:** eight levels. In matches of 20 games between neighbours, each level scored 72–98% against the one below. An unfinished game resumes after the app is closed.

### M4. Import and blunder review
1. Import PGN by paste, file or Android share; handle several games per file, variations and malformed input.
2. Analyse in the foreground with progress, cancel, resume and a battery-friendly limit.
3. Classify by loss of *win chance*, not raw centipawns, so errors in already decided positions are not overstated.
4. Review screen: replay, key mistakes, opponent's strongest reply, "try again".
5. Turn mistakes into memory cards.

**Done when:** a fixed set of annotated games gives the expected blunders, cancel and resume lose nothing, and bad PGN never crashes.

**Result:** import by paste, file and share. Randomly damaged PGN (2,000 variants) never crashes. Stockfish turned out to exit, closing the app, on input it refuses, so every position and move is now checked first.

### M5. Coaching
1. Detectors: hanging piece, fork, pin, skewer, discovered attack, back-rank mate, missed mate, trapped piece, removed defender.
2. English and Dutch templates giving consequence, reason and memorable rule.
3. Per-pattern skill scores and a daily plan weighted to weak patterns.
4. Achievements for learning, not just for streaks.

**Done when:** each detector has positive and near-miss tests. Measure precision against Lichess theme tags and disable any detector below 90%.

**Result:** nine patterns, each at least 97% right on 30,000 random Lichess puzzles that were not used for tuning. That is agreement with Lichess tags on puzzles; accuracy on ordinary games has not been measured.

### M6. Quality and art
1. Finish Dutch, TalkBack labels, large text, contrast, small screens and tablets.
2. Icon and badges from the existing SVG direction; decorative renders scripted in Blender 5.3. Chessground's `cburnett` pieces are the default, subject to a licence check.
3. Remove unused piece sets and engine flavours where the packages allow it.
4. JSON backup and restore, licences screen, privacy text.

**Done when:** accessibility and screenshot tests pass, every asset is in the register, and the arm64 download is under 40 MB.

**Result:** every screen passes label, touch-target and contrast checks on four screen sizes, and fits with double-size text. The arm64 APK is 24.8 MB. The pictures and the achievement shield are modelled and rendered by a Blender script (`art/render_art.py`).

### M7. Release
1. Signed app bundle built by a tagged CI run.
2. Store listing in English and Dutch, screenshots captured from the real app, privacy policy, Data Safety and content-rating answers for you to submit.
3. Internal test, then closed test, then production.

**Done when:** the Play build installs offline, has no unexpected permissions, and its exact source is public.

**Status:** the store texts, screenshots, privacy policy and signed-build workflow are ready. Sharing a game, analysis, resuming, backup and restore were tried in the release build on an emulator in flight mode. The signing key, the Play tests and publishing the source are still open; see [the Google Play guide](../GooglePlay/README.md).

### Added after M7
- **Calculate ahead:** puzzles of 2, 3 or 4 moves, entered while the pieces stay where they are. Seeing the pieces counts as help. The results join the normal reviews, but do not change the training rating.
- **Memory aids:** an image to remember for each of the 20 patterns, and a quiz that shows moves and asks for the pattern.
- **Traps:** four lessons. `tool/content/verify_lessons.dart` checks with Stockfish that setting the trap costs nothing when the opponent sees it.
- **Title matches:** all 143 games of the 11 world title matches from 2016 to 2026, open and women's. Every game can be replayed with White's winning chances, and Stockfish picked the moments where the player should find the move. The two women's knockout tournaments of 2017 and 2018 are not included. Results are saved as attempts: they count as practice, but do not return as reviews or change the training rating.
- **Notation course:** seven short levels to read and write moves, with a memory picture for every sign. Exercises use positions from the title matches; the last level plays Morphy's opera game from its notation. The best number of stars is saved as an attempt. Replayed games also show each move in words.
- **Stronger opponents:** the first levels were too easy, so the old levels 3, 5, 6 and 7 became 1 to 4, and level 8 is now Stockfish without a limit. In matches of 16 to 24 games between neighbours, at 0.1 second a move, each level scored 75–100% against the one below.
- **Woodpecker training:** a fixed set of 50, 100 or 200 mixed puzzles, solved in 5 to 7 rounds that each take about half the days of the one before. The first wrong move counts as missed. Every round shows the score and the seconds per puzzle. Results are saved as attempts, but do not count for the daily goal, the reviews or the training rating.
- **Harder puzzles:** 2,480 puzzles rated 1800 to 2400, 62 for each topic and band, checked with more engine time. The first 4,958 puzzles did not change, so saved progress stays valid. Woodpecker training has two more difficulties, and the training rating can rise to 2600.
- **Train section:** six picture tiles instead of one long list. Lessons, puzzle topics and calculation each have their own page.
- **Tour:** seven pages that show what the app can do, with a first mate in one to try. It is offered once on the home screen and stays in the menu.
- **Training plan:** four weeks, for the goal, days and minutes that the player chooses. The player sees the first week before deciding. After ten exercises the real results count instead of the player's own guess of their level. Each session is chosen on its own day, with the weakest patterns most often, and steps are ticked off from saved results. A missed day skips nothing. There are no reminders outside the app: those would need a permission to send notifications.

### 3D expansion

The [expansion package](NewFeatures/Chess3D_Expansion_Package) describes the whole idea. Its roadmap, and where it stands:

| Part | Status |
|---|---|
| 1. Choose a renderer | Done: `flutter_scene`, because it draws inside Flutter and needs no other engine |
| 2. Basic 3D board | Done. The normal board stays the default |
| 3. Movement and captures | Done: off, fast, normal, and a film mode in which the camera comes closer to a capture. A tap skips the movement |
| 4. Sound and music | Done: ten effects, the sound of ten places, and sixteen pieces of music in eight moods |
| 5. Winter board, Viking and robot armies | Done |
| 6. Theme browser | Done: a picture of every board and army, and a different army for each side |
| 7. More environments and armies | Done: ten places besides the classic board, and thirteen armies besides the classic pieces |
| 8. 3D in training and replays | Done, with a switch of its own. Solving without seeing the pieces move and the notation course keep the flat board |
| 9. Speed and battery on real phones | Open: only an emulator was used so far |

- The 3D board receives positions and returns the move the player taps. Rules, saving and undo stay in the code that the normal board uses.
- When a phone cannot draw in 3D, the normal board returns. If the app stops while the 3D board starts, the next start uses the normal board.
- TalkBack reads the same squares on both boards. When the phone removes animations, pieces move at once.
- Each of the eleven boards is a small world of its own with water, plants, animals and things in the air (`world.dart`, `art/nature.py`, `art/places.py`). `looks.json` holds the colours, the light and the paths. The shaders in `assets/board3d/shaders` do the moving, so that a frame costs little.
- Nothing around the board may come between the player and the board. Models, animals and flakes stay below a slope that starts at the edge of the board (`sightLimit`), and a test checks the animals.
- The world moves at 20 pictures a second. It stops when nobody touches the board for three minutes, when the board is out of sight, when the phone asks for less movement, or with the switch "Living worlds". Then the board is only drawn again when something changes, and uses no processor time.
- The time of day is a choice of the player, or follows the clock. It changes the sun, the sky and the lamps (`daylight.dart`).
- Worlds are not locked behind results: every board stays free to choose.
- The package asks for an African court. That became a court of the stars that belongs to no real people, because one army cannot stand for a continent. The armies of the two world wars carry no emblems, and nobody bleeds.
- Moves can be heard from the start. Music and surroundings wait until the player chooses them. Music does not start by itself while another app is playing, pauses for calls, and everything stops when the app is out of sight.
- The music was checked by its loudness, its spectrum and the seams of its loops. Nobody has judged it by ear yet.

### Order

M0 comes first. M1 and M3 can then proceed independently. M2 needs M1; M4 needs M2 and M3; M5 needs M4. M6 and M7 finish the work.

## 5. What runs without you

| Automated by me | Needs you |
|---|---|
| Code, tests, content pipeline, lessons | Approving each milestone's pull request |
| Emulator tests and screenshots | Allowing test installs on your Pixel |
| Dutch translation | A read-through for natural Dutch (about 30 minutes) |
| Icon, badges and art candidates | Choosing the icon |
| CI, signing configuration, release build | Creating and backing up the signing key and its passwords |
| Listing text, policy text, form answers | Play account, identity checks, declarations, final submit |
| Tester instructions and feedback triage | Recruiting testers |

**Permissions to grant once:** committing and pushing milestone branches, and downloading the Lichess puzzle file (311 MB, database.lichess.org), a desktop Stockfish build (official GitHub release) and GitHub CLI.

I will otherwise use the defaults above. I will stop only for spending, legal terms, public exposure, irreversible steps, or a change to the 1.0 scope.

## 6. Time

- **My work:** about 4–8 hours of running time across M0–M7. Most of it is builds, emulator runs and engine checks, so this is a rough estimate; a clean release build alone took 3.5 minutes. Fixes after your reviews are extra.
- **Google Play:** if your personal developer account was created after 13 November 2023, Google requires at least 12 testers opted in for 14 consecutive days before production access. Its review then usually takes up to 7 days. **This is the longest item, so start the account and tester list during M0.**

## 7. Main risks

| Risk | Response |
|---|---|
| Stockfish unstable on some phones | Prove it first in M0; fallback package behind the same interface |
| Explanations sound confident but are wrong | Tested detectors with a precision threshold; silence when unsure |
| Analysis drains the battery | Fixed limits, foreground only, cancel and resume; measure on the Pixel |
| GPL obligations missed | Make the repository public before the **first tester** gets a build, not at launch |
| Asset licences | At least one bundled chessground piece set has its own restrictive licence; ship only reviewed sets |
| Flutter's Material library is moving to `material_ui` | Settled in M0: the app uses `material_ui`, as do go_router and the current Flutter template |

## 8. Sources

- [Play testing requirement](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en)
- [Play target API levels](https://support.google.com/googleplay/android-developer/answer/11926878?hl=en) and [16 KB pages](https://developer.android.com/guide/practices/page-sizes)
- [Lichess database and licence](https://database.lichess.org/)
- [dartchess](https://pub.dev/packages/dartchess), [chessground](https://pub.dev/packages/chessground), [multistockfish](https://pub.dev/packages/multistockfish)
