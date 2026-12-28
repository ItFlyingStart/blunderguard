# Premium redesign: notes

The plan is in [plan/BlunderGuard_Redesign](../../plan/BlunderGuard_Redesign/README.md). It asks for figures
that look sculpted. Two sets are done: the robots, and Imperial China as a trial of soft shapes.
`robots-before-after.webp` and `china-before-after.webp` show the result.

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

`organic.py` has the soft shapes for people and animals: `Robe` is cloth with folds and embroidery that follows
it, `clay` melts parts into one shape, and `loft` makes sleeves and ribbons. Your own pieces are seen from behind,
so the backs have the best embroidery.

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

## Imperial China in numbers

| What | Before | Now |
|---|---|---|
| Triangles, one side in the start position | 41776 | 70124 |
| Most alike pair of pieces | queen and bishop .51 | queen and bishop .60 |
| Size of the pictures in the app | none | 0.8 MB |

White wears ivory and pale jade with gold, Black dark silk and deep red with silver. With one strong green for all
coats, White did not look white on the board.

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
| The other eleven sets | Not started; they wait for a review of these two |

The size limit of the app in `check_apk.dart` went from 50 to 55 MB. A sculpted set adds about 1 MB.
