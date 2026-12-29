"""The heavenly court: pearl, soft enamel and light, above the clouds.

It is freely invented, and belongs to no real belief.
"""

import math

import numpy as np

import people
from figures import ball, box, lathe, ring, rod, tube
from organic import Robe, around, clay, cloud, detail, loft
from people import aim, arm, beard, drawn, face, flat, hair, out, swirl

SLOTS = {
    "pearl": {"white": "fdf6f7", "black": "4b3d63", "rough": .28, "metal": 0},
    "sky": {"white": "bcd9f5", "black": "2f2a55", "rough": .35, "metal": 0},
    "rose": {"white": "f0b3c4", "black": "a33f6e", "rough": .4, "metal": 0},
    "gold": {"white": "ecc068", "black": "d9a070", "rough": .25, "metal": .4},
    "mist": {"white": "ffffff", "black": "8d7fae", "rough": .7, "metal": 0},
    "hair": {"white": "e8cf9a", "black": "2b2238", "rough": .5, "metal": 0},
    "wood": {"white": "b08258", "black": "54394a", "rough": .55, "metal": 0},
    "skin": {"white": "f6d3ba", "black": "d9a693", "rough": .55, "metal": 0},
    "lip": {"white": "d47f7c", "black": "a04a5c", "rough": .5, "metal": 0},
    "ink": {"white": "5a4a5c", "black": "1e1829", "rough": .5, "metal": 0},
    "glow": {"white": "ffe07a", "black": "ff7ab0", "rough": .25, "metal": 0, "glow": 1},
}
WORN = {"white": "ffffff", "black": "b9a8d0"}
SIZES = {"pawn": .9}


def plinth():
    people.plinth("pearl", "sky", "gold", "pearl", swirl, 16)


def clouds(spots, faces=500, base=.5):
    """Banks of cloud: (x, y, size)."""
    def puffs():
        for x, y, r in spots:
            for dx, dy, dz, q in ((0, 0, .25, 1), (.8, .2, 0, .75), (-.8, -.1, 0, .78), (.1, .75, 0, .7), (-.1, -.7, .05, .72)):
                ball("mist", (x + dx * r, y + dy * r, base + dz * r), r * q, (1, 1, .85), 10)
    clay("mist", puffs, .035, 2, faces)
    for x, y, r in spots:
        way = math.atan2(y, x)
        for line in cloud(1):
            detail(tube("sky", [(x + r * 1.0 * math.cos(way) - u * r * .6 * math.sin(way), y + r * 1.0 * math.sin(way) + u * r * .6 * math.cos(way), base + .02 + r * .45 * v) for u, v in line], [.013] * len(line), sides=5))


def halo(z, r, y=-.16, count=0, thick=.035):
    ring("glow", (0, y, z), r, thick, (90, 0, 0))
    for i in range(count):
        a = math.tau * i / count
        c, s = math.cos(a), math.sin(a)
        long = .3 if i % 2 == 0 else .17
        flat("gold", [((r + .05) * math.cos(a - .1), (r + .05) * math.sin(a - .1)), ((r + long) * c, (r + long) * s), ((r + .05) * math.cos(a + .1), (r + .05) * math.sin(a + .1))], .05, (0, y, z), 90, .01)


def ribbon(slot, points, wide=.1, thick=.022):
    loft(slot, points, [(thick, wide * (.8 + .3 * math.sin(i * 1.7))) for i in range(len(points))], 6, 3)


def pawn():
    """A small spirit with a flame, carried by a cloud."""
    clouds([(.36, .3, .17), (-.38, .26, .17), (.4, -.28, .17), (-.36, -.32, .18), (0, -.5, .15), (0, .5, .13)], 460)
    robe = Robe([(.44, .3, .3, 0), (.62, .42, .4, 0), (.86, .4, .37, 0), (1.1, .32, .28, 0), (1.3, .33, .28, 0), (1.44, .28, .23, 0), (1.54, .13, .13, 0)])
    robe.cloth("pearl", .44, 1.54, 7, .04, around=18, rows=8)
    robe.cloth("sky", .74, 1.12, 9, .035, lift=.05, thick=.03, around=18, rows=3, hem=lambda a: .07 * math.cos(math.radians(a * 5)))
    robe.band("gold", 1.12, .07, .04, 16)
    ball("glow", robe.at(90, 1.12, .07), .055, segments=8)
    for a in (210, 270, 330):
        robe.scroll("gold", a, .9, .08, .015, lift=.085)
    lathe("rose", [(.37, 1.32), (.38, 1.35), (.26, 1.48), (.14, 1.54), (.01, 1.54)], segments=18, stretch=(1, .85, 1))
    arm("pearl", (.28, 0, 1.34), (.42, .12, 1.16), (.14, .36, 1.16), .1, "sky")
    arm("pearl", (-.28, 0, 1.34), (-.42, .12, 1.16), (-.14, .36, 1.16), .1, "sky")
    ball("glow", (0, .47, 1.24), .085, segments=10)
    face(1.77, .25, 360)
    hair("hair", 1.77, .255, .0)
    lathe("gold", [(.262, 1.9), (.28, 1.92), (.28, 1.97), (.262, 1.99)], segments=20)
    clay("glow", lambda: [tube("glow", [(0, -.02, 2.0), (.02, -.05, 2.18), (-.02, -.02, 2.42)], [.12, .11, .008], 9, 3), tube("glow", [(-.06, 0, 2.02), (-.13, 0, 2.14), (-.1, 0, 2.27)], [.08, .06, .008], 7, 3), tube("glow", [(.06, 0, 2.02), (.13, 0, 2.12), (.12, 0, 2.23)], [.08, .06, .008], 7, 3)], .024, 1, 200)
    for x in (-1, 1):
        ribbon("rose", [(x * .1, -.3, 1.36), (x * .34, -.42, 1.3), (x * .5, -.4, 1.02), (x * .62, -.46, .8)], .07)


def rook():
    """The gate of the sky: two wide pillars, a curved roof and a door of light."""
    clouds([(.6, .4, .18), (-.6, .4, .18), (.6, -.4, .18), (-.6, -.4, .18), (0, .62, .13), (0, -.62, .13)], 560)
    for x in (-1, 1):
        lathe("pearl", [(.33, .42), (.33, .55), (.27, .62), (.24, 1.32), (.33, 1.42), (.33, 1.52), (.01, 1.52)], (x * .46, 0, 0), 18)
        for z, r in ((.62, .285), (1.33, .26)):
            ring("gold", (x * .46, 0, z), r, .03)
        for px, py, a in around(8, 1):
            detail(tube("sky", [(x * .46 + px * .272, py * .272, .68), (x * .46 + px * .245, py * .245, 1.28)], [.018] * 2, sides=6))
        # A cloud winds around each pillar.
        line = [(x * .46 + .275 * math.cos(t), .275 * math.sin(t), .74 + .1 * t) for t in np.linspace(0, 5, 12)]
        detail(tube("gold", line, [.022] * 12, sides=6))
        for px, py, a in around(6, .29, .3):
            box("pearl", (x * .46 + px, py, 1.62), (.13, .13, .16), (0, 0, math.degrees(a)), .02)
        lathe("sky", [(.27, 1.5), (.24, 1.62), (.1, 1.82), (.04, 1.94), (.01, 2.0)], (x * .46, 0, 0), 16)
        ball("glow", (x * .46, 0, 2.02), .08, segments=10)
        ring("gold", (x * .46, 0, 1.94), .055, .02)
    arch = [(-.22, 0), (.22, 0), (.22, .62), *((.22 * math.cos(a), .62 + .24 * math.sin(a)) for a in np.linspace(0, math.pi, 9)[1:-1]), (-.22, .62)]
    flat("glow", arch, .1, (0, 0, .42), 90, .01)
    for way in (-1, 1):
        drawn("gold", [(.23 * math.cos(a), .62 + .25 * math.sin(a)) for a in np.linspace(0, math.pi, 9)], (0, way * .09, .42), 90, 1, .02)
        for line in swirl():
            drawn("pearl", line, (0, way * .052, .84), 90 * way, .15, .018)
        for x in (-.1, 0, .1):
            drawn("pearl", [(x, .04), (x, .3)], (0, way * .052, .42), 90 * way, 1, .014)
    loft("pearl", [(-.5, 0, 1.36), (0, 0, 1.5), (.5, 0, 1.36)], [(.2, .1), (.22, .1), (.2, .1)], 10, 4)
    loft("sky", [(-.86, 0, 1.62), (-.5, 0, 1.52), (0, 0, 1.63), (.5, 0, 1.52), (.86, 0, 1.62)], [(.1, .03), (.27, .05), (.29, .06), (.27, .05), (.1, .03)], 10, 3)
    for y in (-.24, .24):
        detail(tube("gold", [(-.82, y * .5, 1.62), (-.5, y, 1.54), (0, y * 1.08, 1.645), (.5, y, 1.54), (.82, y * .5, 1.62)], [.025] * 5, sides=6))
    ball("glow", (0, 0, 1.8), .12, segments=12)
    ring("gold", (0, 0, 1.8), .17, .03, (90, 0, 0))


def knight():
    """A long dragon that rises out of a cloud."""
    clouds([(.5, .2, .19), (-.5, .3, .18), (.32, -.5, .19), (-.42, -.42, .2), (.05, .6, .15)], 460)
    path = [(.42, -.42, .5), (-.08, -.62, .78), (-.46, -.2, .98), (-.24, .24, 1.12), (.24, .16, 1.3), (.26, -.24, 1.6), (.02, -.24, 1.94), (0, .04, 2.16)]
    size = [.12, .2, .24, .25, .24, .22, .2, .19]

    def body():
        tube("pearl", path, size, 14, 6)
        tube("pearl", [(0, -.02, 2.16), (0, .2, 2.25), (0, .44, 2.13), (0, .66, 2.08), (0, .86, 2.1)], [.19, .2, .13, .105, .115], 14, 4)
        tube("pearl", [(0, .14, 2.06), (0, .4, 1.92), (0, .7, 1.84)], [.13, .085, .06], 9, 3)
        for x in (-1, 1):
            ball("pearl", (x * .08, .88, 2.15), .07, segments=9)
            ball("pearl", (x * .13, .3, 2.34), .09, segments=9)
            tube("pearl", [(x * .1, .34, 1.12), (x * .34, .48, 1.0), (x * .36, .62, .82)] if x < 0 else [(.2, .2, 1.24), (.44, .38, 1.16), (.5, .5, 1.0)], [.12, .08, .06], 9, 3)
    clay("pearl", body, .03, 3, 2100)
    from organic import curve
    fine, sizes = curve(path, 14), curve([[s] for s in size], 14)[:, 0]
    # Scales over the back, a crest and a soft belly.
    for i in range(6, len(fine) - 8, 3):
        way = fine[i + 1] - fine[i - 1]
        way /= np.linalg.norm(way)
        side = np.cross(way, (0, 0, 1))
        side /= max(.01, np.linalg.norm(side))
        up = np.cross(side, way)
        for t in (-.9, -.3, .3, .9):
            t += .3 * (i % 2)
            spot = lambda d, back: tuple(fine[i] + sizes[i] * 1.0 * (side * math.sin(d) + up * math.cos(d)) - way * back)
            detail(tube("sky", [spot(t - .26, .0), spot(t, .055), spot(t + .26, .0)], [.013] * 3, sides=5))
    crest = [i for i in range(10, len(fine) - 4, 6)]
    for i in crest:
        way = fine[i + 1] - fine[i - 1]
        way /= np.linalg.norm(way)
        side = np.cross(way, (0, 0, 1))
        side /= max(.01, np.linalg.norm(side))
        up = np.cross(side, way)
        p = fine[i] + up * sizes[i] * .85
        loft("rose", [tuple(p), tuple(p + up * .12 - way * .05), tuple(p + up * .2 - way * .17)], [(.04, .09), (.03, .06), (.008, .01)], 6, 2)
    for x in (-1, 1):
        ball("glow", (x * .185, .36, 2.31), .065, (.7, 1.2, .9), 10)
        ball("ink", (x * .215, .385, 2.31), .03, (.6, 1, 1.3), 8)
        # A red mouth with two teeth on each side.
        tube("rose", [(x * .03, .8, 1.965), (x * .1, .6, 1.96), (x * .13, .38, 2.0)], [.05, .045, .02], 7, 2)
        for y in (.62, .8):
            rod("gold", (x * .09, y, 1.995), (x * .09, y + .01, 1.9), .025, .004, 6)
        tube("gold", [(x * .1, .5, 2.28), (x * .19, .36, 2.41), (x * .17, .14, 2.45)], [.02, .042, .012], 6, 2)
        detail(ball("ink", (x * .08, .945, 2.16), .025, segments=6))
        tube("gold", [(x * .1, .06, 2.38), (x * .18, -.1, 2.58), (x * .16, -.22, 2.78)], [.05, .04, .01], 7, 3)
        tube("gold", [(x * .17, -.08, 2.55), (x * .28, -.1, 2.66), (x * .32, -.06, 2.76)], [.032, .026, .008], 6, 2)
        tube("rose", [(x * .1, .86, 2.08), (x * .3, .94, 1.98), (x * .36, .82, 1.72), (x * .46, .88, 1.54)], [.028, .024, .018, .006], 6, 3)
        for x2, y2, z2 in ((-.36, .62, .82),) if x < 0 else ((.5, .5, 1.0),):
            for d in (-.07, 0, .07):
                rod("gold", (x2 + d, y2, z2), (x2 + d * 1.6, y2 + .12, z2 - .05), .028, .005, 6)
    clay("rose", lambda: [tube("rose", [(x * .3, .02, 2.34 - z), (x, -.16, 2.3 - z), (x * 1.3, -.34, 2.24 - z * 1.3)], [.09, .075, .008], 7, 3) for x in (-.2, -.07, .07, .2) for z in (0, .2)], .026, 2, 420)
    ball("glow", (.5, .66, 1.02), .1, segments=12)


def bishop():
    """The sage, with a split halo and a gourd on his staff."""
    robe = Robe([(.42, .56, .52, 0), (.6, .51, .47, 0), (1.0, .42, .37, 0), (1.42, .32, .28, 0), (1.66, .35, .28, 0), (1.84, .3, .22, 0), (1.96, .13, .13, 0)])
    robe.cloth("pearl", .42, 1.96, 10, .05, around=22, rows=9)
    robe.cloth("sky", .56, 1.92, 8, .045, start=122, end=418, lift=.045, thick=.03, around=20, rows=8)
    for a in (122, 418):
        tube("gold", [robe.at(a, z, .06) for z in np.linspace(.6, 1.88, 6)], [.034] * 6, 6, 2)
    tube("gold", [robe.at(a, .58, .06) for a in np.linspace(122, 418, 15)], [.03] * 15, 6, 1)
    for a, z, s in ((270, 1.42, .2), (225, .92, .14), (315, .92, .14), (270, .82, .13), (180, 1.1, .12), (0, 1.1, .12)):
        robe.scroll("gold", a, z, s, .02 + s * .05, 1 if a < 270 else -1, .085)
    robe.band("rose", 1.4, .1, .075, 18)
    for way in (-1, 1):
        loft("rose", [robe.at(90 + way * 6, 1.4, .09), robe.at(90 + way * 9, 1.1, .05), robe.at(90 + way * 12, .82, .05)], [(.045, .02), (.06, .02), (.075, .02)], 6, 2)
    arm("pearl", (.3, 0, 1.76), (.47, .1, 1.5), (.46, .4, 1.46), .125, "rose")
    arm("pearl", (-.3, 0, 1.76), (-.46, .1, 1.48), (-.2, .42, 1.42), .125, "rose")
    rod("mist", (-.36, .56, 1.5), (-.04, .56, 1.5), .065, sides=10)
    for x in (-.38, -.02):
        ball("gold", (x, .56, 1.5), .06, segments=8)
    face(2.16, .235, 380)
    ball("skin", (0, -.02, 2.32), .222, (1, 1, 1.12), 14)
    beard("mist", 2.16, .62, .235, 5)
    clay("mist", lambda: [tube("mist", [(x * .2, .06, 2.3), (x * .25, -.06, 2.14), (x * .2, -.18, 1.98)], [.05, .08, .03], 8, 3) for x in (-1, 1)] + [ball("mist", (0, -.12, 2.18), .19, segments=12), ball("mist", (0, -.06, 2.58), .1, segments=10)], .024, 2, 260)
    ring("rose", (0, -.04, 2.52), .08, .025)
    for x in (-1, 1):
        clay("mist", lambda: [tube("mist", [(x * .05, .235, 2.25), (x * .15, .22, 2.29), (x * .27, .16, 2.18)], [.022, .03, .008], 6, 2)], .015, 1, 50)
        # Two halves of a halo that do not touch, like a split mitre.
        arc = [(x * (.08 + .34 * math.sin(a)), -.18, 2.5 - .5 * math.cos(a) * (1 if math.cos(a) > 0 else 1.0)) for a in np.linspace(.6, 2.95, 9)]
        tube("glow", arc, [.02, .035, .04, .045, .045, .045, .04, .035, .02], 7, 2)
        for i in (3, 5, 7):
            p = np.array(arc[i])
            q = p + (p - (0, -.18, 2.5)) * .32
            rod("gold", tuple(p), tuple(q), .035, .006, 6)
    tube("wood", [(.48, .5, .42), (.52, .5, 1.1), (.46, .5, 1.7), (.5, .5, 2.3), (.42, .52, 2.44)], [.042, .038, .045, .042, .02], 8, 3)
    lathe("rose", [(.01, 1.9), (.11, 1.94), (.13, 2.03), (.07, 2.12), (.08, 2.18), (.05, 2.25), (.01, 2.26)], (.6, .56, 0), 12)
    tube("gold", [(.5, .5, 2.3), (.58, .53, 2.32), (.6, .56, 2.25)], [.014] * 3, 5, 2)
    detail(ring("gold", (.6, .56, 2.12), .072, .016))


def queen():
    """Two high loops of hair, a halo, and ribbons that float around her."""
    robe = Robe([(.42, .82, .79, 0), (.56, .77, .73, 0), (.88, .58, .54, 0), (1.2, .38, .34, 0), (1.46, .225, .2, 0), (1.62, .28, .24, 0), (1.82, .32, .24, 0), (1.94, .24, .19, 0), (2.02, .1, .1, 0)])
    robe.cloth("pearl", .42, 2.02, 13, .06, around=26, rows=11)
    robe.band("sky", .49, .1, .012, 26)
    # Petals over her skirt.
    for row, (z, n, long, slot) in enumerate(((1.3, 9, .74, "rose"), (1.4, 7, .5, "sky"))):
        for k in range(n):
            a = 360 * (k + row / 2) / n
            lift = .045 + .03 * row
            loft(slot, [robe.at(a, z, lift), robe.at(a, z - long * .4, lift + .02), robe.at(a, z - long * .78, lift + .03), robe.at(a, z - long, lift + .06)], [(.07, .018), (.15, .02), (.17, .02), (.02, .012)], 6, 2)
            detail(tube("gold", [robe.at(a, z - .05, lift + .03), robe.at(a, z - long * .5, lift + .05), robe.at(a, z - long * .95, lift + .08)], [.012] * 3, sides=5))
    robe.band("gold", 1.46, .08, .03, 18)
    lathe("rose", [(.35, 1.78), (.36, 1.81), (.25, 1.93), (.12, 2.0), (.01, 2.0)], segments=20, stretch=(1, .8, 1))
    ball("glow", (0, .27, 1.82), .05, segments=8)
    arm("pearl", (.28, 0, 1.82), (.45, .08, 1.56), (.16, .4, 1.52), .105, "sky")
    arm("pearl", (-.28, 0, 1.82), (-.45, .08, 1.56), (-.16, .4, 1.52), .105, "sky")
    for i in range(7):
        a = math.tau * i / 7
        loft("rose", [(0, .52, 1.56), (.12 * math.cos(a), .52 + .12 * math.sin(a), 1.6), (.17 * math.cos(a), .52 + .17 * math.sin(a), 1.72)], [(.03, .015), (.055, .018), (.01, .008)], 6, 1)
    ball("glow", (0, .52, 1.68), .085, segments=10)
    for x in (-1, 1):
        ribbon("sky", [(0, -.4, 1.7), (x * .34, -.4, 1.88), (x * .62, -.14, 1.76), (x * .64, .1, 1.36), (x * .82, .08, 1.02), (x * .86, -.12, .72)], .09)
        ribbon("rose", [(0, -.42, 1.62), (x * .28, -.56, 1.4), (x * .3, -.74, 1.0), (x * .5, -.8, .74)], .08)
    face(2.2, .23, 380)
    hair("hair", 2.2, .235, .5, .9)
    for x in (-1, 1):
        # Loops of hair with a string of pearls.
        loop = [(x * .1, -.02, 2.44), (x * .34, -.04, 2.5), (x * .45, -.05, 2.72), (x * .3, -.05, 2.92), (x * .13, -.04, 2.8), (x * .1, -.02, 2.52)]
        tube("hair", loop, [.075, .08, .08, .08, .075, .06], 8, 3)
        for p in loop[1:5]:
            detail(ball("gold", tuple(np.add(p, (0, .08, 0))), .03, segments=6))
            detail(ball("gold", tuple(np.add(p, (0, -.08, 0))), .03, segments=6))
        tube("gold", [(x * .24, .1, 2.38), (x * .3, .1, 2.24), (x * .29, .1, 2.08)], [.014, .014, .03], 6, 2)
    lathe("gold", [(.25, 2.34), (.275, 2.36), (.275, 2.43), (.25, 2.45)], segments=20)
    flat("gold", [(-.13, 0), (.13, 0), (.1, .16), (0, .36), (-.1, .16)], .04, (0, .22, 2.4), 90, .015, 8)
    ball("glow", (0, .26, 2.52), .055, segments=8)


def king():
    """The ruler of the sky before a sun of light."""
    robe = Robe([(.42, .74, .66, 0), (.6, .7, .62, 0), (1.0, .58, .5, 0), (1.45, .48, .39, 0), (1.75, .52, .38, 0), (2.05, .55, .35, 0), (2.2, .4, .27, 0), (2.32, .16, .16, 0)])
    robe.cloth("pearl", .42, 2.32, 11, .05, around=24, rows=10)
    robe.band("sky", .5, .13, .012, 24)
    for a in range(0, 360, 30):
        robe.scroll("gold", a, .72, .09, .016)
    robe.cloth("rose", .56, 1.46, 0, 0, start=70, end=110, lift=.04, thick=.025, around=4, rows=5)
    for z in (.8, 1.1):
        for line in swirl():
            robe.sewn("gold", line, 90, z, .11, .02, .07)
    robe.band("gold", 1.46, .13, .05, 20)
    ball("glow", robe.at(90, 1.46, .08), .08, (1, .6, 1), 10)
    cape = Robe([(.42, .88, .85, -.05), (.7, .83, .79, -.05), (1.2, .72, .65, -.05), (1.7, .65, .53, -.04), (2.05, .63, .45, -.02), (2.26, .44, .33, 0)])
    cape.cloth("sky", .43, 2.24, 11, .06, start=160, end=380, thick=.04, around=20, rows=9)
    for a in (160, 380):
        tube("gold", [cape.at(a, z, .03) for z in np.linspace(.48, 2.12, 6)], [.045] * 6, 6, 2)
    tube("gold", [cape.at(a, .49, .04) for a in np.linspace(160, 380, 15)], [.04] * 15, 6, 1)
    # A tree of clouds and a star on his back.
    for a, z, s in ((270, 1.0, .24), (238, 1.28, .2), (302, 1.28, .2), (212, .82, .16), (328, .82, .16), (190, 1.5, .13), (350, 1.5, .13)):
        cape.scroll("gold", a, z, s, .018 + .06 * s, 1 if a < 270 else -1, .045)
    for line in people.star(8):
        cape.sewn("gold", line, 270, 1.66, .24, .035, .05)
    detail(ball("glow", cape.at(270, 1.66, .05), .07, (1, .5, 1), 10))
    # A collar like a cloud.
    clay("mist", lambda: [ball("mist", (.52 * math.cos(a), .36 * math.sin(a), 2.14 + .03 * (i % 2)), .17, (1, 1, .8), 10) for i, a in enumerate(np.linspace(0, math.tau, 13)[:-1])] + [ball("mist", (0, 0, 2.18), .4, (1.1, .75, .5), 12)], .035, 2, 460)
    arm("pearl", (.5, .05, 2.02), (.72, .22, 1.7), (.2, .6, 1.6), .14, "gold")
    arm("pearl", (-.5, .05, 2.02), (-.72, .22, 1.7), (-.2, .6, 1.6), .14, "gold")
    ball("glow", (0, .74, 1.68), .16, segments=14)
    for a in (0, 60, 120):
        detail(aim(ring("gold", (0, 0, 0), .165, .012), (0, .74, 1.68), out(a)))
    ring("gold", (0, .74, 1.68), .2, .02, (70, 20, 0))
    face(2.6, .265, 440, True)
    hair("mist", 2.6, .27, .36, 1.2)
    beard("mist", 2.6, .6, .268, 5, wide=.6, faces=340)
    halo(2.72, .52, -.2, 16, .045)
    lathe("gold", [(.285, 2.76), (.31, 2.78), (.3, 2.88), (.24, 2.98), (.34, 3.12), (.32, 3.14), (.01, 3.06)], segments=22)
    for x, y, a in around(8, 1, math.pi / 8):
        detail(ball("rose", (x * .305, y * .305, 2.82), .035, segments=8))
        rod("gold", (x * .32, y * .32, 3.1), (x * .38, y * .38, 3.28), .05, .008, 6)
    ball("glow", (0, 0, 3.24), .16, segments=14)
    for x, y, a in around(4, .13, math.pi / 4):
        tube("gold", [(x, y, 3.1), (x * 1.35, y * 1.35, 3.26), (x * .4, y * .4, 3.48)], [.035, .032, .01], 6, 2)
    rod("gold", (0, 0, 3.4), (0, 0, 3.62), .045, .006, 7)
