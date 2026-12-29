# Bundled content

| File | Origin |
|---|---|
| `tool/content/puzzles.csv` | Selected from the [Lichess puzzle database](https://database.lichess.org/#puzzles), CC0 |
| `plan/Trainer/chess-calculation-trainer/lessons/*.json` | The 10,000 lessons of the calculation trainer |
| `assets/content/catalogue.db`, `manifest.json` | Built from `puzzles.csv` and those lessons |
| `assets/content/lessons.json` | Written for Blunder Guard, GPL-3.0 |
| `tool/content/champions/*.pgn` | World title matches from [Lichess](https://lichess.org/page/world-championships), CC BY-SA 4.0, without comments |
| `tool/content/champions/matches.json` | Stories and notes written for Blunder Guard |
| `assets/content/champions.json` | Built from both, CC BY-SA 4.0 |
| `tool/content/tablebase.json` | Lichess tablebase answers that prove the endgame lessons |

The current selection comes from the database dated 1 December 2026
(SHA-256 `5ca83388981ff2f480ebc2e18f532bef820ec89312ec0583cd5c19a9d52ef12a`).
It was checked with Stockfish 19.

## Rebuild the puzzles

You need `lichess_db_puzzle.csv.zst`, a desktop Stockfish, and Python with the
`zstandard` package.

```sh
python tool/content/select_candidates.py lichess_db_puzzle.csv.zst candidates.csv
dart run tool/content/verify_puzzles.dart <stockfish> candidates.csv tool/content/puzzles.csv
dart run tool/content/build_catalogue.dart
```

A puzzle is kept only if it is legal, any claimed mate is mate, and Stockfish
finds each solution move clearly better than every alternative.

Puzzles that are already in `puzzles.csv` stay as they are, so that players keep
their progress. Delete that file first to check everything again.

## The calculation trainer

`build_catalogue.dart` also packs the lessons of the calculation trainer.
`test/content/trainer_test.dart` checks each of them with the rules of the app:
lines, mates, checks, loose pieces and routes. The Dutch texts come from
`lib/domain/trainer_text.dart`; the same test fails for a sentence that it does
not know. Keep the ids of the lessons, because the progress of players uses them.

## Rebuild the title matches

```sh
dart run tool/content/build_champions.dart <stockfish>
```

Stockfish evaluates every position and picks the key moments: those where one
or two moves are clearly better than the rest. That takes about half an hour,
but evaluated games are kept in `build/champions/`, so changing a text is quick.

To add a match, save its PGN in `tool/content/champions/`, describe it in
`matches.json`, and add its result to `test/content/champions_test.dart`.

## Check the lessons

After changing `lessons.json`:

```sh
dart run tool/content/verify_lessons.dart <stockfish>
```

This needs an internet connection for the tablebase. `flutter test` then
compares the lessons with the recorded answers, without a connection.
