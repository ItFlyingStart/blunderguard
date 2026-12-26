"""The scenery around the winter board: snow, mountains, trees, a cabin and a snowman."""

import math
import random

from mathutils import noise

from figures import ball, box, mesh_part, parts, rod

FLOOR = -.33  # Where the board's frame ends.
EDGE = 4.35


def beyond(x, y):
    """How far a place is from the board."""
    return math.hypot(max(abs(x) - EDGE, 0), max(abs(y) - EDGE, 0))


def height(x, y):
    d = beyond(x, y)
    soft = min(max(d - .4, 0) / 2.5, 1)
    hills = (noise.noise((x * .35, y * .35, 3)) + .45) * .45 * soft
    peaks = max(d - 6, 0) * .5 * max(noise.noise((x * .16, y * .16, 8)) + .32, 0)
    return FLOOR + max(hills, 0) + min(peaks * 1.5, .4 * d, 4.5)


def ground():
    line = [i * 1.1 - 27.5 for i in range(51)]
    at = lambda i, j: (line[i], line[j])
    top = {}
    for i in range(51):
        for j in range(51):
            x, y = at(i, j)
            if beyond(x, y) > .8:
                x += noise.noise((i * .9, j * .9, 1)) * .3
                y += noise.noise((i * .9, j * .9, 5)) * .3
            top[i, j] = (x, y, height(x, y))
    index = {key: n for n, key in enumerate(top)}
    faces = {"snow": [], "rock": []}
    for i in range(50):
        for j in range(50):
            for three in (((i, j), (i + 1, j), (i + 1, j + 1)), ((i, j), (i + 1, j + 1), (i, j + 1))):
                p = [top[k] for k in three]
                if min(math.hypot(q[0], q[1]) for q in p) > 27 or all(max(abs(q[0]), abs(q[1])) < 3.9 for q in p):
                    continue
                rise = max(q[2] for q in p) - min(q[2] for q in p)
                faces["rock" if rise > .85 else "snow"].append([index[k] for k in three])
    for slot, mine in faces.items():
        used = sorted({n for f in mine for n in f})
        new = {n: k for k, n in enumerate(used)}
        points = list(top.values())
        mesh_part(slot, [points[n] for n in used], [[new[n] for n in f] for f in mine])


def tree(x, y, size):
    z = height(x, y) - .05
    rod("wood", (x, y, z), (x, y, z + .3 * size), .09 * size, sides=6)
    for i, (low, r, tall) in enumerate(((.2, .5, .75), (.55, .4, .7), (.9, .28, .7))):
        part = rod("pine", (x, y, z + low * size), (x, y, z + (low + tall) * size), r * size, 0, 8)
        part.rotation_euler.z = i * .4
        rod("snow", (x, y, z + (low + tall * .42) * size), (x, y, z + (low + tall * 1.02) * size), r * .62 * size, 0, 8)


def crystal(x, y, size, chance):
    z = height(x, y) - .03
    for _ in range(4):
        a, lean = chance.uniform(0, math.tau), chance.uniform(.1, .4)
        tall = size * chance.uniform(.6, 1)
        rod("ice", (x + .1 * math.cos(a), y + .1 * math.sin(a), z),
            (x + (.1 + lean * tall) * math.cos(a), y + (.1 + lean * tall) * math.sin(a), z + tall), .09 * size / .4, .01, 5)


def snowman(x, y):
    z = height(x, y)
    turn = math.atan2(-y, -x)
    front = lambda far, up, side=0: (x + far * math.cos(turn) - side * math.sin(turn), y + far * math.sin(turn) + side * math.cos(turn), z + up)
    ball("snow", (x, y, z + .2), .28, segments=12)
    ball("snow", (x, y, z + .56), .2, segments=12)
    ball("snow", (x, y, z + .83), .14, segments=12)
    rod("glow", front(.12, .83), front(.32, .81), .035, .005, 6)
    for side in (-.055, .055):
        ball("wood", front(.13, .88, side), .02, segments=6)
        rod("wood", front(0, .6, side * 3), front(.05, .78, side * 8), .018, sides=5)
    rod("rock", (x, y, z + .94), (x, y, z + .97), .17, sides=12)
    rod("rock", (x, y, z + .96), (x, y, z + 1.13), .1, sides=12)


def cabin(x, y, turn):
    from mathutils import Matrix
    first = len(parts)
    box("wood", (0, 0, .35), (1.3, 1.0, .8), bevel=.02)
    for way in (1, -1):
        box("snow", (0, way * .32, .98), (1.6, .9, .14), (-way * 42, 0, 0), bevel=.04)
    box("wood", (0, 0, .8), (1.2, .55, .5), bevel=.02)
    box("rock", (.35, .2, 1.2), (.2, .2, .6), bevel=.02)
    for way in (1, -1):
        for at in (-.35, .35):
            box("glow", (at, way * .5, .4), (.24, .04, .26), bevel=0)
    place = Matrix.Translation((x, y, height(x, y))) @ Matrix.Rotation(turn, 4, "Z")
    import bpy
    bpy.context.view_layer.update()
    for part in parts[first:]:
        part.matrix_world = place @ part.matrix_world


def build():
    chance = random.Random(7)
    ground()
    cabins = [(-8.6, 8.2, .6), (8.8, -8.0, .6)]
    for place in cabins:
        cabin(*place)
    men = [(7.6, 6.4), (-7.6, -6.4)]
    for place in men:
        snowman(*place)
    taken = [(x, y, 1.7) for x, y, _ in cabins] + [(x, y, .8) for x, y in men]
    wanted, tries = 46, 0
    while wanted and tries < 5000:
        tries += 1
        x, y = chance.uniform(-17, 17), chance.uniform(-17, 17)
        d = beyond(x, y)
        size = min(chance.uniform(.8, 1.9), (d - .3) * .26)
        if size < .5 or any(math.hypot(x - a, y - b) < r + size * .4 for a, b, r in taken):
            continue
        tree(x, y, size)
        taken.append((x, y, size * .45))
        wanted -= 1
    for x, y in ((5.3, 5.2), (-5.4, 5.3), (5.5, -5.2), (-5.2, -5.4), (5.6, .8), (-5.6, -1.2)):
        crystal(x, y, .42, chance)


def check():
    """The scenery must never come between the camera and the board."""
    import bpy
    for thing in bpy.data.objects:
        for v in thing.data.vertices:
            x, y, z = thing.matrix_world @ v.co
            assert z <= .5 * beyond(x, y) + .001, (thing.name, round(x, 2), round(y, 2), round(z, 2))
