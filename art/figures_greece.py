"""Ancient Greece: marble, bronze and lapis, like statues and painted vases."""

import math

import numpy as np

import people
from figures import ball, box, lathe, plate, ring, rod, tube
from organic import Robe, around, clay, detail, loft
from people import arm, beard, bridle, drawn, face, feather, flat, hair, horse, key, leaf, out, shield

SLOTS = {
    "marble": {"white": "f7f3ea", "black": "3d3b45", "rough": .4, "metal": 0},
    "lapis": {"white": "3a67b0", "black": "cf6a34", "rough": .3, "metal": 0},
    "cloth": {"white": "c9d8ef", "black": "8f3f26", "rough": .55, "metal": 0},
    "bronze": {"white": "dca24c", "black": "d0955a", "rough": .3, "metal": .4},
    "wood": {"white": "a8764a", "black": "5a3a2c", "rough": .6, "metal": 0},
    "hair": {"white": "c98f52", "black": "2a2328", "rough": .6, "metal": 0},
    "foam": {"white": "ffffff", "black": "cfc6c0", "rough": .6, "metal": 0},
    "skin": {"white": "f0c4a0", "black": "d9a27c", "rough": .55, "metal": 0},
    "lip": {"white": "c26f62", "black": "9c4c46", "rough": .5, "metal": 0},
    "ink": {"white": "39343c", "black": "1d1b21", "rough": .5, "metal": 0},
    "glow": {"white": "4fd8ff", "black": "ff9a30", "rough": .25, "metal": 0, "glow": 1},
}
WORN = {"white": "ffffff", "black": "b9a99c"}
SIZES = {"pawn": .9}


def plinth():
    people.plinth("marble", "lapis", "bronze", "marble", key, 24)


def brush(z, slot="lapis", size=1.0, y=0.0, faces=0):
    """The crest of horse hair on a helmet."""
    points = [(-.44, -.2), (-.46, .1), (-.32, .34), (-.05, .46), (.22, .38), (.36, .16), (.3, .08), (.16, .2), (-.04, .26), (-.24, .14), (-.34, -.02), (-.36, -.22)]
    plate(slot, [(y + a * size, z + b * size) for a, b in points], .12 * size, 0, .03)
    tube("bronze", [(0, y + a * size, z + b * size) for a, b in ((-.33, -.04), (-.23, .13), (-.04, .25), (.16, .19), (.3, .07))], [.03 * size] * 5, 6, 2)
    for x in (-1, 1):
        for a in np.linspace(.3, 3.0, 16):
            c, s = math.cos(a), math.sin(a)
            detail(tube("ink", [(x * .06 * size, y + size * (.29 * c - .02), z + size * (.25 * s + .02)), (x * .06 * size, y + size * (.38 * c - .04), z + size * (.4 * s + .02))], [.009] * 2, sides=5))


def helmet(z, r=.27, y=0.0, cheeks=True):
    """A bronze helmet that leaves a T open for the eyes and the mouth."""
    lathe("bronze", [(r, z - .05), (r * 1.05, z), (r * 1.02, z + .12), (r * .74, z + .27), (.01, z + .34)], (0, y, 0), 20)
    neck = Robe([(z - .36, r * 1.18, r * 1.2, y), (z - .2, r * 1.0, r * 1.02, y), (z + .04, r * 1.05, r * 1.05, y)])
    neck.cloth("bronze", z - .34, z + .02, 0, 0, start=150, end=390, thick=.025, around=12, rows=3)
    for x in (-1, 1):
        if cheeks:
            loft("bronze", [(x * r * .92, y + r * .5, z), (x * r * .86, y + r * .72, z - .16), (x * r * .62, y + r * .96, z - .32)], [(.025, .11), (.025, .1), (.02, .05)], 6, 2)
        detail(tube("lapis", [(x * r * .1, y + r * 1.03, z + .05), (x * r * .5, y + r * .94, z + .1), (x * r * .95, y + r * .5, z + .06)], [.018] * 3, sides=6))
        for line in people.swirl():
            detail(tube("lapis", [(x * (r * 1.02 - .3 * v * v * .02), y - .03 + u * .07, z + .1 + v * .07) for u, v in line], [.012] * len(line), sides=5))
    box("bronze", (0, y + r * 1.03, z - .08), (.05, .04, .18), bevel=.012)


def cuirass(robe, low, high):
    """Armour in the shape of a chest, above strips of leather."""
    robe.cloth("bronze", low, high, 0, 0, lift=.04, thick=.025, around=18, rows=4)
    chest = lambda side: [robe.at(90 + side * a, z, .075) for a, z in ((4, low + (high - low) * .5), (22, low + (high - low) * .42), (42, low + (high - low) * .6))]
    for side in (-1, 1):
        detail(tube("ink", chest(side), [.012] * 3, sides=5))
    for a in range(0, 360, 20):
        loft("cloth", [robe.at(a, low + .02, .05), robe.at(a, low - .12, .07), robe.at(a, low - .24, .09)], [(.055, .015), (.06, .018), (.06, .015)], 6, 1)
        detail(ball("bronze", robe.at(a, low - .2, .1), .022, segments=6))


def spear(x, y, high):
    rod("wood", (x, y, .42), (x, y, high), .032, sides=7)
    plate("bronze", [(y - .055, high + .06), (y, high - .02), (y + .055, high + .06), (y, high + .34)], .045, x, .015)
    ring("bronze", (x, y, high), .035, .018)


def pawn():
    """A hoplite with a crest, a round shield and a spear."""
    robe = Robe([(.42, .5, .46, 0), (.6, .47, .43, 0), (.92, .35, .31, 0), (1.06, .32, .28, 0), (1.32, .39, .31, 0), (1.46, .34, .26, 0), (1.57, .14, .14, 0)])
    robe.cloth("marble", .42, 1.57, 12, .05, around=20, rows=8)
    robe.band("lapis", .5, .08, .012, 20)
    cuirass(robe, 1.02, 1.5)
    robe.cloth("cloth", .56, 1.46, 6, .04, start=205, end=335, lift=.09, thick=.025, around=9, rows=5)
    for a in (240, 270, 300):
        for line in key():
            robe.sewn("bronze", line, a, .72, .07, .014, .125)
    arm("skin", (.34, 0, 1.4), (.49, .1, 1.18), (.43, .34, 1.12), .095, "bronze")
    arm("skin", (-.34, 0, 1.4), (-.46, .1, 1.18), (-.36, .28, 1.08), .095, "bronze")
    shield((-.38, .46, 1.02), 115, .35, "lapis", "bronze", "bronze", [[(math.cos(a) * .95, math.sin(a) * .95) for a in np.linspace(0, math.tau, 15)], *([(.4 * math.cos(a), .4 * math.sin(a)), (.8 * math.cos(a), .8 * math.sin(a))] for a in np.arange(8) * math.pi / 4)], "marble")
    face(1.8, .235, 340)
    helmet(1.92, .262)
    brush(2.06, size=.86)
    spear(.46, .43, 2.2)


def column(x, y, low, high, r=.085):
    lathe("marble", [(r * 1.5, low), (r * 1.5, low + .035), (r * 1.1, low + .07), (r, low + .1), (r * .84, high - .1), (r * 1.3, high - .04), (r * 1.5, high - .035), (r * 1.5, high)], (x, y, 0), 10)
    for px, py, a in around(10, 1):
        detail(tube("ink", [(x + px * r * q, y + py * r * q, z) for q, z in ((1.01, low + .12), (.85, high - .12))], [.008] * 2, sides=5, steps=1))
    detail(ring("bronze", (x, y, high - .08), r * .95, .014))


def rook():
    """A square temple with columns on every side."""
    for i, (w, z) in enumerate(((.66, .47), (.62, .55), (.58, .63))):
        box("marble", (0, 0, z), (w * 2, w * 2, .09), bevel=.012)
    box("cloth", (0, 0, .97), (.76, .76, .62), bevel=.01)
    for i in range(4):
        for j in range(4):
            if i in (0, 3) or j in (0, 3):
                column(-.49 + i * .327, -.49 + j * .327, .67, 1.28)
    for y in (-1, 1):
        box("bronze", (0, y * .39, .92), (.28, .04, .5), bevel=.01)
        detail(box("ink", (0, y * .412, .92), (.014, .012, .46), bevel=0))
        for x in (-.07, .07):
            for z in (.78, .92, 1.06):
                detail(box("lapis", (x, y * .412, z), (.08, .012, .09), bevel=.01))
    box("marble", (0, 0, 1.33), (1.24, 1.24, .1), bevel=.012)
    box("lapis", (0, 0, 1.43), (1.19, 1.19, .12), bevel=.01)
    for turn in range(4):
        for k in range(6):
            x = -.5 + .2 * k
            for u in (-.03, 0, .03):
                p = (x + u, .602, 1.43)
                c, s = ((1, 0), (0, 1), (-1, 0), (0, -1))[turn]
                detail(box("marble", (p[0] * c - p[1] * s, p[0] * s + p[1] * c, 1.43), (.016, .016, .12), (0, 0, 90 * turn), 0))
    box("marble", (0, 0, 1.52), (1.34, 1.34, .07), bevel=.015)
    for y in (-1, 1):
        flat("marble", [(-.67, 0), (.67, 0), (0, .37)], .1, (0, y * .6, 1.55), 90 * y, .012)
        flat("lapis", [(-.48, .045), (.48, .045), (0, .3)], .03, (0, y * .655, 1.555), 90 * y, .005)
        ball("glow", (0, y * .67, 1.67), .06, (1, .5, 1), 10)
        for x in (-1, 1):
            for line in leaf():
                drawn("bronze", line, (x * .22, y * .675, 1.64), 90 * y, .08, .012)
        lathe("bronze", [(.05, 1.92), (.08, 1.98), (.04, 2.04), (.09, 2.1), (.01, 2.16)], (0, y * .6, 0), 8)
        for x in (-1, 1):
            lathe("bronze", [(.04, 1.56), (.07, 1.64), (.03, 1.72), (.01, 1.78)], (x * .64, y * .6, 0), 8)
    slope = math.degrees(math.atan2(.37, .67))
    for way in (-1, 1):
        box("bronze", (way * .345, 0, 1.755), (.8, 1.34, .055), (0, way * slope, 0), bevel=.012)
        for k in range(9):
            y = -.6 + .15 * k
            detail(tube("lapis", [(way * .02, y, 1.965), (way * .7, y, 1.588)], [.022] * 2, sides=6))
        for t in (.25, .5, .75):
            detail(tube("ink", [(way * .7 * t, -.65, 1.972 - .377 * t), (way * .7 * t, .65, 1.972 - .377 * t)], [.01] * 2, sides=5))
    rod("lapis", (0, -.66, 1.95), (0, .66, 1.95), .045, sides=8)


def knight():
    """A winged horse that is about to fly."""
    turn = horse("marble", "lapis", "bronze", 24, faces=1700)
    bridle(turn, "bronze", "glow")
    for x in (-1, 1):
        root = turn((x * .24, .16, 1.42))
        # Three rows of feathers, spread to the back.
        for i in range(7):
            t = i / 6
            tip = np.add(root, (x * (.3 + .3 * math.sin(t * 2.4)), -.12 - .74 * t, .92 - .92 * t))
            mid = np.add(root, (x * (.26 + .16 * math.sin(t * 2.4)), -.02 - .36 * t, .5 - .4 * t))
            feather("marble", [root, tuple(mid), tuple(tip)], .155, thick=.028)
            detail(tube("bronze", [tuple(np.add(q, (x * .03, 0, .01))) for q in (root, mid, tuple(np.array(mid) * .25 + np.array(tip) * .75))], [.012] * 3, sides=5))
        for i in range(5):
            t = i / 4
            tip = np.add(root, (x * (.27 + .16 * math.sin(t * 2.4)), -.04 - .4 * t, .56 - .5 * t))
            feather("cloth", [tuple(np.add(root, (x * .03, 0, 0))), tuple((np.array(root) + tip) / 2 + (x * .09, 0, .02)), tuple(np.add(tip, (x * .05, 0, 0)))], .13, thick=.03)
        ball("bronze", tuple(np.add(root, (x * .05, .02, 0))), .08, segments=10)
    # A collar of laurel.
    for a in range(0, 360, 24):
        c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
        p = turn((.27 * c, .43 + .25 * s, 1.62 - .1 * s))
        q = turn((.35 * c, .45 + .31 * s, 1.72 - .1 * s))
        loft("bronze", [p, tuple((np.array(p) + q) / 2), q], [(.02, .015), (.045, .015), (.008, .008)], 5, 1)


def bishop():
    """The oracle: a veil, a tall fillet and a bowl of fire."""
    robe = Robe([(.42, .55, .51, 0), (.6, .49, .45, 0), (1.0, .4, .35, 0), (1.42, .3, .26, 0), (1.66, .34, .27, 0), (1.84, .3, .22, 0), (1.96, .13, .13, 0)])
    robe.cloth("marble", .42, 1.96, 14, .05, around=22, rows=10)
    robe.band("lapis", .5, .1, .012, 22)
    for a in range(0, 360, 18):
        for line in key():
            robe.sewn("bronze", line, a, .5, .045, .012, .036)
    robe.band("bronze", 1.42, .07, .03, 18)
    # A cloth over one shoulder.
    robe.cloth("cloth", 1.0, 1.4, 9, .03, lift=.045, thick=.025, around=20, rows=3, hem=lambda a: .16 * math.cos(math.radians(a - 200)))
    arm("marble", (.3, 0, 1.76), (.45, .1, 1.46), (.24, .44, 1.44), .12, "bronze")
    arm("marble", (-.3, 0, 1.76), (-.45, .1, 1.46), (-.24, .44, 1.44), .12, "bronze")
    lathe("bronze", [(.1, 1.36), (.05, 1.42), (.2, 1.5), (.27, 1.6), (.25, 1.62), (.01, 1.55)], (0, .6, 0), 18)
    for x, y, a in around(12, .25):
        detail(ball("lapis", (x, .6 + y, 1.57), .02, segments=6))
    clay("glow", lambda: [tube("glow", [(x, .6 + y, 1.56), (x * 1.7, .6 + y * 1.5, 1.74), (x * .5, .6 + y * .6, 1.92 + 1.2 * x)], [.09, .08, .008], 7, 3) for x, y, a in around(5, .07)], .025, 1, 200)
    face(2.12, .23, 360)
    hair("hair", 2.12, .23, 0)
    veil = Robe([(.86, .43, .44, -.06), (1.3, .4, .4, -.05), (1.7, .4, .34, -.03), (1.95, .33, .31, -.02), (2.2, .29, .3, -.02), (2.42, .22, .23, -.02), (2.54, .06, .06, -.02)])
    veil.cloth("lapis", .86, 2.54, 9, .04, start=150, end=390, lift=.02, thick=.03, around=18, rows=10, hem=lambda a: -.1 * math.sin(math.radians((a - 150) * .75)))
    for a in (150, 390):
        tube("bronze", [veil.at(a, z, .035) for z in np.linspace(.9, 2.42, 7)], [.026] * 7, 6, 2)
    for z in (1.2, 1.55):
        for a in (215, 270, 325):
            for line in leaf():
                veil.sewn("bronze", line, a, z, .11, .016, .055)
    # The fillet rises to a point.
    lathe("bronze", [(.27, 2.34), (.3, 2.36), (.3, 2.44), (.26, 2.46)], (0, -.02, 0), 18)
    lathe("marble", [(.24, 2.44), (.25, 2.54), (.15, 2.8), (.05, 2.98), (.01, 3.0)], (0, -.02, 0), 16)
    for x, y, a in around(8, 1):
        detail(tube("lapis", [(x * r, y * r - .02, z) for r, z in ((.252, 2.5), (.21, 2.68), (.12, 2.88))], [.016] * 3, sides=5))
    ball("glow", (0, .28, 2.42), .05, segments=8)


def queen():
    """A goddess of wisdom: a high crest, a cloak with scales and a spear."""
    robe = Robe([(.42, .8, .77, 0), (.56, .75, .71, 0), (.88, .57, .53, 0), (1.2, .38, .34, 0), (1.46, .235, .21, 0), (1.62, .29, .25, 0), (1.82, .33, .25, 0), (1.94, .24, .19, 0), (2.02, .1, .1, 0)])
    robe.cloth("marble", .42, 2.02, 16, .055, around=26, rows=11)
    robe.band("lapis", .52, .13, .012, 26)
    for a in range(0, 360, 15):
        for line in key():
            robe.sewn("bronze", line, a, .52, .055, .014, .04)
    robe.cloth("cloth", .96, 1.44, 14, .035, lift=.04, thick=.025, around=22, rows=4, hem=lambda a: .12 * math.cos(math.radians(a * 2)))
    robe.cloth("bronze", 1.56, 1.96, 0, 0, lift=.03, thick=.02, around=18, rows=3, hem=lambda a: -.05 * abs(math.cos(math.radians(a * 4))))
    for i, z in enumerate((1.6, 1.68, 1.76, 1.84)):
        for k in range(16):
            a = 22.5 * (k + i % 2 / 2)
            detail(tube("ink", [robe.at(a - 9, z + .04, .055), robe.at(a, z - .03, .06), robe.at(a + 9, z + .04, .055)], [.01] * 3, sides=5))
    robe.band("lapis", 1.46, .1, .03, 18)
    ball("glow", robe.at(90, 1.8, .06), .06, segments=10)
    arm("skin", (.29, 0, 1.82), (.48, .06, 1.58), (.5, .36, 1.62), .095, "bronze")
    arm("skin", (-.29, 0, 1.82), (-.48, .1, 1.56), (-.38, .36, 1.42), .095, "bronze")
    shield((-.42, .52, 1.32), 112, .42, "lapis", "bronze", "bronze", [[(math.cos(a), math.sin(a)) for a in np.linspace(0, math.tau, 17)], *leaf(), *([(.42 * math.cos(a), .42 * math.sin(a)), (.88 * math.cos(a), .88 * math.sin(a))] for a in np.arange(12) * math.pi / 6)], "marble")
    face(2.2, .23, 380)
    hair("hair", 2.2, .235, .62, .9)
    helmet(2.36, .268, -.01, False)
    brush(2.54, size=1.36, y=-.02)
    spear(.54, .47, 2.5)


def king():
    """Inspired by Zeus: a white beard, a laurel crown and a bolt of lightning."""
    robe = Robe([(.42, .73, .65, 0), (.6, .69, .61, 0), (1.0, .57, .49, 0), (1.45, .48, .39, 0), (1.75, .52, .38, 0), (2.05, .54, .35, 0), (2.2, .4, .27, 0), (2.32, .16, .16, 0)])
    robe.cloth("marble", .42, 2.32, 14, .05, around=24, rows=10)
    robe.band("lapis", .53, .16, .012, 24)
    for a in range(0, 360, 18):
        for line in key():
            robe.sewn("bronze", line, a, .53, .065, .016, .04)
    # The cloak goes over his left shoulder and around him.
    cape = Robe([(.42, .85, .82, -.04), (.7, .81, .76, -.04), (1.2, .7, .62, -.04), (1.7, .63, .5, -.03), (2.05, .6, .42, -.02), (2.24, .42, .31, 0)])
    cape.cloth("lapis", .46, 2.22, 12, .06, start=150, end=385, thick=.04, around=20, rows=9)
    tube("bronze", [cape.at(a, .5, .04) for a in np.linspace(150, 385, 15)], [.032] * 15, 6, 1)
    for a in range(160, 380, 22):
        for line in key():
            cape.sewn("bronze", line, a, .68, .09, .02, .045)
    # An eagle's wings around the sun, on his back.
    detail(ball("bronze", cape.at(270, 1.5, .05), .13, (1, .5, 1), 12))
    for side in (-1, 1):
        for i in range(5):
            cape.sewn("bronze", [(side * .32, .1 - i * .14), (side * (1.5 - i * .2), .75 - i * .3), (side * (1.75 - i * .26), 1.05 - i * .36)], 270, 1.47, .25, .03, .05)
    loft("lapis", [cape.at(215, 2.1, 0), (-.5, .24, 2.2), (-.2, .44, 1.86), (.24, .5, 1.52), (.52, .34, 1.32)], [(.14, .05), (.16, .06), (.15, .05), (.14, .05), (.12, .04)], 8, 3, 5, .1)
    ball("bronze", (-.48, .28, 2.2), .09, (1, .7, 1), 10)
    arm("skin", (.5, .04, 2.04), (.76, .18, 1.86), (.66, .52, 1.86), .14, "bronze")
    arm("skin", (-.5, .05, 2.0), (-.72, .22, 1.66), (-.4, .58, 1.5), .14, "bronze")
    # The bolt, with the glow in the middle.
    bolt = [(-.1, 1.0), (.22, 1.0), (.08, .46), (.28, .46), (-.16, -.75), (-.02, .1), (-.24, .1)]
    plate("bronze", [(.68 + a * 1.14, 1.72 + b * 1.05) for a, b in bolt], .08, .66, .02)
    plate("glow", [(.68 + a * .86, 1.72 + b * .92) for a, b in bolt], .13, .66, .02)
    face(2.58, .27, 440, True)
    hair("foam", 2.58, .28, .34, 1.35, 420)
    beard("foam", 2.58, .56, .28, 5, wide=.66, faces=360)
    lathe("bronze", [(.3, 2.68), (.325, 2.7), (.325, 2.78), (.3, 2.8)], segments=20)
    # Laurel leaves that rise like a crown.
    for i in range(12):
        a = 30 * i + 15
        tall = .42 if i % 2 else .27
        p, q, r = out(a, .31, 2.76), out(a, .38, 2.78 + tall * .55), out(a, .44, 2.78 + tall)
        loft("bronze", [p, q, r], [(.03, .02), (.075, .022), (.01, .01)], 6, 2)
        detail(tube("ink", [tuple(np.add(v, out(a, .025))) for v in (p, q, r)], [.009] * 3, sides=5))
        if i % 2:
            ball("glow" if i % 4 == 1 else "lapis", out(a, .34, 2.76), .04, segments=8)
    clay("foam", lambda: [ball("foam", (.1 * x, .1 * y, 2.9 + .03 * (i % 2)), .13, segments=10) for i, (x, y, a) in enumerate(around(5, 1.3))], .03, 2, 140)
    lathe("bronze", [(.1, 3.0), (.14, 3.06), (.06, 3.14), (.09, 3.22), (.01, 3.5)], segments=10)
