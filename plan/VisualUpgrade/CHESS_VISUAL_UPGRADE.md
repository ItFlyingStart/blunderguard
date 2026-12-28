# Chess visual upgrade

Work package for Claude Code. Put this file in the root of the chess app repo.

## How to use this (for the developer)

Run one step per session. Start each session with:

> Read CHESS_VISUAL_UPGRADE.md and do step N only. Stop when its "Done when" list is met and show me the result.

After each step: look at it on a real phone, commit, then start the next one.
Steps 0 to 3 give the biggest improvement. Everything after that can wait.

| Step | What | Depends on |
|---|---|---|
| 0 | Explore the code, take "before" pictures | - |
| 1 | Build the silhouette test | 0 |
| 2 | Fix one set: Court of the stars | 1 |
| 3 | Fix contrast on the boards | 0 |
| 4 | Fix crowding and camera | 2 |
| 5 | Fix the picker previews | 0 |
| 6 | Roll out to the other sets | 2, 4 |
| 7 | Make look-alike themes distinct | 6 |
| 8 | Final check | all |

---

## Rules for Claude Code (every step)

1. Do only the requested step. List other ideas at the end; do not build them.
2. This file was written from screenshots, without seeing the code. If it disagrees with the code, trust the code and say so.
3. Follow the project's existing architecture, naming and rendering approach. Add no new dependency without asking.
4. Do not change chess rules, the opponent, training, review or progress features.
5. Keep existing theme and piece-set IDs, so users' saved choices still work.
6. Keep the team colours: cream and gold for White, navy and red for Black.
7. Keep any existing asset generator as the source of truth. Change the generator, not its output. If models are hand-made files that you cannot edit properly, stop and explain the options.
8. Numbers marked (start value) are starting points. Tune them by looking at renders, and report the final value.
9. Run the existing tests and static analysis before saying a step is done.
10. Never claim something looks right without rendering it and looking at the picture. If you cannot render, say so and tell the developer what to check.

---

## What exists today (from screenshots)

- A 3D board on the Play screen, with zoom buttons, "Change the view" and a "Normal board" button.
- A "Board and pieces" screen with three sections: boards, White pieces, Black pieces. White and Black can use different sets.
- Boards seen: Classic, Cherry blossom garden, Tropical beach, Golden forest, Winter kingdom, Ancient desert, Lost temple, Volcanic realm, plus two more (sky islands and underwater).
- Piece sets seen: Classic, Middle Ages, Vikings, Imperial China, Ancient Greece, Ancient Rome, The Andes, Heavenly court, Court of the stars, Robots, Transforming mechs, First World War, Second World War, Animals.

**Keep:** the variety of boards, matching board frames, the shared team colours, and the standout pieces (centaur knight, llama knight, biplane queen, lion king).

**Problems:**

1. Many kings, queens and bishops share one robe shape and differ only at the head.
2. Pawns and their spears cover the back row.
3. Cream pieces fade into pale squares, worst on Volcanic realm, also on Classic and Golden forest.
4. Piece previews look hazy compared with the game, and show both colours in each section.
5. Robots and Transforming mechs look nearly the same. The world war kings still wear robes.

---

## Step 0: Explore and take "before" pictures

Change no app behaviour in this step.

1. Find and summarise in `docs/visual-upgrade/NOTES.md`:
   - the 3D engine or renderer, and how the scene is lit
   - where piece models come from (generated in code, a script, or model files)
   - where board colours, themes and camera positions are defined
   - how the picker preview images are made
   - the commands to run, test and render the app
2. Find or build the smallest developer-only way to render a chosen board and two piece sets from the normal game camera to a PNG. Keep it out of the release build.
3. Save "before" pictures in `docs/visual-upgrade/before/`:
   - every piece set in the starting position on Winter kingdom
   - every board with the Classic pieces
   - the picker screen

**Done when**

- [ ] NOTES.md answers every point above
- [ ] One documented command makes the pictures
- [ ] "Before" pictures are saved
- [ ] You have listed anything in this plan that does not fit the code

---

## Step 1: Build the silhouette test

Idea: recognise a piece by its shadow. If two shadows nearly match, players will mix the pieces up.

1. For one set, render king, queen, bishop, knight, rook and pawn as solid black shapes on white. Use the game camera angle, the same scale for all, and line them up at the base.
2. Compare each pair by overlap: shared black area divided by total black area of both. 1.0 means identical.
3. Output a contact sheet with the six shapes at large size and at real on-phone size, plus a table of overlap scores.
4. Run it for all sets and rank them from most to least confusing.

Use the Classic set as the reference, because players already know those shapes. The target for other sets: no pair overlaps more than Classic's most similar pair.

The score is a warning light, not a judge. Always look at the contact sheet too.

**Done when**

- [ ] One command produces the sheet and table for any set
- [ ] A test proves that identical shapes score 1.0 and separate shapes score 0
- [ ] The ranking of all sets is saved in `docs/visual-upgrade/`

---

## Step 2: Fix one set (Court of the stars)

This set becomes the template for the others.

Height is measured without hand-held items. All heights are start values.

| Piece | Height | Body shape | Main clue |
|---|---|---|---|
| King | 1.00 | Broad and square, wide shoulders, cape | Large sun crown, tallest piece |
| Queen | 0.90 | Narrow waist, wide skirt | Large crescent moon, readable from the front |
| Bishop | 0.78 | Slim, no skirt flare | Tall pointed hood |
| Knight | 0.70 | Animal, leaning forward | Long antelope horns |
| Rook | 0.62 | Wide, straight tower | Observatory dome with telescope |
| Pawn | 0.48 | Small and simple | Round helmet |

Rules:

- The difference must be in the body, not only the head.
- Only the king has the broad cape. Only the queen has the wide skirt.
- Make head symbols thick enough to read at phone size.
- Held items stay close to the body and never rise above the piece's own head by much.
- Keep base sizes consistent, and keep every piece inside its square.
- Keep the triangle count close to the current model's.

**Done when**

- [ ] The set meets the Step 1 target, or you explain which pair does not and why
- [ ] All six pieces can be named from the phone-size black shapes
- [ ] Before and after pictures are saved side by side
- [ ] Both colours are checked
- [ ] The developer approves the look before Step 6 starts

---

## Step 3: Fix contrast on the boards

Change the board squares first. Change piece colours only if that is not enough, because pieces are shared by every board.

1. Measure rendered colours, after lighting, for the piece body and the square under it. Check cream pieces on light squares and navy pieces on dark squares.
2. Make light squares slightly darker or more tinted where cream pieces fade. Start with Volcanic realm, then Classic and Golden forest, then the rest.
3. Check Volcanic realm for over-bright lighting: its white pieces lose all their shading. Lower the light if so.
4. If a board still fails, add a thin dark rim or a stronger contact shadow, on all sets alike.

Targets (start values), using the WCAG contrast ratio on average rendered colours:

- piece against its square: at least 1.5 to 1
- light square against dark square: at least 1.8 to 1

Each board must keep its mood. If hitting a number makes a board ugly, stop and show the options.

**Done when**

- [ ] A before and after table covers every board
- [ ] White pieces on every board show visible shading
- [ ] Selected-square, legal-move, last-move and check highlights still stand out on every board

---

## Step 4: Fix crowding and camera

1. Make pawns about 15% smaller (start value), unless Step 2 already did this for the set.
2. Shorten pawn spears to about helmet height, or hold them closer to the body.
3. Raise the default camera by about 8 degrees (start value), so the back row shows above the pawns.
4. Frame the board so all 64 squares and the coordinates fit on narrow and wide phones.
5. If "Change the view" does not already offer a near-top-down view, add one.
6. If pinch-to-zoom does not exist, add it. Keep the zoom buttons for accessibility.

**Done when**

- [ ] In the starting position, every back-row piece shows its head and upper body
- [ ] Tapping still selects the correct square in every view and zoom level, including the far corners
- [ ] It works when playing as Black
- [ ] Checked on a small phone size and a large one

---

## Step 5: Fix the picker previews

1. White section: show only white pieces. Black section: show only black pieces.
2. Show king, queen and knight, in the same order and pose for every set.
3. Use the same lighting and colour handling as the game. Find the cause of the haze (for example fog, exposure, transparency or colour space) and fix that, rather than boosting saturation afterwards.
4. Use a neutral background that both cream and navy stand out against.
5. Make the previews with a repeatable command, so they update when models change.

**Done when**

- [ ] A preview and an in-game picture of the same piece match in colour
- [ ] Each section shows one colour only
- [ ] The list still scrolls smoothly and app size has not grown noticeably (report the numbers)

---

## Step 6: Roll out to the other sets

Do at most two sets per session, starting with the most confusing in the Step 1 ranking. Skip Classic.
Leave Robots, Transforming mechs and both world war sets for Step 7.

For each set:

1. Apply the heights and body rules from Step 2.
2. Keep the set's best idea and make it bigger, such as the centaur, llama or lion.
3. Run the silhouette test, save before and after pictures, update the preview.

**Done when (per set)**

- [ ] It meets the Step 1 target or the exception is explained
- [ ] It looks right next to a different set, because players can mix them
- [ ] Its preview is updated

---

## Step 7: Make look-alike themes distinct

**Robots:** friendly, rounded, retro. Domes, antennas, single wheels, big round eyes.

**Transforming mechs:** angular vehicles that are partly robot. Each piece shows its vehicle: king as a truck, queen as a jet, bishop as a rocket, knight as a motorbike, rook as a tank, pawn as a small car. Use original designs only. Do not imitate characters, logos or colour schemes from existing films, toys or games.

**First World War and Second World War:** replace the robes with period clothing, such as a long officer's coat and cap for the king. Keep the biplane, the plane and the motorbike. Use fictional, neutral armies: no real flags, party symbols, insignia or recognisable leaders.

**Done when**

- [ ] Robots and Transforming mechs can be told apart from black shapes alone
- [ ] No world war piece uses the robe body
- [ ] All four sets meet the Step 1 target or exceptions are explained

---

## Step 8: Final check

- [ ] Every set tested on Winter kingdom, Classic and Volcanic realm
- [ ] Several mixed pairs tested
- [ ] A full game played, including castling, en passant, promotion, check and undo
- [ ] Promotion uses the correct set for that colour
- [ ] Saved board and piece choices survive an app update
- [ ] Frame rate and memory compared with the version before this work, on a mid-range phone
- [ ] Developer-only tools are not in the release build
- [ ] NOTES.md updated with final numbers and how to add a new set
