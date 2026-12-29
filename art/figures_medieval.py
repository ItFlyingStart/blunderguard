"""The Middle Ages: a court in enamel, polished steel and brass."""

import math

import numpy as np

import people
from figures import ball, box, lathe, plate, ring, rod, tube
from organic import Robe, around, clay, detail, loft, tilt
from people import aim, arm, beard, bridle, crown, drawn, face, flat, hair, horse, lily, out, stones

SLOTS = {
    "cloth": {"white": "f6efdf", "black": "434d63", "rough": .55, "metal": 0},
    "enamel": {"white": "3f79b5", "black": "a8323a", "rough": .28, "metal": 0},
    "coat": {"white": "bcd3e8", "black": "7d2a33", "rough": .45, "metal": 0},
    "steel": {"white": "ccd3da", "black": "7f8a97", "rough": .3, "metal": .45},
    "brass": {"white": "e0ad4c", "black": "c69a50", "rough": .3, "metal": .35},
    "stone": {"white": "e9e0cc", "black": "4c5468", "rough": .7, "metal": 0},
    "wood": {"white": "9a6a42", "black": "5a3c2c", "rough": .6, "metal": 0},
    "fur": {"white": "fbf6ea", "black": "b9b4b4", "rough": .8, "metal": 0},
    "hair": {"white": "a8764a", "black": "3a2a26", "rough": .6, "metal": 0},
    "skin": {"white": "f0c4a0", "black": "d9a27c", "rough": .55, "metal": 0},
    "lip": {"white": "c26f62", "black": "9c4c46", "rough": .5, "metal": 0},
    "ink": {"white": "3b3230", "black": "1f2029", "rough": .45, "metal": 0},
    "glow": {"white": "4fd0ff", "black": "ff7440", "rough": .25, "metal": 0, "glow": 1},
}
WORN = {"white": "fffaf0", "black": "aeb4c4"}
SIZES = {"pawn": .9}


def plinth():
    people.plinth("stone", "enamel", "brass", "stone", lily, 18)


def belt(robe, z, slot="wood", height=.09):
    robe.band(slot, z, height, .03, 20)
    detail(box("brass", robe.at(90, z, .055), (.13, .04, .13), bevel=.02))
    for a in range(0, 360, 30):
        detail(ball("brass", robe.at(a, z, .05), .022, segments=6))


def heater(at, angle, size):
    """A shield with a point below, and a lily on it."""
    shape = [(-1, 1), (0, 1.08), (1, 1), (1, .1), (.6, -.75), (0, -1.3), (-.6, -.75), (-1, .1)]
    d = out(angle, 1)
    flat("brass", [(u * size, v * size) for u, v in shape], .07, at, angle, .02)
    spot = tuple(p + q * .025 for p, q in zip(at, d))
    flat("enamel", [(u * size * .86, v * size * .86) for u, v in shape], .07, spot, angle, .015)
    for line in lily():
        drawn("brass", line, tuple(p + q * .065 for p, q in zip(at, d)), angle, size * .6, .022)


def pawn():
    """A guard with a wide iron hat, a shield and a halberd."""
    robe = Robe([(.42, .54, .5, 0), (.6, .5, .46, 0), (.9, .37, .33, 0), (1.06, .32, .28, 0), (1.3, .39, .31, 0), (1.46, .35, .26, 0), (1.57, .14, .14, 0)])
    robe.cloth("steel", .42, .7, deep=0, around=20, rows=2)
    for i, z in enumerate((.47, .54, .61)):
        for k in range(26):
            detail(ball("ink", robe.at(360 * (k + i % 2 / 2) / 26, z, .002), .018, segments=6))
    robe.cloth("cloth", .6, 1.57, 8, .045, lift=.03, around=20, rows=7, hem=lambda a: .04 * math.cos(math.radians(a * 8)))
    robe.cloth("coat", .6, 1.5, 0, 0, start=52, end=128, lift=.045, thick=.02, around=6, rows=4)
    robe.cloth("coat", .6, 1.5, 0, 0, start=232, end=308, lift=.045, thick=.02, around=6, rows=4)
    for a in (90, 270):
        for line in lily():
            robe.sewn("brass", line, a, 1.27, .13, .02, .075)
    belt(robe, 1.06)
    lathe("steel", [(.33, 1.44), (.34, 1.5), (.24, 1.62), (.2, 1.66)], segments=18)
    for z, r in ((1.48, .345), (1.55, .3), (1.61, .25)):
        detail(ring("ink", (0, 0, z), r, .01))
    arm("steel", (.34, 0, 1.4), (.48, .1, 1.18), (.42, .34, 1.12), .1, "wood", rings="ink")
    arm("steel", (-.34, 0, 1.4), (-.46, .1, 1.18), (-.36, .3, 1.12), .1, "wood", rings="ink")
    heater((-.42, .44, 1.08), 118, .27)
    face(1.8, .24, 340)
    lathe("steel", [(.24, 1.72), (.27, 1.76), (.27, 1.9)], segments=16, stretch=(1, .92, 1)).location.y = -.05
    lathe("steel", [(.46, 1.88), (.47, 1.91), (.3, 1.98), (.25, 2.1), (.12, 2.22), (.01, 2.25)], segments=22)
    lathe("brass", [(.3, 1.96), (.315, 1.98), (.3, 2.03), (.28, 2.04)], segments=20)
    for x, y, a in around(12, .4):
        detail(ball("brass", (x, y, 1.93), .022, segments=6))
    detail(tube("steel", [(0, .3, 2.0), (0, .16, 2.2), (0, 0, 2.27), (0, -.16, 2.2), (0, -.3, 2.0)], [.025] * 5, sides=6))
    rod("wood", (.46, .42, .42), (.46, .42, 2.3), .034, sides=7)
    plate("steel", [(.36, 2.02), (.5, 2.02), (.68, 1.92), (.72, 2.12), (.66, 2.3), (.5, 2.2), (.36, 2.2), (.22, 2.11)], .05, .46, .015)
    rod("steel", (.46, .42, 2.24), (.46, .42, 2.56), .045, .004, 6)


def rook():
    """A round keep with battlements, a gate and banners."""
    radius = lambda z: np.interp(z, (.42, .6, 1.3), (.72, .63, .585))
    lathe("stone", [(.76, .4), (.76, .5), (.66, .58), (.585, 1.3), (.78, 1.46), (.8, 1.5), (.8, 1.62), (.62, 1.62), (.6, 1.5), (.01, 1.5)], segments=24)
    stones("ink", radius, .6, 1.28, 5, 12)
    ring("brass", (0, 0, .56), .675, .035)
    for x, y, a in around(16, 1):
        turn = math.degrees(a)
        tilt(box("stone", (x * .7, y * .7, 1.38), (.18, .09, .16), (0, 0, turn), .02), (x * .7, y * .7, 1.38), (0, 0, 0))
        detail(box("ink", (x * .802, y * .802, 1.56), (.02, .02, .1), (0, 0, turn), 0))
    for x, y, a in around(8, .71, math.pi / 8):
        turn = math.degrees(a)
        box("stone", (x, y, 1.77), (.2, .32, .32), (0, 0, turn), .03)
        box("coat", (x, y, 1.945), (.24, .36, .05), (0, 0, turn), .015)
        detail(box("ink", (x * 1.15, y * 1.15, 1.78), (.02, .04, .18), (0, 0, turn), 0))
        detail(box("ink", (x * 1.15, y * 1.15, 1.78), (.02, .13, .035), (0, 0, turn), 0))
    for angle in (90, 270):
        arch = [(-.24, 0), (.24, 0), (.24, .38), (.16, .54), (0, .61), (-.16, .54), (-.24, .38)]
        flat("stone", [(u * 1.25, v * 1.12) for u, v in arch], .2, out(angle, .6, .42), angle, .025)
        flat("wood", arch, .2, out(angle, .625, .42), angle, .01)
        for u in (-.14, -.05, .05, .14):
            drawn("steel", [(u, .02), (u, .5)], out(angle, .73, .42), angle, 1, .016)
        for v in (.12, .26, .4):
            drawn("steel", [(-.22, v), (.22, v)], out(angle, .73, .42), angle, 1, .016)
    for angle in (0, 180, 45, 135, 225, 315):
        if angle % 90 == 0:
            flat("enamel", [(-.16, .0), (.16, 0), (.16, -.5), (0, -.66), (-.16, -.5)], .05, out(angle, .68, 1.34), angle, .01, -4)
            rod("brass", tuple(np.add(out(angle, .69, 1.35), out(angle + 90, .22))), tuple(np.add(out(angle, .69, 1.35), out(angle - 90, .22))), .03, sides=6)
            for line in lily():
                drawn("brass", line, out(angle, .725, 1.1), angle, .12, .018, -4)
        else:
            box("ink", out(angle, .6, .98), (.05, .06, .3), (0, 0, angle), .01)
            detail(box("ink", out(angle, .605, 1.0), (.05, .16, .05), (0, 0, angle), .01))
    # The floor of planks, with a fire for the watch.
    for x in np.arange(-.45, .5, .15):
        detail(box("ink", (x, 0, 1.505), (.014, 2 * math.sqrt(max(.01, .34 - x * x)), .014), bevel=0))
    lathe("brass", [(.1, 1.5), (.08, 1.62), (.22, 1.72), (.24, 1.8), (.01, 1.76)], segments=14)
    clay("glow", lambda: [tube("glow", [(x, y, 1.74), (x * 1.3, y * 1.3, 1.9), (x * .4, y * .4, 2.06 + x)], [.09, .08, .01], 7, 3) for x, y, a in around(4, .07)], .025, 1, 160)


def knight():
    """A war horse under a long cloth, with a mask of steel."""
    turn = horse("cloth", "hair", "ink", faces=1500)
    robe = Robe([(.62, .43, .72, -.03), (.85, .42, .68, -.03), (1.15, .38, .6, -.03), (1.38, .31, .52, -.02), (1.56, .1, .4, 0)])
    robe.cloth("coat", .62, 1.55, 12, .04, start=122, end=418, thick=.03, around=24, rows=7, hem=lambda a: .07 * abs(math.sin(math.radians(a * 5))))
    edge = [robe.at(a, .66 + .07 * abs(math.sin(math.radians(a * 5))), .04) for a in range(122, 419, 9)]
    detail(tube("brass", edge, [.022] * len(edge), sides=6, steps=2))
    for a in (180, 0, 225, 315, 270):
        robe.sewn("enamel", [(-.85, 1), (.85, 1), (.85, 0), (0, -1.15), (-.85, 0), (-.85, 1)], a, 1.02, .19, .026, .05)
        for line in lily():
            robe.sewn("brass", line, a, 1.02, .12, .022, .05)
    neck = [(0, .33, 1.42), (0, .455, 1.68), (0, .425, 1.96)]
    for (a, b), r in zip(zip(neck, neck[1:]), (.31, .245)):
        aim(lathe("steel", [(r, 0), (r * 1.03, .05), (r * .9, .2), (r * .8, .22)], segments=16), a, np.subtract(b, a))
    aim(lathe("steel", [(.2, -.02), (.21, .04), (.17, .16)], segments=16), neck[2], (0, -.05, .2))
    # The mask covers the brow and the nose.
    loft("steel", [(0, .42, 2.41), (0, .6, 2.375), (0, .82, 2.15), (0, 1.0, 1.98)], [(.13, .03), (.16, .035), (.115, .03), (.08, .025)], 8, 3)
    detail(tube("brass", [(0, .45, 2.45), (0, .62, 2.415), (0, .84, 2.185), (0, .99, 2.02)], [.022] * 4, sides=6))
    rod("brass", (0, .6, 2.38), (0, .72, 2.68), .05, .006, 8)
    bridle(turn, "wood")
    clay("enamel", lambda: [tube("enamel", [(x * .3, .4, 2.42), (x, .3, 2.76), (x * 1.4, .06, 2.86), (x * 1.6, -.16, 2.64)], [.05, .1, .1, .012], 8, 3) for x in (-.08, 0, .08)], .026, 2, 260)
    # The saddle, high in front and behind.
    loft("wood", [(0, -.34, 1.74), (0, -.26, 1.58), (0, -.02, 1.53), (0, .12, 1.7)], [(.2, .05), (.22, .06), (.2, .07), (.14, .05)], 10, 2)
    for y, z in ((-.35, 1.76), (.13, 1.72)):
        detail(tube("brass", [(-.17, y, z - .03), (0, y, z + .02), (.17, y, z - .03)], [.025] * 3, sides=6))


def bishop():
    """A tall mitre, a cope with a wide border, and a staff that curls."""
    robe = Robe([(.42, .57, .53, 0), (.6, .52, .48, 0), (1.0, .42, .38, 0), (1.4, .35, .3, 0), (1.66, .36, .28, 0), (1.86, .32, .23, 0), (1.98, .14, .14, 0)])
    robe.cloth("cloth", .42, 1.98, 9, .05, around=22, rows=9)
    robe.cloth("coat", .6, 1.93, 7, .035, start=122, end=418, lift=.045, thick=.03, around=20, rows=8)
    for a in (122, 418):
        tube("brass", [robe.at(a, z, .06) for z in np.linspace(.62, 1.9, 6)], [.04] * 6, 6, 2)
    tube("brass", [robe.at(a, .62, .06) for a in np.linspace(122, 418, 15)], [.034] * 15, 6, 1)
    # A cross of brocade on his back.
    robe.cloth("enamel", .7, 1.85, 0, 0, start=257, end=283, lift=.09, thick=.015, around=3, rows=6)
    robe.cloth("enamel", 1.4, 1.56, 0, 0, start=226, end=314, lift=.088, thick=.015, around=8, rows=1)
    for z in (.85, 1.05, 1.25, 1.48, 1.72):
        for line in lily():
            robe.sewn("brass", line, 270, z, .075, .015, .115)
    robe.cloth("enamel", .62, 1.7, 0, 0, start=80, end=100, lift=.03, thick=.02, around=2, rows=5)
    for z in (.75, .95, 1.15, 1.35):
        for line in lily():
            robe.sewn("brass", line, 90, z, .06, .015, .06)
    ball("brass", robe.at(90, 1.78, .06), .07, (1, .5, 1), 10)
    arm("cloth", (.3, 0, 1.78), (.46, .1, 1.5), (.46, .4, 1.46), .125, "brass")
    arm("cloth", (-.3, 0, 1.78), (-.46, .1, 1.5), (-.22, .42, 1.42), .125, "brass")
    box("enamel", (-.16, .55, 1.5), (.3, .12, .38), (-12, 0, 8), .02)
    box("fur", (-.155, .56, 1.5), (.27, .09, .4), (-12, 0, 8), .01)
    drawn("brass", [(0, -1), (0, 1)], (-.17, .625, 1.5), 98, .12, .016)
    drawn("brass", [(-.7, .3), (.7, .3)], (-.17, .625, 1.5), 98, .12, .016)
    face(2.18, .235, 380)
    hair("fur", 2.18, .235, .0)
    beard("fur", 2.18, .3, .235)
    lathe("brass", [(.25, 2.3), (.275, 2.33), (.28, 2.44), (.26, 2.46)], segments=20)
    for way in (-1, 1):
        shape = [(-.27, 0), (.27, 0), (.33, .3), (.2, .55), (0, .78), (-.2, .55), (-.33, .3)]
        flat("cloth", shape, .11, (0, way * .13, 2.38), 90 * way, .035, 7)
        drawn("brass", [shape[i] for i in (1, 2, 3, 4, 5, 6, 0)], (0, way * .19, 2.38), 90 * way, .93, .02, 7)
        flat("enamel", [(-.05, .08), (.05, .08), (.05, .6), (0, .66), (-.05, .6)], .05, (0, way * .18, 2.38), 90 * way, .01, 7)
        flat("enamel", [(-.27, .2), (.27, .2), (.27, .3), (-.27, .3)], .05, (0, way * .18, 2.38), 90 * way, .01, 7)
    ball("glow", (0, .25, 2.64), .05, segments=8)
    for x in (-.08, .08):
        loft("enamel", [(x, -.27, 2.36), (x * 1.3, -.36, 2.1), (x * 1.5, -.36, 1.86)], [(.05, .02)] * 3, 6, 2)
    rod("wood", (.48, .5, .42), (.48, .5, 2.3), .038, sides=8)
    for z in (1.0, 1.75, 2.28):
        ring("brass", (.48, .5, z), .045, .02)
    a = np.linspace(-math.pi * .5, math.pi * 1.75, 12)
    curl = [(.48, .5, 2.3)] + [(.48, .5 + .17 + r * math.sin(t - math.pi / 2), 2.6 + r * math.cos(t - math.pi / 2)) for t, r in zip(np.linspace(-.1, 5.6, 10), np.linspace(.19, .07, 10))]
    tube("brass", curl, [.045] * 8 + [.035, .03, .02], 8, 2)
    ball("glow", (.48, .67, 2.6), .055, segments=8)


def queen():
    """A wide gown with a train, a long veil and an open crown."""
    robe = Robe([(.42, .82, .8, -.02), (.56, .78, .75, 0), (.88, .6, .56, 0), (1.2, .38, .35, 0), (1.46, .225, .2, 0), (1.62, .28, .24, 0), (1.82, .32, .24, 0), (1.94, .24, .19, 0), (2.02, .1, .1, 0)])
    robe.cloth("coat", .42, 2.02, 11, .055, around=26, rows=11)
    robe.band("brass", .47, .09, .012, 26)
    # The gown opens over a skirt of brocade.
    robe.cloth("cloth", .44, 1.42, 0, 0, start=64, end=116, lift=.03, thick=.02, around=6, rows=6)
    for i, z in enumerate((.6, .8, 1.0, 1.2)):
        for a in ((82, 98) if i % 2 else (90,)):
            for line in lily():
                robe.sewn("brass", line, a, z, .08, .015, .06)
    for a in (64, 116):
        tube("brass", [robe.at(a, z, .045) for z in np.linspace(.46, 1.42, 6)], [.03] * 6, 6, 2)
    for a in range(150, 400, 30):
        for line in lily():
            robe.sewn("fur", line, a, .68, .11, .02, .04)
            robe.sewn("fur", line, a + 15, .92, .08, .017, .03)
    robe.band("brass", 1.46, .09, .03, 18)
    ball("glow", robe.at(90, 1.46, .06), .05, segments=8)
    robe.cloth("cloth", 1.78, 1.95, 0, 0, lift=.02, thick=.02, around=18, rows=1)
    for a in range(0, 360, 24):
        detail(ball("brass", robe.at(a, 1.78, .04), .025, segments=6))
    arm("coat", (.27, 0, 1.82), (.44, .08, 1.56), (.16, .38, 1.52), .105, "brass")
    arm("coat", (-.27, 0, 1.82), (-.44, .08, 1.56), (-.16, .38, 1.52), .105, "brass")
    # The orb.
    ball("enamel", (0, .5, 1.62), .14, segments=14)
    ring("brass", (0, .5, 1.62), .142, .022)
    ring("brass", (0, .5, 1.62), .142, .022, (90, 0, 90))
    box("brass", (0, .5, 1.83), (.04, .04, .16), bevel=.01)
    box("brass", (0, .5, 1.84), (.13, .04, .04), bevel=.01)
    face(2.2, .23, 380)
    hair("hair", 2.2, .23, 0)
    veil = Robe([(.98, .42, .52, -.12), (1.3, .36, .42, -.08), (1.7, .33, .36, -.04), (2.05, .28, .32, -.03), (2.3, .27, .29, -.02), (2.46, .16, .17, -.02)])
    veil.cloth("cloth", 1.0, 2.46, 9, .04, start=168, end=372, lift=.02, thick=.025, around=16, rows=8, hem=lambda a: -.12 * math.sin(math.radians((a - 168) * 180 / 204)))
    edge = [veil.at(a, 1.03 - .12 * math.sin(math.radians((a - 168) * 180 / 204)), .045) for a in range(168, 373, 12)]
    detail(tube("brass", edge, [.02] * len(edge), sides=6, steps=2))
    for a in (200, 235, 270, 305, 340):
        for line in lily():
            veil.sewn("brass", line, a, 1.35 if a % 70 else 1.6, .08, .015, .05)
    crown("brass", 2.36, .27, 8, .38, "glow", 1.6)


def king():
    """A cape with a fur collar, a sword and a crown with a cross."""
    robe = Robe([(.42, .72, .64, 0), (.6, .68, .6, 0), (1.0, .56, .48, 0), (1.45, .46, .38, 0), (1.75, .5, .37, 0), (2.05, .54, .35, 0), (2.2, .42, .28, 0), (2.32, .16, .16, 0)])
    robe.cloth("cloth", .42, 2.32, 9, .05, around=24, rows=9)
    robe.band("brass", .5, .13, .012, 24)
    robe.cloth("enamel", .62, 1.95, 0, 0, start=66, end=114, lift=.035, thick=.02, around=6, rows=6)
    for z in (1.72,):
        for line in lily():
            robe.sewn("brass", line, 90, z, .16, .026, .065)
    belt(robe, 1.42, "wood", .13)
    cape = Robe([(.42, .86, .84, -.05), (.7, .82, .78, -.05), (1.2, .7, .64, -.05), (1.7, .62, .52, -.04), (2.05, .6, .42, -.02), (2.22, .44, .32, 0)])
    cape.cloth("coat", .43, 2.2, 10, .06, start=158, end=382, thick=.04, around=20, rows=9)
    for a in (158, 382):
        tube("fur", [cape.at(a, z, .02) for z in np.linspace(.48, 2.1, 6)], [.075] * 6, 7, 2)
    tube("fur", [cape.at(a, .5, .03) for a in np.linspace(158, 382, 13)], [.075] * 13, 7, 1)
    # The arms of his house on his back.
    cape.sewn("brass", [(-.85, 1), (.85, 1), (.85, 0), (0, -1.15), (-.85, 0), (-.85, 1)], 270, 1.45, .36, .04, .06)
    for line in lily():
        cape.sewn("brass", line, 270, 1.47, .24, .038, .06)
    for a in (205, 335, 225, 315):
        for line in lily():
            cape.sewn("brass", line, a, .85 if a in (225, 315) else 1.25, .12, .022, .05)
    lathe("fur", [(.6, 1.98), (.65, 2.03), (.62, 2.12), (.4, 2.28), (.2, 2.38), (.01, 2.38)], segments=24, stretch=(1, .74, 1))
    for i, (x, y, a) in enumerate(around(22, 1)):
        r, z = (.6, 2.1) if i % 2 else (.47, 2.22)
        detail(ball("ink", (x * r, y * r * .74, z), .03, (1, 1, 1.4), 6))
    ball("brass", (0, .43, 2.12), .09, (1, .6, 1), 12)
    detail(ball("glow", (0, .48, 2.12), .05, segments=8))
    for x in (-1, 1):
        arm("cloth", (x * .5, .05, 2.02), (x * .68, .2, 1.68), (x * .16, .62, 1.62), .14, "brass")
    # The sword stands in front of him, point down.
    flat("steel", [(-.075, 0), (.075, 0), (.065, -.75), (0, -.95), (-.065, -.75)], .05, (0, .74, 1.4), 90, .015)
    detail(box("ink", (0, .772, 1.05), (.03, .012, .6), bevel=0))
    box("brass", (0, .74, 1.43), (.44, .09, .09), bevel=.03)
    for x in (-.22, .22):
        ball("brass", (x, .74, 1.43), .06, segments=8)
    rod("wood", (0, .74, 1.45), (0, .74, 1.8), .045, sides=8)
    ball("brass", (0, .74, 1.84), .075, segments=10)
    face(2.6, .265, 440, True)
    hair("hair", 2.6, .265, .34, 1.2)
    beard("hair", 2.6, .42, .265, 5)
    crown("brass", 2.78, .3, 6, .3, "glow", 1.35, cap="enamel")
    for a in (0, 90):
        detail(aim(ring("brass", (0, 0, 0), .3, .03), (0, 0, 2.92), out(a)))
    ball("brass", (0, 0, 3.24), .08, segments=10)
    flat("brass", [(-.05, 0), (.05, 0), (.06, .14), (.19, .12), (.19, .26), (.06, .24), (.07, .42), (-.07, .42), (-.06, .24), (-.19, .26), (-.19, .12), (-.06, .14)], .09, (0, 0, 3.26), 90, .02)
