"""The eleven worlds of the 3D board, each a small landscape with its own frame."""

import math

import bpy
from mathutils import Matrix, Vector, noise

import nature
from figures import ball, box, lathe, mesh_part, parts, plate, ring, rod, tube
from nature import (EDGE, FLOOR, bird, blend, bloom, both, bridge, bumps, bush, butterfly, cards, chance, check, clump,
                    colours, complete, fern, fish, flattened, frame, ground, land, lantern, litter, mover, pagoda, painted, palette,
                    palm, pillar, pine, pond, put, rock, roofing, sailing, scatter, sheet, shade, smooth, steps, taken,
                    tree, tuft)

ANGLES = lambda n, first=0.0: [first + i * math.tau / n for i in range(n)]


def meadow(x, y, d):
    """Gentle hills that rise towards the edge of the world."""
    return max(bumps(x, y) + .35, 0) * .55 + smooth(4, 10, d) * max(bumps(x, y, .16, 8) + .35, 0) * 2.2


def petals(slot, n=5):
    """A flower in relief, for the frame."""
    def relief():
        for a in ANGLES(n):
            ball(slot, (.075 * math.cos(a), .075 * math.sin(a), .008), .052, (1, 1, .5), 8)
        ball(slot, (0, 0, .02), .032, (1, 1, .8), 8)
    return relief


def classic():
    colours({"soil": "4a3323", "stonework": "5d4230", "table": "7a5439", "plank": "684630", "mat": "2c4f57", "matline": "c9a55c",
             "red": "8e3b34", "green": "3f6650", "blue": "36506f", "page": "efe4cc", "clay": "e9e2d4", "tea": "7a4322", "wax": "f1e6cc",
             "ink": "26303c", "plume": "e8e4da", "wood": "6b4630", "sandy": "e3c388", "glassy": "cfe0e2"},
            shine={"brass": "c9a04e"}, frame={"frame": "ffffff"}, trim={"trim": "ffffff"}, glow={"flame": "ffc864"},
            leaf={"leaf": "5b8f5a"})

    def wood(x, y, d, z, steep):
        # Boards with narrow joints.
        joint = abs((y / 1.55) % 1 - .5) * 2
        c = blend("table", "plank", (math.floor(y / 1.55) * .37) % 1 + bumps(x * .3, y * 5, .8, 3) * .5)
        return c * (1 - .45 * smooth(.9, .99, joint))

    ground(lambda x, y, d: 0, wood, ("soil", "stonework"), under=1.1)
    # A cloth under the chess board.
    for half, z, slot in ((6.0, .02, "mat"), (5.75, .028, "matline"), (5.62, .036, "mat")):
        box(slot, (0, 0, FLOOR + z / 2), (half * 2, half * 2, z), bevel=0)
    taken.extend((x, y, .5) for x in (-5.6, 5.6) for y in (-5.6, 5.6))

    def relief():
        ball("trim", (0, 0, 0), .06, (1.6, 1.6, .45), 10)
        for way in (-1, 1):
            tube("trim", [(way * .1, 0, .005), (way * .2, .05, .015), (way * .3, 0, .005), (way * .24, -.03, .005)], [.022, .022, .018, .006], sides=6, steps=3)

    frame(relief)

    def books():
        z = 0
        for slot, w, d, h, a in (("red", 1.5, 1.05, .24, 0), ("blue", 1.35, .95, .2, 9), ("green", 1.2, .85, .26, -7)):
            box("page", (.02, 0, z + h / 2), (w * .96, d * .93, h * .76), (0, 0, a), bevel=0)
            for up in (.06, .94):
                box(slot, (0, 0, z + h * up), (w, d, h * .13), (0, 0, a), bevel=.008)
            turn = math.radians(a)
            box(slot, (-w / 2 * math.cos(turn), -w / 2 * math.sin(turn), z + h / 2), (.05, d, h), (0, 0, a), bevel=.015)
            z += h + .01

    def candle():
        lathe("brass", [(.01, 0), (.42, .0), (.44, .05), (.36, .06), (.1, .1), (.07, .25), (.16, .33), (.16, .38), (.01, .38)], segments=24)
        lathe("wax", [(.1, .36), (.1, .82), (.08, .86), (.01, .85)], segments=14)
        lathe("flame", [(.005, .9), (.045, .97), (.035, 1.06), (.003, 1.18)], segments=10)

    def cup():
        lathe("clay", [(.01, .02), (.5, .04), (.56, .1), (.52, .1), (.3, .07)], segments=28)
        lathe("clay", [(.16, .07), (.3, .2), (.36, .46), (.38, .5), (.34, .48), (.28, .22), (.01, .16)], segments=28)
        lathe("tea", [(.335, .4), (.01, .4)], segments=24)
        ring("clay", (.42, 0, .32), .12, .03, (90, 0, 0))

    def hourglass():
        for z in (.05, 1.15):
            lathe("wood", [(.01, z - .05), (.33, z - .05), (.36, z), (.33, z + .05), (.01, z + .05)], segments=22)
        for a in ANGLES(3):
            rod("brass", (.28 * math.cos(a), .28 * math.sin(a), .1), (.28 * math.cos(a), .28 * math.sin(a), 1.1), .025, sides=8)
        lathe("glassy", [(.2, .1), (.23, .3), (.03, .6), (.23, .9), (.2, 1.1)], segments=18)
        lathe("sandy", [(.215, .11), (.235, .2), (.02, .36)], segments=16)

    def quill():
        lathe("ink", [(.01, 0), (.2, 0), (.24, .12), (.2, .26), (.1, .3), (.12, .36), (.01, .36)], segments=18)
        points, faces = [], []
        for i in range(9):
            t = i / 8
            p, w = Vector((.1 + .5 * t, .12 * t * t, .3 + .85 * t)), .11 * math.sin(math.pi * min(1, .15 + t * .85)) if t > .25 else .01
            points += [p + Vector((0, w, .02)), p, p + Vector((0, -w, .02))]
        for i in range(8):
            faces += [(3 * i, 3 * i + 1, 3 * i + 4, 3 * i + 3), (3 * i + 1, 3 * i + 2, 3 * i + 5, 3 * i + 4)]
        mesh_part("plume", points, faces + [f[::-1] for f in faces])

    def plant():
        lathe("red", [(.01, 0), (.26, 0), (.36, .4), (.4, .42), (.4, .5), (.34, .5), (.32, .44), (.01, .44)], segments=20)
        for a in ANGLES(5):
            clump("leaf", (.2 * math.cos(a), .2 * math.sin(a), .68), .24, 16)
        clump("leaf", (0, 0, .9), .28, 20)

    def scroll():
        rod("page", (-.7, 0, .1), (.7, 0, .1), .1, sides=14)
        for x in (-.76, .76):
            rod("wood", (x - .08, 0, .1), (x + .08, 0, .1), .045, sides=10)
        rod("red", (-.06, 0, .1), (.06, 0, .1), .108, sides=14)

    both(books, 7.9, 6.0, 1.15, .4, 1.1)
    both(candle, 7.0, -4.4, 1.1, 0, .6)
    both(cup, 7.1, 2.2, .95, .6, .7)
    both(hourglass, 8.5, -7.2, 1.3, .3, .6)
    both(quill, 6.9, -1.2, 1.0, .9, .5)
    both(plant, 9.6, .4, 1.4, 0, .8)
    both(scroll, 3.2, 7.0, 1.0, .25, .9)
    both(books, -3.6, 8.6, 1.3, -.3, 1.2)
    both(candle, .4, 9.4, 1.3, 0, .6)


def spring():
    colours({"grass": "8fbf6b", "moss": "5f9a4f", "path": "d9cdb2", "soil": "7a5a45", "stonework": "a9a79d", "rock": "8f9493", "wood": "5d4038",
             "plaster": "f1e8d8", "tiles": "3f5564", "lacquer": "bf4436", "pool": "3f6b6b", "lily": "5fa05a", "window": "6b4a3a", "scale": "f0793a",
             "white": "f5efe6", "beak": "3a3030", "sea": "3f8fa0", "heart": "ffd45a"},
            shine={"gold": "d8b25a"}, leaf={"blossom": "f2a3bd", "petal": "fbd3df", "deepblossom": "e27fa3", "blade": "6fae55", "lotus": "f7b8cf", "fin": "f7efe4",
                                            "wing": "fbd38a"},
            water={"water": "ffffff"}, glow={"lamp": "ffcf7a"}, frame={"frame": "ffffff"}, trim={"trim": "ffffff"})
    ground(flattened(meadow, [(7.9, 4.0, 1.9)]), lambda x, y, d, z, steep: blend(blend("grass", "moss", .5 + bumps(x, y, .5, 4) * 1.6), "petal", max(0, bumps(x, y, 1.1, 9) - .12) * 1.6))
    frame(petals("trim"))

    def gate():
        """A torii."""
        for x in (-.8, .8):
            rod("lacquer", (x * 1.06, 0, -.05), (x, 0, 1.75), .1, .085, 12)
            lathe("stonework", [(.17, 0), (.18, .1), (.12, .14)], (x * 1.06, 0, 0), 12)
        box("lacquer", (0, 0, 1.38), (2.1, .12, .13), bevel=.02)
        tube("lacquer", [(-1.25, 0, 1.9), (-.6, 0, 1.79), (.6, 0, 1.79), (1.25, 0, 1.9)], [.11] * 4, sides=4, steps=4)
        tube("tiles", [(-1.32, 0, 2.02), (-.6, 0, 1.9), (.6, 0, 1.9), (1.32, 0, 2.02)], [.1] * 4, sides=4, steps=4)
        box("gold", (0, -.07, 1.6), (.24, .05, .3), bevel=.01)

    both(pagoda(3), 9.7, 8.7, 1.2, -.75, 1.9)
    both(pond(), 7.9, 4.0, 1.05, .9, 1.9)
    both(bridge(), 7.9, 4.0, 1.05, .9 + math.pi / 2, 0)
    both(gate, -7.2, 6.9, 1.15, .78, 1.3)
    both(steps(6), -5.9, 5.7, 1, 2.35, .4)
    for x, y in ((5.75, 5.55), (6.0, -5.6), (5.75, -1.3)):
        both(lantern, x, y, .8, 0, .4)
    scatter(26, nature.models(tree(["blossom", "petal", "deepblossom"]), 5), (.75, 2.5), 1.65, near=1.1)
    scatter(12, bush("moss", "petal"), (.5, 1.0), .5)
    scatter(12, rock("rock", "moss"), (.35, .9), .45)
    scatter(34, bloom("petal"), (.6, 1.1), .34, 5, .3, .25)
    scatter(30, tuft(), (.5, .9), .5, 7, .3, .2)
    scatter(46, nature.models(litter(["blossom", "petal"]), 3), (.7, 1.1), .1, 7, .3, .25)
    mover("koi", fish("scale", "fin"))
    mover("butterfly", butterfly())


def summer():
    colours({"sand": "ecd3a0", "wet": "c4a271", "dune": "f6e4bc", "grass": "8db565", "soil": "c9a672", "stonework": "a98a62", "rock": "9c9488", "wood": "8d6442",
             "bark": "6d4a30", "cloth": "ec6a52", "white": "faf3e4", "star": "ee7a4c", "shell": "f7ddcb", "hull": "f4efe6", "sail": "fffaf0", "beak": "f2a53c",
             "plume": "fbfaf6", "crab": "e2543a", "sea": "2aa3ad", "towel": "4fb0c6", "moss": "7fa35a", "roof": "c79a5b", "heart": "fcd05a"},
            leaf={"leaf": "3f9447", "young": "94c257", "blade": "86b356", "hibiscus": "f0567a", "wing": "eef1f4", "sail": "fff8ec"},
            water={"water": "ffffff"}, frame={"frame": "ffffff"}, trim={"trim": "ffffff"}, glow={"lamp": "ffd27a"})

    def shore(x, y):
        return 4.6 + bumps(x, y, .28, 2) * 2.4

    islands = ((11.6, -8.2, 2.4), (-11.6, 8.2, 2.4), (-3.4, 13.0, 1.7), (3.4, -13.0, 1.7))

    def beach(x, y, d):
        s = shore(x, y)
        dunes = max(bumps(x, y, .6) + .15, 0) * .4 + .03 * math.sin(x * 5 + bumps(x, y, .8) * 5)
        low = dunes * smooth(s, s - 2.2, d) + .16 - 1.15 * smooth(s - .7, s + 2.6, d)
        for a, b, r in islands:
            low = max(low, 1.15 - 2.0 * smooth(0, r * 1.5, math.hypot(x - a, y - b)) + bumps(x, y, .9, 5) * .3)
        return low

    def paint(x, y, d, z, steep):
        c = blend("sand", "dune", .4 + bumps(x, y, .7, 4) * 1.5 + math.sin(x * 5 + bumps(x, y, .8) * 5) * .18)
        c = blend(c, "wet", smooth(.16, .0, z) * smooth(1.4, 1.8, d))
        return blend(c, "grass", smooth(.55, .85, z + bumps(x, y, 1.5) * .3) * (d > 5))

    ground(beach, paint, water=.05, deep=.95)

    def relief():
        # A shell.
        for i in range(5):
            a = math.pi * (i + 1) / 6
            rod("trim", (0, -.07, .004), (.13 * math.cos(a), -.07 + .17 * math.sin(a), .008), .012, .032, 6)
        ball("trim", (0, -.075, .008), .035, (1.4, .8, .6), 8)

    frame(relief)

    def parasol():
        rod("wood", (0, 0, -.05), (.12, 0, 1.15), .028, sides=8)
        points, n = [], 16
        for r, z in ((.02, 1.24), (.42, 1.12), (.76, .86)):
            points += [(.13 + r * math.cos(a), r * math.sin(a), z - (.05 if k % 2 and r > .7 else 0)) for k, a in enumerate(ANGLES(n))]
        for i in range(n):
            j = (i + 1) % n
            slot = "cloth" if i // 2 % 2 else "white"
            f = [(i, n + i, n + j, j), (n + i, 2 * n + i, 2 * n + j, n + j)]
            mesh_part(slot, points, f + [q[::-1] for q in f])
        box("towel", (.95, .25, .035), (.6, 1.3, .03), (0, 0, 8), bevel=.01)
        for y in (-.2, .1, .4):
            box("white", (.95 - y * .14, .25 + y, .053), (.6, .09, .01), (0, 0, 8), bevel=0)
        ball("cloth", (1.0, 1.15, .14), .14, segments=12)

    def starfish():
        points = [(0, 0, .09)]
        for i in range(10):
            a, r = i * math.tau / 10, .3 if i % 2 == 0 else .12
            points += [(r * math.cos(a), r * math.sin(a), .035), (r * 1.05 * math.cos(a), r * 1.05 * math.sin(a), -.01)]
        faces = []
        for i in range(10):
            j = (i + 1) % 10
            faces += [(0, 1 + 2 * i, 1 + 2 * j), (1 + 2 * i, 2 + 2 * i, 2 + 2 * j, 1 + 2 * j)]
        mesh_part("star", points, faces)

    def seashell():
        for i in range(8):
            a = i * .85
            ball("shell", (.17 * (1 - i / 9) * math.cos(a), .17 * (1 - i / 9) * math.sin(a), .06 + i * .022), .1 * (1 - i / 10), segments=9)

    def castle():
        box("dune", (0, 0, .15), (.9, .9, .36), bevel=.04, taper=.9)
        for x in (-.4, .4):
            for y in (-.4, .4):
                rod("dune", (x, y, 0), (x, y, .55), .19, .16, 12)
                rod("dune", (x, y, .55), (x, y, .8), .2, .01, 12)
        rod("dune", (0, 0, .3), (0, 0, .85), .22, .18, 12)
        rod("dune", (0, 0, .85), (0, 0, 1.15), .24, .01, 12)
        rod("wood", (0, 0, 1.1), (0, 0, 1.45), .012, sides=5)
        mesh_part("cloth", [(0, 0, 1.43), (.22, 0, 1.36), (0, 0, 1.28)], [(0, 1, 2), (0, 2, 1)])

    def hut():
        box("wood", (0, 0, .28), (2.0, 1.7, .08), bevel=.01)
        for x in (-.85, .85):
            for y in (-.7, .7):
                rod("bark", (x, y, -.5), (x, y, 1.35), .06, sides=8)
        for i in range(9):
            box("wood", (-.84 + i * .21, .7, .75), (.17, .05, .95), bevel=.01)
        for k, (r, z) in enumerate(((1.35, 1.2), (1.02, 1.5), (.66, 1.8))):
            roofing("roof", z, r, r * .55, .42, .05, 3)
        rod("lamp", (0, -.6, .95), (0, -.6, 1.1), .06, .05, 8)

    def jetty():
        for i in range(17):
            box("wood", (i * .27, chance.uniform(-.02, .02), .42), (.235, .9, .05), (0, 0, chance.uniform(-2, 2)), bevel=.008)
        for i in range(6):
            for y in (-.42, .42):
                rod("bark", (i * .86, y, -.9), (i * .86, y, .58), .055, sides=8)
        rod("bark", (4.3, .42, .3), (4.3, .42, .95), .05, sides=8)

    def rowing():
        sailing("cloth", "sail")()
        for part in parts[2:]:
            bpy.data.objects.remove(part)
        del parts[2:]
        for x in (-.2, .2):
            box("wood", (x, 0, .22), (.1, .42, .03), bevel=0)
        rod("wood", (-.1, -.5, .3), (.1, .5, .33), .02, sides=6)

    palms = nature.models(palm, 5)
    both(hut, 9.9, 7.0, 1.0, .75, 1.6)
    both(jetty, -8.2, -5.6, 1.0, math.pi + .35, .8, z=-.42)
    for x, y in ((6.6, -5.3), (5.9, 6.3)):
        both(parasol, x, y, 1.05, .7, 1.2)
    both(castle, -6.0, 2.6, .8, .3, .7)
    both(rowing, 7.5, 1.9, 1.1, .8, .8, sink=-.0)
    for x, y, r in islands:
        for q, w, s in ((.25, .1, 1.7), (-.35, .3, 1.45), (.05, -.4, 1.3)):
            put(palms, x + q * r, y + w * r, s, chance.uniform(0, 6), .3)
        put(rock("rock", "moss"), x - .5 * r, y - .3 * r, 1.4, 1, .3)
    dry = lambda x, y, d, z: z > .16
    scatter(20, palms, (.9, 2.2), 1.85, 6, near=1.2, wide=.62, where=dry)
    scatter(18, rock("rock"), (.35, 1.1), .45, 8)
    scatter(12, starfish, (.55, .9), .1, 4, .35, .3, where=dry)
    scatter(18, seashell, (.6, 1.0), .25, 4, .3, .25, where=dry)
    scatter(18, bloom("hibiscus"), (.8, 1.4), .34, 4.5, .4, .25, where=dry)
    scatter(26, tuft(), (.6, 1.1), .5, 5, .35, .22, where=dry)
    scatter(12, fern("young"), (.7, 1.3), .5, 5, .5, .4, where=dry)
    mover("boat", sailing())
    mover("gull", bird())

    def crab():
        ball("crab", (0, 0, .1), .13, (.8, 1.25, .6), 10)
        for way in (-1, 1):
            for x in (-.06, .0, .06):
                tube("crab", [(x, way * .1, .1), (x * 1.6, way * .24, .15), (x * 2, way * .3, .0)], [.018, .016, .008], sides=4, steps=1)
            rod("crab", (.08, way * .12, .1), (.19, way * .17, .13), .02, .03, 6)
            ball("crab", (.23, way * .16, .14), .05, (1.2, .7, .7), 7)
            ball("beak", (.09, way * .05, .2), .022, segments=6)

    mover("crab", crab)


def autumn():
    colours({"grass": "a89048", "moss": "72803a", "path": "b58c56", "leafy": "c07a34", "soil": "5e4230", "stonework": "8b8172", "rock": "857f76", "wood": "553a2a", "bark": "6a4a34",
             "cap": "b83a2a", "foam": "efe5d2", "pumpkin": "e07a22", "stalk": "6d7a3a", "roof": "7a4630", "plaster": "d8c19a", "window": "4a2f22", "sea": "4f7f86", "pool": "3f5650",
             "lily": "c98a3a", "beak": "2f2620", "fur": "b5622e"},
            leaf={"amber": "e59427", "russet": "bf4a24", "gold": "f2bf45", "blade": "b39a48", "fern": "b9822f", "wing": "f0a13a", "lotus": "bf4a24"}, water={"water": "ffffff"},
            glow={"lamp": "ffc25e"}, frame={"frame": "ffffff"}, trim={"trim": "ffffff"})
    ground(flattened(meadow, [(-8.4, 6.4, 2.1)]), lambda x, y, d, z, steep: blend(blend("grass", "moss", .5 + bumps(x, y, .45, 4) * 1.8), "leafy", smooth(-.05, .4, bumps(x, y, .9, 9))))

    def relief():
        # A leaf with its veins.
        points = [(0, -.1, .012), (.06, -.02, .012), (.045, .06, .014), (0, .15, .008), (-.045, .06, .014), (-.06, -.02, .012), (0, .02, .036)]
        mesh_part("trim", points, [(6, i, (i + 1) % 6) for i in range(6)])
        rod("trim", (0, -.17, .008), (0, .1, .03), .009, sides=5)

    frame(relief)

    def mushrooms():
        for x, y, s in ((0, 0, 1), (.24, .1, .65), (-.1, .22, .5)):
            rod("foam", (x, y, -.02), (x, y, .26 * s), .06 * s, .045 * s, 9)
            lathe("cap", [(.19 * s, .22 * s), (.18 * s, .27 * s), (.1 * s, .36 * s), (.01, .39 * s)], (x, y, 0), 14)
            for a in ANGLES(5, x):
                ball("foam", (x + .115 * s * math.cos(a), y + .115 * s * math.sin(a), .325 * s), .022 * s, segments=6)

    def log():
        tube("bark", [(-.8, 0, .18), (-.2, .05, .2), (.8, .1, .18)], [.21, .2, .19], sides=11, steps=4)
        for x, y in ((-.81, 0), (.81, .1)):
            rod("foam", (x - .01, y, .18), (x + .01, y, .18), .155, sides=11)
        rod("bark", (.1, 0, .3), (.28, -.12, .6), .06, .035, 7)
        nature.capped("moss")
        for x in (-.4, -.25, .45):
            lathe("cap", [(.07, 0), (.05, .05), (.005, .06)], (x, .1, .38), 9)

    def pumpkins():
        for x, y, r in ((0, 0, .27), (.42, .16, .19)):
            for a in ANGLES(8):
                ball("pumpkin", (x + r * .42 * math.cos(a), y + r * .42 * math.sin(a), r * .72), r * .6, (.8, .8, 1.15), 8)
            tube("stalk", [(x, y, r * 1.3), (x + .02, y, r * 1.55), (x + .08, y, r * 1.7)], [.035, .028, .03], sides=5, steps=1)

    def cabin():
        box("stonework", (0, 0, .08), (1.9, 1.5, .2), bevel=.03)
        for i in range(6):
            for y in (-.62, .62):
                rod("wood", (-.92, y, .24 + i * .135), (.92, y, .24 + i * .135), .072, sides=8)
            for x in (-.8, .8):
                rod("wood", (x, -.74, .24 + i * .135), (x, .74, .24 + i * .135), .072, sides=8)
        for way in (-1, 1):
            box("roof", (0, way * .46, 1.33), (2.1, 1.22, .09), (-way * 42, 0, 0), bevel=.015)
            for i in range(5):
                box("wood", (0, way * (.1 + i * .19), 1.67 - i * .172), (2.12, .05, .05), (-way * 42, 0, 0), bevel=0)
            box("lamp", (way * .45, -.7, .62), (.32, .06, .32), bevel=0)
            mesh_part("wood", [(way * .82, -.68, 1.0), (way * .82, .68, 1.0), (way * .82, 0, 1.66)], [(0, 1, 2), (0, 2, 1)])
        box("window", (0, -.7, .52), (.36, .06, .66), bevel=0)
        box("stonework", (.5, .3, 1.7), (.26, .26, .75), bevel=.02)

    def fence():
        for x in (-.7, 0, .7):
            rod("wood", (x, 0, -.05), (x + .02, 0, .55), .05, .04, 6)
        for z in (.2, .42):
            rod("wood", (-.85, .02, z), (.85, -.02, z + .03), .03, sides=6)

    def fox():
        ball("fur", (0, 0, .24), .13, (1.8, .8, .9), 10)
        ball("fur", (.27, 0, .37), .095, segments=10)
        rod("fur", (.32, 0, .36), (.44, 0, .33), .05, .012, 7)
        tube("fur", [(-.2, 0, .24), (-.4, .04, .3), (-.58, .08, .22)], [.05, .09, .02], sides=8, steps=3)
        ball("foam", (-.57, .08, .22), .045, segments=7)
        for way in (-1, 1):
            rod("fur", (.25, way * .05, .43), (.24, way * .07, .54), .035, .004, 5)
            for x in (-.15, .15):
                rod("beak", (x, way * .06, 0), (x, way * .06, .2), .022, .035, 6)

    both(cabin, 9.4, 8.2, 1.3, -.75, 1.9)
    both(pond(1.9, 1.3), -8.4, 6.4, 1.05, .6, 2)
    both(bridge("wood", "bark"), -8.4, 6.4, 1.0, .6 + math.pi / 2, 0)
    both(log, 6.4, 3.4, 1.0, .5, .9)
    both(pumpkins, 6.3, 5.9, 1.0, 0, .6)
    both(fence, 7.4, 6.4, 1.0, -.8, .8)
    both(fence, 6.6, 7.4, 1.0, -.8, .8)
    both(fox, 6.0, -3.1, .95, 2.4, .5)
    scatter(36, nature.models(tree(["amber", "russet", "gold"], "bark"), 6), (.75, 2.6), 1.65, near=1.0)
    scatter(14, nature.models(mushrooms, 1), (.6, 1.1), .42, 4, .35, .3)
    scatter(12, bush("russet", "cap"), (.45, .9), .5)
    scatter(16, rock("rock", "moss"), (.35, 1), .45)
    scatter(18, fern("fern"), (.6, 1.1), .5, 6, .4, .4)
    scatter(22, tuft(), (.5, .9), .5, 7, .3, .2)
    scatter(80, nature.models(litter(["amber", "russet", "gold"]), 5), (.8, 1.3), .1, 8, .3, .25)
    mover("butterfly", butterfly())


def winter():
    colours({"snow": "eef3f8", "blue": "c3d6e6", "rock": "707e8d", "soil": "8fa6ba", "stonework": "93a7b8", "wood": "5f412c", "sea": "6fb0cc", "wall": "c4d3e0", "roof": "3f6484",
             "carrot": "f0862e", "coal": "2c3138", "scarf": "c2443c", "plume": "f4f6f8", "beak": "3a3a40", "pool": "8cc0d6"},
            leaf={"pine": "2c6652", "wing": "e6ebf0"}, water={"water": "ffffff"}, shine={"ice": "9fdcf2", "gold": "d9c07a"},
            veil={"aurora": "ffffff"}, glow={"lamp": "ffc15a"}, frame={"frame": "ffffff"}, trim={"trim": "ffffff"})
    palette["cap"] = palette["snow"]
    lakes = ((8.4, -5.2, 2.7), (-8.4, 5.2, 2.7))

    def snowfield(x, y, d):
        z = max(bumps(x, y) + .45, 0) * .5 + smooth(3.5, 10, d) * max(bumps(x, y, .2, 8) + .42, 0) * 3.4
        for a, b, r in lakes:
            z = z + (-.3 - z) * smooth(r * 1.35, r * .8, math.hypot(x - a, (y - b) * 1.15) + bumps(x, y, .7) * .8)
        return z

    ground(snowfield, lambda x, y, d, z, steep: blend(blend("blue", "snow", .75 + bumps(x, y, .7, 4)), "rock", smooth(.75, 1.15, steep + bumps(x, y, 1.6) * .3)),
           water=-.08, deep=.3)

    def relief():
        for a in ANGLES(6):
            c, s = math.cos(a), math.sin(a)
            rod("trim", (0, 0, .012), (.14 * c, .14 * s, .012), .013, .008, 5)
            for b in (-.6, .6):
                rod("trim", (.075 * c, .075 * s, .012), (.075 * c + .05 * math.cos(a + b), .075 * s + .05 * math.sin(a + b), .012), .009, .005, 4)
        ball("trim", (0, 0, .012), .026, segments=8)

    frame(relief)

    def crystals():
        for _ in range(6):
            a, lean, tall = chance.uniform(0, math.tau), chance.uniform(.05, .45), chance.uniform(.45, 1)
            c, s = math.cos(a), math.sin(a)
            foot = Vector((.14 * c, .14 * s, -.05))
            tip = Vector(((.12 + lean * tall) * c, (.12 + lean * tall) * s, tall))
            r = .1 * tall + .04
            rod("ice", foot, foot.lerp(tip, .78), r * .8, r, 6)
            rod("ice", foot.lerp(tip, .78), tip, r, .004, 6)

    def snowman():
        for z, r in ((.2, .28), (.56, .2), (.83, .14)):
            ball("snow", (0, 0, z), r, segments=16)
        rod("carrot", (.12, 0, .83), (.32, 0, .81), .035, .005, 8)
        for y in (-.055, .055):
            ball("coal", (.13, y, .88), .02, segments=6)
            rod("wood", (0, y * 3, .6), (.05, y * 8, .8), .018, .01, 5)
        for z in (.48, .56, .64):
            ball("coal", (.195, 0, z), .02, segments=6)
        ring("scarf", (0, 0, .71), .13, .04)
        rod("scarf", (.1, .08, .7), (.16, .1, .46), .04, .045, 6)
        rod("coal", (0, 0, .94), (0, 0, .97), .18, sides=16)
        rod("coal", (0, 0, .96), (0, 0, 1.15), .11, .115, 16)

    def cabin():
        for i in range(6):
            for y in (-.5, .5):
                rod("wood", (-.78, y, .07 + i * .135), (.78, y, .07 + i * .135), .072, sides=8)
            for x in (-.66, .66):
                rod("wood", (x, -.62, .07 + i * .135), (x, .62, .07 + i * .135), .072, sides=8)
        for way in (-1, 1):
            mesh_part("wood", [(way * .66, -.56, .8), (way * .66, .56, .8), (way * .66, 0, 1.4)], [(0, 1, 2), (0, 2, 1)])
            box("snow", (0, way * .36, 1.14), (1.8, 1.02, .16), (-way * 42, 0, 0), bevel=.06)
            for x in (-.38, .38):
                box("lamp", (x, way * .57, .45), (.26, .05, .28), bevel=0)
        box("coal", (0, -.57, .33), (.26, .05, .55), bevel=0)
        box("rock", (.35, .2, 1.45), (.22, .22, .6), bevel=.02)
        nature.capped("snow", len(parts) - 1)
        for i in range(8):
            rod("ice", (-.75 + i * .21, -.75, .8), (-.75 + i * .21, -.75, .62 - .08 * (i % 3)), .025, .002, 5)

    def castle():
        def tower(x, y, r, tall):
            lathe("wall", [(r * 1.12, -.2), (r, .3), (r * .94, tall), (r * 1.18, tall + .1), (r * 1.18, tall + .26), (r * .95, tall + .26)], (x, y, 0), 16)
            for a in ANGLES(8):
                box("wall", (x + r * 1.07 * math.cos(a), y + r * 1.07 * math.sin(a), tall + .32), (.1, .1, .14), (0, 0, math.degrees(a)), bevel=0)
            lathe("roof", [(r * 1.08, tall + .24), (r * .5, tall + .24 + r * 1.7), (.01, tall + .24 + r * 3.1)], (x, y, 0), 16)
            ball("gold", (x, y, tall + .26 + r * 3.1), .05, segments=7)
            for a in ANGLES(4, .4):
                box("lamp", (x + r * .97 * math.cos(a), y + r * .97 * math.sin(a), tall * .7), (.05, .1, .24), (0, 0, math.degrees(a)), bevel=0)

        box("wall", (0, 0, .55), (2.0, 1.5, 1.4), bevel=.02)
        for i in range(9):
            for y in (-.75, .75):
                box("wall", (-.92 + i * .23, y, 1.31), (.12, .1, .14), bevel=0)
        roofing("roof", 1.25, .8, .1, .9, .02, 3)
        for x, y, r, tall in ((-1.05, -.8, .34, 1.7), (1.05, -.8, .34, 1.7), (-1.05, .8, .34, 1.9), (1.05, .8, .34, 1.9), (0, .25, .4, 2.5)):
            tower(x, y, r, tall)
        box("coal", (0, -.76, .35), (.5, .06, .9), bevel=0)
        nature.capped("snow")

    both(castle, 9.7, 9.0, 1.25, -.78, 2.1)
    both(cabin, -7.9, 7.9, 1.15, .75, 1.4)
    both(snowman, 6.2, 5.6, 1.0, -2.4, .5)
    for x, y, r in lakes:
        taken.append((x, y, r * .95))
    for i in range(2):
        turn = i * math.pi
        line = [(math.cos(a + turn) * 13.6, math.sin(a + turn) * 13.6) for a in [math.pi * (.27 + .023 * k + .012 * math.sin(k * 1.3)) for k in range(22)]]
        sheet("aurora", line, .8, 4.1)
    scatter(36, nature.models(pine, 4), (.65, 2.7), 1.78, near=.9, wide=.42)
    scatter(18, crystals, (.35, .9), 1.05, 5, .4, .35)
    scatter(22, rock("rock", "snow"), (.4, 1.2), .45)
    mover("bird", bird())


def desert():
    colours({"sand": "e6bd7c", "dune": "f0d29a", "shadow": "c98f52", "soil": "b97f48", "stonework": "d0ab74", "rock": "a87f55", "brick": "d9b47e", "wood": "6d4a30", "bark": "7a5638",
             "clay": "b5603a", "cactus": "5c8f55", "blue": "2f7f93", "cloth": "b8503a", "sea": "3f9f9a", "pool": "4f8f7a", "plume": "5b4436", "beak": "d9a03c", "lily": "6fa860", "camel": "bd8a56", "white": "f3e6cc"},
            shine={"gold": "e0b04c"}, leaf={"leaf": "5f9a4a", "young": "a5bf5c", "blade": "a89a52", "wing": "4a382e", "lotus": "f2c0a8", "bud": "ee6a7a"}, water={"water": "ffffff"},
            frame={"frame": "ffffff"}, trim={"trim": "ffffff"}, glow={"lamp": "ffb648"})

    def dunes(x, y, d):
        # Long on the side of the wind, and steep on the other.
        wave = (x * .2 + y * .13 + bumps(x, y, .11) * 1.1) % 1
        crest = smooth(0, .7, wave) * smooth(1, .7, wave)
        return crest * (.25 + smooth(2, 9, d) * 1.35) + .02 * math.sin(x * 7 + y * 4 + bumps(x, y, .7) * 6)

    ground(flattened(dunes, [(9.2, 1.4, 2.0), (-9.0, 7.8, 2.0), (8.0, -4.0, 1.4)]), lambda x, y, d, z, steep: blend(blend("sand", "dune", .5 + bumps(x, y, .5, 4) + math.sin(x * 7 + y * 4 + bumps(x, y, .7) * 6) * .3), "shadow", smooth(.45, 1.1, steep)))

    def relief():
        # A winged sun.
        ball("trim", (0, 0, .01), .05, (1, 1, .5), 12)
        for way in (-1, 1):
            for i in range(3):
                rod("trim", (way * .05, .035 - i * .035, .008), (way * (.3 - i * .06), .05 - i * .045, .008), .018, .008, 5)

    frame(relief)

    def pyramid():
        n = 11
        for i in range(n):
            w = 3.7 * (1 - i / n) + .1
            box("brick", (0, 0, .12 + i * .235), (w, w, .24), bevel=.012)
        box("gold", (0, 0, .12 + n * .235), (.3, .3, .34), bevel=0, taper=.02)
        box("shadow", (0, -1.72, .3), (.5, .5, .7), bevel=.02)
        box("wood", (0, -1.98, .25), (.28, .02, .5), bevel=0)

    def temple():
        for i in range(3):
            box("stonework", (0, 0, .05 + i * .1), (3.4 - i * .25, 2.2 - i * .25, .11), bevel=.01)
        first = len(parts)
        for x in (-1.2, -.4, .4, 1.2):
            for y in (-.75, .75):
                lathe("brick", [(.2, .35), (.21, .42), (.16, .5), (.15, 1.35), (.24, 1.6), (.24, 1.66)], (x, y, 0), 14)
                ring("blue", (x, y, 1.33), .155, .02)
        box("brick", (0, 0, 1.76), (3.1, 2.0, .2), bevel=.02)
        box("brick", (0, 0, 1.92), (3.3, 2.2, .12), bevel=.02, taper=1.04)
        for i in range(7):
            box("blue" if i % 2 else "cloth", (-1.2 + i * .4, -1.005, 1.76), (.2, .03, .12), bevel=0)
        box("shadow", (0, .2, .95), (1.5, .9, 1.4), bevel=.01)
        ball("gold", (0, -1.09, 1.9), .12, (1, .4, 1), 12)

    def sphinx():
        """A lion's body with a crowned head."""
        box("stonework", (0, 0, .12), (2.3, .95, .26), bevel=.02)
        ball("brick", (-.35, 0, .55), .42, (1.7, .85, .85), 14)
        box("brick", (.3, 0, .5), (.8, .55, .5), bevel=.1)
        for way in (-1, 1):
            box("brick", (.75, way * .22, .33), (.85, .19, .18), bevel=.05)
            ball("brick", (-.75, way * .32, .4), .24, (1.2, .6, 1), 10)
        box("brick", (.45, 0, .85), (.42, .4, .4), bevel=.08)
        ball("brick", (.52, 0, 1.12), .2, (1, .9, 1.2), 14)
        for way in (-1, 1):
            plate("blue", [(way * .1, 1.36), (way * .27, 1.2), (way * .33, .82), (way * .17, .85)], .16, x=.42, bevel=.02)
            ball("wood", (.7, way * .07, 1.15), .022, segments=6)
        box("gold", (.45, 0, 1.38), (.3, .34, .08), bevel=.02)

    def obelisk():
        box("stonework", (0, 0, .1), (.75, .75, .24), bevel=.02)
        box("brick", (0, 0, 1.15), (.44, .44, 1.9), bevel=.01, taper=.66)
        box("gold", (0, 0, 2.23), (.29, .29, .26), bevel=0, taper=.02)
        for i in range(6):
            for s in (-1, 1):
                box("shadow", (.03 * (i % 3 - 1), s * (.212 - i * .0125), .5 + i * .25), (.14, .02, .09), bevel=0)
                box("shadow", (s * (.212 - i * .0125), .03 * (i % 2), .5 + i * .25), (.02, .14, .09), bevel=0)

    def cactus():
        def ribbed(points, radii):
            tube("cactus", points, radii, sides=9, steps=3)
        ribbed([(0, 0, -.05), (0, 0, .5), (.01, 0, .98), (.01, 0, 1.08)], [.14, .16, .14, .05])
        for way, z in ((1, .42), (-1, .58)):
            ribbed([(0, 0, z), (way * .28, 0, z + .02), (way * .33, 0, z + .3), (way * .33, 0, z + .4)], [.08, .09, .085, .03])
        cards("bud", [(Vector((.01, 0, 1.06)), Vector((math.cos(a), math.sin(a), 1))) for a in ANGLES(5)], .07, loose=0)

    def jars():
        for x, y, s in ((0, 0, 1), (.36, .12, .75), (.1, -.32, .6)):
            lathe("clay", [(r * s, z * s) for r, z in ((.1, 0), (.2, .15), (.21, .3), (.1, .45), (.14, .52), (.1, .5), (.08, .44))], (x, y, 0), 14)
            ring("white", (x, y, .3 * s), .212 * s, .012 * s)

    def tent():
        n = 8
        points = [(0, 0, 1.3)] + [(1.0 * math.cos(a), 1.0 * math.sin(a), .55 if k % 2 == 0 else .48) for k, a in enumerate(ANGLES(n))]
        points += [(1.08 * math.cos(a), 1.08 * math.sin(a), 0) for a in ANGLES(n)]
        for i in range(n):
            j = (i + 1) % n
            f = [(0, 1 + i, 1 + j)] + ([(1 + i, 9 + i, 9 + j, 1 + j)] if i != 6 else [])
            mesh_part("cloth" if i % 2 else "white", points, f + [q[::-1] for q in f])
        rod("wood", (0, 0, 0), (0, 0, 1.45), .03, sides=6)

    def camel():
        ball("camel", (0, 0, .75), .24, (1.6, .8, .85), 12)
        ball("camel", (-.03, 0, 1.0), .16, (1, .8, 1), 10)
        tube("camel", [(.3, 0, .72), (.5, 0, .72), (.6, 0, 1.0), (.66, 0, 1.15)], [.12, .09, .07, .07], sides=8, steps=3)
        ball("camel", (.74, 0, 1.17), .075, (1.6, .8, .85), 9)
        box("cloth", (-.03, 0, .97), (.4, .43, .08), bevel=.03)
        for x in (-.25, .25):
            for way in (-1, 1):
                rod("camel", (x, way * .1, 0), (x, way * .11, .65), .035, .06, 7)

    both(pyramid, 10.2, 9.0, 1.3, .3, 2.7)
    both(temple, -9.0, 7.8, 1.2, .75, 2.0)
    both(sphinx, 8.0, -4.0, 1.25, 2.7, 1.3)
    both(obelisk, 6.4, 6.2, 1.1, .2, .5)
    both(obelisk, -6.4, 5.5, 1.0, .2, .5)
    both(pond(1.8, 1.3), 9.2, 1.4, 1.0, .3, 2)
    both(tent, 6.8, -7.6, 1.0, .4, 1.1)
    both(camel, 7.1, 3.4, .95, 2.2, .7)
    palms = nature.models(palm, 3)
    for x, y, s in ((7.6, .2, 1.3), (10.8, .3, 1.8), (10.9, 2.6, 1.9), (9.4, 3.2, 1.6)):
        both(palms, x, y, s, chance.uniform(0, 6), .3)
    scatter(12, pillar("brick", cap="dune"), (.55, 1.2), 1.7, 6, near=.9)
    scatter(16, cactus, (.55, 1.3), 1.15, 8)
    scatter(26, rock("rock", "dune"), (.35, 1.2), .45)
    scatter(12, jars, (.6, 1.0), .55, 4, .4, .4)
    scatter(26, tuft(), (.5, .9), .5, 7, .35, .2)
    mover("vulture", bird())


def jungle():
    colours({"grass": "4b7f42", "moss": "6f9f45", "path": "6a5a3e", "soil": "4a3a2a", "stonework": "8f9483", "rock": "686e62", "wood": "54402d", "bark": "4a3826", "sea": "3f8f80", "pool": "2f5f52",
             "lily": "5fa04f", "beak": "f2b23c", "plume": "d8392f", "shadow": "3a4036", "cliff": "7a7f6e"},
            leaf={"leaf": "3a8a48", "young": "8cc152", "deep": "23633d", "blade": "5fa048", "orchid": "e2558a", "wing": "2f7fd0", "lotus": "f4a8cc", "heart": "ffd45a"},
            shine={"gold": "d2a648"}, water={"water": "ffffff"}, veil={"fall": "ffffff"}, glow={"rune": "ffffff"}, frame={"frame": "ffffff"}, trim={"trim": "ffffff"})
    ground(flattened(meadow, [(-7.45, 7.05, 1.8)]), lambda x, y, d, z, steep: blend(blend("grass", "moss", .5 + bumps(x, y, .5, 4) * 1.9), "path", smooth(.12, .4, bumps(x, y, .7, 9))))

    def relief():
        # A stepped sign with a shining stone.
        for r, z in ((.13, .012), (.09, .03)):
            box("trim", (0, 0, z - .006), (r * 2, r * 2, .02), (0, 0, 45), bevel=.004)
        ball("rune", (0, 0, .03), .032, (1, 1, .7), 8)

    frame(relief)

    def temple():
        first = len(parts)
        for i in range(6):
            w = 3.4 - i * .46
            box("stonework", (0, 0, .17 + i * .34), (w, w, .3), bevel=.025, taper=.96)
            box("stonework", (0, 0, .34 + i * .34), (w * 1.0, w * 1.0, .06), bevel=.01)
        for i in range(14):
            for side in range(4):
                a = side * math.pi / 2
                r = 1.86 - i * .1
                box("rock", (r * math.sin(a), -r * math.cos(a), .07 + i * .146), (.72, .16, .15), (0, 0, math.degrees(a)), bevel=0)
        box("stonework", (0, 0, 2.35), (.95, .95, .62), bevel=.02)
        box("stonework", (0, 0, 2.72), (1.15, 1.15, .14), bevel=.02)
        for i in range(5):
            box("stonework", (-.4 + i * .2, 0, 2.88), (.12, .3, .2), bevel=.01)
        nature.capped("moss", first)
        for side in range(4):
            a = side * math.pi / 2
            c, s = math.cos(a), math.sin(a)
            box("shadow", (.48 * s, -.48 * c, 2.3), (.34, .04, .46), (0, 0, math.degrees(a)), bevel=0)
            for k in range(3):
                for way in (-1, 1):
                    x, y = way * (.62 + .24 * k), 1.695 - .23 * k
                    ball("rune", (x * c + y * s, x * s - y * c, .2 + .34 * k), .055, (1, 1, 1), 6)

    def cascade():
        """A cliff with a waterfall that ends in a pool."""
        first = len(parts)
        for x, y, w, z in ((-1.25, .5, 1.0, 1.6), (1.25, .5, 1.0, 1.9), (0, .95, 1.9, 2.2), (-.75, .2, .6, .9), (.85, .15, .6, 1.1), (-1.9, .7, .8, 1.0), (1.95, .6, .8, 1.2)):
            bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=3, radius=1, location=(x, y, 0))
            part = bpy.context.object
            for v in part.data.vertices:
                n = v.co.normalized()
                k = 1 + round(noise.noise(n * 2.1 + Vector((x * 3, y, 0))) * 5) / 5 * .5
                v.co = (n.x * k * w * .62, n.y * k * w * .5, n.z * k * z)
            nature.figures.add("cliff", part)
        nature.capped("moss", first)
        sheet("fall", [(-.42 + i * .12, .1 - .12 * math.sin(math.pi * i / 7)) for i in range(8)], -.05, 1.95, .35)
        sheet("fall", [(-.36 + i * .1, .02 - .12 * math.sin(math.pi * i / 7)) for i in range(8)], -.05, 1.8, .35)
        fern("young")()
        for part in parts[-1:]:
            part.location = (-.9, -.2, .55)

    def giant():
        """A tall tree with roots like walls, and hanging vines; 1.75 high."""
        tube("bark", [(0, 0, -.05), (.03, .02, .5), (-.02, 0, 1.0), (0, 0, 1.35)], [.17, .1, .08, .05], sides=8, steps=3)
        for a in ANGLES(5, chance.uniform(0, 1)):
            c, s = math.cos(a), math.sin(a)
            tube("bark", [(.42 * c, .42 * s, -.04), (.2 * c, .2 * s, .12), (.05 * c, .05 * s, .42)], [.03, .06, .05], sides=5, steps=2)
        slot = chance.choice(["leaf", "deep", "leaf"])
        for a in ANGLES(5, chance.uniform(0, 1)):
            r, z = chance.uniform(.3, .42), chance.uniform(1.08, 1.28)
            c, s = math.cos(a), math.sin(a)
            tube("bark", [(0, 0, .85), (r * .5 * c, r * .5 * s, z - .16), (r * c, r * s, z)], [.05, .035, .02], sides=5, steps=1)
            clump(slot, (r * c, r * s, z), chance.uniform(.28, .36), 20, .6, .32)
            q = r + .16
            line = [(q * c, q * s, z), (q * 1.03 * c, q * 1.03 * s, z - .3), (q * c, q * s, z - chance.uniform(.45, .7))]
            tube("moss", line, [.012, .012, .008], sides=4, steps=2)
        clump(slot, (0, 0, 1.42), .36, 24, .65, .32)

    def idol():
        first = len(parts)
        box("stonework", (0, 0, .1), (.78, .7, .22), bevel=.03)
        box("stonework", (0, 0, .68), (.56, .52, 1.0), bevel=.07, taper=.88)
        box("stonework", (0, 0, 1.22), (.66, .6, .14), bevel=.03)
        box("stonework", (.3, 0, .72), (.13, .12, .3), bevel=.03)
        box("stonework", (.27, 0, .92), (.1, .48, .09), bevel=.02)
        for way in (-1, 1):
            box("stonework", (0, way * .32, .7), (.24, .1, .42), bevel=.03)
        nature.capped("moss", first)
        box("shadow", (.275, 0, .42), (.05, .32, .1), bevel=0)
        for way in (-1, 1):
            box("rune", (.262, way * .14, .8), (.05, .12, .07), bevel=0)
        for i in range(3):
            box("rune", (.36 - i * .0, -.2 + i * .2, .12), (.06, .07, .09), (0, 0, 0), bevel=0)

    def stele():
        """A leaning stone with signs that shine."""
        plate("stonework", [(-.3, -.1), (.3, -.1), (.32, .9), (.12, 1.15), (-.2, 1.1), (-.31, .85)], .18, bevel=.03)
        nature.capped("moss")
        for z, shape in ((.25, 0), (.52, 1), (.79, 2)):
            for x in (-.095, .095):
                if shape == 0:
                    ring("rune", (x, 0, z), .08, .014, (0, 90, 0))
                    ball("rune", (x, 0, z), .022, segments=6)
                elif shape == 1:
                    for w in (-.08, 0, .08):
                        box("rune", (x, w, z), (.02, .03, .14), bevel=0)
                else:
                    box("rune", (x, 0, z), (.02, .13, .03), (45, 0, 0), bevel=0)
                    box("rune", (x, 0, z), (.02, .13, .03), (-45, 0, 0), bevel=0)

    both(temple, 9.8, 8.6, 1.15, -.78, 2.3)
    both(cascade, -8.7, 8.3, 1.4, .8, 2.2)
    both(pond(1.6, 1.15), -7.45, 7.05, .95, .8 + 0, 1.5)
    for x, y, turn in ((-6.6, 4.0, -.6), (6.5, 5.4, 3.7)):
        both(idol, x, y, 1.0, turn, .6)
    both(stele, 6.2, -3.4, 1.0, 2.7, .5)
    both(stele, 5.9, .7, .9, 3.3, .5)
    scatter(30, nature.models(giant, 5), (.75, 2.7), 1.85, near=1.0, wide=.45)
    scatter(12, palm, (.8, 1.7), 1.85, 7, near=1.0, wide=.6)
    scatter(34, fern(), (.6, 1.3), .5, 7, .4, .45)
    scatter(18, bush("deep"), (.45, 1.0), .5)
    scatter(18, bloom("orchid"), (.7, 1.3), .34, 5, .3, .25)
    scatter(14, rock("rock", "moss"), (.4, 1.1), .45)
    scatter(9, pillar("stonework", cap="moss"), (.5, 1.0), 1.7, 5, .9)
    scatter(26, tuft(), (.6, 1.1), .5, 7, .3, .2)
    mover("parrot", bird())
    mover("butterfly", butterfly("orchid"))


def volcano():
    colours({"basalt": "3f393d", "ash": "6a5f60", "rock": "57494a", "ember": "8a3f2a", "soil": "2f2629", "stonework": "463b3f", "wood": "3a2a24", "sea": "c2441a", "plume": "2c2629", "beak": "e07a2c", "bone": "d8cdbb"},
            shine={"glass": "2a2630", "iron": "6d625f"}, molten={"lava": "ffffff"}, veil={"smoke": "ffffff"}, glow={"lamp": "ff8a2c"}, leaf={"wing": "3a3036", "dry": "6a5046"},
            frame={"frame": "ffffff"}, trim={"trim": "ffffff"})
    peaks = ((10.4, 8.9, 3.9), (-10.4, -8.9, 3.9))

    def slopes(x, y, d):
        z = max(bumps(x, y) + .4, 0) * .7 + .2 + abs(bumps(x, y, 1.1, 5)) * .3
        # Streams of lava run between the rocks.
        stream = abs(bumps(x, y, .21, 6) + .05)
        z = z + (-.35 - z) * smooth(.075, .03, stream) * smooth(.9, 1.7, d)
        for a, b, tall in peaks:
            far = math.hypot(x - a, y - b) * (1 + bumps(x, y, .7, 9) * .14)
            cone = tall * max(0, 1 - far / 4.4) ** 1.25 * 1.35 + math.sin(math.atan2(y - b, x - a) * 9 + far) * .09 * smooth(0, 2, far)
            if far < 4.4:
                z = max(z, cone) if far > .95 else tall * .92 - .5
        return z

    def paint(x, y, d, z, steep):
        c = blend(blend("basalt", "rock", .5 + bumps(x, y, .5, 4) * 1.8), "ash", smooth(.35, .0, steep) * .5)
        return blend(c, "ember", smooth(.22, -.05, z) * .8 * smooth(1.2, 1.9, d))

    ground(slopes, paint, water=-.02, deep=.4, liquid="lava")

    def relief():
        # Spikes of black glass around an ember.
        for i, x in enumerate((-.13, -.06, .06, .13)):
            rod("trim", (x, 0, -.01), (x * 1.35, 0, .05 if i in (1, 2) else .03), .028, .004, 5)
        ball("lamp", (0, 0, .008), .028, segments=8)

    frame(relief)

    def spikes():
        for x, y, z, r, a in ((0, 0, 1.05, .17, .1), (.2, .08, .7, .13, .35), (-.17, .13, .55, .12, -.3), (.02, -.2, .42, .1, .1), (.3, -.1, .3, .08, .4)):
            foot, tip = Vector((x, y, -.06)), Vector((x + a * z * .6, y + y * z * .6, z))
            rod("glass", foot, foot.lerp(tip, .66), r, r * .72, 5)
            rod("glass", foot.lerp(tip, .66), tip, r * .72, .004, 5)

    def columns():
        for i, (x, y) in enumerate((.27 * (q + r / 2), .234 * r) for q in range(-2, 3) for r in range(-2, 3) if abs(q + r) < 3):
            z = chance.uniform(.25, 1.0) * (1.1 - math.hypot(x, y))
            rod("stonework", (x, y, -.08), (x, y, max(z, .1)), .152, .148, 6)

    def ember():
        rock("basalt")()
        for x, y in ((.12, -.24), (-.2, -.2), (.3, .22)):
            ball("lamp", (x, y, .06), .06, (1, 1, .7), 7)

    def stump():
        tube("wood", [(0, 0, -.05), (.05, 0, .5), (-.05, .04, 1.0)], [.1, .07, .025], sides=7, steps=3)
        for a, z in ((.3, .5), (2.5, .65), (4.4, .8)):
            c, s = math.cos(a), math.sin(a)
            tube("wood", [(0, 0, z), (.2 * c, .2 * s, z + .16), (.34 * c, .34 * s, z + .36)], [.04, .03, .008], sides=5, steps=2)

    def gate():
        """The ruin of a black fortress."""
        for x in (-.75, .75):
            box("stonework", (x, 0, .75), (.55, .6, 1.6), bevel=.03, taper=.88)
            for q in (-.17, .17):
                rod("glass", (x + q, 0, 1.5), (x + q * 1.4, 0, 2.05), .08, .004, 5)
        box("stonework", (0, 0, 1.45), (1.6, .46, .3), bevel=.03)
        for x in (-.75, .75):
            lathe("iron", [(.05, .0), (.12, .06), (.13, .1)], (x, -.38, .95), 10)
            lathe("lamp", [(.1, .08), (.07, .2), (.005, .34)], (x, -.38, .95), 8)
        for i in range(5):
            rod("iron", (-.4 + i * .2, 0, .0), (-.4 + i * .2, 0, 1.3), .022, sides=5)

    def ribs():
        """The bones of something large."""
        tube("bone", [(-.9, 0, .1), (-.3, 0, .2), (.4, 0, .18), (.9, 0, .06)], [.05, .07, .06, .03], sides=7, steps=3)
        for i in range(5):
            x, s = -.6 + i * .3, 1 - abs(i - 2) * .18
            for way in (-1, 1):
                tube("bone", [(x, 0, .17), (x, way * .36 * s, .45 * s), (x + .05, way * .3 * s, .75 * s)], [.035, .03, .006], sides=5, steps=3)

    for i, (x, y, tall) in enumerate(peaks):
        taken.append((x, y, 3.0))
        for k in range(2):
            line = [(x + (.55 + k * .3) * math.cos(a), y + (.55 + k * .3) * math.sin(a)) for a in [q * math.tau / 11 + k for q in range(8)]]
            top = nature.SIGHT * min(nature.beyond(*p) for p in line)
            sheet("smoke", line, land[0](x, y), top, .8)
    both(gate, -8.0, 7.2, 1.25, .75, 1.5)
    both(ribs, 7.2, -3.6, 1.2, .6, 1.0)
    solid = lambda x, y, d, z: z > .12
    scatter(36, spikes, (.45, 1.9), 1.1, where=solid)
    scatter(16, columns, (.6, 1.6), 1.0, wide=.6, where=solid)
    scatter(18, ember, (.45, 1.0), .45, 7, .4, .42, where=solid)
    scatter(12, stump, (.6, 1.5), 1.2, where=solid)
    scatter(26, rock("rock"), (.35, 1.2), .45, where=solid)
    mover("bird", bird())


def sky():
    colours({"grass": "86bf6a", "moss": "5f9f55", "rock": "94806f", "soil": "7d6a5c", "stonework": "e8e0cf", "cloud": "ffffff", "wood": "6b4a3a", "bark": "6b4a3a", "sea": "5fb4dc", "plaster": "f4ecdc", "tiles": "4f7fb5",
             "lacquer": "e8e0cf", "window": "5a7f9f", "plume": "ffffff", "beak": "f0a040", "balloon": "e8604f", "band": "fbe6b8", "basket": "9a6b40", "pool": "4f9fb0", "lily": "6fae62"},
            shine={"gold": "e6bf5c"}, leaf={"leaf": "6fb35c", "blossom": "f4aac4", "blade": "7fbf62", "white": "ffffff", "heart": "ffd45a", "wing": "e8eef6", "lotus": "ffd0e0"},
            veil={"fall": "ffffff"}, water={"water": "ffffff"}, glow={"lamp": "fff0b0"}, frame={"frame": "ffffff"}, trim={"trim": "ffffff"})
    land[0] = lambda x, y: FLOOR

    def relief():
        # A curl of cloud.
        tube("trim", [(-.18, -.03, .006), (-.05, -.045, .012), (.08, -.03, .014), (.1, .04, .014), (.03, .06, .012), (.01, .01, .01)], [.014, .022, .024, .022, .018, .01], sides=6, steps=3)
        ball("trim", (-.14, .025, .008), .032, (1.2, 1, .6), 8)

    frame(relief)

    def island(r, deep, lush=1.0):
        n, rows = 30, []
        points, paints, faces = [], [], []
        for q, z, name in ((.02, .06, "grass"), (.5, .07, "grass"), (.86, .04, "moss"), (1.0, -.04, "moss"), (1.02, -.14, "soil"), (.9, -.3, "rock"),
                           (.7, -.42 * deep, "rock"), (.42, -.68 * deep, "rock"), (.2, -.88 * deep, "rock"), (.03, -deep, "soil")):
            for i, a in enumerate(ANGLES(n)):
                x, y = math.cos(a), math.sin(a)
                w = 1 + bumps(x * 2, y * 2, .9, r) * .3 + (bumps(x * 3, y * 3, 1, z * 3) * .5 if z < -.2 else 0)
                points.append((r * q * w * x, r * q * w * y, z + (bumps(x * 4, y * 4, 1, r + z) * .3 * deep if z < -.3 else 0)))
                paints.append(palette[name] * (.9 + .5 * bumps(x * 3, y * 3, 1.3, z * 5)))
        for j in range(9):
            faces += [(j * n + i, (j + 1) * n + i, (j + 1) * n + (i + 1) % n, j * n + (i + 1) % n) for i in range(n)]
        painted("grass", points, faces, paints)

    trees = nature.models(tree(["blossom", "leaf", "blossom"]), 4)
    pillars = nature.models(pillar("stonework", broken=False), 1)
    broken = nature.models(pillar("stonework"), 3)
    tufts = nature.models(tuft(), 3)
    blooms = nature.models(bloom("white"), 2)
    stones = nature.models(rock("rock", "moss"), 3)
    grasses = nature.models(bush("leaf", "white"), 2)

    # The board itself rests on a large island.
    def home():
        n = 72
        points, paints, faces = [], [], []
        levels = ((4.6, FLOOR, "grass"), (5.4, FLOOR, "grass"), (6.1, FLOOR + .01, "moss"), (6.5, FLOOR - .04, "moss"), (6.62, FLOOR - .2, "soil"), (6.35, FLOOR - .55, "rock"), (5.6, -1.7, "rock"),
                  (4.2, -3.2, "rock"), (2.8, -5.0, "rock"), (1.3, -6.8, "soil"), (.2, -8.2, "soil"))
        for k, (r, z, name) in enumerate(levels):
            for a in ANGLES(n):
                x, y = math.cos(a), math.sin(a)
                square = 4.6 / max(abs(x), abs(y))
                far = square + (max(r, square) - square) * 1.0 if k < 3 else r + max(0, square - 6.2) * .9
                w = 1 + (bumps(x * 4, y * 4, 1, 40 + (k > 4) * k) * (.14 if k < 5 else .34) if k > 1 else 0)
                points.append((far * w * x, far * w * y, z))
                paints.append(palette[name] * (.92 + .5 * bumps(x * 6, y * 6, 1.1, k)))
        faces = [(j * n + i, (j + 1) * n + i, (j + 1) * n + (i + 1) % n, j * n + (i + 1) % n) for j in range(len(levels) - 1) for i in range(n)]
        painted("grass", points, faces, paints)

    home()
    for x, y, s in ((5.4, 1.3, .32), (5.4, -3.4, .32), (1.3, 5.4, .32), (-3.4, 5.4, .32)):
        both(pillars, x, y, s, 0, .3)
    for i, a in enumerate(ANGLES(22, .1)):
        r = 5.62 + (.9 if abs(math.sin(2 * a)) > .8 else 0)
        put((tufts, stones, blooms)[i % 3], r * math.cos(a), r * math.sin(a), .55, a, .3)

    def shrine():
        """A round temple."""
        for i in range(3):
            lathe("stonework", [(.01, .1 + i * .1), (1.25 - i * .13, .1 + i * .1), (1.25 - i * .13, i * .1)], segments=28)
        for a in ANGLES(8):
            lathe("stonework", [(.1, .3), (.07, .36), (.062, 1.2), (.1, 1.27)], (.82 * math.cos(a), .82 * math.sin(a), 0), 10)
        lathe("stonework", [(.7, 1.27), (.98, 1.27), (1.0, 1.42), (.94, 1.46), (.01, 1.46)], segments=28)
        lathe("tiles", [(.86, 1.46), (.78, 1.7), (.5, 1.93), (.12, 2.04), (.01, 2.05)], segments=28)
        rod("gold", (0, 0, 2.02), (0, 0, 2.35), .03, .006, 7)
        ball("lamp", (0, 0, .75), .16, segments=12)

    spots = []
    for i, (a, far, r, z) in enumerate(((.62, 11.4, 2.5, -.3), (2.25, 11.8, 2.3, -.8), (1.42, 10.6, 1.5, -1.6), (3.0, 9.9, 1.3, -1.3), (.05, 10.2, 1.2, -2.0))):
        for half in (0, math.pi):
            spots.append((far * math.cos(a + half), far * math.sin(a + half), r, z, i))
    for r, z in {(s[2], s[3]) for s in spots}:
        model = nature.models(lambda: island(r, r * 1.35), 1)
        for x, y, q, h, i in spots:
            if q != r:
                continue
            turn = math.atan2(-y, -x) + math.pi / 2
            put(model, x, y, 1, turn, r, h)
            if i == 0:
                put(shrine, x, y, 1.05, turn, 0, h + .05)
            elif i == 1:
                put(pagoda(3), x, y, .95, turn, 0, h + .05)
            for k, b in enumerate(ANGLES(6, chance.uniform(0, 1))):
                w = r * .7
                put((trees, tufts, trees, broken if i > 1 else blooms, grasses, stones)[k], x + w * math.cos(b), y + w * math.sin(b), chance.uniform(.6, 1.0) * (1 if i < 2 else .75), b, 0, h + .04)
            if i in (0, 1):
                # Water falls from the edge of the larger islands.
                out = Vector((-x, -y, 0)).normalized()
                side = Vector((-out.y, out.x, 0))
                line = [tuple((Vector((x, y, 0)) + out * (r * 1.03) + side * (.05 * r + (k - 3.5) * .12)).to_2d()) for k in range(8)]
                sheet("fall", line, h - 3.6, h + .02, .5)

    def cloud():
        nature.cloudlet()

    clouds = nature.models(cloud, 2)
    for i in range(30):
        a, far = chance.uniform(0, math.tau), chance.uniform(8.4, 17)
        put(clouds, far * math.cos(a), far * math.sin(a), chance.uniform(1.0, 2.4), a, 0, chance.uniform(-6.5, -3.4))
    mover("cloud", cloud)
    mover("bird", bird())

    def balloon():
        n = 16
        rows = [(.02, 1.55), (.36, 1.46), (.62, 1.2), (.68, .9), (.52, .55), (.26, .25), (.17, .12)]
        points = [(r * math.cos(a), r * math.sin(a), z) for r, z in rows for a in ANGLES(n)]
        for i in range(n):
            j = (i + 1) % n
            mesh_part("balloon" if i // 2 % 2 else "band", points, [(k * n + i, (k + 1) * n + i, (k + 1) * n + j, k * n + j) for k in range(len(rows) - 1)])
        box("basket", (0, 0, -.32), (.26, .26, .2), bevel=.03)
        for x in (-.11, .11):
            for y in (-.11, .11):
                rod("basket", (x, y, -.24), (x * 1.35, y * 1.35, .14), .008, sides=4)

    mover("balloon", balloon)


def ocean():
    colours({"sand": "d6cba0", "pale": "ece2bf", "rock": "5b7884", "moss": "4f8f7f", "soil": "a8997a", "stonework": "a9bdb8", "wood": "5f4a3a", "sea": "1f6f9a", "coral": "f4705c", "violet": "a565c8", "orange": "f9a048",
             "pink": "f490b0", "shell": "f6e6da", "scale": "ffb52e", "scale2": "3f8ff0", "beak": "20262e", "turtle": "5f8f4f", "skin": "8fb56a", "iron": "4a5560"},
            shine={"gold": "f0c04a"}, leaf={"weed": "3f9f72", "kelp": "7fb04f", "fin": "ff8a3a", "fan": "c860a8", "jelly": "f4c8f0", "blade": "4fb07f"},
            veil={"rays": "ffffff"}, glow={"lamp": "ffe08a"}, frame={"frame": "ffffff"}, trim={"trim": "ffffff"})

    def seabed(x, y, d):
        return max(bumps(x, y) + .3, 0) * .6 + .025 * math.sin(x * 6 + bumps(x, y, .6) * 6) + smooth(4, 10, d) * max(bumps(x, y, .19, 8) + .35, 0) * 2.6

    ground(seabed, lambda x, y, d, z, steep: blend(blend("sand", "pale", .5 + math.sin(x * 6 + bumps(x, y, .6) * 6) * .35 + bumps(x, y, .6, 4)), blend("rock", "moss", .5 + bumps(x, y, 1, 7) * 2), smooth(.5, .95, steep)))

    def relief():
        # A wave that breaks.
        tube("trim", [(-.2, -.04, .004), (-.06, .0, .012), (.05, .07, .014), (.13, .03, .014), (.08, -.01, .01)], [.012, .026, .028, .02, .008], sides=6, steps=3)
        ball("trim", (.17, -.03, .006), .02, segments=7)

    frame(relief)

    def branches():
        slot = chance.choice(("coral", "violet", "orange", "pink"))
        for a in ANGLES(6, chance.uniform(0, 1)):
            lean, tall = chance.uniform(.12, .4), chance.uniform(.5, 1)
            c, s = math.cos(a), math.sin(a)
            tube(slot, [(0, 0, -.04), (lean * .6 * c, lean * .6 * s, tall * .5), (lean * c, lean * s, tall)], [.085, .06, .045], sides=6, steps=2)
            b = a + chance.choice((-.8, .8))
            tube(slot, [(lean * .55 * c, lean * .55 * s, tall * .48), (lean * .55 * c + .14 * math.cos(b), lean * .55 * s + .14 * math.sin(b), tall * .75)], [.05, .035], sides=5, steps=2)
            ball(slot, (lean * c, lean * s, tall), .052, segments=7)

    def brain():
        slot = chance.choice(("pink", "orange", "violet"))
        bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=4, radius=.36, location=(0, 0, .08))
        part = bpy.context.object
        for v in part.data.vertices:
            v.co *= 1 + .07 * math.sin(noise.noise(v.co * 5) * 16)
        nature.figures.add(slot, part)

    def tubes():
        slot = chance.choice(("violet", "orange", "coral"))
        for x, y, r, z in ((0, 0, .13, .75), (.24, .06, .1, .55), (-.17, .15, .11, .45), (.05, -.22, .09, .35)):
            lathe(slot, [(r * .7, -.05), (r, z * .6), (r * 1.15, z), (r * .85, z + .01), (r * .6, z * .7)], (x, y, 0), 12)

    def fan():
        n, points, paints, faces = 13, [(0, 0, 0)], [palette["fan"] * .6], []
        for j in range(1, 5):
            for i in range(n):
                a, r = math.pi * (.08 + .84 * i / (n - 1)), j / 4 * (.95 + .1 * (i % 2))
                points.append((r * .62 * math.cos(a), .05 * math.sin(a * 3 + j), r * math.sin(a)))
                paints.append(palette["fan"] * (.6 + .13 * j))
        faces = [(0, 1 + i, 2 + i) for i in range(n - 1)]
        faces += [(1 + (j - 1) * n + i, 1 + j * n + i, 2 + j * n + i, 2 + (j - 1) * n + i) for j in range(1, 4) for i in range(n - 1) if (i + j) % 4]
        painted("fan", points, faces, paints)

    def weed():
        points, paints, alpha, faces = [], [], [], []
        slot = chance.choice(("weed", "kelp"))
        for _ in range(6):
            x, y, a, tall = chance.uniform(-.22, .22), chance.uniform(-.22, .22), chance.uniform(0, 3), chance.uniform(.7, 1.15)
            c, s, q = math.cos(a), math.sin(a), chance.uniform(0, 6)
            for k in range(8):
                t = k / 7
                w = .055 * math.sin(math.pi * min(1, .25 + t * .75))
                m, row = .07 * math.sin(q + t * 6), len(points)
                points += [(x + c * w + s * m, y + s * w - c * m, tall * t - .03), (x - c * w + s * m, y - s * w - c * m, tall * t - .03)]
                paints += [palette[slot] * (.55 + .65 * t)] * 2
                alpha += [t] * 2
                if k:
                    faces.append((row - 2, row - 1, row + 1, row))
        painted(slot, points, faces, paints, alpha)

    def clam():
        for way in (1, -1):
            for i in range(7):
                a = math.pi * (i + .5) / 7
                rod("shell", (-.1, 0, .06), (.26 * math.sin(a), .28 * math.cos(a), .06 + (.16 if way > 0 else -.02)), .03, .055, 6)
        ball("lamp", (.05, 0, .1), .065, segments=10)

    def wreck():
        rows = []
        for x, w, z in ((-1.5, .3, .95), (-1.0, .48, .7), (-.2, .55, .58), (.6, .48, .62), (1.2, .26, .8), (1.6, .03, 1.0)):
            rows.append([(x, -w, z), (x * .97, -w * .85, .3), (x * .92, 0, -.05), (x * .97, w * .85, .3), (x, w, z)])
        points = [p for r in rows for p in r]
        faces = [(j * 5 + i, j * 5 + i + 1, j * 5 + i + 6, j * 5 + i + 5) for j in range(5) for i in range(4) if (j, i) not in ((1, 3), (3, 0))]
        mesh_part("wood", points, faces + [f[::-1] for f in faces])
        for j, r in enumerate(rows[:-1]):
            tube("wood", [r[0], r[1], r[2], r[3], r[4]], [.045] * 5, sides=5, steps=2)
        for i in range(6):
            if i != 3:
                box("wood", (-1.2 + i * .4, 0, .55), (.3, .8, .04), (0, chance.uniform(-6, 6), 0), bevel=0)
        rod("wood", (-.3, 0, .2), (-.75, .15, 2.0), .06, .04, 8)
        rod("wood", (-.95, -.45, 1.35), (-.4, .7, 1.45), .03, sides=6)
        nature.capped("moss")
        box("wood", (.9, -.95, .13), (.5, .32, .24), (0, 0, 20), bevel=.02)
        rod("gold", (.9, -.95, .25), (.9, -.95, .31), .2, .1, 10)

    def ruin():
        """What is left of a sunken temple."""
        box("stonework", (0, 0, .06), (2.4, 1.6, .2), bevel=.03)
        for x, y, z in ((-.9, -.5, 1.5), (0, -.5, 1.5), (.9, -.5, .7), (-.9, .5, 1.5), (.9, .5, 1.1)):
            lathe("stonework", [(.2, .16), (.15, .22), (.13, z), (.2, z + .08)], (x, y, 0), 12)
        box("stonework", (-.45, -.5, 1.67), (1.3, .34, .18), (0, 2, 0), bevel=.02)
        nature.capped("moss")

    both(wreck, 8.9, 7.4, 1.3, .9, 2.0)
    both(ruin, -8.7, 7.6, 1.3, .75, 1.9)
    for half in (0, math.pi):
        for k in range(4):
            a = half + .35 + k * .75
            line = [(12.2 * math.cos(a + q * .035), 12.2 * math.sin(a + q * .035)) for q in range(9)]
            sheet("rays", line, -.4, 3.6, .7)
    scatter(30, nature.models(branches, 5), (.5, 1.7), 1.1, near=.6)
    scatter(14, nature.models(brain, 3), (.5, 1.4), .48)
    scatter(14, nature.models(tubes, 3), (.5, 1.3), .8)
    scatter(14, fan, (.6, 1.6), 1.05)
    scatter(28, nature.models(weed, 4), (.6, 2.1), 1.15, near=.7, wide=.3)
    scatter(10, clam, (.7, 1.1), .3, 4, .4, .35)
    scatter(18, rock("rock", "moss"), (.4, 1.3), .45)
    scatter(20, tuft(), (.6, 1.1), .5, 6, .3, .2)
    mover("goldfish", fish("scale", "fin"))
    mover("bluefish", fish("scale2", "blade"))

    def turtle():
        ball("turtle", (0, 0, 0), .24, (1.25, 1, .5), 14)
        ball("skin", (.36, 0, .02), .075, (1.3, .9, .9), 9)
        for way in (-1, 1):
            c = palette["skin"]
            painted("fin", [(.16, way * .16, 0), (.05, way * .2, 0), (.12, way * .5, .01), (-.04, way * .46, .0)], [(0, 1, 3, 2)], [c] * 4, [.1, .1, 1, 1])
            painted("fin", [(-.2, way * .12, 0), (-.27, way * .06, 0), (-.36, way * .24, 0)], [(0, 1, 2)], [c] * 3, [0, 0, .5])

    mover("turtle", turtle)

    def jelly():
        lathe("jelly", [(.01, .2), (.12, .17), (.2, .07), (.21, 0), (.16, .02)], segments=16)
        for a in ANGLES(7):
            c, s = math.cos(a), math.sin(a)
            tube("jelly", [(.14 * c, .14 * s, 0), (.17 * c, .17 * s, -.22), (.12 * c, .12 * s, -.45)], [.014, .012, .004], sides=4, steps=2)

    mover("jelly", jelly, sway=0)


def zen():
    colours({"gravel": "e2dccd", "groove": "b9b2a2", "grass": "86a463", "moss": "5c8a48", "soil": "6f6252", "stonework": "a5a49b", "rock": "6c6e70", "wood": "553c2e", "bark": "553c2e", "plaster": "efe7d6", "tiles": "4a4f55",
             "lacquer": "8f3a2e", "window": "f3ead2", "pool": "3f6b66", "sea": "4f8f94", "lily": "6f9f52", "scale": "f2f0ea", "beak": "33302e", "plume": "f7f7f3", "tip": "2e3036", "cane": "8fb35a"},
            shine={"gold": "c9a75a"}, leaf={"maple": "cf4430", "russet": "e27834", "leaf": "7fae52", "pine": "4c8547", "blade": "7fa05a", "lotus": "f6b6cc", "fin": "ef6a3a", "wing": "ffffff"},
            water={"water": "ffffff"}, glow={"lamp": "ffd98f"}, frame={"frame": "ffffff"}, trim={"trim": "ffffff"})
    stones = ((5.9, 3.0), (-5.9, -3.0), (-3.4, 5.9), (3.4, -5.9))
    garden = lambda x, y: 3.0 + bumps(x, y, .35, 2) * 1.6

    def groove(x, y, d):
        far = min([d] + [math.hypot(x - a, y - b) - .35 for a, b in stones])
        return math.sin((far if far < 1.1 and far < d - .01 else d) * 13)

    def raked(x, y, d):
        s = garden(x, y)
        return meadow(x, y, d) * smooth(s, s + 1.2, d) + .02 + .03 * groove(x, y, d) * smooth(s, s - .4, d)

    ground(flattened(raked, [(-8.7, 6.7, 2.2)]), lambda x, y, d, z, steep: blend(blend("groove", "gravel", .62 + .45 * groove(x, y, d)), blend("grass", "moss", .5 + bumps(x, y, .5, 4) * 2), smooth(garden(x, y) - .1, garden(x, y) + .15, d)))

    def relief():
        # A knot of waves.
        for r in (.13, .085, .04):
            tube("trim", [(r * math.cos(a), -.06 + r * 1.3 * math.sin(a), .01) for a in [math.pi * k / 6 for k in range(7)]], [.012] * 7, sides=5, steps=1)

    frame(relief)

    def bamboo():
        for _ in range(8):
            x, y, tall = chance.uniform(-.38, .38), chance.uniform(-.38, .38), chance.uniform(1.0, 1.7)
            rod("cane", (x, y, -.05), (x * 1.18, y * 1.18, tall), .036, .024, 7)
            for k in range(5):
                t = (k + 1) / 6
                rod("moss", (x * (1 + .18 * t), y * (1 + .18 * t), tall * t), (x * (1 + .18 * t), y * (1 + .18 * t), tall * t + .02), .04 - .01 * t, sides=7)
            spots = []
            for k in range(11):
                t, a = chance.uniform(.45, 1), chance.uniform(0, math.tau)
                spots.append((Vector((x * (1 + .18 * t), y * (1 + .18 * t), tall * t)), Vector((math.cos(a), math.sin(a), .1))))
            cards("leaf", spots, .17, .35)

    def bonsai():
        """A pine trained into flat clouds."""
        tube("bark", [(0, 0, -.05), (.16, .02, .35), (-.06, -.02, .7), (.12, 0, 1.05)], [.12, .09, .07, .04], sides=8, steps=4)
        for x, y, z, r in ((.42, .05, .62, .3), (-.4, -.06, .82, .32), (.15, .1, 1.2, .36), (-.1, .32, .55, .22)):
            tube("bark", [(.05, 0, z - .22), (x * .6, y * .6, z - .12), (x, y, z - .02)], [.045, .035, .02], sides=5, steps=2)
            clump("pine", (x, y, z), r, 26, .42, .24)

    def boulder():
        for x, y, r, tall in ((0, 0, .3, 1.7), (.36, .1, .22, .9), (-.28, .2, .18, .7)):
            bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=3, radius=1, location=(x, y, 0))
            part = bpy.context.object
            for v in part.data.vertices:
                n = v.co.normalized()
                k = 1 + noise.noise(n * 1.5 + Vector((x * 9, 1, 2))) * .4 + round(noise.noise(n * 2.6) * 4) / 4 * .16
                v.co = (n.x * k * r, n.y * k * r, n.z * k * r * tall)
            nature.figures.add("rock", part)
        nature.capped("moss")

    def teahouse():
        box("stonework", (0, 0, .06), (2.7, 2.2, .18), bevel=.03)
        box("wood", (0, 0, .26), (2.4, 1.9, .1), bevel=.01)
        box("plaster", (0, .2, .75), (1.8, 1.2, .9), bevel=0)
        for x in (-1.1, 0, 1.1):
            for y in (-.85, .85):
                rod("wood", (x, y, .2), (x, y, 1.25), .05, sides=8)
        for i in range(6):
            box("wood", (-.75 + i * .3, -.41, .75), (.03, .03, .9), bevel=0)
        for z in (.5, .8, 1.1):
            box("wood", (0, -.41, z), (1.8, .03, .025), bevel=0)
        for i in (0, 1, 3, 4):
            box("lamp", (-.6 + i * .3, -.405, .8), (.26, .01, .55), bevel=0)
        for part in [roofing("tiles", 1.2, 1.35, .32, .85, .13, 6)]:
            part.scale = (1.08, .9, 1)
        rod("tiles", (-.42, 0, 2.07), (.42, 0, 2.07), .07, sides=8)

    both(teahouse, 9.6, 8.6, 1.25, -.75, 2.1)
    both(pond(2.0, 1.4), -8.7, 6.7, 1.05, .7, 2.2)
    both(bridge(), -8.7, 6.7, 1.15, .7 + math.pi / 2, 0)
    for x, y in stones:
        put(nature.models(boulder, 1), x, y, .85, chance.uniform(0, 6), .5)
    for x, y in ((5.8, 5.7), (6.2, -5.7), (8.0, 4.4)):
        both(lantern, x, y, .85, 0, .45)
    both(steps(8), 5.7, 6.9, 1, .5, .3)
    green = lambda x, y, d, z: d > garden(x, y) + .2
    scatter(20, nature.models(tree(["maple", "maple", "russet"]), 5), (1.0, 2.6), 1.65, 9, 3.2, where=green)
    scatter(12, nature.models(bamboo, 4), (.9, 2.1), 1.75, 8, 3.2, where=green)
    scatter(12, nature.models(bonsai, 2), (.8, 1.7), 1.45, 8, 2.8, .5, where=green)
    scatter(20, bush("pine"), (.5, 1.1), .5, 8, 3, where=green)
    scatter(12, rock("rock", "moss"), (.4, 1.0), .45, 8, 3, where=green)
    scatter(28, tuft(), (.5, .9), .5, 8, 3, .2, where=green)
    scatter(44, nature.models(litter(["maple", "russet"]), 3), (.7, 1.0), .1, 8, .3, .25)
    mover("koi", fish("scale", "fin"))
    mover("crane", bird())


PLACES = {place.__name__: place for place in (classic, spring, summer, autumn, winter, desert, jungle, volcano, sky, ocean, zen)}


def build(name):
    chance.seed(7)
    PLACES[name]()
    complete(name)
    check()
