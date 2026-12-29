# Visual upgrade: notes

The plan is in [CHESS_VISUAL_UPGRADE.md](../../plan/VisualUpgrade/CHESS_VISUAL_UPGRADE.md). It was written
from pictures; this page says how it fits the code, and what has been done.

## How it works

| Question | Answer |
|---|---|
| Renderer | `flutter_scene`, inside Flutter. `lib/features/board3d/board_scene.dart` draws the board and the pieces, `world.dart` the surroundings |
| Light | One sun with shadows and light from the sky. `daylight.dart` changes both for each time of day |
| Models of the pieces | Made by Blender scripts: `art/export_board3d.py` the classic pieces, `art/sculpt.py` the others, with simple parts from `art/figures.py`. Never edit the `.glb` files |
| Colours of boards and pieces | `assets/board3d/looks.json`. Cream and navy are in `Army` in `looks.dart` |
| Camera | `board_camera.dart`; the fixed views are `BoardView` in `board3d_settings.dart` |
| Pictures in the picker | `art/render_looks.py`, from the same models and colours |

## Commands

`blender` is Blender 5.3. The pictures of the real board need a device or emulator.

```sh
# One army: the model and its skin (copy them to assets/board3d), its two pictures and its silhouettes
blender -b --factory-startup -P art/sculpt.py -- stars FOLDER
blender -b --factory-startup -P art/render_looks.py -- army_stars_white army_stars_black
blender -b --factory-startup -P art/silhouettes.py -- docs/visual-upgrade/silhouettes stars
# Silhouettes and ranking of every army, and a test of the score
blender -b --factory-startup -P art/silhouettes.py -- docs/visual-upgrade/silhouettes
blender -b --factory-startup -P art/silhouettes.py -- --test
# Pictures of the real board, in build/pictures or the folder in OUT
flutter drive --driver=test_driver/pictures.dart --target=integration_test/pictures.dart -d DEVICE \
  --dart-define=PICTURES=winter:stars:stars,volcano:classic:vikings:night,picker,contrast
flutter analyze && flutter test
```

Without `PICTURES` it photographs every army, every board and the picker. `contrast` measures the
colours after lighting. None of this is in the release app.

## What differs from the plan

- From the game's camera every piece shows its round foot, and that is most of its shadow. With the foot,
  even very different pieces score .9. So the score that counts leaves the foot out, and takes the worse
  of the views from behind and from the front.
- The classic pieces are the most alike of all (.88), so "not worse than Classic" is met by every army.
  It is no useful target. A new army should score at most about .55, and pass a look at the sheet.
- White pieces were not too light for the light squares by day: their own shading makes them darker. The
  weak spots were sunset, black pieces on dark squares at night, and white pieces on the blue boards.
- "Change the view" already had a view from nearly above (74 degrees), and pinching already zoomed.
- The camera did not go up. With smaller pawns the back row can be seen from 54 degrees, and a higher
  camera would hide the surroundings.
- Mechs already had a second shape for while they move: a vehicle. Each now stands as a robot made of that
  same vehicle, so the bishop became a rocket in both shapes.

## Final numbers

| What | Value |
|---|---|
| Pawns of the other armies | 14% smaller; spears end just above the helmet |
| Contrast, 11 boards at 4 times of day | Piece and its own square 1.44 or more (was 1.05); light and dark squares 2.4 or more. All in `contrast.md`; `before/contrast.md` is how it was |

Heights with the king as 1, and the triangles of one side in the start position before and after steps 6 and 7:

| Army | Queen | Bishop | Knight | Rook | Pawn | Triangles before | After |
|---|---|---|---|---|---|---|---|
| andes | 0.82 | 0.84 | 0.73 | 0.55 | 0.43 | 52176 | 45596 |
| animals | 0.89 | 0.78 | 0.67 | 0.64 | 0.45 | 54200 | 48018 |
| china | 0.93 | 0.80 | 0.84 | 0.65 | 0.46 | 46552 | 41776 |
| classic | 0.89 | 0.84 | 0.84 | 0.57 | 0.53 | 64608 | 64608 |
| first | 0.84 | 0.77 | 0.69 | 0.51 | 0.40 | 43336 | 43616 |
| greece | 0.92 | 0.83 | 0.78 | 0.53 | 0.49 | 49972 | 46284 |
| heaven | 0.86 | 0.73 | 0.77 | 0.60 | 0.47 | 53868 | 42396 |
| mechs | 0.90 | 0.80 | 0.79 | 0.58 | 0.41 | 36040 | 27184 |
| medieval | 0.80 | 0.83 | 0.80 | 0.52 | 0.42 | 51084 | 46912 |
| robots | 0.87 | 0.78 | 0.72 | 0.59 | 0.45 | 46300 | 43932 |
| rome | 0.90 | 0.81 | 0.80 | 0.52 | 0.47 | 47848 | 42672 |
| second | 0.86 | 0.82 | 0.71 | 0.67 | 0.44 | 43440 | 41916 |
| stars | 0.92 | 0.77 | 0.74 | 0.67 | 0.47 | 47012 | 43044 |
| vikings | 0.93 | 0.82 | 0.74 | 0.67 | 0.48 | 48740 | 52852 |

Seven of the 88 values for a piece on its square are between 1.44 and 1.5, the target. That is too small
to see, and lighter squares would lose the wood and sand colours.

Pictures are in `before` and `after`, and `stars-before-after.webp` shows the new court next to the old one.

## A new army

Since the redesign every army but the classic one is sculpted; see [the notes of the redesign](../redesign/NOTES.md).
The heights and triangles above are those of the armies before that.

1. Write `art/figures_NAME.py` with `SLOTS`, `plinth` and six functions, one for each piece. Add one large sign
   on the head. Keep rooks low and wide.
2. Add it to `armies` in `looks.json`, with `"sculpted": true` and the colour that shines for each side.
3. Run the commands above and look at the results.

## Status

Steps 0 to 8 are done, except one check: speed and memory on a real, mid-range phone. The number of
triangles above is the best comparison so far.

- No pair of different pieces scores above .67, and the classic pieces have .88. Before the redesign the limit was .62;
  the sculpted figures are fuller, so their outlines share more, but their colours and signs differ more.
- Every army was photographed on the winter, classic and volcano boards, and four mixed pairs on others.
- `integration_test/board3d_test.dart` plays castling, en passant, promotion and undo on a device.
- Names of boards and armies did not change, so saved choices stay valid.
- The tools are outside `lib`, so they are not in the release app.
