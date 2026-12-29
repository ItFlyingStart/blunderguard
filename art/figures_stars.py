"""The court of the stars: dark enamel, silver and starlight.

An invented court of people who watch the sky; it belongs to no real belief.
"""

import math

import numpy as np

import people
from figures import ball, box, lathe, mesh_part, ring, rod, tube
from organic import Robe, around, clay, detail, loft
from people import aim, arm, beard, drawn, face, flat, hair, out, star

SLOTS = {
    "enamel": {"white": "eef1fa", "black": "232a4f", "rough": .25, "metal": 0},
    "night": {"white": "5b7fd0", "black": "4b3f9a", "rough": .28, "metal": 0},
    "cloth": {"white": "c2d0f0", "black": "343c70", "rough": .5, "metal": 0},
    "silver": {"white": "cfd8e6", "black": "d8b06a", "rough": .22, "metal": .5},
    "hair": {"white": "dfe3ee", "black": "6b5f9c", "rough": .5, "metal": 0},
    "skin": {"white": "efc8ac", "black": "cf9c84", "rough": .55, "metal": 0},
    "lip": {"white": "c57a76", "black": "94505a", "rough": .5, "metal": 0},
    "ink": {"white": "2e3657", "black": "11142a", "rough": .45, "metal": 0},
    "glow": {"white": "8fe6ff", "black": "ffd45c", "rough": .2, "metal": 0, "glow": 1},
}
WORN = {"white": "ffffff", "black": "9aa3d6"}
SIZES = {"pawn": .9}


def plinth():
    people.plinth("enamel", "night", "silver", "enamel", lambda: star(4), 20)
    # The path of a planet on the floor.
    for i in range(20):
        a = i * 2.399
        r = .2 + .45 * ((i * 37) % 20) / 20
        detail(ball("silver", (r * math.cos(a), r * math.sin(a), .42), .016, segments=6))


def constellation(robe, spots, links, angle, z, size, r=.012, lift=.02):
    """Stars with thin lines between them, sewn on the cloth."""
    for a, b in links:
        robe.sewn("silver", [spots[a], spots[b]], angle, z, size, r, lift)
    for i, (u, v) in enumerate(spots):
        x, y, h = robe.at(angle, z + v * size, lift)
        turn = math.degrees(u * size / max(.12, math.hypot(x, y)))
        detail(ball("glow" if i % 3 == 0 else "silver", robe.at(angle - turn, h, lift), r * 2.3, segments=8))


BEAR = ([(-1, .5), (-.6, .62), (-.25, .4), (.1, .2), (.15, -.35), (.8, -.45), (.85, .15)], [(0, 1), (1, 2), (2, 3), (3, 4), (4, 5), (5, 6), (6, 3)])
SWAN = ([(0, 1), (0, .3), (0, -.9), (-.9, .5), (.9, .4), (-.45, .4), (.45, .35)], [(0, 1), (1, 2), (3, 5), (5, 1), (1, 6), (6, 4)])
HUNTER = ([(-.6, .9), (.6, .8), (-.2, .05), (0, 0), (.2, -.05), (-.6, -.9), (.6, -.9)], [(0, 2), (1, 4), (2, 3), (3, 4), (2, 5), (4, 6), (0, 1)])


def spark(at, r, angle=90, slot="glow", thick=.05, points=4):
    """A star with long points."""
    shape = []
    for i in range(points * 2):
        q = r if i % 2 == 0 else r * .3
        a = math.pi * i / points
        shape.append((q * math.sin(a), q * math.cos(a)))
    flat(slot, shape, thick, at, angle, .008)


def pawn():
    """A watcher in a round helmet, with a star before the chest."""
    robe = Robe([(.42, .52, .48, 0), (.62, .47, .43, 0), (.92, .35, .31, 0), (1.08, .31, .27, 0), (1.3, .37, .3, 0), (1.45, .34, .26, 0), (1.56, .14, .14, 0)])
    robe.cloth("enamel", .42, 1.56, 8, .045, around=20, rows=8)
    robe.band("night", .5, .1, .012, 20)
    robe.cloth("cloth", .62, 1.5, 7, .04, start=200, end=340, lift=.055, thick=.03, around=11, rows=5)
    constellation(robe, *BEAR, 270, 1.0, .2, .014, .09)
    robe.band("silver", 1.06, .07, .03, 16)
    lathe("silver", [(.4, 1.36), (.42, 1.39), (.3, 1.52), (.27, 1.6), (.01, 1.6)], segments=20, stretch=(1, .88, 1))
    arm("enamel", (.33, 0, 1.38), (.46, .12, 1.18), (.15, .36, 1.12), .1, "night")
    arm("enamel", (-.33, 0, 1.38), (-.46, .12, 1.18), (-.15, .36, 1.12), .1, "night")
    spark((0, .5, 1.2), .2, 90, points=5)
    ball("silver", (0, .5, 1.2), .07, (1, .7, 1), 8)
    face(1.8, .225, 320)
    # The helmet is open in front.
    shell = Robe([(1.56, .24, .24, 0), (1.68, .305, .305, 0), (1.85, .33, .33, 0), (2.02, .27, .27, 0), (2.13, .13, .13, 0), (2.16, .02, .02, 0)])
    shell.cloth("silver", 1.58, 2.155, 0, 0, start=136, end=404, thick=.03, around=18, rows=7)
    shell.cloth("silver", 1.98, 2.155, 0, 0, start=44, end=136, thick=.03, around=6, rows=3)
    rim = [shell.at(136, z, .02) for z in (1.6, 1.8, 1.96)] + [shell.at(a, 1.99, .02) for a in (115, 90, 65)] + [shell.at(44, z, .02) for z in (1.96, 1.8, 1.6)]
    tube("night", rim, [.032] * 9, 6, 2)
    for a in (170, 210, 250, 290, 330, 10):
        detail(tube("night", [shell.at(a, z, .02) for z in (1.66, 1.85, 2.02, 2.12)], [.016] * 4, sides=5))
    spark((0, 0, 2.3), .15, 90, thick=.06)
    rod("silver", (0, 0, 2.12), (0, 0, 2.24), .04, .02, 8)


def rook():
    """An observatory whose telescope looks out of the dome."""
    radius = lambda z: np.interp(z, (.42, .6, 1.24), (.74, .68, .64))
    lathe("enamel", [(.78, .4), (.78, .5), (.69, .57), (.64, 1.24), (.78, 1.34), (.8, 1.38), (.8, 1.46), (.01, 1.46)], segments=28)
    people.stones("cloth", radius, .6, 1.2, 4, 12, .009)
    for z, r in ((.55, .72), (1.3, .75)):
        ring("silver", (0, 0, z), r, .035)
    for i, (x, y, a) in enumerate(around(8, 1, math.pi / 8)):
        turn = math.degrees(a)
        arch = [(-.09, 0), (.09, 0), (.09, .28), (0, .42), (-.09, .28)]
        flat("silver", [(u * 1.35, v * 1.12 - .02) for u, v in arch], .05, (x * .645, y * .645, .7), turn, .012, -3)
        flat("glow", arch, .06, (x * .65, y * .65, .7), turn, .008, -3)
        drawn("ink", [(0, .02), (0, .4)], (x * .682, y * .682, .7), turn, 1, .012, -3)
        drawn("ink", [(-.09, .2), (.09, .2)], (x * .682, y * .682, .7), turn, 1, .012, -3)
        # A low wall around the dome.
        box("enamel", (x * .73, y * .73, 1.54), (.11, .3, .18), (0, 0, turn), .025)
        ball("silver", (.73 * math.cos(a + math.pi / 8), .73 * math.sin(a + math.pi / 8), 1.52), .05, segments=8)
    dome = Robe([(1.44, .62, .62, 0), (1.62, .6, .6, 0), (1.82, .5, .5, 0), (1.98, .33, .33, 0), (2.06, .16, .16, 0), (2.09, .02, .02, 0)])
    dome.cloth("night", 1.44, 2.088, 0, 0, start=112, end=428, thick=.03, around=26, rows=8)
    ball("ink", (0, 0, 1.5), .54, (1, 1, .95), 14)
    for a in (112, 428):
        tube("silver", [dome.at(a, z, .03) for z in (1.46, 1.7, 1.9, 2.02, 2.085)], [.035] * 5, 6, 2)
    for a in range(150, 420, 30):
        detail(tube("silver", [dome.at(a, z, .035) for z in (1.46, 1.7, 1.9, 2.02, 2.08)], [.012] * 5, sides=5))
    constellation(dome, *BEAR, 270, 1.76, .22, .016, .04)
    constellation(dome, *SWAN, 200, 1.7, .16, .013, .04)
    constellation(dome, *HUNTER, 340, 1.7, .16, .013, .04)
    # The telescope.
    a, b = (0, .1, 1.62), (0, .92, 2.2)
    rod("silver", a, b, .13, .155, 14)
    for t in (.35, .62, .97):
        p = tuple(q + (w - q) * t for q, w in zip(a, b))
        aim(ring("night", (0, 0, 0), .13 + .035 * t, .025), p, np.subtract(b, a))
    aim(lathe("glow", [(.13, 0), (.13, .02), (.07, .045), (.01, .05)], segments=14), b, np.subtract(b, a))
    ball("silver", (0, 0, 2.12), .06, segments=8)


def knight():
    """An antelope that leaps between the stars, with long horns."""
    turn = lambda p: (p[0], p[1], p[2])

    def body():
        tube("enamel", [(0, -.5, 1.1), (0, -.36, 1.18), (0, 0, 1.24), (0, .28, 1.4), (0, .4, 1.48)], [.18, .29, .255, .29, .18], 16, 4)
        tube("enamel", [(0, .28, 1.46), (0, .46, 1.74), (0, .44, 2.02), (0, .42, 2.18)], [.25, .185, .145, .13], 14, 4)
        tube("enamel", [(0, .38, 2.2), (0, .56, 2.18), (0, .78, 2.02), (0, .92, 1.91)], [.145, .155, .1, .085], 14, 4)
        for x in (-1, 1):
            ball("enamel", (x * .12, -.32, 1.1), .24, (.8, 1, 1.15))
            tube("enamel", [(x * .19, -.38, 1.02), (x * .23, -.24, .8), (x * .22, -.44, .62), (x * .22, -.42, .46)], [.17, .09, .055, .07], 9, 4)
            tube("enamel", [(x * .17, .34, 1.3), (x * .2, .72, 1.3), (x * .2, .76, 1.08), (x * .2, .62, .96)], [.14, .075, .055, .06], 9, 4)
            tube("enamel", [(x * .11, .4, 2.28), (x * .26, .34, 2.34), (x * .38, .3, 2.32)], [.05, .06, .012], 8, 2)
        tube("enamel", [(0, -.54, 1.2), (0, -.72, 1.3), (0, -.76, 1.14)], [.07, .08, .015], 8, 3)
    clay("enamel", body, .027, 4, 1900)
    for x in (-1, 1):
        lathe("silver", [(.085, .42), (.09, .46), (.065, .56), (.01, .56)], (x * .22, -.42, 0), 10)
        aim(lathe("silver", [(.08, -.06), (.085, -.02), (.06, .06), (.01, .06)], segments=10), (x * .2, .6, .94), (0, .14, .12))
        detail(ball("ink", (x * .135, .6, 2.17), .045, (.7, 1.2, 1), 10))
        detail(ball("ink", (x * .05, .985, 1.93), .022, segments=6))
        detail(tube("ink", [(0, .99, 1.86), (x * .07, .9, 1.88), (x * .1, .78, 1.94)], [.01] * 3, sides=5))
        # The horns sweep back in rings.
        horn = [(x * .07, .46, 2.3), (x * .12, .32, 2.56), (x * .2, .04, 2.76), (x * .3, -.3, 2.8), (x * .4, -.6, 2.7)]
        tube("silver", horn, [.055, .055, .048, .036, .008], 8, 4)
        from organic import curve
        fine = curve(horn, 10)
        for i in range(3, 28, 2):
            detail(aim(ring("night", (0, 0, 0), .056 - .0008 * i, .01), tuple(fine[i]), tuple(fine[i + 1] - fine[i - 1])))
        spark((x * .27, -.32, 1.22), .13, 90 - 90 * x, "night", .03, 5)
        for y, z, r in ((-.12, 1.3, .03), (.06, 1.36, .022), (.24, 1.36, .03), (-.02, 1.14, .02), (.14, 1.18, .026)):
            detail(ball("night", (x * .262, y, z), r, (.5, 1, 1), 8))
    # A collar of stars, and a comet under its hooves.
    aim(ring("silver", (0, 0, 0), .235, .035), (0, .42, 1.6), (0, .35, 1))
    spark((0, .7, 1.5), .13, 90)
    clay("night", lambda: [tube("night", [(0, .02, .42), (0, -.1, .62), (0, -.05, .86), (0, .1, 1.02)], [.22, .16, .12, .1], 10, 3)], .03, 2, 160)
    for i in range(5):
        a = 200 + 35 * i
        loft("cloth", [out(a, .1, .44), out(a, .4, .5), out(a + 14, .62, .62), out(a + 26, .72, .8)], [(.12, .06), (.11, .05), (.07, .035), (.01, .01)], 7, 3)
    ball("glow", (0, .3, .56), .16, segments=12)
    ring("silver", (0, .3, .56), .25, .02, (18, 12, 0))


def bishop():
    """The stargazer: a tall pointed hood and a planet in the hands."""
    robe = Robe([(.42, .55, .51, 0), (.6, .49, .45, 0), (1.0, .4, .35, 0), (1.42, .32, .28, 0), (1.66, .35, .28, 0), (1.84, .3, .22, 0), (1.96, .13, .13, 0)])
    robe.cloth("enamel", .42, 1.96, 10, .05, around=22, rows=9)
    robe.cloth("night", .56, 1.92, 8, .045, start=126, end=414, lift=.05, thick=.03, around=20, rows=8)
    for a in (126, 414):
        tube("silver", [robe.at(a, z, .065) for z in np.linspace(.6, 1.86, 6)], [.03] * 6, 6, 2)
    tube("silver", [robe.at(a, .58, .065) for a in np.linspace(126, 414, 15)], [.028] * 15, 6, 1)
    constellation(robe, *HUNTER, 270, 1.14, .3, .017, .09)
    constellation(robe, *SWAN, 200, 1.0, .2, .014, .09)
    constellation(robe, *BEAR, 340, 1.0, .2, .014, .09)
    robe.band("silver", 1.38, .08, .03, 18)
    arm("enamel", (.3, 0, 1.76), (.46, .1, 1.48), (.24, .42, 1.42), .12, "silver")
    arm("enamel", (-.3, 0, 1.76), (-.46, .1, 1.48), (-.24, .42, 1.42), .12, "silver")
    ball("glow", (0, .6, 1.52), .15, segments=14)
    aim(ring("silver", (0, 0, 0), .245, .03), (0, .6, 1.52), (.25, .3, 1))
    ball("night", (.22, .7, 1.45), .05, segments=8)
    face(2.12, .23, 360)
    beard("hair", 2.12, .34, .23, 4)
    lathe("night", [(.5, 1.64), (.51, 1.69), (.4, 1.88), (.24, 2.02), (.2, 2.04)], segments=20, stretch=(1, .84, 1))
    tube("silver", [(.51 * math.cos(a), .43 * math.sin(a), 1.665) for a in np.linspace(0, math.tau, 21)], [.028] * 21, 6, 1)

    def hood():
        tube("night", [(0, -.04, 1.92), (0, -.08, 2.14), (0, -.04, 2.38), (0, -.05, 2.72), (0, -.1, 3.08)], [.29, .3, .25, .13, .012], 14, 4)
        tube("night", [(-.17, .1, 1.94), (-.24, .15, 2.14), (-.15, .16, 2.36), (0, .16, 2.44), (.15, .16, 2.36), (.24, .15, 2.14), (.17, .1, 1.94)], [.045] * 7, 7, 3)
    clay("night", hood, .026, 3, 560)
    tube("silver", [(-.2, .19, 1.98), (-.26, .2, 2.14), (-.16, .21, 2.38), (0, .21, 2.46), (.16, .21, 2.38), (.26, .2, 2.14), (.2, .19, 1.98)], [.02] * 7, 6, 2)
    tall = Robe([(2.0, .3, .29, -.07), (2.2, .295, .29, -.07), (2.4, .24, .24, -.045), (2.7, .14, .14, -.05), (3.0, .04, .04, -.09)])
    for i in range(16):
        detail(ball("silver" if i % 3 else "glow", tall.at(190 + (i * 67) % 165, 2.08 + .05 * i, .01), .02 + .008 * (i % 2), segments=6))
    spark((0, -.1, 3.14), .13, 90)
    spark((0, .24, 2.56), .09, 90, "silver", .03)


def crescent(z, r, y=0.0, slot="glow"):
    """A moon that opens upwards, thick enough for a phone."""
    points = []
    for k in range(17):
        a = math.radians(128 + 17.75 * k)
        thick = .025 + .26 * math.sin(math.pi * k / 16) ** .8
        points.append([(q * math.cos(a), y + d, z + q * math.sin(a)) for q, d in ((r, 0), (r - thick / 2, .085), (r - thick, 0), (r - thick / 2, -.085))])
    faces = [(4 * k + m, 4 * k + (m + 1) % 4, 4 * k + 4 + (m + 1) % 4, 4 * k + 4 + m) for k in range(16) for m in range(4)]
    mesh_part(slot, [q for four in points for q in four], [*faces, (3, 2, 1, 0), (64, 65, 66, 67)])


def queen():
    """The queen of the moon, with a crescent that opens to the sky."""
    robe = Robe([(.42, .82, .79, 0), (.56, .77, .73, 0), (.88, .59, .55, 0), (1.2, .39, .35, 0), (1.46, .225, .2, 0), (1.62, .28, .24, 0), (1.82, .32, .24, 0), (1.94, .24, .19, 0), (2.02, .1, .1, 0)])
    robe.cloth("enamel", .42, 2.02, 12, .055, around=26, rows=11)
    robe.band("night", .52, .16, .014, 26)
    # The phases of the moon along the hem.
    for i in range(16):
        a = 22.5 * i
        x, y, z = robe.at(a, .52, .04)
        detail(ball("silver", (x, y, z), .055, segments=10))
        if i % 8:
            shift = 3.2 * (1 if i < 8 else -1) * (1 - abs(4 - i % 8) / 5)
            detail(ball("ink", robe.at(a + shift, .52, .052), .052, segments=10))
    robe.cloth("night", .82, 1.42, 9, .04, start=122, end=418, lift=.045, thick=.03, around=18, rows=5, hem=lambda a: -.16 * math.cos(math.radians((a - 270) * 1.2)))
    edge = [robe.at(a, .84 - .16 * math.cos(math.radians((a - 270) * 1.2)), .085) for a in range(122, 419, 14)]
    tube("silver", edge, [.026] * len(edge), 6, 1)
    constellation(robe, *SWAN, 270, 1.0, .24, .018, .085)
    constellation(robe, *BEAR, 205, 1.05, .19, .015, .085)
    constellation(robe, *HUNTER, 335, 1.05, .19, .015, .085)
    robe.band("silver", 1.46, .09, .03, 18)
    lathe("silver", [(.33, 1.8), (.34, 1.83), (.22, 1.95), (.12, 2.0), (.01, 2.0)], segments=20, stretch=(1, .8, 1))
    arm("enamel", (.28, 0, 1.82), (.46, .08, 1.56), (.36, .36, 1.52), .1, "silver")
    arm("enamel", (-.28, 0, 1.82), (-.46, .08, 1.56), (-.36, .36, 1.52), .1, "silver")
    # Small worlds go around in front of her.
    tube("silver", [(-.36, .42, 1.6), (-.2, .56, 1.68), (0, .62, 1.7), (.2, .56, 1.68), (.36, .42, 1.6)], [.02] * 5, 6, 3)
    for x, y, z, r, slot in ((0, .62, 1.72, .11, "glow"), (-.2, .56, 1.69, .06, "night"), (.2, .56, 1.69, .06, "night"), (-.36, .43, 1.62, .045, "silver"), (.36, .43, 1.62, .045, "silver")):
        ball(slot, (x, y, z), r, segments=10)
    face(2.2, .23, 380)
    hair("hair", 2.2, .235, .66, .9)
    veil = Robe([(1.1, .42, .52, -.14), (1.5, .36, .42, -.1), (1.9, .3, .34, -.06), (2.2, .27, .3, -.03), (2.42, .2, .22, -.03)])
    veil.cloth("cloth", 1.12, 2.42, 9, .04, start=205, end=335, lift=.05, thick=.025, around=10, rows=7)
    lathe("silver", [(.25, 2.34), (.28, 2.36), (.28, 2.44), (.25, 2.46), (.01, 2.44)], segments=20)
    crescent(2.92, .47)
    for a in np.linspace(math.radians(160), math.radians(380), 9):
        detail(ball("silver", (.475 * math.cos(a), 0, 2.92 + .475 * math.sin(a)), .03, segments=6))
    spark((0, 0, 2.98), .17, 90, "silver", .06, 4)
    ball("glow", (0, .27, 2.42), .045, segments=8)


def king():
    """The king of the sun: broad shoulders and a crown of rays."""
    robe = Robe([(.42, .74, .66, 0), (.6, .7, .62, 0), (1.0, .58, .5, 0), (1.45, .48, .39, 0), (1.75, .52, .38, 0), (2.05, .56, .36, 0), (2.2, .4, .27, 0), (2.32, .16, .16, 0)])
    robe.cloth("enamel", .42, 2.32, 9, .05, around=24, rows=10)
    robe.band("night", .52, .16, .012, 24)
    for a in range(0, 360, 20):
        for line in star(4):
            robe.sewn("silver", line, a, .52, .06, .013, .04)
    robe.cloth("silver", 1.5, 2.12, 0, 0, start=30, end=150, lift=.04, thick=.03, around=10, rows=5)
    for way in (-1, 1):
        detail(tube("night", [robe.at(90 + way * a, z, .075) for a, z in ((4, 1.6), (30, 1.78), (52, 2.02))], [.018] * 3, sides=5))
    robe.band("night", 1.45, .14, .055, 20)
    spark(robe.at(90, 1.82, .1), .19, 90, points=8)
    ball("silver", robe.at(90, 1.45, .09), .08, (1, .6, 1), 10)
    cape = Robe([(.42, .88, .85, -.05), (.7, .83, .79, -.05), (1.2, .72, .65, -.05), (1.7, .65, .53, -.04), (2.05, .63, .45, -.02), (2.26, .44, .33, 0)])
    cape.cloth("night", .43, 2.24, 11, .06, start=160, end=380, thick=.04, around=20, rows=9)
    for a in (160, 380):
        tube("silver", [cape.at(a, z, .03) for z in np.linspace(.48, 2.12, 6)], [.04] * 6, 6, 2)
    tube("silver", [cape.at(a, .49, .04) for a in np.linspace(160, 380, 15)], [.038] * 15, 6, 1)
    # The planets on their paths around the sun.
    circle = [(math.cos(a), math.sin(a)) for a in np.linspace(0, math.tau, 25)]
    for i, r in enumerate((.17, .28, .4, .53)):
        cape.sewn("silver", circle, 270, 1.4, r, .013, .045)
        a = 1.1 + i * 2.1
        x, y, z = cape.at(270, 1.4 + r * math.sin(a), .05)
        turn = math.degrees(r * math.cos(a) / math.hypot(x, y))
        detail(ball("glow" if i % 2 else "silver", cape.at(270 - turn, z, .05), .045, segments=8))
    detail(ball("glow", cape.at(270, 1.4, .05), .1, (1, .5, 1), 12))
    for a in range(175, 375, 16):
        for line in star(4):
            cape.sewn("silver", line, a, .64, .065, .015, .045)
    lathe("night", [(.6, 2.02), (.64, 2.06), (.5, 2.2), (.28, 2.32), (.01, 2.34)], segments=24, stretch=(1, .72, 1))
    for x in (-1, 1):
        # Half suns on the shoulders.
        lathe("silver", [(.24, -.03), (.25, .02), (.19, .12), (.01, .17)], segments=16).matrix_basis = people.Matrix.Translation((x * .6, 0, 2.1)) @ people.Matrix.Rotation(math.radians(x * 28), 4, "Y")
        for i in range(5):
            a = math.radians(-60 + 30 * i)
            rod("silver", (x * (.6 + .2 * math.cos(a)), .22 * math.sin(a), 2.05), (x * (.62 + .36 * math.cos(a)), .4 * math.sin(a), 2.0), .05, .006, 6)
    arm("enamel", (.52, .05, 2.02), (.74, .22, 1.7), (.68, .56, 1.66), .14, "silver")
    arm("enamel", (-.52, .05, 2.02), (-.74, .22, 1.68), (-.32, .58, 1.5), .14, "silver")
    face(2.58, .265, 440, True)
    hair("hair", 2.58, .27, .3, 1.2)
    beard("hair", 2.58, .5, .265, 5)
    lathe("silver", [(.29, 2.7), (.32, 2.72), (.35, 2.9), (.3, 2.92), (.01, 2.9)], segments=22)
    for x, y, a in around(10, 1):
        detail(ball("night", (x * .335, y * .335, 2.8), .035, segments=8))
    ball("glow", (0, 0, 2.98), .27, (1, 1, .85), 16)
    for i, (x, y, a) in enumerate(around(12, 1, math.pi / 2)):
        long = .78 if i % 2 == 0 else .6
        up = .4 if i % 2 == 0 else .28
        flat("silver", [(-.075, 0), (.075, 0), (.045, .55 * math.hypot(long - .3, up)), (0, math.hypot(long - .3, up)), (-.045, .55 * math.hypot(long - .3, up))],
             .05, (x * .3, y * .3, 2.86), math.degrees(a), .01, math.degrees(math.atan2(long - .3, up)))
    rod("silver", (0, 0, 3.18), (0, 0, 3.52), .06, .006, 8)
    # A sceptre with a sun.
    rod("silver", (.72, .66, .42), (.72, .66, 2.12), .042, sides=8)
    for z in (1.0, 1.9):
        ring("night", (.72, .66, z), .05, .024)
    ball("glow", (.72, .66, 2.28), .12, segments=12)
    ring("silver", (.72, .66, 2.28), .18, .025, (90, 0, 0))
