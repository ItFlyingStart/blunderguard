"""The Andes: stepped stone, gold, turquoise and woven wool."""

import math

import numpy as np

import people
from figures import ball, box, lathe, plate, ring, rod, tube
from organic import Robe, around, clay, detail
from people import aim, arm, drawn, face, feather, flat, hair, out, shield, steps, swirl

SLOTS = {
    "stone": {"white": "efe4cc", "black": "3f3a48", "rough": .65, "metal": 0},
    "wool": {"white": "f9f1e0", "black": "4d4557", "rough": .7, "metal": 0},
    "jade": {"white": "24a596", "black": "9c3f86", "rough": .35, "metal": 0},
    "weave": {"white": "e2603f", "black": "d8862e", "rough": .6, "metal": 0},
    "gold": {"white": "eab03c", "black": "d08a55", "rough": .26, "metal": .42},
    "wood": {"white": "96653f", "black": "4d3529", "rough": .6, "metal": 0},
    "hair": {"white": "41302b", "black": "231e24", "rough": .5, "metal": 0},
    "skin": {"white": "d79d70", "black": "b97e58", "rough": .55, "metal": 0},
    "lip": {"white": "a4583f", "black": "84402f", "rough": .5, "metal": 0},
    "ink": {"white": "3a2e2a", "black": "1d1a21", "rough": .5, "metal": 0},
    "glow": {"white": "3ff0d0", "black": "ff6ad5", "rough": .25, "metal": 0, "glow": 1},
}
WORN = {"white": "fffaf0", "black": "aba2b4"}
SIZES = {"pawn": .9}


def plinth():
    people.plinth("stone", "jade", "gold", "stone", steps, 18)


def stripes(robe, zs, height=.035, lift=.012, start=0, end=360, slots=("weave", "jade", "gold")):
    """Woven bands around the cloth."""
    for i, z in enumerate(zs):
        angles = np.linspace(start, end, 25)
        detail(tube(slots[i % len(slots)], [robe.at(a, z, lift) for a in angles], [height / 2] * 25, sides=6, steps=1))


def poncho(robe, low, high, slot="weave", hem=.18, lift=.05):
    """A cloth that hangs in a point in front and behind."""
    point = lambda a: -hem * abs(math.sin(math.radians(a))) ** 1.5 + hem / 2
    robe.cloth(slot, low, high, 0, 0, lift=lift, thick=.03, around=22, rows=5, hem=point)
    for d, r, s in ((.03, .03, "gold"), (.12, .02, "jade"), (.17, .012, "wool"), (.42, .02, "jade"), (.47, .012, "wool")):
        make = tube(s, [robe.at(a, low + point(a) + d, lift + .03) for a in range(0, 361, 12)], [r] * 31, 6, 1)
        if d > .1:
            detail(make)
    for a in range(0, 360, 24):
        for line in steps():
            robe.sewn("wool", line, a, low + point(a) + .295, .07, .016, lift + .035)
    for a in range(0, 360, 12):
        detail(tube("gold", [robe.at(a, low + point(a) + .02, lift + .03), robe.at(a, low + point(a) - .05, lift + .04)], [.014] * 2, sides=5))


def sun(at, r, angle=90, ways=12, long=.45, glow=True, lean=0, tick=.06):
    """A golden sun with a face."""
    way = out(angle, 1)
    flat("gold", [(r * math.cos(a), r * math.sin(a)) for a in np.linspace(0, math.tau, 21)[:-1]], tick, at, angle, .02, lean)
    for i in range(ways):
        a = math.tau * i / ways
        c, s = math.cos(a), math.sin(a)
        size = r * (1 + (long if i % 2 == 0 else long * .65))
        w = math.pi / ways * .85
        flat("gold", [(r * .93 * math.cos(a - w), r * .93 * math.sin(a - w)), (size * c, size * s), (r * .93 * math.cos(a + w), r * .93 * math.sin(a + w))], tick * .75, at, angle, .008, lean)
    for side in (1, -1):
        spot = tuple(p + side * q * tick * .5 for p, q in zip(at, way))
        turn = angle if side == 1 else angle + 180
        lines = [[(.72 * math.cos(a), .72 * math.sin(a)) for a in np.linspace(0, math.tau, 17)], [(0, .25), (0, -.1), (.1, -.14)], [(-.26, -.36), (0, -.44), (.26, -.36)]]
        lines += [[(x * .14, .2), (x * .3, .27), (x * .46, .2)] for x in (-1, 1)]
        for line in lines:
            drawn("ink", line, spot, turn, r, r * .055, lean * side)
        if glow:
            for x in (-1, 1):
                b = math.radians(turn)
                ball("glow", (spot[0] + x * r * .3 * math.sin(b), spot[1] - x * r * .3 * math.cos(b), spot[2] + r * .08), r * .09, segments=6)


def pawn():
    """A runner with a feather, a round shield and a club with a star."""
    robe = Robe([(.42, .47, .43, 0), (.6, .46, .42, 0), (.92, .38, .34, 0), (1.1, .35, .3, 0), (1.32, .38, .31, 0), (1.46, .33, .25, 0), (1.57, .14, .14, 0)])
    robe.cloth("wool", .42, 1.57, 8, .035, around=20, rows=7)
    stripes(robe, (.48, .54, .6))
    poncho(robe, .82, 1.54, "weave", .16)
    arm("skin", (.34, 0, 1.38), (.5, .1, 1.18), (.45, .34, 1.14), .095, "gold")
    arm("skin", (-.34, 0, 1.38), (-.46, .1, 1.18), (-.36, .3, 1.08), .095, "gold")
    shield((-.38, .46, 1.02), 115, .3, "jade", "gold", "gold", [*swirl(), [(math.cos(a), math.sin(a)) for a in np.linspace(0, math.tau, 15)]], "wool")
    face(1.8, .24, 340)
    hair("hair", 1.8, .245, .26, 1.1, 300)
    lathe("weave", [(.262, 1.9), (.285, 1.92), (.285, 2.0), (.262, 2.02)], segments=20)
    for a in range(0, 360, 30):
        detail(ball("gold", out(a, .29, 1.96), .03, segments=6))
    flat("gold", [(-.08, 0), (.08, 0), (.1, .1), (0, .2), (-.1, .1)], .04, (0, .28, 1.95), 90, .012)
    for x, tall, slot in ((-.1, .3, "weave"), (.1, .3, "weave"), (0, .42, "jade")):
        feather(slot, [(x * .7, -.2, 1.98), (x * 1.2, -.25, 2.0 + tall * .6), (x * 1.7, -.3, 2.0 + tall)], .075)
    for x in (-1, 1):
        ball("gold", (x * .245, .02, 1.7), .045, segments=8)
    rod("wood", (.47, .42, .42), (.47, .42, 1.72), .034, sides=7)
    lathe("gold", [(.05, 1.64), (.1, 1.68), (.1, 1.76), (.04, 1.82), (.01, 1.86)], (.47, .42, 0), 10)
    for x, y, a in around(6, .1):
        rod("gold", (.47 + x * .8, .42 + y * .8, 1.72), (.47 + x * 1.75, .42 + y * 1.75, 1.72), .035, .006, 5)


def rook():
    """A stepped temple with stairs and a golden sun."""
    rows = ((.72, .42, .72), (.57, .72, 1.02), (.42, 1.02, 1.32))
    for i, (w, low, high) in enumerate(rows):
        box("stone", (0, 0, (low + high) / 2), (w * 2, w * 2, high - low), bevel=.025, taper=.95)
        box("jade", (0, 0, high - .035), (w * 1.99, w * 1.99, .06), bevel=.012)
        for turn in range(4):
            angle = 90 * turn
            for u in np.arange(-w + .1, w, .2):
                for line in steps():
                    p = np.add(out(angle, w * .985), out(angle - 90, u))
                    drawn("gold", line, (p[0], p[1], (low + high) / 2 - .02), angle, .062, .013)
            for k in (-1, 1):
                detail(box("ink", tuple(np.add(out(angle, w * .985), (0, 0, low + .06))), (.012, w * 1.94, .012), (0, 0, angle), 0))
        for x in (-1, 1):
            for y in (-1, 1):
                if i < 2:
                    box("stone", (x * (w - .09), y * (w - .09), high + .05), (.13, .13, .12), bevel=.02)
                    ball("gold", (x * (w - .09), y * (w - .09), high + .13), .05, segments=8)
    for y in (-1, 1):
        # Stairs between two walls.
        for i in range(9):
            t = (i + .5) / 9
            box("wool", (0, y * (.9 - .5 * t), .42 + .9 * t * .5), (.3, .07, .9 * t), bevel=.006)
        for x in (-1, 1):
            plate("stone", [(y * .96, .42), (y * .38, 1.36), (y * .38, .42)], .08, x * .2, .012)
    box("stone", (0, 0, 1.5), (.52, .52, .36), bevel=.025, taper=.94)
    for angle in (90, 270):
        flat("ink", [(-.1, 0), (.1, 0), (.075, .22), (-.075, .22)], .05, out(angle, .245, 1.33), angle, .005)
        flat("glow", [(-.06, 0), (.06, 0), (.045, .16), (-.045, .16)], .06, out(angle, .248, 1.33), angle, .005)
    box("jade", (0, 0, 1.7), (.72, .72, .07), bevel=.015)
    box("gold", (0, 0, 1.76), (.6, .6, .06), bevel=.015)
    for x in (-1, 1):
        for y in (-1, 1):
            box("weave", (x * .27, y * .27, 1.83), (.1, .1, .1), bevel=.015)
    sun((0, 0, 2.0), .17, 90, 12, .5)
    rod("gold", (0, 0, 1.76), (0, 0, 1.88), .07, .05, 8)


def knight():
    """A llama with a woven saddle cloth and tassels on its ears."""
    def body():
        tube("wool", [(0, -.6, 1.12), (0, -.42, 1.18), (0, -.05, 1.14), (0, .26, 1.18), (0, .38, 1.2)], [.24, .37, .36, .36, .22], 16, 4)
        tube("wool", [(0, .24, 1.22), (0, .44, 1.6), (0, .43, 2.0), (0, .42, 2.24)], [.32, .24, .195, .17], 14, 4)
        tube("wool", [(0, .38, 2.28), (0, .56, 2.3), (0, .76, 2.21), (0, .88, 2.16)], [.175, .18, .125, .11], 14, 4)
        for i, (y, z) in enumerate(((-.5, 1.3), (-.3, 1.42), (.3, 1.4), (-.62, 1.1), (.5, 1.42), (.6, 1.68), (.34, 2.42), (.44, 2.46))):
            ball("wool", (0, y, z), .13, segments=10)
        for x in (-1, 1):
            for y, z in ((-.52, 1.1), (-.3, .98), (.2, 1.0), (.34, 1.2), (.4, 1.48)):
                ball("wool", (x * .22, y, z), .17, segments=10)
            for y in (-.42, .24):
                tube("wool", [(x * .21, y, 1.0), (x * .23, y + .05, .74), (x * .23, y, .5)], [.17, .105, .09], 10, 4)
            tube("wool", [(x * .1, .42, 2.38), (x * .15, .38, 2.54), (x * .11, .42, 2.74)], [.06, .07, .014], 8, 3)
        tube("wool", [(0, -.66, 1.2), (0, -.86, 1.28), (0, -.92, 1.08)], [.12, .14, .06], 10, 3)
    clay("wool", body, .03, 4, 2000)
    # Curls of wool.
    for k in range(46):
        a, y = k * 2.4, -.55 + (k * .137) % .95
        if abs(math.sin(a)) < .95:
            c, s = math.cos(a), math.sin(a)
            line = people.spiral(1.1, a, 1, (0, 0), .06, 7)
            detail(tube("stone", [((.375 + .0) * c, y + u, 1.15 + .375 * s + v) for u, v in line], [.014] * 8, sides=5))
    for x in (-1, 1):
        for y in (-.42, .24):
            lathe("hair", [(.1, .42), (.11, .46), (.09, .55), (.01, .56)], (x * .23, y + .01, 0), 10)
        detail(ball("ink", (x * .155, .64, 2.32), .045, (.7, 1.1, 1), 10))
        detail(tube("ink", [(x * .1, .74, 2.38), (x * .165, .62, 2.4), (x * .165, .52, 2.36)], [.012, .018, .01], sides=5))
        detail(ball("ink", (x * .045, .985, 2.2), .02, segments=6))
        detail(tube("ink", [(0, .99, 2.12), (x * .07, .95, 2.1), (x * .11, .84, 2.13)], [.012] * 3, sides=5))
        for z, slot in ((2.6, "weave"), (2.68, "jade")):
            ball(slot, (x * .15, .39, z), .05, segments=8)
        tube("weave", [(x * .19, .4, 2.6), (x * .24, .4, 2.48)], [.02, .045], 6, 1)
    # The cloth, with a hem of points.
    seat = Robe([(.72, .43, .42, -.12), (.95, .42, .4, -.12), (1.2, .39, .36, -.12), (1.42, .28, .32, -.12), (1.56, .08, .28, -.12)])
    for way in (0, 180):
        seat.cloth("weave", .8, 1.55, 0, 0, start=way - 58, end=way + 58, lift=.02, thick=.035, around=9, rows=6)
        for z, slot, r in ((.83, "gold", .028), (.92, "jade", .024), (1.2, "jade", .024), (1.26, "wool", .014), (1.4, "gold", .02)):
            detail(tube(slot, [seat.at(way + d, z, .055) for d in np.linspace(-56, 56, 9)], [r] * 9, sides=6, steps=1))
        for d in (-42, -14, 14, 42):
            for line in steps():
                seat.sewn("wool", line, way + d, 1.06, .08, .018, .058)
        for d in np.linspace(-52, 52, 6):
            tube("gold", [seat.at(way + d, .8, .04), seat.at(way + d, .7, .05)], [.016, .035], 6, 1)
    for y, slot in ((-.3, "jade"), (-.12, "gold"), (.06, "jade")):
        aim(lathe(slot, [(.12, -.08), (.13, 0), (.12, .08), (.01, .08)], segments=12), (0, y, 1.62), (1, 0, 0)).scale = (1, 1, 2)
    for z, r, slot in ((1.56, .27, "jade"), (1.64, .255, "gold")):
        aim(ring(slot, (0, 0, 0), r, .035), (0, .44, z), (0, -.1, 1))
    ball("gold", (0, .7, 1.52), .08, segments=10)
    for a, b, r in (((0, .74, 2.22), (0, .9, 2.16), .15), ((0, .46, 2.26), (0, .56, 2.24), .2)):
        aim(ring("weave", (0, 0, 0), r, .02), a, np.subtract(b, a))


def bishop():
    """The priest of the sun: three tall feathers and a staff with a disc."""
    robe = Robe([(.42, .55, .51, 0), (.6, .5, .46, 0), (1.0, .41, .36, 0), (1.42, .32, .28, 0), (1.66, .35, .28, 0), (1.84, .3, .22, 0), (1.96, .13, .13, 0)])
    robe.cloth("wool", .42, 1.96, 9, .045, around=22, rows=9)
    stripes(robe, (.5, .57, .64, .71), .045)
    for a in range(0, 360, 24):
        for line in steps():
            robe.sewn("jade", line, a, .84, .08, .018, .02)
    robe.cloth("jade", 1.0, 1.9, 6, .03, start=196, end=344, lift=.05, thick=.03, around=12, rows=5)
    for a in (225, 270, 315):
        for line in steps():
            robe.sewn("gold", line, a, 1.16, .1, .022, .085)
    # Panels in front and behind, and a wide collar.
    robe.cloth("weave", .74, 1.7, 0, 0, start=68, end=112, lift=.04, thick=.025, around=4, rows=5)
    for z, s in ((.9, "jade"), (1.12, "gold"), (1.34, "jade"), (1.56, "gold")):
        for line in steps():
            robe.sewn(s, line, 90, z, .1, .02, .07)
    lathe("gold", [(.42, 1.7), (.44, 1.74), (.34, 1.88), (.16, 1.96), (.01, 1.96)], segments=22, stretch=(1, .84, 1))
    for x, y, a in around(16, 1):
        detail(tube("jade" if round(a * 8 / math.pi) % 2 else "weave", [(x * .43, y * .36, 1.76), (x * .3, y * .25, 1.915)], [.026] * 2, sides=6))
    arm("wool", (.3, 0, 1.76), (.46, .1, 1.5), (.45, .4, 1.46), .12, "gold")
    arm("wool", (-.3, 0, 1.76), (-.46, .1, 1.48), (-.22, .42, 1.42), .12, "gold")
    lathe("gold", [(.06, 1.4), (.12, 1.46), (.1, 1.54), (.14, 1.62), (.01, 1.58)], (-.18, .56, 0), 12)
    ball("glow", (-.18, .56, 1.63), .08, segments=8)
    face(2.18, .235, 360)
    hair("hair", 2.18, .24, .34, 1.0)
    lathe("gold", [(.262, 2.3), (.29, 2.32), (.31, 2.46), (.27, 2.48), (.01, 2.44)], segments=20)
    for a in range(0, 360, 30):
        detail(flat("jade", [(-.05, 0), (.05, 0), (.03, .08), (-.03, .08)], .02, out(a, .3, 2.35), a, 0))
    for x, tall, slot in ((-.15, .5, "weave"), (.15, .5, "weave"), (0, .72, "jade")):
        feather(slot, [(x * .7, -.04, 2.42), (x * 1.1, -.07, 2.42 + tall * .5), (x * 1.25, -.12, 2.42 + tall)], .14, thick=.05)
        for side in (-1, 1):
            detail(tube("gold", [(x * .7, -.04 + side * .06, 2.44), (x * 1.1, -.07 + side * .055, 2.42 + tall * .5), (x * 1.25, -.12 + side * .03, 2.4 + tall * .92)], [.014] * 3, sides=5))
            detail(ball("wool", (x * 1.18, -.095 + side * .035, 2.42 + tall * .74), .045, (1, .6, 1.2), 8))
    for x in (-1, 1):
        aim(lathe("gold", [(.07, -.02), (.07, .02), (.01, .03)], segments=10), (x * .245, .04, 2.1), (x, 0, 0))
    rod("wood", (.48, .5, .42), (.48, .5, 2.1), .038, sides=8)
    for z in (1.0, 1.7, 2.06):
        ring("weave", (.48, .5, z), .045, .024)
    sun((.48, .5, 2.3), .17, 90, 10, .4)


def queen():
    """A wide fan of feathers above long braids."""
    robe = Robe([(.42, .8, .77, 0), (.56, .76, .72, 0), (.88, .58, .54, 0), (1.2, .39, .35, 0), (1.46, .24, .215, 0), (1.62, .29, .25, 0), (1.82, .33, .25, 0), (1.94, .24, .19, 0), (2.02, .1, .1, 0)])
    robe.cloth("wool", .42, 2.02, 10, .04, around=26, rows=11)
    for z, h, slot in ((.5, .1, "weave"), (.6, .06, "gold"), (.9, .16, "jade"), (1.16, .06, "weave")):
        robe.band(slot, z, h, .012, 26)
    for a in range(0, 360, 18):
        for line in steps():
            robe.sewn("weave", line, a, .74, .075, .018, .02)
            robe.sewn("gold", line, a, .9, .06, .016, .045)
    robe.band("jade", 1.46, .11, .03, 18)
    # A shawl with a golden pin.
    robe.cloth("weave", 1.46, 1.96, 6, .025, lift=.045, thick=.03, around=20, rows=4, hem=lambda a: -.2 * max(0, -math.sin(math.radians(a))) ** 2 + .1 * max(0, math.sin(math.radians(a))))
    stripes(robe, (1.6, 1.68, 1.76), .03, .08, slots=("gold", "jade", "wool"))
    for line in steps():
        robe.sewn("gold", line, 270, 1.46, .11, .022, .085)
    lathe("gold", [(.09, -.02), (.09, .02), (.04, .04), (.01, .04)], segments=14).matrix_basis = people.Matrix.Translation((0, .36, 1.8)) @ people.Matrix.Rotation(math.radians(-90), 4, "X")
    ball("glow", (0, .4, 1.8), .04, segments=8)
    arm("wool", (.28, 0, 1.8), (.46, .08, 1.54), (.17, .42, 1.5), .1, "gold")
    arm("wool", (-.28, 0, 1.8), (-.46, .08, 1.54), (-.17, .42, 1.5), .1, "gold")
    lathe("jade", [(.07, 1.44), (.14, 1.5), (.15, 1.6), (.08, 1.68), (.12, 1.74), (.01, 1.72)], (0, .54, 0), 14)
    for x, y, a in around(8, .152):
        detail(ball("gold", (x, .54 + y, 1.58), .025, segments=6))
    face(2.2, .23, 380)
    hair("hair", 2.2, .235, 0)
    for x in (-1, 1):
        braid = [(x * .16, -.16, 2.16), (x * .22, -.33, 1.86), (x * .2, -.38, 1.5), (x * .22, -.5, 1.16)]
        tube("hair", braid, [.085, .09, .08, .035], 8, 3)
        for i, t in enumerate(np.linspace(.1, 2.7, 10)):
            k = int(t)
            p = [a + (b - a) * (t - k) for a, b in zip(braid[k], braid[k + 1])]
            detail(ring("ink", p, .083, .01, (10, 28 * (-1) ** i, 0)))
        ring("weave", (x * .213, -.46, 1.26), .055, .028)
        aim(lathe("gold", [(.07, -.02), (.07, .02), (.01, .03)], segments=10), (x * .24, .04, 2.1), (x, 0, 0))
    lathe("gold", [(.255, 2.32), (.285, 2.34), (.3, 2.48), (.26, 2.5), (.01, 2.46)], segments=20)
    for i in range(9):
        a = math.radians(90 + 21 * (i - 4))
        c, s = math.cos(a), math.sin(a)
        long = .66 + .08 * s
        spot = lambda d, y=0: (d * c, -.08 - .06 * d + y, 2.44 + d * s * .95)
        feather("weave" if i % 2 else "jade", [spot(.16), spot(long * .6), spot(long)], .145, thick=.035)
        for side in (-1, 1):
            detail(tube("gold", [spot(.2, side * .045), spot(long * .6, side * .045), spot(long * .92, side * .03)], [.013] * 3, sides=5))
            detail(ball("wool", spot(long * .72, side * .036), .05, (1, .6, 1), 8))
            detail(ball("ink", spot(long * .72, side * .058), .025, (1, .6, 1), 8))
        ball("gold", spot(long * 1.0), .035, segments=6)
    sun((0, .22, 2.56), .14, 90, 10, .35)


def king():
    """The son of the sun, whose crown is the sun itself."""
    robe = Robe([(.42, .73, .65, 0), (.6, .69, .61, 0), (1.0, .58, .5, 0), (1.45, .48, .39, 0), (1.75, .52, .38, 0), (2.05, .55, .35, 0), (2.2, .4, .27, 0), (2.32, .16, .16, 0)])
    robe.cloth("wool", .42, 2.32, 9, .045, around=24, rows=10)
    stripes(robe, (.48, .54, .6), .045)
    # A tunic of many squares, each with its own sign.
    robe.cloth("jade", .74, 2.1, 0, 0, lift=.035, thick=.025, around=22, rows=7)
    signs = [steps, swirl, lambda: people.star(4), people.key]
    for i, z in enumerate((.84, 1.02, 1.2)):
        for k in range(20):
            for line in signs[(i + k) % 4]():
                robe.sewn("gold" if (i + k) % 2 else "wool", line, 18 * k, z, .06, .013, .065)
        detail(tube("gold", [robe.at(a, z + .09, .065) for a in range(0, 361, 15)], [.012] * 25, sides=5, steps=1))
    robe.band("weave", 1.45, .16, .06, 20)
    for a in range(0, 360, 24):
        for line in steps():
            robe.sewn("gold", line, a, 1.45, .055, .014, .085)
    cape = Robe([(.42, .87, .84, -.05), (.7, .82, .78, -.05), (1.2, .71, .64, -.05), (1.7, .64, .52, -.04), (2.05, .61, .44, -.02), (2.24, .42, .32, 0)])
    cape.cloth("weave", .43, 2.22, 9, .05, start=164, end=376, thick=.04, around=20, rows=9)
    for z, slot, r in ((.5, "gold", .034), (.6, "jade", .03), (.84, "jade", .03), (.92, "gold", .016)):
        tube(slot, [cape.at(a, z, .04) for a in np.linspace(164, 376, 13)], [r] * 13, 6, 1) if r > .032 else detail(tube(slot, [cape.at(a, z, .045) for a in np.linspace(164, 376, 13)], [r] * 13, sides=6))
    for a in range(174, 372, 16):
        for line in steps():
            cape.sewn("wool", line, a, .72, .08, .02, .045)
    # The sun on his back.
    circle = [(math.cos(a), math.sin(a)) for a in np.linspace(0, math.tau, 21)]
    cape.sewn("gold", circle, 270, 1.52, .2, .045, .05)
    cape.sewn("gold", circle, 270, 1.52, .11, .03, .05)
    for a in np.arange(12) * math.pi / 6:
        cape.sewn("gold", [(1.3 * math.cos(a), 1.3 * math.sin(a)), (1.95 * math.cos(a), 1.95 * math.sin(a))], 270, 1.52, .2, .034, .05)
    detail(ball("glow", cape.at(270, 1.52, .05), .07, (1, .5, 1), 10))
    lathe("gold", [(.62, 2.0), (.65, 2.04), (.52, 2.18), (.3, 2.3), (.18, 2.34), (.01, 2.34)], segments=24, stretch=(1, .7, 1))
    for i, (x, y, a) in enumerate(around(20, 1)):
        detail(tube(("jade", "weave", "wool")[i % 3], [(x * .635, y * .445, 2.07), (x * .42, y * .3, 2.265)], [.034] * 2, sides=6))
    arm("wool", (.5, .05, 2.02), (.74, .2, 1.72), (.66, .54, 1.68), .14, "gold")
    arm("wool", (-.5, .05, 2.02), (-.74, .2, 1.68), (-.34, .56, 1.5), .14, "gold")
    face(2.58, .265, 440, True)
    hair("hair", 2.58, .27, .3, 1.1)
    for x in (-1, 1):
        aim(lathe("gold", [(.1, -.025), (.1, .025), (.05, .04), (.01, .04)], segments=12), (x * .28, .03, 2.48), (x, 0, 0))
    lathe("weave", [(.295, 2.7), (.32, 2.72), (.32, 2.82), (.295, 2.84)], segments=20)
    for i in range(7):
        x = (i - 3) * .06
        detail(tube("weave", [(x, .315, 2.74), (x, .335, 2.64)], [.022, .026], sides=6))
    lathe("gold", [(.3, 2.8), (.33, 2.83), (.3, 2.94), (.01, 2.94)], segments=20)
    sun((0, -.02, 3.14), .33, 90, 16, .5, True, 0, .12)
    for i, x in enumerate((-.12, 0, .12)):
        feather("jade" if i == 1 else "wool", [(x, .02, 3.36), (x * 1.6, 0, 3.52), (x * 2, -.03, 3.68 + (.1 if i == 1 else 0))], .09, thick=.05)
    rod("wood", (.7, .64, .42), (.7, .64, 2.1), .045, sides=8)
    for z in (.95, 1.88):
        ring("weave", (.7, .64, z), .055, .028)
    lathe("gold", [(.07, 2.04), (.15, 2.12), (.15, 2.22), (.06, 2.3), (.01, 2.42)], (.7, .64, 0), 12)
    for x, y, a in around(6, .15):
        rod("gold", (.7 + x * .8, .64 + y * .8, 2.17), (.7 + x * 1.65, .64 + y * 1.65, 2.17), .05, .008, 5)
