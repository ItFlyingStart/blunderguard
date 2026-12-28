# Premium redesign: notes

The plan is in [plan/BlunderGuard_Redesign](../../plan/BlunderGuard_Redesign/README.md). It asks for figures
that look sculpted, starting with one set as a trial: the robots. `robots-before-after.webp` shows the result.

## How a sculpted set is made

```sh
blender -b --factory-startup -P art/sculpt.py -- robots FOLDER
# Then copy army_robots.glb to assets/board3d, and the pictures to assets/board3d/skins
blender -b --factory-startup -P art/render_looks.py -- army_robots_white army_robots_black
```

`art/figures_robots.py` describes the six figures. `sculpt.py` builds each of them twice: a fine one with
grooves, bolts and round edges, and a light one for the phone. It bakes what the
fine one looks like into pictures that the whole set shares: shape, surface, light and the colours of each
side. In `looks.json` the set has `"sculpted": true`. `armies.dart` loads it.

A model from another program can go the same way, as long as it is the fine one.

## The robots in numbers

| What | Before | Now |
|---|---|---|
| Triangles, one side in the start position | 43932 | 59761 |
| Materials for each piece | 4 | 1 |
| Most alike pair of pieces (1 is the same) | .54 | .64 king and rook |
| Size of the pictures in the app | none | 0.7 MB |

The pair scores above the .62 of the other sets because the king has shoulders and a cape. The king is much
taller and has a crown with a cross that shines.

## Checklist of the plan

| Item | State |
|---|---|
| Roles, colours and feet | Seen on the classic, winter and volcano boards |
| Cards show the real pieces | Yes, rendered from the same files |
| Choosing | Three tabs, a card for each set, and a view from close by with a stand that turns |
| Back to the standard set | A button at the top of the screen |
| Missing files | The classic pieces take over; tested on a device with a missing model and a missing picture |
| Quiet moves | 450 ms (was 750); captures, castling and promotion keep 750 |
| Castling, en passant, promotion, undo | Played on a device by `integration_test/board3d_test.dart` |
| Reduced motion | Follows the setting of the phone, also on the stand |
| Speed, memory and heat on real phones | Not measured |
| Party after checkmate | Not made |
| Imperial China, and then the other sets | Not started |

The size limit of the app in `check_apk.dart` went from 50 to 55 MB. A sculpted set adds about 1 MB.
