"""The surroundings of the 3D board: ground, plants, buildings and other scenery."""

import math
import random

import bpy
from mathutils import Matrix, noise

from figures import ball, box, lathe, mesh_part, parts, plate, ring, rod, tube

FLOOR = -.33  # Where the board's frame ends.
EDGE = 4.35
# Anything outside the board may rise this much for each unit of distance. Then
# it can never come between the camera and the board.
SIGHT = .5

chance = random.Random(7)
taken = []


def beyond(x, y):
    """How far a place is from the board."""
    return math.hypot(max(abs(x) - EDGE, 0), max(abs(y) - EDGE, 0))


def bumps(x, y, size=.35, seed=3):
    return noise.noise((x * size, y * size, seed))


land = [None]


def ground(height, slot, radius=27, step=1.1):
    """A landscape; slot(rise, x, y, distance) names the colour of a face."""
    def level(x, y):
        d = beyond(x, y)
        return FLOOR + min(height(x, y, d) * min(max(d - .3, 0) / 1.5, 1), SIGHT * .8 * d)

    land[0] = level
    n = int(radius / step)
    top = {}
    for i in range(-n, n + 1):
        for j in range(-n, n + 1):
            x, y = i * step, j * step
            if beyond(x, y) > .8:
                x += noise.noise((i * .9, j * .9, 1)) * .4 * step
                y += noise.noise((i * .9, j * .9, 5)) * .4 * step
            top[i, j] = (x, y, level(x, y))
    index = {key: k for k, key in enumerate(top)}
    points = list(top.values())
    faces = {}
    for i in range(-n, n):
        for j in range(-n, n):
            for three in (((i, j), (i + 1, j), (i + 1, j + 1)), ((i, j), (i + 1, j + 1), (i, j + 1))):
                p = [top[k] for k in three]
                if min(math.hypot(q[0], q[1]) for q in p) > radius or all(max(abs(q[0]), abs(q[1])) < 3.9 for q in p):
                    continue
                x, y = (sum(q[k] for q in p) / 3 for k in (0, 1))
                rise = max(q[2] for q in p) - min(q[2] for q in p)
                name = slot(rise / step, x, y, beyond(x, y))
                if name:
                    faces.setdefault(name, []).append([index[k] for k in three])
    for name, mine in faces.items():
        used = sorted({k for f in mine for k in f})
        new = {k: i for i, k in enumerate(used)}
        mesh_part(name, [points[k] for k in used], [[new[k] for k in f] for f in mine])


def put(make, x, y, size=1.0, turn=0.0, radius=None, z=None):
    """Builds something around the origin and then puts it in its place."""
    first = len(parts)
    make()
    bpy.context.view_layer.update()
    z = land[0](x, y) - .03 if z is None else z
    place = Matrix.Translation((x, y, z)) @ Matrix.Rotation(turn, 4, "Z") @ Matrix.Scale(size, 4)
    for part in parts[first:]:
        part.matrix_world = place @ part.matrix_world
    taken.append((x, y, size * .45 if radius is None else radius))


def scatter(count, make, sizes, tall, reach=12.0, near=.45, wide=.4):
    """Puts things all around, more of them close to the board.

    [tall] and [wide] are the height and radius of something of size 1."""
    left, tries = count, 0
    while left and tries < count * 80:
        tries += 1
        d = near + reach * chance.random() ** 1.7
        along = chance.uniform(-EDGE - d, EDGE + d)
        x, y = chance.choice(((along, EDGE + d), (along, -EDGE - d), (EDGE + d, along), (-EDGE - d, along)))
        space = beyond(x, y)
        size = min(chance.uniform(*sizes), ((space - .1) * SIGHT * .92 - max(land[0](x, y), 0)) / tall)
        if size < sizes[0] or space < size * wide + .12:
            continue
        if any(math.hypot(x - a, y - b) < r + size * wide for a, b, r in taken):
            continue
        put(make, x, y, size, chance.uniform(0, math.tau), size * wide)
        left -= 1


def check():
    """The scenery must never come between the camera and the board."""
    for thing in bpy.data.objects:
        for v in thing.data.vertices:
            x, y, z = thing.matrix_world @ v.co
            assert z <= SIGHT * beyond(x, y) + .02, (thing.name, round(x, 2), round(y, 2), round(z, 2))


# --- Things that several places use. ---

def stone(slot="rock"):
    def make():
        ball(slot, (0, 0, .12), .4, (1, chance.uniform(.6, .9), chance.uniform(.5, .8)), 8)
        if chance.random() < .5:
            ball(slot, (.32, .12, .06), .2, (1, .8, .7), 6)
    return make


def leafy(crowns, trunk="wood"):
    """A tree with a round crown; about 1.5 high."""
    def make():
        tube(trunk, [(0, 0, 0), (.04, 0, .35), (-.02, .03, .75)], [.09, .07, .05], sides=6, steps=2)
        slot = chance.choice(crowns)
        for x, y, z, r in ((0, 0, 1.05, .4), (.27, .08, .85, .28), (-.25, .1, .88, .3), (.02, -.25, .84, .27)):
            ball(slot, (x, y, z), r, (1, 1, .85), 7)
    return make


def bush(slot):
    def make():
        for x, y, r in ((0, 0, .3), (.25, .08, .22), (-.2, .14, .22)):
            ball(slot, (x, y, r * .5), r, (1, 1, .85), 6)
    return make


def tuft(slot):
    def make():
        for i in range(5):
            a = i * math.tau / 5
            rod(slot, (.05 * math.cos(a), .05 * math.sin(a), 0), (.2 * math.cos(a), .2 * math.sin(a), .42), .045, .004, 4)
    return make


def flower(slot, heart="glow"):
    def make():
        for i in range(5):
            a = i * math.tau / 5
            ball(slot, (.13 * math.cos(a), .13 * math.sin(a), .08), .1, (1, 1, .35), 6)
        ball(heart, (0, 0, .1), .07, (1, 1, .6), 6)
    return make


def leaf(slots):
    def make():
        slot = chance.choice(slots)
        rod(slot, (0, 0, .05), (0, 0, .07), .16, sides=5)
    return make


def pillar(slot="stone", broken=True):
    def make():
        box(slot, (0, 0, .08), (.62, .62, .16), bevel=.02)
        high = chance.uniform(.7, 1.5) if broken else 1.5
        rod(slot, (0, 0, .15), (0, 0, high), .22, .19, 10)
        if high > 1.2 or not broken:
            box(slot, (0, 0, high + .05), (.56, .56, .13), bevel=.02)
    return make


def boat():
    plate("wood", [(-.8, .32), (-.55, .05), (.5, .05), (.9, .4), (.45, .28), (-.5, .26)], .5, bevel=.05)
    rod("wood", (0, 0, .2), (0, 0, 1.4), .035, sides=6)
    plate("cloth", [(-.05, .45), (-.65, .5), (-.05, 1.35)], .02, bevel=0)


# --- The ten places. ---

def spring():
    ground(lambda x, y, d: max(bumps(x, y) + .35, 0) * .6 + max(d - 6, 0) * max(bumps(x, y, .13, 8) + .25, 0) * .6,
           lambda rise, x, y, d: "moss" if bumps(x, y, .5, 4) > .12 else "grass")

    def bridge():
        ball("water", (0, 0, .02), 1.6, (1, .62, .02), 20)
        for i in range(9):
            a = (i - 4) * .2
            box("wood", (.95 * a * 1.2, 0, .5 - a * a * .5), (.22, .55, .06), (0, a * 42, 0), bevel=0)
        for y in (-.28, .28):
            tube("cloth", [(-1, y, .3), (-.5, y, .68), (0, y, .8), (.5, y, .68), (1, y, .3)], [.04] * 5, sides=6)
            for x in (-.9, -.45, 0, .45, .9):
                rod("cloth", (x, y, .4 - x * x * .3), (x, y, .8 - x * x * .48), .03, sides=5)

    put(bridge, 7.4, 6.6, .95, .7, 1.7)
    put(bridge, -7.4, -6.6, .95, .7, 1.7)
    scatter(30, leafy(["blossom", "blossom", "petal"]), (.55, 2.2), 1.5)
    scatter(14, bush("moss"), (.4, .9), .5)
    scatter(12, stone(), (.35, .8), .4, near=.3)
    scatter(26, flower("petal"), (.5, 1), .15, 5, .3, .2)
    scatter(60, leaf(["blossom", "petal"]), (.5, .9), .08, 6, .25, .12)


def summer():
    shore = lambda x, y: 6.2 + bumps(x, y, .3, 2) * 2.2
    ground(lambda x, y, d: max(bumps(x, y) + .2, 0) * .4 if d < shore(x, y) - 1 else -.12,
           lambda rise, x, y, d: "sand" if d < shore(x, y) else ("foam" if d < shore(x, y) + .7 else "water"))

    def palm():
        tube("wood", [(0, 0, 0), (.1, 0, .5), (.28, 0, 1.0), (.55, 0, 1.4)], [.1, .08, .065, .06], sides=7, steps=3)
        for i in range(7):
            a = i * math.tau / 7
            c, s = math.cos(a), math.sin(a)
            mesh_part("leaf", [(.55, 0, 1.44), (.55 + .35 * c - .13 * s, .35 * s + .13 * c, 1.5), (.55 + .35 * c, .35 * s, 1.58),
                               (.55 + .35 * c + .13 * s, .35 * s - .13 * c, 1.5), (.55 + .8 * c, .8 * s, 1.2)],
                      [(0, 1, 2), (0, 2, 3), (1, 4, 2), (2, 4, 3), (0, 2, 1), (0, 3, 2), (1, 2, 4), (2, 3, 4)])
        for x, y in ((.5, .1), (.62, -.08)):
            ball("wood", (x, y, 1.36), .08, segments=6)

    def parasol():
        rod("wood", (0, 0, 0), (0, 0, 1.0), .03, sides=6)
        for i in range(8):
            a, b = i * math.tau / 8, (i + 1) * math.tau / 8
            mesh_part("cloth" if i % 2 else "foam", [(0, 0, 1.08), (.6 * math.cos(a), .6 * math.sin(a), .8), (.6 * math.cos(b), .6 * math.sin(b), .8)],
                      [(0, 1, 2), (0, 2, 1)])
        box("cloth", (.75, .1, .04), (.45, 1.1, .03), bevel=0)

    def star():
        for i in range(5):
            a = i * math.tau / 5
            rod("cloth", (0, 0, .05), (.3 * math.cos(a), .3 * math.sin(a), .03), .09, .02, 5)

    put(boat, 9.5, 8.5, 1.3, .8, 1.4)
    put(boat, -10.5, -7.5, 1.3, 2.4, 1.4)
    for x, y in ((6.7, -6.3), (-6.6, 6.5)):
        put(parasol, x, y, 1.05, .4, 1.1)
    scatter(20, palm, (.8, 1.9), 1.9, 5.5, near=1.2, wide=.7)
    scatter(14, stone(), (.3, .9), .4, 7, .3)
    scatter(12, star, (.5, .9), .1, 4, .3, .3)
    scatter(16, tuft("leaf"), (.5, 1), .45, 5, .4, .25)


def forest_floor(x, y, d):
    return max(bumps(x, y) + .35, 0) * .6 + max(d - 5, 0) * max(bumps(x, y, .13, 8) + .3, 0) * .55


def autumn():
    ground(forest_floor, lambda rise, x, y, d: "moss" if bumps(x, y, .5, 4) > .1 else "grass")

    def mushroom():
        for x, y, s in ((0, 0, 1), (.24, .1, .65)):
            rod("foam", (x, y, 0), (x, y, .26 * s), .06 * s, .05 * s, 7)
            ball("cloth", (x, y, .26 * s), .17 * s, (1, 1, .6), 8)

    def log():
        rod("wood", (-.7, 0, .17), (.7, .1, .17), .2, .18, 9)
        rod("foam", (.69, .1, .17), (.72, .1, .17), .15, .15, 9)
        rod("wood", (.1, 0, .3), (.25, -.1, .55), .06, .03, 6)

    for x, y in ((6.4, 5.9), (-6.2, -6.1)):
        put(log, x, y, 1, .5, .9)
    scatter(46, leafy(["amber", "russet", "gold"]), (.55, 2.4), 1.5)
    scatter(16, mushroom, (.5, 1), .5, 4, .35, .25)
    scatter(12, bush("russet"), (.4, .8), .5)
    scatter(10, stone(), (.3, .8), .4, near=.3)
    scatter(110, leaf(["amber", "russet", "gold"]), (.5, .95), .08, 6, .25, .1)


def winter():
    ground(lambda x, y, d: max(bumps(x, y) + .45, 0) * .5 + max(d - 5.5, 0) * max(bumps(x, y, .16, 8) + .32, 0) * .75,
           lambda rise, x, y, d: "rock" if rise > .75 else "snow")

    def pine():
        rod("wood", (0, 0, 0), (0, 0, .3), .09, sides=6)
        for low, r, tall in ((.2, .5, .75), (.55, .4, .7), (.9, .28, .7)):
            rod("pine", (0, 0, low), (0, 0, low + tall), r, 0, 8)
            rod("snow", (0, 0, low + tall * .42), (0, 0, low + tall * 1.02), r * .62, 0, 8)

    def crystal():
        for _ in range(4):
            a, lean, tall = chance.uniform(0, math.tau), chance.uniform(.1, .4), chance.uniform(.5, 1)
            c, s = math.cos(a), math.sin(a)
            rod("ice", (.1 * c, .1 * s, 0), ((.1 + lean * tall) * c, (.1 + lean * tall) * s, tall), .16, .02, 5)

    def snowman():
        for z, r in ((.2, .28), (.56, .2), (.83, .14)):
            ball("snow", (0, 0, z), r, segments=12)
        rod("glow", (.12, 0, .83), (.32, 0, .81), .035, .005, 6)
        for y in (-.055, .055):
            ball("wood", (.13, y, .88), .02, segments=6)
            rod("wood", (0, y * 3, .6), (.05, y * 8, .78), .018, sides=5)
        rod("rock", (0, 0, .94), (0, 0, .97), .17, sides=12)
        rod("rock", (0, 0, .96), (0, 0, 1.13), .1, sides=12)

    def cabin():
        box("wood", (0, 0, .35), (1.3, 1.0, .8), bevel=.02)
        box("wood", (0, 0, .8), (1.2, .55, .5), bevel=.02)
        for way in (1, -1):
            box("snow", (0, way * .32, .98), (1.6, .9, .14), (-way * 42, 0, 0), bevel=.04)
            for x in (-.35, .35):
                box("glow", (x, way * .5, .4), (.24, .04, .26), bevel=0)
        box("rock", (.35, .2, 1.2), (.2, .2, .6), bevel=.02)

    for x, y in ((-7.6, 7.4), (7.6, -7.4)):
        put(cabin, x, y, 1, .6, 1.4)
    for x, y, turn in ((6.4, 6.3, -2.4), (-6.4, -6.3, .8)):
        put(snowman, x, y, 1, turn, .5)
    scatter(44, pine, (.5, 2.1), 1.65)
    scatter(18, crystal, (.3, .7), 1.0, 4, .3, .3)
    scatter(16, stone("snow"), (.4, 1), .4, near=.3)


def desert():
    ground(lambda x, y, d: (math.sin(x * .55 + bumps(x, y, .2) * 3) * .5 + .5) * .55 + max(d - 5, 0) * max(bumps(x, y, .14, 8) + .25, 0) * .5,
           lambda rise, x, y, d: "dune" if rise > .2 else "sand")

    def pyramid():
        for i in range(6):
            box("stone", (0, 0, .2 + i * .34), (3.6 - i * .62, 3.6 - i * .62, .36), bevel=0)

    def cactus():
        rod("pine", (0, 0, 0), (0, 0, 1.0), .15, .13, 8)
        ball("pine", (0, 0, 1.0), .13, segments=8)
        for way, z in ((1, .45), (-1, .6)):
            tube("pine", [(0, 0, z), (way * .3, 0, z), (way * .34, 0, z + .35)], [.09, .09, .08], sides=7, steps=2)

    def arch():
        for x in (-.6, .6):
            rod("stone", (x, 0, 0), (x, 0, 1.3), .2, .18, 10)
        box("stone", (0, 0, 1.42), (1.75, .5, .26), bevel=.03)
        box("stone", (.25, 0, 1.65), (.8, .42, .2), (0, 6, 0), bevel=.03)

    def jar():
        lathe("cloth", [(.1, 0), (.2, .15), (.2, .3), (.09, .45), (.13, .52)], segments=10)

    put(pyramid, 10.5, 10, 1.25, .3, 3)
    put(pyramid, -10.5, -10, 1.25, .3, 3)
    put(arch, -7.6, 7.3, 1.1, .7, 1.1)
    put(arch, 7.6, -7.3, 1.1, .7, 1.1)
    scatter(18, pillar(), (.4, 1.1), 1.65, 6)
    scatter(16, cactus, (.5, 1.2), 1.15, 8)
    scatter(26, stone(), (.3, 1.1), .4, near=.3)
    scatter(10, jar, (.5, .9), .55, 4, .4, .25)
    scatter(14, tuft("pine"), (.4, .8), .45, 5, .4, .25)


def jungle():
    ground(forest_floor, lambda rise, x, y, d: "moss" if bumps(x, y, .5, 4) > 0 else "grass")

    def temple():
        for i in range(5):
            box("stone", (0, 0, .2 + i * .36), (3.0 - i * .46, 3.0 - i * .46, .38), bevel=.03)
            box("moss", (.3 - i * .1, -1.5 + i * .23, .39 + i * .36), (1.0 - i * .1, .12, .04), bevel=0)
        for a in range(4):
            first = len(parts)
            box("stone", (0, -1.32, .9), (.7, .5, 2.0), (-38, 0, 0), bevel=0)
            for part in parts[first:]:
                part.matrix_world = Matrix.Rotation(a * math.pi / 2, 4, "Z") @ part.matrix_world
        box("stone", (0, 0, 2.05), (.8, .8, .5), bevel=.03)
        box("moss", (0, 0, 2.34), (1, 1, .12), bevel=.03)

    def big_tree():
        tube("wood", [(0, 0, 0), (.05, .03, .5), (0, 0, 1.1)], [.16, .1, .08], sides=7, steps=2)
        for i in range(5):
            a = i * math.tau / 5
            rod("wood", (.3 * math.cos(a), .3 * math.sin(a), 0), (0, 0, .4), .05, .06, 5)
            ball("leaf", (.36 * math.cos(a), .36 * math.sin(a), 1.18), .34, (1, 1, .5), 8)
            rod("pine", (.5 * math.cos(a), .5 * math.sin(a), 1.12), (.52 * math.cos(a), .52 * math.sin(a), .55), .025, .01, 4)
        ball("leaf", (0, 0, 1.35), .4, (1, 1, .6), 8)

    def fern():
        for i in range(7):
            a = i * math.tau / 7
            c, s = math.cos(a), math.sin(a)
            mesh_part("pine", [(0, 0, 0), (.3 * c - .1 * s, .3 * s + .1 * c, .38), (.3 * c + .1 * s, .3 * s - .1 * c, .38), (.62 * c, .62 * s, .2)],
                      [(0, 2, 1), (1, 2, 3), (0, 1, 2), (1, 3, 2)])

    def idol():
        box("stone", (0, 0, .5), (.55, .5, 1.0), bevel=.06)
        box("moss", (0, 0, 1.02), (.62, .56, .1), bevel=.03)
        for y in (-.13, .13):
            box("rock", (.27, y, .68), (.05, .13, .1), bevel=0)
        box("rock", (.27, 0, .3), (.05, .3, .08), bevel=0)
        box("stone", (.3, 0, .5), (.12, .1, .24), bevel=.02)

    put(temple, 9.6, 9.2, 1.15, .4, 2.6)
    put(temple, -9.6, -9.2, 1.15, .4, 2.6)
    for x, y, turn in ((-6.6, 6.4, -.8), (6.6, -6.4, 2.4), (-6.7, -5.4, .7), (6.7, 5.4, -2.4)):
        put(idol, x, y, 1, turn, .6)
    scatter(26, big_tree, (.6, 2.2), 1.62, wide=.5)
    scatter(40, fern, (.5, 1.1), .4, 6, .4, .45)
    scatter(12, flower("cloth"), (.6, 1.1), .15, 4, .3, .2)
    scatter(14, stone(), (.3, .9), .4, near=.3)


def volcano():
    def peak(x, y, d):
        near = min(math.hypot(x - a, y - b) for a, b in ((12.5, 12.5), (-12.5, -12.5)))
        cone = max(7.2 - near, 0) * .72
        return max(bumps(x, y) + .4, 0) * .7 + (cone if near > 1.5 else 3.2)

    def slot(rise, x, y, d):
        if min(math.hypot(x - a, y - b) for a, b in ((12.5, 12.5), (-12.5, -12.5))) < 1.7:
            return "glow"
        return "glow" if d > 1 and abs(bumps(x, y, .22, 6)) < .024 else ("rock" if bumps(x, y, .5, 4) > 0 else "basalt")

    ground(peak, slot, step=.9, radius=24)

    def spike():
        for x, y, z, r in ((0, 0, 1, .28), (.25, .1, .6, .2), (-.2, .15, .45, .18)):
            rod("basalt", (x, y, 0), (x * 1.3, y * 1.3, z), r, .03, 5)

    def columns():
        for i in range(7):
            a = i * math.tau / 6
            r = 0 if i == 6 else .3
            rod("rock", (r * math.cos(a), r * math.sin(a), 0), (r * math.cos(a), r * math.sin(a), chance.uniform(.4, 1)), .16, sides=6)

    def ember():
        ball("basalt", (0, 0, .1), .3, (1, .8, .7), 7)
        ball("glow", (.05, 0, .2), .2, (1, .9, .6), 6)

    scatter(40, spike, (.4, 1.8), 1.0)
    scatter(18, columns, (.5, 1.4), 1.0, wide=.5)
    scatter(24, ember, (.4, .9), .36, 7, .4, .35)
    scatter(22, stone("basalt"), (.3, 1), .4, near=.3)


def sky():
    land[0] = lambda x, y: FLOOR

    def island(r, deep):
        first = len(parts)
        lathe("rock", [(.05, -deep), (r * .35, -deep * .72), (r * .7, -deep * .35), (r * .98, -.16), (r, 0)], segments=11)
        lathe("grass", [(r * 1.0, -.1), (r * 1.06, -.03), (r * 1.0, .06), (.01, .08)], segments=11)
        for part in parts[first:]:
            for v in part.data.vertices:
                n = 1 + noise.noise((v.co.x * .8, v.co.y * .8, v.co.z * .6 + r)) * .28
                v.co.x, v.co.y = v.co.x * n, v.co.y * n

    def cloud():
        for x, y, z, r in ((0, 0, 0, .55), (.6, .1, -.05, .42), (-.58, .05, -.06, .4), (.2, .35, -.08, .36), (-.2, -.3, -.08, .36)):
            ball("cloud", (x, y, z), r, (1, 1, .55), 8)

    # The board itself rests on a large island.
    lathe("rock", [(.3, -8), (1.6, -6), (3.6, -3.4), (5.6, -1.2), (6.6, -.36)], segments=17)
    lathe("grass", [(6.5, -.55), (6.75, -.42), (6.6, -.34), (.01, -.33)], segments=17)
    taken.append((0, 0, 0))
    for x, y in ((5.3, 0), (-5.3, 0), (0, 5.3), (0, -5.3), (5.2, 2.6), (-5.2, -2.6)):
        put(pillar(), x, y, .28, 0, .3)
    for i in range(16):
        a = i * math.tau / 16 + chance.uniform(-.1, .1)
        put(tuft("grass") if i % 2 else stone(), 5.75 * math.cos(a), 5.75 * math.sin(a), .4, a, .3)
    for i in range(9):
        a = i * math.tau / 9 + .35
        far, r = chance.uniform(10.2, 13.5), chance.uniform(1.1, 2)
        x, y, z = far * math.cos(a), far * math.sin(a), chance.uniform(-2.2, .2)
        put(lambda: island(r, r * 1.5), x, y, 1, 0, r, z)
        for _ in range(3):
            b, q = chance.uniform(0, math.tau), chance.uniform(.1, .6) * r
            put(chance.choice((pillar("stone"), leafy(["grass"]), leafy(["blossom"]))), x + q * math.cos(b), y + q * math.sin(b), chance.uniform(.5, .8), b, 0, z + .05)
    for i in range(34):
        a, far = chance.uniform(0, math.tau), chance.uniform(8.2, 17)
        put(cloud, far * math.cos(a), far * math.sin(a), chance.uniform(.9, 2.1), a, 0, chance.uniform(-6.5, -2.6))


def ocean():
    ground(lambda x, y, d: max(bumps(x, y) + .3, 0) * .7 + max(d - 5, 0) * max(bumps(x, y, .15, 8) + .3, 0) * .6,
           lambda rise, x, y, d: "rock" if rise > .55 else "sand")

    def coral():
        slot = chance.choice(("coral", "coral2", "cloth"))
        for i in range(5):
            a, lean = i * math.tau / 5, chance.uniform(.15, .4)
            c, s, tall = math.cos(a), math.sin(a), chance.uniform(.55, 1)
            tube(slot, [(0, 0, 0), (lean * .6 * c, lean * .6 * s, tall * .5), (lean * c, lean * s, tall)], [.1, .08, .07], sides=5, steps=1)

    def fan():
        plate("coral2", [(.45 * math.cos(a) * (1 + .12 * (i % 2)), .5 + .45 * math.sin(a) * (1 + .12 * (i % 2)))
                         for i, a in enumerate(k * math.tau / 16 for k in range(16))], .06, bevel=0)
        rod("coral2", (0, 0, 0), (0, 0, .3), .06, sides=6)

    def weed():
        for i in range(4):
            x, y, bend = chance.uniform(-.2, .2), chance.uniform(-.2, .2), chance.choice((-.14, .14))
            tube("pine", [(x, y, 0), (x + bend, y, .35), (x - bend, y, .7), (x + bend * .5, y, 1.0)], [.05, .06, .05, .01], sides=4, steps=2)

    def fish():
        ball("glow", (0, 0, .8), .2, (1.5, .45, .8), 10)
        mesh_part("glow", [(-.26, 0, .8), (-.5, 0, .95), (-.5, 0, .65)], [(0, 1, 2), (0, 2, 1)])
        for y in (-.08, .08):
            ball("rock", (.2, y, .84), .03, segments=6)

    def shell():
        lathe("foam", [(.2, 0), (.2, .06), (.12, .14), (.01, .18)], segments=9)

    def wreck():
        plate("wood", [(-1.2, .7), (-1.0, .0), (.7, .0), (1.3, .75), (.7, .5), (-.6, .45)], .8, bevel=.06)
        rod("wood", (-.1, 0, .3), (-.5, .2, 1.7), .06, sides=6)
        rod("wood", (-.55, -.35, 1.2), (-.2, .6, 1.25), .035, sides=5)

    for x, y in ((8.2, 7.8), (-8.2, -7.8)):
        put(wreck, x, y, 1.15, .9, 1.6)
    scatter(44, coral, (.4, 1.5), 1.1, 9, .4)
    scatter(14, fan, (.5, 1.4), 1.1, 9)
    scatter(26, weed, (.5, 1.8), 1.05, 9, wide=.3)
    scatter(14, fish, (.7, 1.2), 1.0, 7)
    scatter(18, shell, (.5, .9), .2, 4, .3, .25)
    scatter(18, stone(), (.3, 1.1), .4, near=.3)


def zen():
    def raked(x, y, d):
        return .07 * (math.sin(d * 7) * .5 + .5) if d < 4.2 else max(bumps(x, y) + .4, 0) * .7 + max(d - 7, 0) * max(bumps(x, y, .14, 8) + .3, 0) * .5

    ground(raked, lambda rise, x, y, d: "gravel" if d < 4 + bumps(x, y, .4, 2) else ("moss" if bumps(x, y, .5, 4) > 0 else "grass"), radius=20, step=.62)

    def lantern():
        box("stone", (0, 0, .07), (.5, .5, .14), bevel=.02)
        rod("stone", (0, 0, .1), (0, 0, .62), .1, .09, 8)
        box("stone", (0, 0, .67), (.46, .46, .1), bevel=.02)
        box("glow", (0, 0, .84), (.27, .27, .26), bevel=0)
        for x in (-.15, .15):
            for y in (-.15, .15):
                box("stone", (x, y, .84), (.07, .07, .26), bevel=0)
        rod("stone", (0, 0, .96), (0, 0, 1.18), .42, .06, 4)
        ball("stone", (0, 0, 1.2), .07, segments=6)

    def bamboo():
        for i in range(6):
            x, y, tall = chance.uniform(-.35, .35), chance.uniform(-.35, .35), chance.uniform(1.0, 1.6)
            rod("leaf", (x, y, 0), (x * 1.15, y * 1.15, tall), .045, .035, 6)
            for k in range(3):
                a, z = chance.uniform(0, math.tau), tall * (.6 + .18 * k)
                mesh_part("pine", [(x, y, z), (x + .2 * math.cos(a) - .05 * math.sin(a), y + .2 * math.sin(a) + .05 * math.cos(a), z + .06), (x + .4 * math.cos(a), y + .4 * math.sin(a), z - .04)],
                          [(0, 1, 2), (0, 2, 1)])

    def pond():
        ball("water", (0, 0, .03), 1.7, (1, .7, .02), 20)
        for i in range(13):
            a = i * math.tau / 13
            ball("rock", (1.72 * math.cos(a), 1.2 * math.sin(a), .06), chance.uniform(.14, .26), (1, 1, .7), 7)
        for x, y in ((.6, .3), (-.5, -.4), (.1, -.5)):
            rod("leaf", (x, y, .06), (x, y, .08), .2, sides=9)
        ball("blossom", (.6, .3, .12), .09, segments=7)

    for x, y in ((8.8, 7.0), (-8.8, -7.0)):
        put(pond, x, y, 1.1, .5, 2)
    for x, y in ((5.75, 5.6), (-5.75, -5.6), (6.4, -5.9), (-6.4, 5.9)):
        put(lantern, x, y, .8, 0, .5)

    def rocks():
        ball("rock", (0, 0, .3), .36, (.8, .8, 1.3), 8)
        ball("rock", (.42, .1, .12), .26, (1, .8, .8), 8)
        ball("moss", (-.3, .2, .02), .34, (1, 1, .4), 8)

    scatter(9, rocks, (.45, .95), .8, 3, .5, .55)
    scatter(28, leafy(["maple", "maple", "russet"]), (.7, 2.2), 1.5, 9, 3.6)
    scatter(16, bamboo, (.8, 1.9), 1.65, 8, 3.8)
    scatter(18, bush("moss"), (.4, .9), .5, 8, 3.6)
    scatter(50, leaf(["maple", "russet"]), (.45, .8), .08, 7, .25, .1)


PLACES = {place.__name__: place for place in (spring, summer, autumn, winter, desert, jungle, volcano, sky, ocean, zen)}


def build(name):
    chance.seed(7)
    PLACES[name]()
