# Calculation Trainer: spec

Add a trainer to the existing chess game that teaches the player to calculate moves in their head. It starts with seeing the board and ends with solving multi-move lines on a frozen board. This spec covers logic only. Reuse the game's current boards, pieces and screens.

The lessons are ready-made: **10,000 lessons** in `lessons/`. Do not write or generate lessons in the app; load them.

## 1. Rules that shape everything

1. **The board stays frozen while the player thinks.** Moves appear on the board only in the replay after the answer.
2. **Visual help fades.** Early lessons show colours and trails. Later lessons show nothing.
3. **Every answer gets a reason.** Show why the good move works and, where the lesson has one, why the tempting move fails.
4. **Accuracy before speed.** Timers exist only in stage 6.
5. **Short sessions.** The default session is 10 lessons, about 10 to 15 minutes.

## 2. Stages

| # | Stage | Skill | Lessons | Types |
|---|---|---|---|---|
| 1 | crawl | See the board without looking | 2,000 | square-colour (64), same-colour (186), knight-jumps (64), slide-path (350), knight-route (700), track-pieces (636) |
| 2 | walk | See one move: checks, loose pieces, mate in 1 | 2,500 | mate-in-1 (1000), loose-pieces (500), free-piece (450), find-checks (550) |
| 3 | run | I go, they reply, I go | 1,365 | two-moves (1365) |
| 4 | long-walk | One line of 3 to 4 own moves | 835 | long-line (835) |
| 5 | long-run | Compare a good, an okay and a bad move | 1,000 | compare (1000) |
| 6 | run-faster | New positions against the clock | 1,300 | timed-tactic (500), loose-pieces (150), find-checks (300), track-pieces (350) |
| 7 | endgames | Play it out and win, or hold the draw | 1,000 | two-rooks (150), king-queen (150), king-rook (200), rule-of-square (120), king-pawn-win (180), king-pawn-hold (50), lucena (90), philidor (60) |

Lessons inside each file are sorted from easy to hard. `difficulty` (1 to 10) is an estimate relative to that stage, not a chess rating.

## 3. What the chess code must provide

First check whether the game already has these functions without any UI code in them. Add only what is missing.

- Load a position from FEN and write it back
- List legal moves
- Apply and undo a move, including castling, en passant and promotion
- Detect check, checkmate, stalemate, the 50-move rule, repetition and insufficient material
- Convert moves between UCI (`e2e4`, `e7e8q`) and display notation (`e4`, `e8=Q`)

**Test:** counting all positions from the start (perft) must give 20, 400, 8,902 and 197,281 for depths 1 to 4. From `r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1` it must give 48, 2,039 and 97,862 for depths 1 to 3. The second position tests castling, en passant and pins.

## 4. Lesson format

`lessons/index.json` lists the files and counts. Each file is a JSON array. Fields that do not apply are left out.

| Field | Meaning |
|---|---|
| `id` | Stable unique id. Save progress against this. |
| `stage`, `type`, `difficulty` | See section 2 |
| `aid` | Visual help: `trails+ghosts`, `ghosts`, `text` or `none` |
| `fen` | Start position. Missing for square-colour lessons, which show no board. |
| `side` | Who the player plays, `white` or `black`. Turn the board to that side. |
| `prompt`, `hint` | Text to show. The hint is shown only on request. |
| `answer` | How to check the answer, see section 5 |
| `choices` | Buttons to show for `choice` answers |
| `candidates` | Good, okay and bad moves, each with `move`, `san`, `colour`, `line`, `because` |
| `explanation` | Reason, for lessons without candidates |
| `picture` | The line told as a strange little story |
| `hiddenMoves`, `finalFen` | Track-pieces only: the moves in the prompt and where they lead |
| `timeLimitSec` | Stage 6 only |
| `tags` | Themes such as `fork`, `sacrifice`, `back-rank`, `quiet-move` |
| `verified` | Endgames only: `tablebase` or `engine` |

In `line`, move numbers count from the player's first move. The player's move always comes first, also when they play Black.

Example:

```json
{
  "id": "S5-0689",
  "stage": "long-run",
  "difficulty": 7,
  "aid": "text",
  "type": "compare",
  "fen": "8/8/3P4/1p2R2P/1k4b1/3r2P1/1K6/8 w - - 3 53",
  "side": "white",
  "prompt": "White to move. Three candidates are shown. Which one is best, and what is the opponent's best answer to each?",
  "answer": {
    "mode": "choice",
    "accept": [
      "e5e4"
    ]
  },
  "candidates": [
    {
      "move": "e5e4",
      "san": "Re4+",
      "colour": "green",
      "line": "1.Re4+ Kc5 2.Rxg4",
      "because": "Re4+: the engine's best defence is Kc5 (out of 3 legal replies). Rxg4 collects the prize. After 1.Re4+ Kc5 2.Rxg4 Rxd6 3.Kc3 you have won 2 points."
    },
    {
      "move": "h5h6",
      "san": "h6",
      "colour": "yellow",
      "line": "1.h6 Rd2+ 2.Kb1 Rxd6",
      "because": "Not a blunder, but it misses the win of 2 points. You are slightly worse after Rd2+."
    },
    {
      "move": "e5b5",
      "san": "Rxb5+",
      "colour": "red",
      "line": "1.Rxb5+ Kxb5",
      "because": "The reply Kxb5 punishes it. After 1.Rxb5+ Kxb5 you have lost 4 points."
    }
  ],
  "hint": "Start with checks.",
  "picture": "Your red train thunders to e4. The egg shakes. Their nervous egg wobbles to c5. Your red train thunders to g4 and squashes the blue skater.",
  "tags": [],
  "choices": [
    "e5e4",
    "e5b5",
    "h5h6"
  ]
}
```

## 5. Checking answers

| `answer.mode` | The answer is right when |
|---|---|
| `choice` | The chosen button is in `accept` |
| `squares` | The tapped squares equal `accept`, in any order, none missing or extra |
| `moves` | The entered moves equal `accept` (UCI), in any order |
| `route` | The path starts at `from`, ends at `to`, has exactly `hops` hops, and every hop is a legal knight jump. `example` is one of several right routes. |
| `line` | See below |
| `play` | See section 8 |

### Checking a `line`

`answer.uci` alternates: player, opponent, player, and so on. Keep two positions: `shown`, which never changes while solving, and `actual`, which is hidden.

1. The player enters a move. Reject it without penalty if it is illegal in `actual`.
2. **Last player move:** right if it is in `finalAccept`. Several mating moves can be right.
3. **Earlier player moves:** right if it equals the stored move.
4. After a right move, ask: "What will they reply?" If the prediction is legal but differs from the stored reply, do not mark it wrong. Say "Possible, but this time they play ..." and continue.
5. Apply both moves to `actual` and continue.
6. On a wrong move, store its index, stop, and go to the replay.

States: `Ready → PlayerMove → PredictReply → PlayerMove ... → Result → Replay`

## 6. Feedback

After every answer:

1. Show right or wrong.
2. Show the green move with its `because`.
3. Show the yellow and red moves with their `because`, if present. If the player chose one, show that one first.
4. Replay the line on the board, one move per tap. The player can step back and forward.
5. Show `picture` under the replay, as a memory hook.

Colours: green = best, yellow = okay but misses something, red = loses. Always add an icon or word next to the colour, so the meaning does not depend on colour alone.

## 7. Visual help

Fixed characters, always the same:

| Piece | Character | Trail |
|---|---|---|
| Pawn | Candle | Yellow |
| Knight | Green frog | Green slime on the landing square only |
| Bishop | Blue skater | Blue |
| Rook | Red train | Red |
| Queen | Purple dragon | Purple |
| King | Nervous egg | White, shakes in check, cracks at mate |

| `aid` | While solving |
|---|---|
| `trails+ghosts` | Each entered move draws a coloured trail and a see-through copy on the new square |
| `ghosts` | Only the see-through copy |
| `text` | Only the entered moves as text |
| `none` | Nothing, only a count of entered moves |

The real pieces never move while solving, at any aid level. The replay always uses full trails.

## 8. Endgames

For `play` lessons the player plays the position out on a normal, moving board against the computer.

- **Goal `win`:** pass by checkmate. In `king-pawn-win` lessons, pass once the pawn promotes and the new piece cannot be captured at once. In `lucena` lessons, pass when the player promotes and keeps the new queen, or wins the enemy rook without losing their own.
- **Goal `draw`:** pass by stalemate, repetition, the 50-move rule, insufficient material, or after surviving 20 own moves without the pawn promoting.
- **Fail:** the win or draw is lost, for example by stalemate or a lost piece.
- `firstMoves` lists first moves that keep the result. When `firstMovesComplete` is true the list is complete, so any other first move fails at once with the `explanation`. When it is false, do not fail the player for another first move.
- `parMoves` is a target, not a limit. Show "You: 14, best: 11".
- An endgame type counts as learned after 3 wins in a row on different lessons.

**Opponent:** use the game's own computer player if it has one. If not, a small search of 3 to 4 moves deep is enough for the queen, two-rook and rook mates: it should capture free pieces and otherwise keep its king near the centre. The `lucena` and `philidor` lessons need a real engine. Put the opponent behind an interface so it can be replaced, and hide those two types until an engine is available.

**Unlocking:** `two-rooks` and `king-queen` open with stage 2, `king-rook` and `rule-of-square` with stage 3, `king-pawn-win` and `king-pawn-hold` with stage 4, `lucena` and `philidor` with stage 5.

## 9. Progress

Save per attempt: lesson id, date, right or wrong, index of the first wrong move, seconds used, hint used.

- **Next stage:** opens after at least 8 of 10 right on two different days in a row that the player trained.
- **Difficulty inside a stage:** start at 1. Go up one after 8 of the last 10 right, down one after fewer than 5 of the last 10.
- **Hint used:** the lesson counts as half right.
- **Review:** a missed lesson returns after 1, 3, 7 and 21 days. A miss during review restarts at 1 day. Ordinary mistakes never close a stage again.
- **Never repeat** a lesson outside review until its type and difficulty run out.

A session of 10 lessons:

| Part | Lessons |
|---|---|
| Review that is due | up to 3 |
| Warm-up from an earlier stage | 2 |
| Current stage, mixing its types | 4 or more, fills the rest |
| Endgame | 1 |

If a part has too few lessons, fill it from the current stage. The player does not need to finish all 10,000 lessons. The size is there so positions stay new.

## 10. Build order

Each step is small and ends in something that works. Do not start a step before the previous one passes.

1. **Chess rules:** the perft numbers in section 3 match.
2. **Load lessons:** all files load, the total is 10,000, every FEN loads and every `answer.uci` line is legal.
3. **Simple answers:** `choice`, `squares`, `moves` and `route` work. Stage 1 is playable.
4. **Frozen board:** `line` works for mate in 1, then for longer lines, with replay.
5. **Feedback:** green, yellow and red reasons, and the picture text.
6. **Progress:** saving, unlocking, difficulty and review.
7. **Visual help:** trails and ghosts at all four aid levels.
8. **Endgames:** tablebase types first. Add `lucena` and `philidor` when an engine is connected.
9. **Timers:** stage 6.

## 11. Tests to write

- A legal but different predicted reply is not a mistake.
- Every move in `finalAccept` is accepted, not only the stored one.
- An illegal move gives no penalty and does not change `actual`.
- `shown` is identical before and after solving.
- Another shortest frog route than `example` is accepted.
- One missing or one extra square is wrong.
- Promotion asks for a piece, and `e7e8q` differs from `e7e8n`.
- Black lessons turn the board.
- Stage unlock needs two separate training days.

## 12. How the lessons were checked

- All positions, moves and mating moves were replayed with the python-chess rules library. Run `python validate_lessons.py lessons` to repeat this.
- **Mate in 1 and 2:** every possibility was searched. All mates in 1 are listed, and in mate in 2 the first move is proven to be the only one.
- **Mate in 3 and 4, and winning material:** checked twice with Stockfish 16, the second time deeper. Very reliable, but not a mathematical proof.
- **Endgames with 3 or 4 pieces:** checked with Syzygy tablebases, which are exact.
- **`lucena` and `philidor`:** checked with Stockfish only.
- The tactical positions come from computer-played games, so some look odd compared with human games.
- The explanations are built from the checked lines with fixed sentences. They are correct but plain.

Add a "Report this lesson" button that stores the lesson id, so odd ones can be removed.

## 13. Not in this version

Online play, accounts, leaderboards, an in-app lesson editor, and changes to the current board and piece design.

## 14. Ten example lessons

One from each step of the path, straight from the files.

### 1. square-colour (`S1-0021`)

**Ask:** Eyes closed. Is e3 light or dark?

**Hint:** a1 is dark. Each single step sideways or up flips the colour.

**Answer:** dark

**Why:** e3 is dark: from a1 you take 6 single steps, an even number.

### 2. knight-route (`S1-0670`)

Position: `8/8/8/8/8/8/2N5/8 w - - 0 1`

**Ask:** The frog sits on c2. Take it to e2 in as few hops as possible. Name every landing square.

**Hint:** It takes 2 hops. Work backwards from e2.

**Answer:** 2 hops, for example c2 → d4 → e2

**Why:** 2 hops, for example c2 → d4 → e2. Any other 2-hop route is also right.

### 3. track-pieces (`S1-0970`)

Position: `8/5K2/5R2/8/7k/5B2/1r6/8 w - - 0 1`

**Ask:** The board stays frozen. In your head, play 1.Rd6. On which squares do White's men (pieces, pawns and king) stand now?

**Hint:** Move one ghost at a time. Say the new square out loud.

**Answer:** d6, f3, f7

**Why:** White stands on d6, f3, f7.

### 4. find-checks (`S2-0586`)

Position: `8/R6p/3k4/5r1P/8/4Kp2/8/8 w - - 15 64`

**Ask:** White to move. Find every check. There are 2.

**Hint:** Go piece by piece: which piece can touch the egg?

**Answer:** Rd7+, Ra6+

**Why:** The checks are Rd7+, Ra6+.

### 5. mate-in-1 (`S2-0059`)

Position: `8/5p2/1p6/1k6/2R5/Qp3PK1/8/8 w - - 0 53`

**Ask:** White to move. Find mate in 1.

**Hint:** Start with checks.

**Answer:** 1.Qa4#

- **Green, Qa4#:** Qa4# is checkmate.
- **Red, Qa5+:** The reply bxa5 punishes it. After 1.Qa5+ bxa5 you have lost 9 points.

**Picture:** Your purple dragon swoops to a4. The egg cracks!

### 6. free-piece (`S2-0483`)

Position: `8/8/8/3k4/p7/P1R5/P4K2/2q5 w - - 2 58`

**Ask:** White to move. One capture wins material safely. Which one?

**Hint:** Look at captures.

**Answer:** 1.Rxc1

- **Green, Rxc1:** Rxc1 collects the prize. After 1.Rxc1 you have won 9 points.
- **Red, Rc5+:** The reply Qxc5+ punishes it. After 1.Rc5+ Qxc5+ 2.Ke1 Qxa3 you have lost 6 points.

**Picture:** Your red train thunders to c1 and squashes the purple dragon.

### 7. two-moves (`S3-0013`)

Position: `1k6/7R/2P5/1b1P1K2/8/1r6/8/8 b - - 0 61`

**Ask:** Black to move. Win material in 2 moves. Enter the whole line before the board moves.

**Hint:** Start with checks.

**Answer:** 1.Bd3+ Kf6 2.Bxh7

- **Green, Bd3+:** Bd3+: the engine's best defence is Kf6 (out of 6 legal replies). Bxh7 collects the prize. After 1.Bd3+ Kf6 2.Bxh7 you have won 5 points.
- **Red, Rc3:** The reply Rb7+ punishes it. After 1.Rc3 Rb7+ 2.Ka8 Rxb5 you have lost 3 points.

**Picture:** Your blue skater glides to d3. The egg shakes. Their nervous egg wobbles to f6. Your blue skater glides to h7 and squashes the red train.

### 8. long-line (`S4-0001`)

Position: `8/8/8/6r1/1R2p3/4k2K/5p2/8 b - - 1 63`

**Ask:** Black to move. Find mate in 3. Enter the whole line before the board moves.

**Hint:** Start with checks.

**Answer:** 1.f1=Q+ Kh4 2.Qf4+ Kh3 3.Qg3#

- **Green, f1=Q+:** f1=Q+: the engine's best defence is Kh4 (out of 2 legal replies). Qf4+: Kh3 is the only legal reply. Qg3# is checkmate.
- **Red, Rg2:** The reply Kxg2 punishes it. After 1.Rg2 Kxg2 you have lost 5 points.

**Picture:** Your candle steps to f1 and turns into a purple dragon. The egg shakes. Their nervous egg wobbles to h4. Your purple dragon swoops to f4. The egg shakes. Their nervous egg wobbles to h3. Your purple dragon swoops to g3. The egg cracks!

### 9. compare (`S5-0689`)

Position: `8/8/3P4/1p2R2P/1k4b1/3r2P1/1K6/8 w - - 3 53`

**Ask:** White to move. Three candidates are shown. Which one is best, and what is the opponent's best answer to each?

**Hint:** Start with checks.

- **Green, Re4+:** Re4+: the engine's best defence is Kc5 (out of 3 legal replies). Rxg4 collects the prize. After 1.Re4+ Kc5 2.Rxg4 Rxd6 3.Kc3 you have won 2 points.
- **Yellow, h6:** Not a blunder, but it misses the win of 2 points. You are slightly worse after Rd2+.
- **Red, Rxb5+:** The reply Kxb5 punishes it. After 1.Rxb5+ Kxb5 you have lost 4 points.

**Picture:** Your red train thunders to e4. The egg shakes. Their nervous egg wobbles to c5. Your red train thunders to g4 and squashes the blue skater.

### 10. king-rook (`E-0311`)

Position: `8/8/3R4/8/8/8/8/3K1k2 w - - 0 1`

**Ask:** Checkmate with king and rook.

**Hint:** Make the box smaller. When you cannot, bring your king closer.

**Answer:** 1.Rd2 Kg1 2.Ke1 Kh1 3.Kf2 Kh2 4.Rd3 Kh1 5.Rh3#

**Why:** Best play mates in 5. A good first move is Rd2. Aim for a win, then try to get close to 5 moves.

**Picture:** Your red train thunders to d2. Their nervous egg wobbles to g1. Your nervous egg wobbles to e1. Their nervous egg wobbles to h1. Your nervous egg wobbles to f2.

