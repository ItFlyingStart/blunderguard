"""The Vikings: carved wood, wool, weathered iron and bronze."""

import math

import numpy as np

import people
from figures import ball, box, lathe, plate, ring, rod, tube
from organic import Robe, around, clay, detail, loft
from people import aim, arm, beard, drawn, face, feather, flat, hair, knot, out, shield, swirl

SLOTS = {
    "wool": {"white": "f3ead6", "black": "4a4648", "rough": .75, "metal": 0},
    "cloak": {"white": "8fc0bd", "black": "a34a30", "rough": .65, "metal": 0},
    "dye": {"white": "2f7f86", "black": "c25a34", "rough": .5, "metal": 0},
    "iron": {"white": "bcc6cc", "black": "79828a", "rough": .4, "metal": .45},
    "bronze": {"white": "d99c4e", "black": "b98548", "rough": .35, "metal": .35},
    "wood": {"white": "e2c698", "black": "5d4435", "rough": .65, "metal": 0},
    "dark": {"white": "9c6b43", "black": "38291f", "rough": .65, "metal": 0},
    "fur": {"white": "b98d62", "black": "2f2a2b", "rough": .9, "metal": 0},
    "horn": {"white": "fff3d8", "black": "d8cdb8", "rough": .4, "metal": 0},
    "hair": {"white": "e0a24a", "black": "a8542a", "rough": .6, "metal": 0},
    "skin": {"white": "f0c4a0", "black": "d9a27c", "rough": .55, "metal": 0},
    "lip": {"white": "c26f62", "black": "9c4c46", "rough": .5, "metal": 0},
    "ink": {"white": "3b3230", "black": "1f1c1e", "rough": .5, "metal": 0},
    "glow": {"white": "5ff0dc", "black": "ff8a30", "rough": .25, "metal": 0, "glow": 1},
}
WORN = {"white": "fffaf0", "black": "b0a59a"}
SIZES = {"pawn": .9}


def plinth():
    people.plinth("wood", "dye", "bronze", "wood", knot, 15)
    # Planks.
    for x in np.arange(-.5, .55, .2):
        detail(box("dark", (x, 0, .421), (.016, 2 * math.sqrt(.43 - x * x), .012), bevel=0))


def pelt(rows, low, high, faces=420, start=0, end=360, count=14):
    """Fur over the shoulders, in locks."""
    robe = Robe(rows)

    def locks():
        for i, z in enumerate(np.linspace(high, low, 3)):
            for k in range(count):
                a = start + (end - start) * (k + i % 2 / 2) / count
                tube("fur", [robe.at(a, z + .06, -.02), robe.at(a + 4, z, .05), robe.at(a, z - .14, .03)], [.05, .085, .012], 6, 2)
    clay("fur", locks, .03, 1, faces)


def spiked(z, r=.27, y=0.0, nose=True, slot="iron"):
    """An iron helmet with bands of bronze and a guard for the nose."""
    lathe(slot, [(r, z - .06), (r * 1.04, z), (r * .98, z + .12), (r * .68, z + .3), (.05, z + .42), (.01, z + .43)], (0, y, 0), 18)
    lathe("bronze", [(r * 1.02, z - .06), (r * 1.13, z - .05), (r * 1.13, z + .04), (r * 1.02, z + .05)], (0, y, 0), 18)
    for a in (0, 90):
        c, s = out(a)[:2]
        detail(tube("bronze", [(q * r * c * d, y + q * r * s * d, z + h) for d, q, h in ((1, 1.02, .05), (1, .99, .14), (1, .71, .31), (1, 0, .435), (-1, .71, .31), (-1, .99, .14), (-1, 1.02, .05))], [.028] * 7, sides=6))
    for x, yy, a in around(12, r * 1.13):
        detail(ball("iron", (x, y + yy, z), .02, segments=6))
    if nose:
        box("bronze", (0, y + r * 1.06, z - .1), (.06, .05, .2), bevel=.015)


def axe(x, y, low, high, size=1.0, double=False):
    rod("dark", (x, y, low), (x, y, high), .042, sides=8)
    for z in np.arange(low + .3, low + .7, .06):
        detail(ring("bronze", (x, y, z), .044, .012))
    z = high - .2 * size
    for way in (1, -1) if double else (1,):
        plate("iron", [(y + way * a * size, z + b * size) for a, b in ((0, -.1), (.16, -.12), (.34, -.34), (.46, -.18), (.5, 0), (.46, .2), (.36, .32), (.18, .12), (0, .1))], .06, x, .02)
        for side in (-1, 1):
            detail(tube("bronze", [(x + side * .034, y + way * a * size, z + b * size) for a, b in ((.36, -.24), (.4, 0), (.36, .24))], [.014] * 3, sides=5))
            detail(tube("bronze", [(x + side * .034, y + way * a * size, z + b * size) for a, b in ((.1, -.05), (.2, .06), (.3, -.05), (.34, .05))], [.012] * 4, sides=5))
    rod("bronze", (x, y, z - .14 * size), (x, y, z + .14 * size), .06, sides=8)


def pawn():
    """A warrior behind a round shield, with a short axe."""
    robe = Robe([(.42, .52, .48, 0), (.62, .48, .44, 0), (.95, .35, .31, 0), (1.08, .33, .29, 0), (1.32, .39, .31, 0), (1.46, .33, .25, 0), (1.56, .14, .14, 0)])
    robe.cloth("wool", .42, 1.56, 8, .05, around=20, rows=8)
    robe.band("dye", .55, .12, .02, 20)
    for a in range(0, 360, 30):
        for line in knot():
            robe.sewn("bronze", line, a, .55, .055, .012, .045)
    robe.band("dark", 1.04, .1, .03, 18)
    ball("bronze", robe.at(90, 1.04, .05), .07, (1, .5, 1), 10)
    # A short cloak over his back.
    robe.cloth("cloak", .68, 1.5, 7, .04, start=190, end=350, lift=.06, thick=.03, around=11, rows=5)
    pelt([(1.2, .46, .38, 0), (1.45, .4, .32, 0), (1.62, .2, .2, 0)], 1.36, 1.54, 330)
    arm("wool", (.34, 0, 1.38), (.5, .1, 1.18), (.44, .34, 1.12), .1, "dark")
    arm("wool", (-.34, 0, 1.38), (-.46, .1, 1.18), (-.38, .28, 1.08), .1, "dark")
    shield((-.36, .46, 1.0), 115, .33, "dye", "bronze", "iron", [[(0, -1), (0, 1)], [(-1, 0), (1, 0)], *([(math.cos(a) * .6, math.sin(a) * .6) for a in np.linspace(q + .3, q + 1.3, 5)] for q in np.arange(4) * math.pi / 2)], "wool")
    face(1.8, .24, 340)
    beard("hair", 1.8, .24, .24, 4, faces=200)
    hair("hair", 1.8, .235, .16, faces=200)
    spiked(1.92, .265)
    axe(.47, .43, .42, 1.95, .72)


def rook():
    """A tower of logs under a steep roof with crossed dragons."""
    half = .58
    for i, z in enumerate(np.arange(.5, 1.3, .145)):
        for way in (-1, 1):
            rod("wood", (-half - .13, way * half, z), (half + .13, way * half, z), .08, sides=8)
            rod("wood", (way * half, -half - .13, z + .07), (way * half, half + .13, z + .07), .08, sides=8)
            for x in (-1, 1):
                for r in (.05, .025):
                    detail(aim(ring("dark", (0, 0, 0), r, .008), (x * (half + .132), way * half, z), (1, 0, 0)))
                    detail(aim(ring("dark", (0, 0, 0), r, .008), (way * half, x * (half + .132), z + .07), (0, 1, 0)))
    box("dark", (0, 0, .9), (1.12, 1.12, .92), bevel=0)
    for y in (-1, 1):
        angle = 90 * y
        flat("bronze", [(-.21, 0), (.21, 0), (.21, .5), (0, .68), (-.21, .5)], .1, (0, y * .66, .42), angle, .02)
        flat("dark", [(-.16, 0), (.16, 0), (.16, .48), (0, .61), (-.16, .48)], .12, (0, y * .665, .42), angle, .01)
        for line in swirl():
            drawn("bronze", line, (0, y * .73, .74), angle, .11, .014)
        drawn("bronze", [(0, .02), (0, .4)], (0, y * .73, .42), angle, 1, .012)
        for x in (-1, 1):
            shield((x * .42, y * .7, 1.02), angle, .2, "dye", "bronze", "iron", [[(0, -1), (0, 1)], [(-1, 0), (1, 0)]], "wool")
        # The gable, with carved bands.
        flat("wood", [(-.64, 0), (.64, 0), (0, .82)], .08, (0, y * .6, 1.34), angle, .015)
        for line in knot():
            drawn("dark", line, (0, y * .645, 1.62), angle, .2, .024)
        for x in (-1, 1):
            shield((x * .72, 0, .98), 90 - 90 * x, .2, "dye", "bronze", "iron", [[(0, -1), (0, 1)], [(-1, 0), (1, 0)]], "wool")
    slope = math.degrees(math.atan2(.86, .8))
    for way in (-1, 1):
        box("cloak", (way * .42, 0, 1.73), (1.16, 1.5, .09), (0, way * slope, 0), bevel=.02)
        # Shingles.
        for i in range(6):
            x, z = way * (.09 + .125 * i), 2.13 - .134 * i
            detail(tube("dye", [(x + way * .035, -.74, z + .03), (x + way * .035, .74, z + .03)], [.018] * 2, sides=5))
            for k in range(9):
                y = -.68 + .17 * k + (i % 2) * .085
                if abs(y) < .73:
                    detail(tube("dye", [(x + way * .035, y, z + .03), (x + way * .12, y, z - .062)], [.012] * 2, sides=5))
        # Boards along the edge that cross and end as heads.
        for y in (-.76, .76):
            tube("dark", [(way * .82, y, 1.28), (way * .4, y, 1.74), (-way * .04, y, 2.2), (-way * .2, y, 2.4), (-way * .34, y, 2.42)], [.06, .06, .06, .05, .012], 7, 2)
            detail(ball("bronze", (-way * .2, y, 2.41), .03, segments=6))
    rod("dark", (0, -.78, 2.17), (0, .78, 2.17), .06, sides=8)
    for y in (-.4, 0, .4):
        ball("bronze", (0, y, 2.22), .06, segments=8)


def knight():
    """The horse at the front of a longship that cuts through the waves."""
    # The hull is made of overlapping planks.
    ribs = [(-.84, .05, 1.0), (-.6, .3, .74), (-.2, .43, .62), (.2, .4, .64), (.52, .25, .78), (.72, .1, .96)]
    loft("wood", [(0, y, z) for y, _, z in ribs], [(w, .24) for _, w, _ in ribs], 14, 3)
    for k in range(5):
        a = math.radians(-50 + 24 * k)
        for x in (-1, 1):
            detail(tube("dark", [(x * w * 1.01 * math.cos(a), y, z + .243 * math.sin(a)) for y, w, z in ribs], [.013] * 6, sides=5))
    for x in (-1, 1):
        tube("dark", [(x * w * .8, y, z + .2) for y, w, z in ribs], [.045] * 6, 7, 2)
        for y, w, z in ((-.42, .39, .74), (-.08, .46, .7), (.26, .42, .74)):
            shield((x * w, y, z + .06), 90 - 90 * x, .17, "dye", "bronze", "iron", [[(0, -1), (0, 1)], [(-1, 0), (1, 0)]], "wool")
    tube("dark", [(0, -.76, .95), (0, -.96, 1.3), (0, -.88, 1.62), (0, -.68, 1.66), (0, -.68, 1.48)], [.1, .085, .07, .055, .02], 8, 3)

    def neck():
        tube("wood", [(0, .5, .7), (0, .66, 1.05), (0, .58, 1.5), (0, .36, 1.9), (0, .3, 2.18)], [.2, .25, .235, .2, .17], 14, 4)
        tube("wood", [(0, .26, 2.24), (0, .46, 2.24), (0, .72, 2.06), (0, .9, 1.9)], [.18, .2, .145, .13], 14, 4)
        ball("wood", (0, .42, 2.14), .185)
        for x in (-1, 1):
            tube("wood", [(x * .1, .3, 2.36), (x * .13, .26, 2.52), (x * .13, .28, 2.66)], [.07, .065, .012], 8, 2)
            ball("wood", (x * .08, .9, 1.95), .07, segments=8)
    clay("wood", neck, .028, 3, 1100)
    for x in (-1, 1):
        ball("glow", (x * .165, .5, 2.2), .06, (.6, 1.2, .9), 10)
        tube("bronze", [(x * .1, .66, 2.2), (x * .18, .52, 2.3), (x * .15, .34, 2.34)], [.02, .035, .012], 6, 2)
        detail(ball("ink", (x * .085, .985, 1.95), .03, segments=8))
        detail(tube("ink", [(x * .05, 1.02, 1.84), (x * .13, .86, 1.86), (x * .15, .72, 1.95)], [.014] * 3, sides=5))
        # Carved spirals along the neck.
        for y, z, r in ((.62, 1.02, .13), (.6, 1.36, .13), (.46, 1.68, .11)):
            for t in ((0, 1.35), (math.pi, 1.35)):
                line = people.spiral(t[1], t[0], 1, (0, 0), r)
                detail(tube("dye", [(x * (.235 - .6 * (u * u)), y + u, z + v) for u, v in line], [.018] * len(line), sides=5))
        detail(tube("bronze", [(x * .17, .78, .9), (x * .21, .78, 1.2), (x * .19, .66, 1.6), (x * .16, .46, 1.92)], [.022] * 4, sides=6))
    # The mane stands up in carved flames.
    for y, z, long, up in ((.18, 2.36, .3, .26), (.13, 2.12, .34, .2), (.17, 1.86, .36, .15), (.27, 1.58, .36, .1), (.36, 1.3, .32, .06)):
        plate("cloak", [(y + .14, z + .12), (y + .16, z - .14), (y - long * .5, z - .02), (y - long, z + up), (y - long * .35, z + .17)], .1, 0, .025)
        for x in (-.052, .052):
            detail(tube("bronze", [(x, y + .06, z), (x, y - long * .4, z + .06), (x, y - long * .8, z + up * .8)], [.016] * 3, sides=5))
    for z, r in ((.98, .27), (1.97, .21)):
        ring("bronze", (0, .66 if z < 1 else .33, z), r, .035, (0, 0, 0) if z < 1 else (24, 0, 0))
    # Benches, and a deck with a rolled sail.
    for y, w in ((-.46, .3), (-.2, .36), (.06, .36)):
        box("dark", (0, y, .9), (w * 1.75, .09, .05), bevel=.012)
    rod("cloak", (0, -.52, .98), (0, .22, 1.0), .085, sides=10)
    for y in (-.4, -.16, .08):
        detail(aim(ring("bronze", (0, 0, 0), .088, .014), (0, y, .985), (0, 1, 0)))
    # Waves.
    for x, y, a in around(9, .62, .2):
        turn = math.degrees(a)
        loft("cloak", [tuple(np.add(out(turn - 20, .66), (0, 0, .42))), tuple(np.add(out(turn - 4, .7), (0, 0, .54))), tuple(np.add(out(turn + 9, .7), (0, 0, .64))), tuple(np.add(out(turn + 15, .64), (0, 0, .57)))],
             [(.09, .05), (.09, .07), (.05, .04), (.012, .012)], 7, 2)


def bishop():
    """The seer: a deep hood, a long beard and a raven on the staff."""
    robe = Robe([(.42, .56, .52, 0), (.6, .5, .46, 0), (1.0, .4, .36, 0), (1.4, .32, .28, 0), (1.66, .35, .27, 0), (1.84, .3, .22, 0), (1.96, .13, .13, 0)])
    robe.cloth("wool", .42, 1.96, 9, .05, around=22, rows=9)
    robe.cloth("cloak", .56, 1.9, 8, .045, start=126, end=414, lift=.05, thick=.03, around=20, rows=8, hem=lambda a: .05 * math.sin(math.radians(a * 6)))
    for a in range(145, 410, 25):
        for line in knot():
            robe.sewn("bronze", line, a, .74, .085, .018, .09)
    for line in knot():
        robe.sewn("bronze", line, 270, 1.38, .22, .032, .09)
    robe.band("dark", 1.36, .08, .03, 18)
    for a in (75, 90, 105):
        tube("bronze", [robe.at(a, 1.33, .06), robe.at(a, 1.12, .06)], [.015, .015], 5, 1)
        ball("horn" if a == 90 else "bronze", robe.at(a, 1.08, .07), .05, segments=8)
    arm("wool", (.3, 0, 1.76), (.46, .1, 1.48), (.44, .4, 1.44), .125, "dye")
    arm("wool", (-.3, 0, 1.76), (-.44, .1, 1.48), (-.2, .4, 1.4), .125, "dye")
    # A bowl of runes that shine.
    lathe("horn", [(.05, 1.4), (.13, 1.44), (.16, 1.54), (.13, 1.54), (.01, 1.5)], (-.16, .54, 0), 14)
    for x, y in ((-.2, .52), (-.12, .56), (-.16, .6)):
        box("glow", (x, y, 1.55), (.06, .04, .08), (20, 10, x * 400), .01)
    face(2.12, .235, 360)
    beard("horn", 2.12, .56, .235, 5)
    # The hood falls into a point.
    lathe("cloak", [(.52, 1.62), (.53, 1.67), (.42, 1.86), (.26, 2.0), (.2, 2.02)], segments=20, stretch=(1, .84, 1))
    for x, y, a in around(14, 1):
        detail(tube("bronze", [(x * .515, y * .43, 1.68), (x * .5, y * .42, 1.75)], [.016] * 2, sides=5))
    def hood():
        tube("cloak", [(0, -.04, 1.92), (0, -.09, 2.14), (0, -.06, 2.36), (0, -.16, 2.62), (0, -.36, 2.82)], [.3, .305, .27, .15, .012], 14, 4)
        tube("cloak", [(-.17, .1, 1.94), (-.245, .16, 2.14), (-.15, .16, 2.38), (0, .16, 2.45), (.15, .16, 2.38), (.245, .16, 2.14), (.17, .1, 1.94)], [.05] * 7, 7, 3)
    clay("cloak", hood, .026, 3, 560)
    detail(tube("bronze", [(-.2, .21, 1.98), (-.265, .22, 2.14), (-.16, .22, 2.4), (0, .22, 2.48), (.16, .22, 2.4), (.265, .22, 2.14), (.2, .21, 1.98)], [.018] * 7, sides=6))
    tube("dark", [(.47, .48, .42), (.5, .5, 1.1), (.46, .5, 1.7), (.5, .5, 2.2), (.44, .5, 2.42)], [.042, .04, .045, .045, .05], 8, 3)
    tube("dark", [(.5, .5, 2.16), (.64, .5, 2.3), (.66, .5, 2.46)], [.04, .035, .012], 7, 2)
    def raven():
        tube("ink", [(.46, .26, 2.46), (.46, .44, 2.55), (.46, .58, 2.7)], [.05, .12, .085], 10, 3)
        ball("ink", (.46, .62, 2.77), .09, segments=10)
        tube("ink", [(.46, .3, 2.5), (.46, .12, 2.42)], [.07, .02], 8, 2)
    clay("ink", raven, .02, 2, 260)
    for x in (-.03, .03):
        rod("bronze", (.46 + x, .44, 2.4), (.46 + x, .44, 2.5), .016, sides=6)
    tube("dark", [(.45, .52, 2.38), (.46, .4, 2.41), (.48, .28, 2.4)], [.045, .035, .015], 7, 2)
    rod("bronze", (.46, .69, 2.77), (.46, .83, 2.73), .035, .004, 6)
    for x in (-1, 1):
        ball("glow", (.46 + x * .07, .66, 2.8), .022, segments=6)
        loft("ink", [(.46 + x * .1, .52, 2.64), (.46 + x * .13, .36, 2.54), (.46 + x * .08, .16, 2.42)], [(.03, .08), (.035, .09), (.01, .02)], 6, 2)


def queen():
    """The shield queen: long braids and a helmet with wide wings."""
    robe = Robe([(.42, .8, .77, 0), (.56, .76, .72, 0), (.88, .59, .55, 0), (1.2, .39, .35, 0), (1.46, .235, .21, 0), (1.62, .29, .25, 0), (1.82, .33, .25, 0), (1.94, .24, .19, 0), (2.02, .1, .1, 0)])
    robe.cloth("wool", .42, 2.02, 11, .055, around=26, rows=11)
    robe.band("dye", .55, .16, .015, 26)
    for a in range(0, 360, 20):
        for line in knot():
            robe.sewn("bronze", line, a, .55, .075, .015, .045)
    robe.cloth("cloak", .86, 1.42, 8, .035, start=118, end=422, lift=.04, thick=.03, around=18, rows=4)
    edge = [robe.at(a, .88, .075) for a in range(118, 423, 16)]
    tube("bronze", edge, [.025] * len(edge), 6, 1)
    # A coat of rings, with two brooches.
    robe.cloth("iron", 1.5, 1.92, 0, 0, lift=.02, thick=.02, around=16, rows=3)
    for i, z in enumerate(np.arange(1.54, 1.9, .06)):
        for k in range(20):
            detail(ball("ink", robe.at(360 * (k + i % 2 / 2) / 20, z, .035), .016, segments=6))
    robe.band("dark", 1.46, .1, .03, 18)
    ball("glow", robe.at(90, 1.46, .06), .05, segments=8)
    for a in (62, 118):
        ball("bronze", robe.at(a, 1.8, .05), .06, (1, .6, 1.2), 8)
    arm("wool", (.28, 0, 1.82), (.48, .06, 1.58), (.5, .36, 1.6), .105, "bronze")
    arm("wool", (-.28, 0, 1.82), (-.48, .1, 1.58), (-.38, .36, 1.44), .105, "bronze")
    shield((-.42, .52, 1.34), 112, .4, "dye", "bronze", "iron", [*swirl(), [(-1, -.8), (1, -.8)], [(-1, .8), (1, .8)]], "wool")
    face(2.2, .23, 380)
    hair("hair", 2.2, .235, 0)
    for x in (-1, 1):
        # Braids over her shoulders and a thick one behind.
        points = [(x * .2, .06, 2.1), (x * .27, .2, 1.9), (x * .2, .32, 1.66), (x * .19, .3, 1.42)]
        tube("hair", points, [.07, .075, .065, .03], 8, 3)
        for t in np.linspace(.15, 2.8, 9):
            i = int(t)
            p = [a + (b - a) * (t - i) for a, b in zip(points[i], points[i + 1])]
            detail(ring("ink", p, .068, .01, (20, 25 * (-1) ** int(t * 3), 0)))
        ring("bronze", points[3], .05, .022)
    braid = [(0, -.22, 2.2), (0, -.36, 1.9), (0, -.36, 1.5), (0, -.5, 1.12)]
    tube("hair", braid, [.12, .12, .1, .03], 9, 3)
    for i, t in enumerate(np.linspace(.1, 2.7, 10)):
        k = int(t)
        p = [a + (b - a) * (t - k) for a, b in zip(braid[k], braid[k + 1])]
        detail(ring("ink", p, .112, .012, (10, 28 * (-1) ** i, 0)))
    ring("bronze", (0, -.44, 1.24), .08, .03)
    spiked(2.34, .262, nose=False)
    for x in (-1, 1):
        ball("bronze", (x * .28, 0, 2.38), .07, segments=8)
        for i, (wide, tall, back) in enumerate(((.5, .84, 0), (.6, .64, -.09), (.62, .42, -.18), (.56, .22, -.24))):
            feather("horn", [(x * .27, back * .2, 2.38), (x * (.27 + (wide - .2) * .75), back * .7, 2.4 + tall * .45), (x * wide, back, 2.4 + tall)], .1, thick=.035)
            detail(tube("bronze", [(x * .3, back * .2 - .04, 2.4), (x * (.27 + (wide - .2) * .75), back * .7 - .045, 2.4 + tall * .45), (x * wide * .97, back - .03, 2.38 + tall * .9)], [.014] * 3, sides=5))
    rod("dark", (.54, .47, .42), (.54, .47, 2.3), .036, sides=8)
    plate("iron", [(.4, 2.34), (.47, 2.26), (.54, 2.34), (.47, 2.72)], .05, .54, .02)
    ring("bronze", (.54, .47, 2.26), .045, .02)


def king():
    """The chieftain: a bear skin, great horns and a double axe."""
    robe = Robe([(.42, .74, .66, 0), (.6, .7, .62, 0), (1.0, .58, .5, 0), (1.45, .5, .41, 0), (1.75, .54, .4, 0), (2.05, .56, .37, 0), (2.2, .42, .28, 0), (2.32, .16, .16, 0)])
    robe.cloth("wool", .42, 2.32, 9, .05, around=24, rows=9)
    robe.band("dye", .55, .18, .012, 24)
    for a in range(0, 360, 24):
        for line in knot():
            robe.sewn("bronze", line, a, .55, .085, .018, .045)
    robe.cloth("iron", 1.05, 2.0, 0, 0, start=40, end=140, lift=.03, thick=.02, around=9, rows=6)
    for i, z in enumerate(np.arange(1.1, 1.95, .07)):
        for k in range(13):
            detail(ball("ink", robe.at(42 + 7.5 * (k + i % 2 / 2), z, .05), .018, segments=6))
    robe.band("dark", 1.42, .16, .055, 20)
    rod("bronze", robe.at(90, 1.42, .06), tuple(np.add(robe.at(90, 1.42, .06), (0, .06, 0))), .13, .11, 14)
    for line in knot():
        drawn("ink", line, tuple(np.add(robe.at(90, 1.42, .06), (0, .06, 0))), 90, .08, .014)
    cape = Robe([(.42, .88, .84, -.05), (.7, .83, .78, -.05), (1.2, .72, .64, -.05), (1.7, .65, .52, -.04), (2.05, .62, .44, -.02), (2.22, .44, .32, 0)])
    cape.cloth("cloak", .43, 2.2, 10, .06, start=158, end=382, thick=.04, around=20, rows=9)
    # Two beasts that bite each other's tail, on his back.
    for line in knot():
        cape.sewn("bronze", line, 270, 1.42, .4, .045, .05)
    cape.sewn("bronze", [(.62 * math.cos(a), .62 * math.sin(a)) for a in np.linspace(0, math.tau, 17)], 270, 1.42, .55, .035, .05)
    for a in range(170, 380, 20):
        for line in knot():
            cape.sewn("bronze", line, a, .62, .09, .02, .05)
    pelt([(1.7, .76, .56, -.02), (2.0, .7, .5, -.02), (2.2, .5, .38, 0), (2.4, .26, .24, 0)], 1.9, 2.26, 780, count=18)
    arm("wool", (.5, .05, 2.0), (.74, .2, 1.68), (.66, .54, 1.66), .15, "bronze")
    arm("wool", (-.5, .05, 2.0), (-.74, .2, 1.68), (-.34, .56, 1.5), .15, "bronze")
    face(2.58, .27, 440, True)
    hair("hair", 2.58, .265, .36, 1.3)
    beard("hair", 2.58, .62, .27, 5, wide=.62, faces=340)
    for x in (-.1, .1):
        ring("bronze", (x, .4, 1.98), .055, .025)
    spiked(2.74, .305)
    for i in range(6):
        a = 60 * i + 30
        flat("bronze", [(-.07, 0), (.07, 0), (.05, .14), (0, .26), (-.05, .14)], .05, out(a, .32, 2.77), a, .012, 6)
    for x in (-1, 1):
        # Horns with rings.
        horn = [(x * .27, 0, 2.86), (x * .52, 0, 2.86), (x * .74, 0, 3.02), (x * .76, 0, 3.3), (x * .64, 0, 3.52)]
        tube("horn", horn, [.125, .12, .1, .065, .01], 10, 4)
        aim(ring("bronze", (0, 0, 0), .125, .035), (x * .34, 0, 2.855), (1, 0, 0))
        for p, w, r in (((x * .5, 0, 2.86), (x, 0, .3), .118), ((x * .6, 0, 2.905), (x, 0, .7), .112), ((x * .69, 0, 2.98), (x * .7, 0, 1), .103)):
            detail(aim(ring("dark", (0, 0, 0), r, .012), p, w))
    rod("bronze", (0, 0, 3.12), (0, 0, 3.4), .07, .008, 8)
    axe(.7, .62, .42, 2.62, .8, True)
