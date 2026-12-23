# BlunderGuard product and engineering specification

## Goal
Reduce repeated middlegame and endgame blunders through short, explainable practice. Target: casual and intermediate players. Offline first; no account required. English first, Dutch next.

## User journey
Home → daily queue → attempt → feedback → recall schedule → progress. Train by topic; replay errors from imported games once review is implemented. No timed pressure by default.

## Curriculum
1. Threat awareness: checks, captures, threats, loose pieces.
2. Middlegame: forks, pins, defenders, candidate moves, king safety, pawn structure.
3. Endgame: basic mates, opposition, passed pawns, rook activity, Lucena and Philidor.
4. Review: explain the opponent's strongest reply and ask the player to retry.

## C.A.R.E. habit
Checks: look for checks. Attacks: identify attacked pieces. Replies: consider the opponent's best reply. Evaluate: compare the resulting position. Show reminders before moves, then fade them as recall improves.

## Memory model
Starter uses 1, 3, 7, 14, 30 day intervals for consecutive unaided successes; assisted or failed attempts reset to one day. Production: record every attempt, distinguish hints from errors, avoid counting immediate repeats as spaced mastery, track per-pattern recall and transfer to new positions.

## Architecture
Flutter UI → training controller → rules adapter / puzzle catalogue / review scheduler → local storage. Starter uses chess Dart package and SharedPreferences for small progress records. Production: Riverpod, Drift, Stockfish adapter and PGN import. Keep engine work off the UI thread; cancel analysis on navigation. No network or AI needed for starter.

## Production data model
Puzzle(id, fen, solution UCI list, tags, difficulty, source, license); Attempt(id, puzzleId, timestamp, correct, hints, duration); Review(puzzleId, dueAt, interval, streak); Game(id, pgn, playedAt); Mistake(gameId, ply, bestMove, category, explanation); Skill(tag, evidenceCount, score). Use migrations and transactional writes.

## Coaching
Engine evaluates candidate lines; a deterministic pattern detector identifies a supported reason; templates explain the consequence and a memorable rule. Never invent a reason from a score alone. Show alternatives when multiple moves solve a puzzle. Stockfish evaluation is not a teaching explanation.

## Delivery milestones
M1: runnable board, curated puzzles, local reviews (included starter). M2: legal destination highlighting, more validated puzzles, Dutch, accessibility. M3: Stockfish integration, engine strength and battery limits, PGN import and review. M4: adaptive daily plan, pattern explanations, achievements. M5: device testing and release.

## Acceptance tests
- Validate each FEN and solution with a rules engine; verify checkmate where claimed.
- Reject illegal moves; allow alternative winning solutions in production.
- Persist progress across restarts; test corrupted storage and clock changes.
- Hints and retries must not count as unaided success.
- Test small screens, large text, TalkBack, dark contrast and offline use.
- Verify engine output, cancellation, licensing and Android ABI support before release.

## Risks and scope
Starter has two authored mate-in-one targets, not a complete trainer. Other legal mates may be rejected by the target matcher. No Stockfish, full game play, automatic blunder analysis, Dutch or PGN import yet. Screens are design concepts, not screenshots. Flutter SDK was unavailable here; build and tests require local verification.

## References
https://docs.flutter.dev/get-started/install
https://pub.dev/packages/chess
https://pub.dev/packages/shared_preferences
https://stockfishchess.org/
https://database.lichess.org/#puzzles
https://docs.flutter.dev/ui/accessibility-and-internationalization/internationalization
