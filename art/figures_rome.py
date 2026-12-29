"""Ancient Rome: travertine, bronze and red enamel; black basalt with purple."""

import math

import numpy as np

import people
from figures import ball, box, lathe, ring, rod, tube
from organic import Robe, around, clay, detail, loft
from people import aim, arm, beard, bridle, drawn, face, flat, hair, horse, leaf, out

SLOTS = {
    "stone": {"white": "f3e8d3", "black": "45434e", "rough": .6, "metal": 0},
    "toga": {"white": "fbf5ea", "black": "56525f", "rough": .6, "metal": 0},
    "red": {"white": "c0392f", "black": "7c3f96", "rough": .4, "metal": 0},
    "bronze": {"white": "dfa64a", "black": "c8ccd6", "rough": .28, "metal": .42},
    "steel": {"white": "c9d0d6", "black": "83889a", "rough": .32, "metal": .45},
    "wood": {"white": "96653f", "black": "4d3529", "rough": .6, "metal": 0},
    "hair": {"white": "8a5f3c", "black": "2c2529", "rough": .6, "metal": 0},
    "skin": {"white": "f0c4a0", "black": "d9a27c", "rough": .55, "metal": 0},
    "lip": {"white": "c26f62", "black": "9c4c46", "rough": .5, "metal": 0},
    "ink": {"white": "3d302c", "black": "1e1c24", "rough": .5, "metal": 0},
    "glow": {"white": "ffc93c", "black": "d07aff", "rough": .25, "metal": 0, "glow": 1},
}
WORN = {"white": "fffaf0", "black": "aba7bb"}
SIZES = {"pawn": .9}


def plinth():
    people.plinth("stone", "red", "bronze", "stone", leaf, 20)


def brush(z, size=1.0, y=0.0):
    """A crest that stands across, from ear to ear."""
    points = [(-.4, -.06), (-.4, .16), (-.24, .37), (0, .45), (.24, .37), (.4, .16), (.4, -.06), (.3, -.06), (.22, .14), (0, .25), (-.22, .14), (-.3, -.06)]
    flat("red", [(a * size, b * size) for a, b in points], .12 * size, (0, y, z), 90, .025)
    for way in (-1, 1):
        for a in np.linspace(.05, math.pi - .05, 19):
            c, s = math.cos(a), math.sin(a)
            drawn("ink", [(.29 * c, .24 * s), (.39 * c, .42 * s)], (0, y + way * .06 * size, z), 90 * way, size, .009)
    tube("bronze", [(a * size, y, z + b * size) for a, b in ((-.3, -.05), (-.2, .14), (0, .245), (.2, .14), (.3, -.05))], [.032 * size] * 5, 6, 2)


def helmet(z, r=.26):
    lathe("steel", [(r, z - .05), (r * 1.04, z), (r * 1.0, z + .14), (r * .7, z + .27), (.01, z + .33)], segments=20)
    lathe("bronze", [(r * 1.02, z - .03), (r * 1.1, z - .02), (r * 1.1, z + .04), (r * 1.02, z + .05)], segments=20)
    neck = Robe([(z - .3, r * 1.45, r * 1.5, -.02), (z - .2, r * 1.05, r * 1.08, 0), (z, r * 1.02, r * 1.02, 0)])
    neck.cloth("steel", z - .28, z, 0, 0, start=195, end=345, thick=.025, around=9, rows=3)
    for x in (-1, 1):
        loft("steel", [(x * r * .97, r * .25, z), (x * r * .95, r * .45, z - .16), (x * r * .72, r * .8, z - .32)], [(.025, .09), (.025, .1), (.02, .05)], 6, 2)
        detail(ball("bronze", (x * r * 1.05, r * .3, z - .08), .035, segments=8))
    loft("bronze", [(-r * .85, r * .75, z + .03), (0, r * 1.24, z + .05), (r * .85, r * .75, z + .03)], [(.05, .02)] * 3, 6, 3)


def plates(robe, zs, slot="steel"):
    """Hoops of steel around the body."""
    for z in zs:
        robe.cloth(slot, z - .05, z + .05, 0, 0, lift=.045, thick=.03, around=18, rows=1)
        detail(tube("ink", [robe.at(a, z - .052, .075) for a in range(0, 361, 20)], [.011] * 19, sides=5, steps=1))
        for a in (82, 98, 262, 278):
            detail(ball("bronze", robe.at(a, z, .08), .02, segments=6))


def pawn():
    """A legionary behind his tall shield."""
    robe = Robe([(.42, .48, .45, 0), (.6, .46, .42, 0), (.92, .36, .32, 0), (1.06, .33, .29, 0), (1.32, .39, .31, 0), (1.46, .34, .26, 0), (1.57, .14, .14, 0)])
    robe.cloth("red", .42, 1.57, 11, .045, around=20, rows=8)
    plates(robe, (1.04, 1.14, 1.24, 1.34))
    for a in range(0, 360, 24):
        loft("wood", [robe.at(a, 1.0, .05), robe.at(a, .88, .07), robe.at(a, .76, .07)], [(.05, .014), (.055, .016), (.055, .014)], 6, 1)
        detail(ball("bronze", robe.at(a, .79, .085), .022, segments=6))
    for x in (-1, 1):
        for i, (w, z) in enumerate(((.3, 1.5), (.36, 1.46), (.41, 1.4))):
            loft("steel", [(x * w, -.2, z - .04), (x * w, 0, z + .03), (x * w, .2, z - .04)], [(.075, .02), (.08, .025), (.075, .02)], 6, 2)
        detail(tube("bronze", [(x * .26, -.2, 1.5), (x * .26, 0, 1.555), (x * .26, .2, 1.5)], [.014] * 3, sides=5))
    arm("skin", (.36, 0, 1.36), (.49, .1, 1.16), (.43, .34, 1.1), .092, "bronze")
    arm("skin", (-.36, 0, 1.36), (-.46, .1, 1.16), (-.3, .3, 1.06), .092, "bronze")
    # The shield is bent, with wings and lightning.
    bend = Robe([(.5, .3, .34, 0), (1.4, .3, .34, 0)])
    def shell(slot, low, high, half, lift):
        part = bend.cloth(slot, low, high, 0, 0, start=90 - half, end=90 + half, lift=lift, thick=.03, around=8, rows=2)
        part.matrix_basis = people.Matrix.Translation((-.27, .3, 0)) @ people.Matrix.Rotation(math.radians(24), 4, "Z") @ part.matrix_basis
        return part
    shell("bronze", .52, 1.34, 66, 0)
    shell("red", .57, 1.29, 60, .015)
    middle = lambda a, z, lift: tuple(people.Matrix.Translation((-.27, .3, 0)) @ people.Matrix.Rotation(math.radians(24), 4, "Z") @ people.Vector(bend.at(a, z, lift)))
    ball("bronze", middle(90, .93, .05), .075, segments=10)
    for up in (-1, 1):
        for a in (-1, 1):
            detail(tube("bronze", [middle(90, .93 + up * .1, .055), middle(90 + a * 14, .93 + up * .17, .055), middle(90 + a * 8, .93 + up * .2, .055), middle(90 + a * 24, .93 + up * .31, .055)], [.018] * 4, sides=5))
            detail(tube("bronze", [middle(90 + a * 12, .93 + up * .04, .055), middle(90 + a * 34, .93 + up * .1, .055), middle(90 + a * 48, .93 + up * .02, .055)], [.018] * 3, sides=5))
    face(1.8, .235, 340)
    helmet(1.92, .258)
    brush(2.08, .86)
    # A short sword that points up.
    flat("steel", [(-.05, 0), (.05, 0), (.045, .5), (0, .64), (-.045, .5)], .035, (.46, .42, 1.24), 90, .012)
    box("bronze", (.46, .42, 1.22), (.2, .07, .06), bevel=.015)
    rod("wood", (.46, .42, .96), (.46, .42, 1.2), .035, sides=8)
    ball("bronze", (.46, .42, .94), .05, segments=8)


def rook():
    """A gate with arches, battlements and eagles of bronze."""
    box("stone", (0, 0, .9), (1.24, 1.0, .96), bevel=.03)
    for x in (-1, 1):
        for y in (-1, 1):
            box("stone", (x * .57, y * .44, .98), (.3, .3, 1.12), bevel=.03)
            for z in (.62, .8, .98, 1.16):
                detail(box("ink", (x * .57, y * .44, z), (.306, .306, .012), bevel=0))
            box("bronze", (x * .57, y * .44, 1.55), (.36, .36, .06), bevel=.012)
            box("stone", (x * .57, y * .44, 1.62), (.32, .32, .1), bevel=.015)
            for px in (-1, 1):
                for py in (-1, 1):
                    box("stone", (x * .57 + px * .105, y * .44 + py * .105, 1.73), (.1, .1, .14), bevel=.015)
            lathe("bronze", [(.05, 1.66), (.04, 1.74), (.12, 1.82), (.13, 1.86), (.01, 1.84)], (x * .57, y * .44, 0), 10)
            tube("glow", [(x * .57, y * .44, 1.84), (x * .57 + .02, y * .44, 1.94), (x * .57, y * .44, 2.06)], [.075, .06, .006], 7, 2)
    arch = lambda w, h: [(-w, 0), (w, 0), (w, h), *((w * math.cos(a), h + w * math.sin(a)) for a in np.linspace(0, math.pi, 9)[1:-1]), (-w, h)]
    for angle, far, wide in ((90, .5, .22), (270, .5, .22)):
        flat("bronze", arch(wide + .05, .42), .05, out(angle, far, .42), angle, .012)
        flat("ink", arch(wide, .42), .08, out(angle, far, .42), angle, .008)
        for u in np.arange(-.15, .16, .075):
            drawn("bronze", [(u, .02), (u, .42 + math.sqrt(max(0, wide**2 - u * u)) - .02)], out(angle, far + .045, .42), angle, 1, .014)
        for v in (.14, .3, .46):
            drawn("bronze", [(-wide, v), (wide, v)], out(angle, far + .045, .42), angle, 1, .012)
        for t in np.linspace(.2, math.pi - .2, 7):
            drawn("ink", [(math.cos(t) * .28, .42 + math.sin(t) * .28), (math.cos(t) * .36, .42 + math.sin(t) * .36)], out(angle, far + .005, .42), angle, 1, .011)
        ball("bronze", out(angle, .55, 1.22), .075, (1, .6, 1), 10)
        for side in (-1, 1):
            for i in range(3):
                drawn("bronze", [(side * .05, .02 - .03 * i), (side * (.2 - .03 * i), .12 - .05 * i), (side * (.27 - .05 * i), .06 - .07 * i)], out(angle, .515, 1.22), angle, 1, .02)
    for angle in (0, 180):
        flat("red", [(-.15, 0), (.15, 0), (.15, -.6), (0, -.72), (-.15, -.6)], .04, out(angle, .665, 1.36), angle, .01)
        for line in leaf():
            drawn("bronze", line, out(angle, .69, 1.05), angle, .11, .018)
        for z in (.62, .8, .98, 1.16):
            detail(box("ink", out(angle, .62, z), (.012, .6, .012), (0, 0, angle), 0))
    box("bronze", (0, 0, 1.4), (1.3, 1.06, .06), bevel=.012)
    box("red", (0, 0, 1.45), (1.18, .94, .05), bevel=.01)
    for x in (-.2, .0, .2):
        for y in (-.46, .46):
            box("stone", (x, y, 1.54), (.13, .12, .16), bevel=.015)
    for y in (-.2, 0, .2):
        for x in (-.52, .52):
            box("stone", (x, y * .8, 1.54), (.12, .1, .16), bevel=.015)


def knight():
    """The horse of an officer rears, with a skin and round medals."""
    turn = horse("toga", "red", "bronze", 22, faces=1750)
    bridle(turn, "wood", "bronze")
    seat = Robe([(.86, .4, .42, -.04), (1.1, .38, .36, -.04), (1.35, .33, .3, -.04), (1.52, .1, .22, -.04)])
    def on(part):
        c, s = math.cos(math.radians(22)), math.sin(math.radians(22))
        o = people.Vector(turn((0, 0, 0)))
        part.matrix_basis = people.Matrix.Translation(o) @ people.Matrix.Rotation(math.radians(22), 4, "X") @ part.matrix_basis
        return part
    for way in (0, 180):
        on(seat.cloth("red", .88, 1.52, 0, 0, start=way - 58, end=way + 58, lift=.01, thick=.035, around=8, rows=5))
        on(tube("bronze", [seat.at(way + d, z, .04) for d, z in ((-56, 1.46), (-56, .92), (-28, .89), (0, .89), (28, .89), (56, .92), (56, 1.46))], [.026] * 7, 6, 2))
        for line in leaf():
            on(seat.sewn("bronze", line, way, 1.12, .14, .022, .05))
    loft("wood", [turn(p) for p in ((0, -.34, 1.66), (0, -.22, 1.56), (0, .02, 1.54), (0, .14, 1.66))], [(.18, .05), (.21, .06), (.2, .06), (.14, .05)], 10, 2)
    # Medals on the straps.
    for x, y, z in ((0, .66, 1.22), (.22, .56, 1.28), (-.22, .56, 1.28), (.35, .3, 1.36), (-.35, .3, 1.36)):
        way = np.subtract(turn((x * 1.4, y + (.3 if abs(x) < .3 else 0), z)), turn((0, y, z)))
        aim(lathe("bronze", [(.085, -.03), (.09, .015), (.05, .035), (.01, .045)], segments=12), turn((x, y, z)), way)
    tube("wood", [turn(p) for p in ((-.35, .3, 1.36), (-.24, .56, 1.28), (0, .665, 1.22), (.24, .56, 1.28), (.35, .3, 1.36))], [.025] * 5, 6, 3)
    top = turn((0, .42, 2.36))
    brush(top[2] + .02, .62, top[1])
    lathe("bronze", [(.1, -.05), (.12, 0), (.05, .1), (.01, .12)], (0, top[1], top[2]), 12)


def drape(robe, slot, high, low, rim):
    """The folds of a toga, from the left shoulder to the right hip."""
    robe.cloth(slot, low, high, 13, .05, lift=.055, thick=.03, around=22, rows=7, hem=lambda a: .1 * math.cos(math.radians(a - 200)))
    line = [robe.at(a, low + .1 * math.cos(math.radians(a - 200)) + .015, .09) for a in range(0, 361, 15)]
    tube(rim, line, [.03] * len(line), 6, 1)


def bishop():
    """The augur: a toga over the head and a staff that curls."""
    robe = Robe([(.42, .54, .5, 0), (.6, .49, .45, 0), (1.0, .4, .36, 0), (1.42, .33, .29, 0), (1.66, .35, .28, 0), (1.84, .3, .22, 0), (1.96, .13, .13, 0)])
    robe.cloth("toga", .42, 1.96, 12, .05, around=22, rows=9)
    robe.band("red", .5, .08, .012, 22)
    drape(robe, "toga", 1.5, .72, "red")
    loft("toga", [(.42, .1, 1.1), (.24, .38, 1.36), (-.04, .36, 1.62), (-.3, .14, 1.86), (-.3, -.14, 1.84)], [(.12, .06), (.13, .07), (.12, .06), (.12, .05), (.1, .05)], 8, 3, 5, .12)
    tube("red", [(.5, .16, 1.16), (.3, .47, 1.42), (.0, .44, 1.7), (-.27, .2, 1.94)], [.026] * 4, 6, 3)
    arm("toga", (.3, 0, 1.76), (.47, .1, 1.5), (.46, .4, 1.46), .12, "red")
    arm("toga", (-.3, 0, 1.76), (-.46, .1, 1.48), (-.22, .42, 1.42), .12, "red")
    # A dish for the birds.
    lathe("bronze", [(.05, 1.42), (.17, 1.48), (.2, 1.54), (.17, 1.55), (.01, 1.5)], (-.18, .56, 0), 14)
    for x, y, a in around(6, .08):
        ball("glow", (-.18 + x, .56 + y, 1.55), .035, segments=6)
    face(2.12, .23, 360)
    hair("hair", 2.12, .23, 0)
    beard("hair", 2.12, .16, .23, 4, faces=200)
    veil = Robe([(1.5, .42, .36, -.04), (1.75, .37, .33, -.04), (1.95, .3, .31, -.03), (2.2, .28, .3, -.03), (2.42, .2, .22, -.04), (2.52, .05, .05, -.05)])
    veil.cloth("toga", 1.5, 2.52, 8, .035, start=146, end=394, lift=.02, thick=.03, around=16, rows=7)
    rim = [veil.at(146, z, .04) for z in np.linspace(1.55, 2.4, 5)] + [(0, .15, 2.5)] + [veil.at(394, z, .04) for z in np.linspace(2.4, 1.55, 5)]
    tube("red", rim, [.03] * 11, 6, 2)
    for i in range(8):
        a = 45 * i + 22
        loft("bronze", [out(a, .27, 2.36), out(a, .33, 2.47), out(a, .36, 2.62)], [(.02, .015), (.055, .018), (.008, .008)], 5, 2)
    # The peak of his cap, with an olive rod.
    lathe("red", [(.2, 2.44), (.21, 2.5), (.13, 2.64), (.01, 2.7)], (0, -.02, 0), 14)
    rod("wood", (0, -.02, 2.66), (0, -.02, 2.92), .03, .02, 7)
    ball("bronze", (0, -.02, 2.94), .05, segments=8)
    tube("wood", [(.49, .5, .42), (.49, .5, 1.5), (.49, .5, 2.36)], [.04, .04, .045], 8, 3)
    curl = [(.49, .5, 2.34)] + [(.49, .5 - .02 + .2 - r * math.cos(t), 2.52 + r * math.sin(t)) for t, r in zip(np.linspace(.0, 7.2, 12), np.linspace(.2, .05, 12))]
    tube("bronze", curl, [.055] + [.05] * 8 + [.04, .035, .03, .02], 8, 2)


def queen():
    """The empress: high curls behind a wide diadem, and a horn of plenty."""
    robe = Robe([(.42, .8, .77, 0), (.56, .75, .71, 0), (.88, .57, .53, 0), (1.2, .38, .34, 0), (1.46, .235, .21, 0), (1.62, .29, .25, 0), (1.82, .33, .25, 0), (1.94, .24, .19, 0), (2.02, .1, .1, 0)])
    robe.cloth("toga", .42, 2.02, 16, .055, around=26, rows=11)
    robe.band("red", .5, .12, .012, 26)
    robe.cloth("red", .8, 1.42, 12, .045, lift=.045, thick=.03, around=24, rows=5, hem=lambda a: .16 * math.cos(math.radians(a - 60)))
    line = [robe.at(a, .82 + .16 * math.cos(math.radians(a - 60)), .085) for a in range(0, 361, 15)]
    tube("bronze", line, [.028] * len(line), 6, 1)
    for a in range(0, 360, 30):
        for q in leaf():
            robe.sewn("bronze", q, a, 1.02 + .13 * math.cos(math.radians(a - 60)), .08, .016, .085)
    loft("red", [robe.at(330, 1.36, .05), robe.at(20, 1.5, .08), (.2, .3, 1.72), (-.1, .28, 1.9), (-.32, .02, 1.92), (-.26, -.24, 1.8), (-.1, -.36, 1.5), (-.02, -.52, 1.12)], [(.08, .05), (.09, .05), (.09, .05), (.09, .05), (.1, .05), (.1, .05), (.13, .04), (.15, .03)], 8, 2, 5, .12)
    robe.band("bronze", 1.47, .08, .03, 18)
    arm("skin", (.29, 0, 1.82), (.46, .08, 1.56), (.3, .4, 1.52), .092, "bronze")
    arm("skin", (-.29, 0, 1.82), (-.46, .08, 1.56), (-.2, .4, 1.46), .092, "bronze")
    # A veil that the wind lifts into an arch behind her.
    arch = [(-.4, .12, 1.52), (-.68, -.1, 1.78), (-.76, -.24, 2.2), (-.56, -.32, 2.66), (0, -.34, 2.88), (.56, -.32, 2.66), (.76, -.24, 2.2), (.68, -.1, 1.78), (.42, .12, 1.52)]
    loft("red", arch, [(.05, .04), (.07, .05), (.09, .055), (.1, .055), (.11, .055), (.1, .055), (.09, .055), (.07, .05), (.05, .04)], 8, 2, 4, .15)
    tube("bronze", [(x * 1.07, y + .02, z + .05 * (z > 2)) for x, y, z in arch[1:-1]], [.025] * 7, 6, 2)
    # The horn is full of fruit.
    tube("bronze", [(-.12, .5, 1.18), (.02, .56, 1.3), (.2, .52, 1.5), (.34, .5, 1.74)], [.02, .07, .12, .17], 10, 3)
    for x, y, z, slot in ((.32, .5, 1.84, "red"), (.44, .44, 1.82, "glow"), (.26, .6, 1.82, "red"), (.42, .6, 1.84, "red"), (.25, .42, 1.84, "glow"), (.36, .52, 1.92, "glow")):
        ball(slot, (x, y, z), .08, segments=8)
    face(2.2, .23, 380)
    hair("hair", 2.2, .235, .3, .8)
    clay("hair", lambda: [ball("hair", (.2 * math.sin(a) * (1 - .12 * i), .06 - .09 * i + .1 * math.cos(a) * .4, 2.42 + .11 * i), .1, segments=8) for i in range(3) for a in np.linspace(-1.5, 1.5, 5)], .024, 1, 300)
    # The diadem is a half moon with spikes.
    for i in range(9):
        t = (i - 4) / 4
        a = 90 - 62 * t
        tall = .56 - .22 * t * t
        flat("bronze", [(-.075, 0), (.075, 0), (.07, tall * .5), (.035, tall * .72), (0, tall), (-.035, tall * .72), (-.07, tall * .5)], .05, out(a, .27, 2.4), a, .012, 14)
        ball("glow" if i % 2 == 0 else "red", tuple(np.add(out(a, .3 + tall * .25), (0, 0, 2.42 + tall))), .055, segments=8)
    ring("bronze", (0, 0, 2.42), .262, .035)
    ball("glow", (0, .32, 2.58), .06, segments=10)


def king():
    """The emperor: a chest of bronze, a long cloak and an eagle on his staff."""
    robe = Robe([(.42, .7, .62, 0), (.6, .66, .58, 0), (1.0, .55, .47, 0), (1.4, .47, .38, 0), (1.75, .52, .38, 0), (2.05, .55, .35, 0), (2.2, .4, .27, 0), (2.32, .16, .16, 0)])
    robe.cloth("toga", .42, 2.32, 13, .05, around=24, rows=10)
    robe.band("red", .52, .14, .012, 24)
    robe.cloth("bronze", 1.36, 2.14, 0, 0, lift=.04, thick=.03, around=22, rows=6)
    for side in (-1, 1):
        detail(tube("ink", [robe.at(90 + side * a, z, .078) for a, z in ((3, 1.86), (20, 1.76), (44, 1.88))], [.014] * 3, sides=5))
        for i in range(4):
            detail(tube("red", [robe.at(90 + side * (6 + 4 * i), 1.98 - .02 * i, .08), robe.at(90 + side * (24 + 3 * i), 2.06 - .05 * i, .08), robe.at(90 + side * (40 - 2 * i), 2.02 - .09 * i, .08)], [.018] * 3, sides=5))
    detail(tube("ink", [robe.at(90, z, .078) for z in (1.44, 1.6, 1.82)], [.012] * 3, sides=5))
    robe.band("red", 1.5, .1, .07, 20)
    ball("glow", robe.at(90, 1.5, .1), .06, segments=10)
    for row, (z, long, n) in enumerate(((1.36, .34, 20), (1.36, .5, 17))):
        for k in range(n):
            a = 360 * k / n
            lift = .1 if row == 0 else .06
            loft("red" if row else "wood", [robe.at(a, z, lift), robe.at(a, z - long * .5, lift + .02), robe.at(a, z - long, lift + .02)], [(.065, .018), (.075, .018), (.075, .016)], 6, 1)
            detail(ball("bronze", robe.at(a, z - long + .05, lift + .04), .028, segments=6))
    cape = Robe([(.42, .87, .84, -.05), (.7, .82, .78, -.05), (1.2, .71, .64, -.05), (1.7, .64, .52, -.04), (2.05, .61, .44, -.02), (2.24, .42, .32, 0)])
    cape.cloth("red", .43, 2.22, 11, .06, start=164, end=376, thick=.04, around=20, rows=9)
    tube("bronze", [cape.at(a, .48, .04) for a in np.linspace(164, 376, 15)], [.034] * 15, 6, 1)
    for a in range(172, 372, 22):
        for line in leaf():
            cape.sewn("bronze", line, a, .66, .1, .022, .045)
    # A wreath with a star, on his back.
    for side in (-1, 1):
        for i in range(8):
            t = math.radians(-78 + 20 * i)
            u, v = side * math.cos(t), math.sin(t)
            cape.sewn("bronze", [(u * .9, v * .9), (u * 1.12, v * 1.12 + .16)], 270, 1.45, .3, .03, .05)
        cape.sewn("bronze", [(side * .95 * math.cos(t), .95 * math.sin(t)) for t in np.linspace(-1.5, 1.2, 8)], 270, 1.45, .3, .02, .05)
    for line in people.star(8):
        cape.sewn("bronze", line, 270, 1.45, .17, .026, .05)
    loft("red", [cape.at(376, 2.0, .02), (.42, .3, 2.16), (0, .42, 2.08), (-.42, .3, 2.16), cape.at(164, 2.0, .02)], [(.1, .08), (.09, .08), (.08, .07), (.09, .08), (.1, .08)], 8, 2, 5, .12)
    ball("bronze", (-.44, .32, 2.18), .1, (1, .7, 1), 12)
    arm("toga", (.5, .05, 2.02), (.74, .2, 1.72), (.66, .54, 1.7), .14, "bronze")
    arm("toga", (-.5, .05, 2.02), (-.74, .2, 1.68), (-.42, .58, 1.52), .14, "bronze")
    rod("toga", (-.6, .62, 1.56), (-.2, .66, 1.56), .06, sides=10)
    for x in (-.61, -.19):
        ball("bronze", (x, .64, 1.56), .06, segments=8)
    face(2.58, .265, 440, True)
    hair("hair", 2.58, .27, .1, faces=300)
    ring("bronze", (0, 0, 2.74), .29, .03)
    for side in (-1, 1):
        # Two branches of laurel that meet above his brow.
        for i in range(6):
            a = 90 - side * (12 + 27 * i)
            tall = .4 - .035 * i
            p, q, r = out(a, .29, 2.73), out(a + side * 8, .37, 2.75 + tall * .55), out(a + side * 14, .43, 2.77 + tall)
            loft("bronze", [p, q, r], [(.03, .02), (.08, .022), (.01, .01)], 6, 2)
            detail(tube("ink", [tuple(np.add(v, out(a, .025))) for v in (p, q, r)], [.009] * 3, sides=5))
    ball("glow", (0, .31, 2.78), .065, segments=10)
    lathe("red", [(.24, 2.8), (.2, 2.96), (.01, 3.02)], segments=16)
    lathe("bronze", [(.07, 2.98), (.1, 3.04), (.05, 3.12), (.07, 3.2), (.01, 3.44)], segments=10)
    # The staff with the eagle.
    rod("wood", (.7, .64, .42), (.7, .64, 2.2), .045, sides=8)
    for z in (1.0, 1.9, 2.2):
        ring("bronze", (.7, .64, z), .05, .022)
    ball("bronze", (.7, .64, 2.28), .08, segments=10)
    def eagle():
        tube("bronze", [(.7, .5, 2.36), (.7, .64, 2.46), (.7, .7, 2.64)], [.04, .1, .07], 9, 3)
        ball("bronze", (.7, .73, 2.7), .07, segments=9)
        rod("bronze", (.7, .77, 2.7), (.7, .88, 2.66), .035, .005, 6)
        for x in (-1, 1):
            for i in range(3):
                tube("bronze", [(.7 + x * .06, .62, 2.54 - .03 * i), (.7 + x * (.2 - .02 * i), .58, 2.64 - .08 * i), (.7 + x * (.38 - .05 * i), .54, 2.74 - .15 * i)], [.06, .065, .015], 6, 2)
    clay("bronze", eagle, .02, 1, 420)
