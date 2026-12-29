# Premium redesign: notes

The plan is in [plan/BlunderGuard_Redesign](../../plan/BlunderGuard_Redesign/README.md). It asks for figures
that look sculpted. All sets but the classic pieces are made in this way. `sets-before-after.webp` shows
eleven of them, and `robots-before-after.webp` and `china-before-after.webp` the first two.

## How a sculpted set is made

```sh
blender -b --factory-startup -P art/sculpt.py -- robots FOLDER
# Then copy army_robots.glb to assets/board3d, and the pictures to assets/board3d/skins
blender -b --factory-startup -P art/render_looks.py -- army_robots_white army_robots_black
```

`art/figures_robots.py` describes the six figures; every set has such a file. `sculpt.py` builds each of them twice: a fine one with
grooves, bolts and round edges, and a light one for the phone. It bakes what the
fine one looks like into pictures that the whole set shares: shape, surface, light and the colours of each
side. In `looks.json` the set has `"sculpted": true`. `armies.dart` loads it.

`organic.py` has the soft shapes for people and animals: `Robe` is cloth with folds and embroidery that follows
it, `clay` melts parts into one shape, and `loft` makes sleeves and ribbons. `people.py` has faces, hair, arms,
shields, crowns and a rearing horse; `machines.py` wheels, tracks and wings; `toys.py` the soldiers of the two wars. Your own pieces are seen from behind,
so the backs have the best embroidery.

A model from another program can go the same way, as long as it is the fine one.

## The sets in numbers

Triangles are those of one side in the start position. The outlines of two pieces are compared without their
round foot: 1 is the same shape, and the classic king and queen, knight and rook reach .82 and .88.

| Set | Triangles before | Now | Most alike pieces | Pictures in the app |
|---|---|---|---|---|
| andes | 45596 | 75697 | queen-bishop 0.57 | 1.1 MB |
| animals | 48018 | 72649 | knight-rook 0.66 | 0.9 MB |
| china | 41776 | 70097 | queen-bishop 0.60 | 1.1 MB |
| first | 43616 | 81473 | bishop-knight 0.66 | 0.9 MB |
| greece | 46284 | 81004 | queen-bishop 0.67 | 1.0 MB |
| heaven | 42396 | 76518 | king-queen 0.51 | 1.0 MB |
| mechs | 27184 | 56542 | queen-bishop 0.52 | 1.2 MB |
| medieval | 46912 | 70218 | queen-bishop 0.64 | 1.0 MB |
| robots | 43932 | 59815 | king-rook 0.64 | 1.0 MB |
| rome | 42672 | 80407 | queen-knight 0.56 | 1.1 MB |
| second | 41916 | 83507 | king-queen 0.52 | 0.9 MB |
| stars | 43044 | 70944 | queen-bishop 0.65 | 1.0 MB |
| vikings | 52852 | 81859 | king-rook 0.62 | 1.1 MB |

A piece has one material, where it had about four. A game with two sets uses ten pictures of 1024 pixels.

- White is light and Black is dark in every set, also where the colours are natural. With one strong green for
  all coats, White of Imperial China did not look white on the board.
- The Roman queen got a veil that the wind lifts, the elephant a raised trunk and the owl a taller hat, because
  their outlines were too much like others.
- The two sets of the world wars are toys: a lantern, a map, a cane and a crown, and no sign of any country.
- Embroidery that lies high on the cloth used to come out as dark spots, because the bake saw it from the
  inside. `sculpt.py` now turns those spots around.
- A mech has a second figure, such as `pawnmove`, for while it drives or flies. It uses the same pictures.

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
| The other eleven sets | Made |

The app has no size limit any more. A set takes about 1.5 MB. Google Play has a limit of its own for downloads.
