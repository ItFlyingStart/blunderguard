# Visual upgrade: notes

The plan is in [CHESS_VISUAL_UPGRADE.md](../../plan/VisualUpgrade/CHESS_VISUAL_UPGRADE.md). It was written
from pictures; this page says how it fits the code, and what has been done.

## How it works

| Question | Answer |
|---|---|
| Renderer | `flutter_scene`, inside Flutter. `lib/features/board3d/board_scene.dart` draws the board and the pieces, `world.dart` the surroundings |
| Light | One sun with shadows and light from the sky. `daylight.dart` changes both for each time of day |
| Models of the pieces | Made by Blender scripts: `art/armies.py`, with simple parts from `art/figures.py`. `art/export_board3d.py` writes the `.glb` files. Never edit those files |
| Colours of boards and pieces | `assets/board3d/looks.json`. Cream and navy are in `Army` in `looks.dart` |
| Camera | `board_camera.dart`; the fixed views are `BoardView` in `board3d_settings.dart` |
| Pictures in the picker | `art/render_looks.py`, from the same models and colours |

## Commands

`blender` is Blender 5.3. The pictures of the real board need a device or emulator.

```sh
# One army: the model, its two pictures and its silhouettes
blender -b --factory-startup -P art/export_board3d.py -- stars assets/board3d/army_stars.glb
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
- Mechs have a second shape for while they move. If they stand as vehicles (step 7), they should move as robots.

## Final numbers

| What | Value |
|---|---|
| Heights in the court of the stars, king = 1 | queen .92, bishop .77, knight .74, rook .67 with its telescope, pawn .47 |
| Pawns of the other armies | 14% smaller; spears end just above the helmet |
| Contrast, 11 boards at 4 times of day | Piece and its own square 1.44 or more (was 1.05); light and dark squares 2.4 or more. All in `contrast.md`; `before/contrast.md` is how it was |

Seven of the 88 values for a piece on its square are between 1.44 and 1.5, the target. That is too small
to see, and lighter squares would lose the wood and sand colours.

Pictures are in `before` and `after`, and `stars-before-after.webp` shows the new court next to the old one.

## A new army

1. Write six functions in `art/armies.py`, one for each piece, and add the army to `PREFIXES`.
   Give each piece another body, not only another head. The court of the stars is the example.
2. Add it to `armies` in `looks.json`, with a colour for each part that is not `side`.
3. Run the first three commands above and look at the results.

## Status

Steps 0 to 5 are done. Step 6 waits for approval of the court of the stars.
