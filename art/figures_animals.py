"""The animals: carved like stone and wood, with enamel and gold."""

import math

import numpy as np

import people
from figures import ball, box, lathe, ring, rod, tube
from organic import Robe, around, clay, curve, detail, loft
from people import aim, crown, drawn, flat, horse, leaf, out

SLOTS = {
    "coat": {"white": "fbf3e2", "black": "4a4452", "rough": .55, "metal": 0},
    "soft": {"white": "fffaf0", "black": "8c8494", "rough": .6, "metal": 0},
    "mane": {"white": "e3a24c", "black": "8c3a2c", "rough": .55, "metal": 0},
    "leaf": {"white": "6fae6a", "black": "3f6f62", "rough": .4, "metal": 0},
    "enamel": {"white": "3f9e9a", "black": "b8473a", "rough": .28, "metal": 0},
    "gold": {"white": "e4af4a", "black": "c99a54", "rough": .28, "metal": .4},
    "rose": {"white": "eaa9a0", "black": "a3645e", "rough": .5, "metal": 0},
    "ink": {"white": "3a302e", "black": "18161d", "rough": .35, "metal": 0},
    "glow": {"white": "ffc545", "black": "ff8038", "rough": .2, "metal": 0, "glow": 1},
}
WORN = {"white": "ffffff", "black": "a89fb0"}
SIZES = {"pawn": .9}


def plinth():
    people.plinth("coat", "leaf", "gold", "coat", leaf, 18)
    for x, y, a in around(26, .73):
        detail(tube("leaf", [(x, y, .42), (x * .93, y * .93, .43)], [.022, .006], sides=5))


def fur(slot, spots, long=.07, r=.011):
    """Short strokes of hair: (place, direction)."""
    for (x, y, z), (a, b, c) in spots:
        detail(tube(slot, [(x, y, z), (x + a * long * .5, y + b * long * .5, z + c * long * .5), (x + a * long, y + b * long, z + c * long)], [r, r, .003], sides=5, steps=1))


def eye(at, r, way=(0, 1, 0), slot="ink"):
    ball(slot, at, r, segments=10)
    p = np.add(at, np.array(way) * r * .8)
    detail(ball("soft", (p[0] + r * .25, p[1], p[2] + r * .35), r * .28, segments=6))


def pawn():
    """A rabbit that sits up, with a scarf and a carrot."""
    def body():
        ball("coat", (0, -.08, .82), .42, (1, 1.05, .98))
        ball("coat", (0, .02, 1.2), .3, (1, .95, 1.1))
        ball("coat", (0, .08, 1.64), .3, (1, 1, .95))
        ball("coat", (0, .28, 1.55), .17, (1.2, 1, .85))
        for x in (-1, 1):
            ball("coat", (x * .3, .02, .68), .27, (.8, 1.15, 1))
            ball("coat", (x * .26, .34, .5), .13, (1, 1.7, .75), 10)
            tube("coat", [(x * .24, .1, 1.28), (x * .3, .3, 1.12), (x * .1, .42, 1.12)], [.12, .09, .08], 9, 3)
            tube("coat", [(x * .11, .02, 1.84), (x * .17, -.08, 2.1), (x * .22, -.18, 2.34), (x * .26, -.3, 2.5)], [.085, .115, .1, .015], 10, 4)
    clay("coat", body, .03, 4, 1500)
    ball("soft", (0, -.52, .72), .15, segments=10)
    clay("soft", lambda: [ball("soft", (0, .26, .92), .23, (.9, .7, 1.25)), ball("soft", (0, .4, 1.51), .1, (1.4, .8, .8))], .03, 3, 160)
    for x in (-1, 1):
        loft("rose", [(x * .125, .075, 1.92), (x * .175, .01, 2.12), (x * .22, -.1, 2.32)], [(.03, .012), (.055, .015), (.02, .01)], 6, 2)
        eye((x * .17, .32, 1.7), .055)
        for d in (-.03, .02, .07):
            detail(tube("ink", [(x * .1, .47, 1.53), (x * .3, .44, 1.52 + d)], [.007, .003], sides=5))
        for d in (-.05, 0, .05):
            detail(tube("ink", [(x * .26 + d, .53, .5), (x * .26 + d, .55, .44)], [.01] * 2, sides=5))
    ball("rose", (0, .485, 1.58), .045, (1.2, .8, .9), 8)
    detail(tube("ink", [(0, .5, 1.55), (0, .5, 1.5), (.05, .48, 1.47)], [.009] * 3, sides=5))
    detail(tube("ink", [(0, .5, 1.5), (-.05, .48, 1.47)], [.009] * 2, sides=5))
    fur("soft", [((.42 * math.cos(a) * math.cos(b), -.08 + .44 * math.sin(a) * math.cos(b), .82 + .41 * math.sin(b)), (0, 0, -1)) for a in np.arange(3.3, 6.2, .35) for b in (0, .35, .7)])
    # The scarf, with its end over the back.
    neck = [(.29 * math.cos(a), .04 + .28 * math.sin(a), 1.4 + .03 * math.sin(a * 2)) for a in np.linspace(0, math.tau, 13)]
    tube("enamel", neck, [.075] * 13, 8, 1)
    loft("enamel", [(.12, -.24, 1.4), (.17, -.42, 1.22), (.16, -.52, .98)], [(.08, .03), (.1, .03), (.11, .025)], 7, 3)
    for t in (1.24, 1.16, 1.04):
        detail(tube("gold", [(.08, -.4 - (1.24 - t) * .45, t), (.26, -.4 - (1.24 - t) * .45, t)], [.016] * 2, sides=5))
    rod("mane", (0, .52, 1.3), (0, .58, .92), .085, .012, 10)
    for x, y in ((-.04, 0), (.04, 0), (0, .04)):
        tube("leaf", [(x * .5, .52 + y, 1.28), (x * 2, .5 + y, 1.44)], [.03, .01], 6, 2)
    for z in (1.2, 1.1, 1.02):
        detail(ring("ink", (0, .535 + (1.24 - z) * .15, z), .068 - (1.24 - z) * .15, .006))


# The elephant greets with its trunk in the air.
TRUNK = [(0, .78, 1.32), (0, .94, 1.12), (0, 1.1, 1.2), (0, 1.12, 1.5), (0, 1.02, 1.78), (0, 1.14, 1.96)]


def rook():
    """An elephant with a tower on its back."""
    def body():
        tube("coat", [(0, -.62, 1.02), (0, -.4, 1.08), (0, 0, 1.12), (0, .3, 1.14)], [.32, .5, .52, .4], 18, 4)
        ball("coat", (0, .54, 1.36), .34, (1, .95, 1.05))
        for x in (-1, 1):
            ball("coat", (x * .13, .56, 1.58), .17)
            for y in (-.42, .26):
                tube("coat", [(x * .28, y, .98), (x * .31, y, .7), (x * .31, y, .44)], [.23, .17, .185], 12, 3)
        tube("coat", TRUNK, [.17, .135, .115, .1, .085, .075], 12, 4)
        tube("coat", [(0, -.86, 1.16), (0, -.96, .96), (0, -.94, .74)], [.05, .035, .03], 7, 3)
    clay("coat", body, .033, 4, 1900)
    for x in (-1, 1):
        ear = loft("coat", [(x * .3, .46, 1.4), (x * .54, .4, 1.4), (x * .78, .32, 1.34), (x * .88, .3, 1.24)], [(.03, .16), (.035, .36), (.03, .32), (.015, .12)], 10, 3)
        loft("rose", [(x * .4, .455, 1.4), (x * .57, .43, 1.38), (x * .76, .36, 1.32)], [(.015, .12), (.015, .25), (.012, .18)], 8, 2)
        tube("soft", [(x * .16, .72, 1.18), (x * .2, .92, 1.04), (x * .19, 1.06, 1.08), (x * .17, 1.14, 1.2)], [.055, .052, .04, .008], 8, 3)
        ring("gold", (x * .195, .88, 1.06), .055, .018, (55, 0, 0))
        eye((x * .24, .78, 1.5), .042)
        for y in (-.42, .26):
            for d in (-.5, 0, .5):
                detail(ball("soft", (x * .31 + .17 * math.sin(d), y + .17 * math.cos(d), .47), .04, (1, .6, 1), 8))
    fine, thick = curve(TRUNK, 6), curve([[r] for r in (.17, .135, .115, .1, .085, .075)], 6)[:, 0]
    for i in range(5, len(fine) - 2, 2):
        detail(aim(ring("ink", (0, 0, 0), thick[i] * 1.0, .007), tuple(fine[i]), tuple(fine[i + 1] - fine[i - 1])))
    for a in range(5):
        detail(tube("ink", [(-.12 + .06 * a, .86, 1.62), (-.1 + .05 * a, .88, 1.56)], [.006] * 2, sides=5))
    tube("ink", [(0, -.94, .76), (0, -.96, .62)], [.05, .012], 7, 2)
    # The cloth, the tower and a small flag.
    seat = Robe([(.72, .56, .5, -.12), (1.0, .55, .48, -.12), (1.3, .5, .44, -.12), (1.52, .38, .4, -.12), (1.62, .1, .36, -.12)])
    for way in (0, 180):
        seat.cloth("enamel", .8, 1.61, 0, 0, start=way - 64, end=way + 64, lift=.02, thick=.035, around=9, rows=6)
        for z in (.83, .93):
            detail(tube("gold", [seat.at(way + d, z, .055) for d in np.linspace(-62, 62, 9)], [.024 if z < .9 else .013] * 9, sides=6))
        for d in (-38, 0, 38):
            for line in leaf():
                seat.sewn("gold", line, way + d, 1.12, .11, .02, .058)
        for d in np.linspace(-56, 56, 6):
            ball("gold", seat.at(way + d, .77, .04), .035, segments=6)
    flat("enamel", [(-.17, .0), (.17, 0), (.1, -.32), (0, -.42), (-.1, -.32)], .03, (0, .84, 1.7), 90, .01, 4)
    ball("glow", (0, .885, 1.52), .045, segments=8)
    lathe("gold", [(.42, 1.56), (.44, 1.6), (.38, 1.64), (.01, 1.64)], (0, -.14, 0), 20)
    lathe("soft", [(.35, 1.6), (.31, 1.88), (.4, 1.96), (.4, 2.04), (.3, 2.04), (.29, 1.98), (.01, 1.98)], (0, -.14, 0), 20)
    for z in (1.7, 1.79, 1.88):
        detail(ring("ink", (0, -.14, z), .352 - (z - 1.6) * .145, .008))
    for i, (x, y, a) in enumerate(around(7, .345)):
        box("soft", (x, y - .14, 2.1), (.1, .17, .14), (0, 0, math.degrees(a)), .02)
        box("enamel", (x, y - .14, 2.18), (.13, .2, .035), (0, 0, math.degrees(a)), .01)
        detail(box("ink", (x * .95, y * .95 - .14, 1.79), (.05, .06, .13), (0, 0, math.degrees(a)), .01))


def knight():
    """A wild horse on its back legs, with a long golden mane."""
    turn = horse("coat", "mane", "gold", 26, faces=1950)
    for x in (-1, 1):
        for i in range(3):
            line = [turn(p) for p in ((x * (.335 - .02 * i), .28 + .07 * i, 1.4 - .08 * i), (x * (.36 - .02 * i), .2, 1.22 - .06 * i), (x * (.33 - .02 * i), .06, 1.12 - .02 * i))]
            detail(tube("soft", line, [.014] * 3, sides=5))
    # A wreath of leaves and flowers.
    for i in range(16):
        a = math.tau * i / 16
        c, s = math.cos(a), math.sin(a)
        p = turn((.27 * c, .42 + .25 * s, 1.6 - .1 * s))
        q = turn((.4 * c, .44 + .37 * s, 1.66 - .1 * s + .08 * (-1) ** i))
        loft("leaf", [p, tuple((np.array(p) + q) / 2), q], [(.03, .02), (.055, .02), (.008, .008)], 6, 1)
        if i % 4 == 0:
            ball("enamel" if i % 8 else "glow", tuple(np.array(p) + (np.array(q) - p) * .45 + (0, 0, .03)), .07, segments=8)
    # Tufts of grass around the back feet.
    for x, y in ((-.44, -.4), (.42, -.44), (0, -.66), (.36, .3), (-.34, .34)):
        for i in range(4):
            a = 1.57 * i + x * 3
            tube("leaf", [(x, y, .42), (x + .06 * math.cos(a), y + .06 * math.sin(a), .56), (x + .15 * math.cos(a), y + .15 * math.sin(a), .64 + .04 * (i % 2))], [.03, .025, .005], 5, 2)


def bishop():
    """An owl in a tall pointed hat, on a stack of books."""
    for i, (z, w, turn, slot) in enumerate(((.49, .76, 8, "enamel"), (.62, .66, -14, "leaf"))):
        box(slot, (0, 0, z), (w, w * .8, .13), (0, 0, turn), .02)
        box("soft", tuple(np.add((0, 0, z), out(turn, .02))), (w * .98, w * .74, .09), (0, 0, turn), .005)
        for q in (-.3, .3):
            detail(tube("gold", [tuple(np.add(out(turn + 90, w * q), out(turn, -w * .5 - .003, z - .06))), tuple(np.add(out(turn + 90, w * q), out(turn, -w * .5 - .003, z + .06)))], [.014] * 2, sides=5))

    def body():
        ball("coat", (0, -.02, 1.14), .37, (1, .92, 1.32))
        ball("coat", (0, .03, 1.78), .35, (1.06, .92, .95))
        for x in (-1, 1):
            tube("coat", [(x * .2, .06, 2.0), (x * .33, .02, 2.14), (x * .4, 0, 2.28)], [.12, .08, .01], 8, 3)
        tube("coat", [(0, -.26, .96), (0, -.38, .74), (0, -.42, .6)], [.2, .14, .05], 10, 3)
    clay("coat", body, .03, 4, 900)
    clay("soft", lambda: [ball("soft", (0, .14, 1.08), .29, (.95, .8, 1.35))], .03, 2, 150)
    for i in range(6):
        for k in range(5):
            x = (k - 2 + (i % 2) * .5) * .1
            z = .86 + .1 * i
            y = .14 + .235 * math.sqrt(max(.05, 1 - (x / .3) ** 2 - ((z - 1.08) / .42) ** 2))
            if abs(x) < .23:
                detail(tube("mane", [(x - .035, y, z + .02), (x, y + .005, z - .025), (x + .035, y, z + .02)], [.012] * 3, sides=5))
    for x in (-1, 1):
        # Wings in rows of feathers.
        for i in range(3):
            top = 1.44 - .16 * i
            loft("mane" if i == 1 else "coat", [(x * .3, .02 - .04 * i, top), (x * (.5 - .015 * i), -.04 - .05 * i, top - .2), (x * (.56 - .03 * i), -.14 - .07 * i, top - .44)], [(.05, .13), (.055, .17), (.015, .05)], 7, 2)
            for q in (-.09, 0, .09):
                detail(tube("ink", [(x * (.55 - .015 * i), -.04 - .05 * i + q, top - .2), (x * (.6 - .03 * i), -.12 - .07 * i + q * .5, top - .4)], [.008] * 2, sides=5))
        # Large eyes in a ring of feathers.
        aim(lathe("soft", [(.19, -.05), (.185, .02), (.12, .045), (.01, .045)], segments=18), (x * .155, .28, 1.82), (x * .25, 1, .02))
        for i in range(14):
            a = math.tau * i / 14
            detail(tube("mane", [(x * .165 + .125 * math.cos(a), .335 - .02 * x * math.cos(a), 1.82 + .125 * math.sin(a)), (x * .165 + .175 * math.cos(a), .31 - .03 * x * math.cos(a), 1.82 + .175 * math.sin(a))], [.009] * 2, sides=5))
        ball("glow", (x * .165, .325, 1.82), .098, (1, .55, 1), 12)
        ball("ink", (x * .163, .372, 1.82), .056, (1, .5, 1), 10)
        for d in (-.06, 0, .06):
            tube("gold", [(x * .14 + d, .24, .74), (x * .14 + d * 1.2, .38, .73), (x * .14 + d * 1.3, .42, .68)], [.035, .035, .01], 6, 2)
    tube("gold", [(0, .34, 1.78), (0, .43, 1.72), (0, .42, 1.6)], [.06, .05, .008], 8, 2)
    # The hat, with stars and a feather.
    lathe("enamel", [(.44, 2.03), (.46, 2.05), (.45, 2.08), (.26, 2.13), (.2, 2.46), (.12, 2.9), (.03, 3.22), (.01, 3.24)], (0, .0, 0), 20)
    lathe("gold", [(.265, 2.12), (.285, 2.14), (.262, 2.24), (.245, 2.25)], segments=20)
    for i in range(14):
        a, z = i * 137.5, 2.3 + .06 * i
        r = np.interp(z, (2.13, 2.46, 2.9, 3.22), (.26, .2, .12, .03)) + .004
        spot = out(a, r, z)
        for line in people.star(4):
            drawn("gold", line, spot, a, .035, .009, -14)
    ball("glow", (0, 0, 3.26), .07, segments=10)


def queen():
    """A swan with raised wings, a long neck and a crown."""
    def body():
        tube("coat", [(0, -.76, .86), (0, -.5, .82), (0, 0, .8), (0, .42, .92)], [.1, .36, .47, .3], 18, 4)
        tube("coat", [(0, .34, .92), (0, .6, 1.2), (0, .5, 1.56), (0, .2, 1.86), (0, .12, 2.16), (0, .26, 2.36)], [.33, .23, .165, .14, .14, .16], 14, 5)
        ball("coat", (0, .32, 2.38), .19, (.95, 1.15, .95))
        tube("coat", [(0, -.7, .9), (0, -.92, 1.06), (0, -.98, 1.2)], [.17, .12, .02], 9, 3)
    clay("coat", body, .03, 4, 1500)
    # The bird lies on water with lilies.
    lathe("enamel", [(.76, .42), (.74, .5), (.62, .53), (.01, .53)], segments=28)
    for r in (.54, .64, .71):
        detail(ring("soft", (0, 0, .525 - max(0, r - .62) * .28), r, .01))
    for a in (40, 140, 262):
        for i in range(6):
            b = 60 * i
            p = np.array(out(a, .74, .5))
            loft("soft", [tuple(p), tuple(p + out(b, .06, .06)), tuple(p + out(b, .1, .15))], [(.02, .015), (.045, .015), (.006, .006)], 5, 1)
        ball("glow", out(a, .74, .58), .035, segments=6)
    for x in (-1, 1):
        for row, (count, long, up, slot) in enumerate(((6, .86, .78, "coat"), (5, .6, .52, "soft"), (4, .38, .3, "mane"))):
            for i in range(count):
                t = i / (count - 1)
                root = np.array((x * (.4 + .02 * row), .3 - .5 * t, .98 + .03 * row))
                tip = root + (x * (.24 - .04 * row + .12 * math.sin(t * 3)), -long * (.45 + .5 * t), up * (1 - .45 * t))
                mid = (root + tip) / 2 + (x * .13, .02, -.02)
                people.feather(slot, [tuple(root), tuple(mid), tuple(tip)], .16 - .02 * row, thick=.035)
                detail(tube("gold" if row == 2 else "rose", [tuple(root + (x * .035, 0, 0)), tuple(mid + (x * .035, 0, 0)), tuple(mid * .3 + tip * .7 + (x * .03, 0, 0))], [.009] * 3, sides=5))
        eye((x * .15, .42, 2.43), .04)
        detail(tube("ink", [(x * .1, .56, 2.4), (x * .14, .46, 2.43)], [.03, .015], sides=6))
    ball("ink", (0, .52, 2.42), .075, (1.1, .9, .9), 8)
    tube("mane", [(0, .5, 2.36), (0, .66, 2.32), (0, .8, 2.24)], [.1, .075, .035], 9, 3)
    detail(tube("ink", [(.09, .54, 2.31), (.07, .68, 2.27), (.02, .81, 2.22)], [.007] * 3, sides=5))
    detail(tube("ink", [(-.09, .54, 2.31), (-.07, .68, 2.27), (-.02, .81, 2.22)], [.007] * 3, sides=5))
    aim(ring("gold", (0, 0, 0), .17, .035), (0, .32, 1.76), (0, -.5, .7))
    ball("glow", (0, .5, 1.7), .055, segments=8)
    crown("gold", 2.52, .19, 7, .3, "glow", 1.75, .24)


def king():
    """A lion with a great mane, a crown and a cloak."""
    def body():
        tube("coat", [(0, -.42, .62), (0, -.3, 1.1), (0, .0, 1.62), (0, .1, 1.9)], [.46, .52, .44, .3], 18, 5)
        for x in (-1, 1):
            ball("coat", (x * .42, -.22, .72), .33, (.75, 1.15, 1))
            ball("coat", (x * .46, .22, .52), .15, (1, 1.6, .75), 10)
            tube("coat", [(x * .26, .16, 1.5), (x * .27, .38, 1.0), (x * .27, .42, .5)], [.21, .15, .13], 12, 4)
            ball("coat", (x * .27, .52, .51), .16, (1, 1.35, .7), 10)
        ball("coat", (0, .24, 2.3), .33, (1, .95, 1))
        ball("coat", (0, .5, 2.2), .19, (1.1, 1, .85))
        ball("coat", (0, .44, 2.36), .12, (.8, 1.3, 1.1))
    clay("coat", body, .033, 4, 1700)
    clay("soft", lambda: [ball("soft", (x * .09, .63, 2.15), .11, segments=10) for x in (-1, 1)] + [ball("soft", (0, .56, 2.03), .09, (1.1, 1, .8), 10), tube("soft", [(0, .55, 2.0), (0, .56, 1.86)], [.07, .012], 8, 2)], .025, 2, 220)
    ball("ink", (0, .7, 2.27), .07, (1.25, .7, .8), 10)
    detail(tube("ink", [(0, .74, 2.24), (0, .74, 2.14), (.09, .72, 2.08), (.16, .66, 2.12)], [.012] * 4, sides=5))
    detail(tube("ink", [(0, .74, 2.14), (-.09, .72, 2.08), (-.16, .66, 2.12)], [.012] * 3, sides=5))
    for x in (-1, 1):
        ball("gold", (x * .15, .53, 2.42), .055, segments=10)
        detail(ball("ink", (x * .15, .582, 2.42), .028, segments=8))
        detail(tube("ink", [(x * .06, .57, 2.44), (x * .15, .57, 2.49), (x * .24, .5, 2.47)], [.012, .02, .01], sides=6))
        for i in range(3):
            detail(ball("ink", (x * (.09 + .035 * i), .735 - .02 * i, 2.16 - .02 * (i % 2)), .009, segments=6))
        for y in (-.09, -.03, .03, .09):
            detail(tube("ink", [(x * .27 + y, .72, .54), (x * .27 + y, .74, .46)], [.012] * 2, sides=5))
        ball("coat", (x * .3, .12, 2.66), .1, (1, .5, 1.1), 10)
        ball("rose", (x * .3, .155, 2.66), .06, (1, .4, 1.1), 8)

    def locks():
        for ring_, (r, y, count, size, back) in enumerate(((.34, .3, 13, .1, .1), (.44, .14, 14, .13, .2), (.46, -.08, 13, .15, .25))):
            for i in range(count):
                a = math.tau * (i + ring_ / 2) / count
                c, s = math.cos(a), math.sin(a)
                drop = .08 if s < 0 else 0
                tube("mane", [(r * .7 * c, y + .02, 2.3 + r * .75 * s), (r * 1.15 * c, y - .02, 2.28 + r * 1.12 * s - drop), (r * 1.5 * c, y - back, 2.26 + r * 1.42 * s - drop * 2.6)], [size, size * .95, .012], 8, 3)
        ball("mane", (0, -.1, 2.24), .44, (1, .8, 1.05))
        for i in range(9):
            x = (i - 4) * .1
            tube("mane", [(x * .8, .36, 2.0), (x * 1.1, .42, 1.78), (x * .9, .44, 1.48 + abs(x) * .5)], [.1, .1, .012], 8, 3)
            tube("mane", [(x, -.3, 2.2), (x * 1.35, -.6, 1.92), (x * 1.5, -.8, 1.46 + abs(x) * .5)], [.13, .14, .012], 8, 3)
    clay("mane", locks, .034, 1, 1900)
    # The cloak lies over his back.
    cape = Robe([(.42, .8, .82, -.12), (.7, .76, .77, -.12), (1.2, .66, .64, -.1), (1.7, .54, .5, -.06), (1.95, .42, .4, 0)])
    cape.cloth("enamel", .44, 1.95, 10, .05, start=188, end=352, thick=.04, around=16, rows=8)
    for a in (188, 352):
        tube("gold", [cape.at(a, z, .03) for z in np.linspace(.48, 1.9, 6)], [.04] * 6, 6, 2)
    tube("gold", [cape.at(a, .5, .04) for a in np.linspace(188, 352, 12)], [.04] * 12, 6, 1)
    for a in (205, 226, 248, 270, 292, 314, 335):
        for line in leaf():
            cape.sewn("gold", line, a, .72, .13, .024, .05)
    for a in (240, 270, 300):
        for line in leaf():
            cape.sewn("gold", line, a, 1.12, .15, .026, .05)
    crown("gold", 2.72, .27, 6, .3, "glow", 1.4, .14, cap="enamel")
    ball("gold", (0, .14, 3.12), .075, segments=10)
    flat("gold", [(-.05, 0), (.05, 0), (.06, .13), (.18, .11), (.18, .24), (.06, .22), (.07, .4), (-.07, .4), (-.06, .22), (-.18, .24), (-.18, .11), (-.06, .13)], .09, (0, .14, 3.14), 90, .02)
