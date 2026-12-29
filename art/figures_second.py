"""Toy figures from the years of the first radios and single-wing aeroplanes.

They carry lanterns, maps and a crown, and no sign of any country.
"""

import math

import numpy as np

import people
import toys
from figures import ball, box, lathe, plate, ring, rod, tube
from machines import track, wheel, wing, wire_wheel
from organic import around, clay, detail, loft
from people import aim, arm, crown, star

SLOTS = {
    "cloth": {"white": "a5b283", "black": "464d56", "rough": .65, "metal": 0},
    "collar": {"white": "f3edda", "black": "b05a45", "rough": .6, "metal": 0},
    "strap": {"white": "c8a46a", "black": "8a6a52", "rough": .6, "metal": 0},
    "leather": {"white": "7d5638", "black": "3d302c", "rough": .45, "metal": 0},
    "wood": {"white": "ece4cc", "black": "33383f", "rough": .5, "metal": 0},
    "brass": {"white": "d9b25c", "black": "cf8f56", "rough": .28, "metal": .4},
    "steel": {"white": "b3bab9", "black": "868e96", "rough": .32, "metal": .4},
    "hair": {"white": "6d452c", "black": "261f20", "rough": .5, "metal": 0},
    "skin": {"white": "ecbd98", "black": "c89273", "rough": .55, "metal": 0},
    "lip": {"white": "b96c5c", "black": "8c5046", "rough": .5, "metal": 0},
    "ink": {"white": "35382f", "black": "15171a", "rough": .5, "metal": 0},
    "glow": {"white": "ffd968", "black": "ff7a4a", "rough": .3, "metal": 0, "glow": 1},
}
WORN = {"white": "fffaea", "black": "a9aeb4"}
SIZES = {"pawn": .9}


def plinth():
    toys.plinth(lambda: star(4), 20)


def pawn():
    """A soldier in a round helmet with a net."""
    z = toys.soldier()
    people.hair("hair", z, .24, 0)
    profile = [(.31, z - .02), (.335, z + .0), (.325, z + .14), (.25, z + .3), (.12, z + .38), (.01, z + .4)]
    lathe("cloth", profile, segments=24)
    detail(ring("ink", (0, 0, z), .333, .012))
    for way in (-1, 1):
        for i in range(12):
            detail(tube("strap", [((r + .003) * math.cos(a), (r + .003) * math.sin(a), h) for (r, h), a in zip(profile[1:5], np.linspace(0, way * .9, 4) + math.tau * i / 12)], [.008] * 4, sides=5))
    for x in (-1, 1):
        detail(tube("leather", [(x * .245, .06, z), (x * .19, .12, z - .16), (0, .18, z - .22)], [.014] * 3, sides=5))


def rook():
    """A tank with a round turret and battlements."""
    line = [(-.86, .7), (-.66, .44), (.62, .44), (.88, .72), (.7, .94), (-.7, .94)]
    for x in (-1, 1):
        track(line, x * .56, .3, "ink", "steel")
        plate("cloth", [(-.88, .9), (.8, .9), (.9, .84), (.92, .9), (.74, 1.02), (-.84, 1.02)], .38, x * .56, .015)
        for i, y in enumerate((-.48, -.16, .16, .48)):
            wheel((x * .7, y, .62), .155, .08, "ink", "steel", "cloth", 5, 0)
        for y in (-.68, .7):
            wheel((x * .7, y, .74), .09, .07, "ink", "steel", "brass", 0, 0)
        box("strap", (x * .58, -.44, 1.09), (.24, .42, .12), bevel=.02)
        for y in (-.54, -.34):
            detail(box("leather", (x * .58, y, 1.152), (.24, .035, .01), (0, 0, 0), 0))
        rod("steel", (x * .56, .7, 1.0), (x * .56, .7, 1.1), .03, sides=6)
        rod("steel", (x * .56, .66, 1.12), (x * .56, .78, 1.12), .075, sides=12)
        rod("glow", (x * .56, .7, 1.12), (x * .56, .79, 1.12), .06, sides=12)
    plate("cloth", [(-.78, .6), (.66, .56), (.86, .74), (.5, 1.14), (-.74, 1.14)], .84, 0, .04)
    box("ink", (.2, .69, .97), (.24, .05, .08), (-48, 0, 0), .01)
    for x, y in ((-.36, .4), (.36, .4), (-.36, -.6), (.36, -.6), (0, .42)):
        detail(ball("steel", (x, y, 1.142), .02, segments=6))
    for i in range(6):
        detail(box("ink", (0, -.5 - .035 * i, 1.142), (.5, .014, .012), (0, 0, 0), 0))
    lathe("steel", [(.47, 1.12), (.47, 1.18), (.01, 1.18)], segments=24)
    lathe("cloth", [(.52, 1.16), (.54, 1.2), (.48, 1.52), (.4, 1.58), (.01, 1.6)], (0, -.04, 0), 24)
    lathe("collar", [(.535, 1.24), (.55, 1.25), (.532, 1.34), (.52, 1.34)], (0, -.04, 0), 24)
    box("cloth", (0, .42, 1.38), (.34, .22, .26), bevel=.04)
    rod("steel", (0, .44, 1.38), (0, 1.02, 1.45), .075, .065, 14)
    rod("steel", (0, .96, 1.443), (0, 1.12, 1.462), .095, sides=14)
    detail(ball("ink", (0, 1.125, 1.463), .055, (1, .3, 1), 10))
    for x, y, a in around(6, .36, math.pi / 6):
        box("cloth", (x, y - .04, 1.7), (.17, .24, .24), (0, 0, math.degrees(a)), .025)
        detail(ball("brass", (x * 1.24, y * 1.24 - .04, 1.72), .022, segments=6))
    lathe("steel", [(.2, 1.58), (.2, 1.64), (.16, 1.67), (.01, 1.67)], (0, -.04, 0), 16)
    detail(ring("ink", (0, -.04, 1.67), .1, .012))
    rod("steel", (-.3, -.42, 1.4), (-.34, -.5, 2.24), .016, .01, 6)
    ball("glow", (-.34, -.5, 2.26), .04, segments=8)


def knight():
    """A messenger on a motorcycle that jumps over a hill."""
    clay("cloth", lambda: [ball("cloth", (0, -.26, .44), .44, (1, 1.2, .72), 14), ball("cloth", (.26, .14, .42), .26, (1, 1, .7), 12), ball("cloth", (-.24, -.62, .42), .24, (1, 1, .7), 12)], .035, 3, 260)
    for i in range(12):
        a = i * 2.4
        x, y = .42 * math.cos(a) * (.5 + .5 * (i % 3) / 2), -.26 + .5 * math.sin(a) * (.5 + .5 * (i % 3) / 2)
        detail(tube("collar", [(x, y, .62), (x + .02, y, .74)], [.02, .004], sides=5))
    from figures import parts
    first = len(parts)
    for y in (.64, -.62):
        wire_wheel((0, y, .34), .34, "ink", "steel", .11)
        loft("cloth", [(0, y + .36 * math.cos(a), .34 + .4 * math.sin(a)) for a in (.35, .9, 1.57, 2.3, 2.9)], [(.08, .015)] * 5, 8, 2)
    loft("cloth", [(0, .34, .92), (0, .12, .88), (0, -.12, .8)], [(.09, .1), (.14, .13), (.08, .07)], 12, 3)
    for x in (-1, 1):
        detail(tube("brass", [(x * .13, .3, .92), (x * .155, .12, .9), (x * .1, -.08, .82)], [.014] * 3, sides=5))
        rod("steel", (x * .1, .64, .34), (x * .1, .4, 1.04), .032, sides=8)
        rod("steel", (x * .09, -.62, .34), (x * .09, -.1, .42), .03, sides=8)
        rod("steel", (x * .09, -.62, .34), (x * .07, -.2, .78), .026, sides=8)
        tube("steel", [(x * .05, .38, 1.06), (x * .24, .34, 1.12), (x * .38, .22, 1.1)], [.026] * 3, 7, 2)
        rod("ink", (x * .32, .27, 1.11), (x * .42, .18, 1.09), .038, sides=8)
        box("leather", (x * .2, -.62, .74), (.14, .34, .26), bevel=.035)
        for y in (-.7, -.54):
            detail(box("strap", (x * .272, y, .76), (.01, .03, .24), (0, 0, 0), 0))
        # The rider.
        arm("cloth", (x * .2, -.1, 1.52), (x * .36, .02, 1.3), (x * .34, .2, 1.16), .082, "collar")
        loft("cloth", [(x * .1, -.24, 1.02), (x * .2, .08, .98), (x * .2, .12, .84)], [(.11, .11), (.1, .1), (.08, .08)], 10, 3)
        clay("leather", lambda: [tube("leather", [(x * .2, .11, .86), (x * .2, .02, .6), (x * .2, .02, .5)], [.085, .075, .08], 9, 3), ball("leather", (x * .2, .1, .48), .075, (1, 1.6, .7), 9)], .02, 2, 110)
    for z in (.36, .43, .5, .57):
        box("steel", (0, .06, z), (.22, .24, .045), bevel=.01)
    lathe("steel", [(.11, .58), (.12, .62), (.08, .7), (.01, .7)], (0, .06, 0), 12)
    tube("steel", [(.13, .12, .42), (.17, -.2, .3), (.17, -.86, .34)], [.035, .045, .055], 9, 3)
    clay("leather", lambda: [tube("leather", [(0, -.12, .92), (0, -.36, .92), (0, -.52, .98)], [.07, .13, .07], 10, 3)], .024, 2, 100)
    aim(lathe("steel", [(.1, -.08), (.11, .0), (.11, .04)], segments=14), (0, .54, .98), (0, 1, 0))
    aim(lathe("glow", [(.095, .0), (.09, .05), (.05, .075), (.01, .08)], segments=14), (0, .54, .98), (0, 1, 0))
    loft("cloth", [(0, -.32, .98), (0, -.26, 1.2), (0, -.12, 1.42), (0, -.06, 1.58)], [(.17, .15), (.18, .15), (.22, .15), (.08, .08)], 14, 3)
    detail(tube("leather", [(.19 * math.cos(a), -.26 + .16 * math.sin(a), 1.16) for a in np.linspace(0, math.tau, 15)], [.025] * 15, sides=6))
    box("strap", (-.06, -.42, 1.3), (.3, .14, .26), (24, 0, 0), .03)
    detail(box("leather", (-.06, -.5, 1.34), (.31, .02, .12), (24, 0, 0), 0))
    toys.pilot((0, .0, 1.76))
    from mathutils import Matrix
    lean = Matrix.Translation((0, .02, .74)) @ Matrix.Rotation(math.radians(20), 4, "X")
    for part in parts[first:]:
        part.matrix_basis = lean @ part.matrix_basis


def bishop():
    """A radio operator with a soft cap that hangs to one side."""
    z = toys.operator()
    clay("collar", lambda: [ball("collar", (.05, -.02, z + .2), .29, (1.12, 1.05, .46), 14), ball("collar", (.2, 0, z + .16), .17, (1, 1, .55), 12), ball("collar", (0, 0, z + .12), .25, (1, 1, .4), 14)], .028, 2, 260)
    lathe("leather", [(.25, z + .06), (.262, z + .07), (.262, z + .115), (.25, z + .125)], segments=22)
    ball("collar", (.05, -.02, z + .35), .035, segments=6)
    ball("brass", (-.13, .225, z + .19), .045, (1, .6, 1), 8)


def queen():
    """An aeroplane with one pair of wings, a glass roof and a crown."""
    toys.stand(high=1.8)
    loft("cloth", [(0, .84, 2.06), (0, .5, 2.05), (0, 0, 2.02), (0, -.5, 1.98), (0, -.98, 1.96)], [(.2, .2), (.25, .25), (.23, .25), (.13, .16), (.04, .06)], 16, 3)
    loft("collar", [(0, .8, 1.95), (0, .3, 1.83), (0, -.3, 1.83)], [(.12, .06), (.2, .07), (.08, .04)], 10, 3)
    rod("steel", (0, .78, 2.06), (0, .92, 2.07), .215, .2, 18)
    for x, y, a in around(9, .14):
        detail(ball("ink", (x, .925, 2.07 + y), .034, segments=6))
    for x, y, a in around(12, .24):
        detail(box("ink", (x, .7, 2.055 + y), (.02, .12, .02), (0, -math.degrees(a), 0), 0))
    toys.propeller((0, .96, 2.075), .52)
    for y in (-.7, -.4, -.1, .5):
        r = np.interp(y, (-.98, -.5, 0, .5), (.05, .145, .24, .25))
        detail(aim(ring("ink", (0, 0, 0), r, .007), (0, y, np.interp(y, (-.98, 0, .5), (1.96, 2.02, 2.05))), (0, 1, .05)))
    wing("cloth", (0, .26, 1.94), 1.02, .28, .05, .13, .05, .55, "collar", 6)
    wing("cloth", (0, -.84, 2.0), .44, .15, .026, .02, .04, .6, "collar", 0)
    plate("collar", [(-.66, 2.04), (-1.02, 2.0), (-1.08, 2.28), (-1.0, 2.42), (-.86, 2.36)], .045, 0, .015)
    for x in (-1, 1):
        ball("glow", (x * 1.02, .22, 2.075), .04, segments=8)
        rod("steel", (x * .34, .3, 1.94), (x * .36, .34, 1.66), .028, sides=6)
        wheel((x * .37, .34, 1.62), .12, .08, "ink", "steel", "brass", 0, 0)
    # The pilot sits under a frame of steel.
    toys.pilot((0, .02, 2.36))
    for y, r in ((.2, .15), (.02, .24), (-.2, .2)):
        tube("steel", [(r * math.cos(a), y, 2.2 + 1.45 * r * math.sin(a)) for a in np.linspace(0, math.pi, 9)], [.014] * 9, 5, 1)
    for a in (.7, math.pi / 2, math.pi - .7):
        tube("steel", [(r * math.cos(a), y, 2.2 + 1.45 * r * math.sin(a)) for y, r in ((.34, .07), (.2, .15), (.02, .24), (-.2, .2), (-.42, .1))], [.013] * 5, 5, 2)
    crown("brass", 2.55, .19, 6, .32, "glow", 1.6, .02)


def king():
    """An officer whose cap wears the crown."""
    z = toys.officer()
    toys.cap(z + .1, .2, .42)
    crown("brass", z + .36, .3, 7, .36, "glow", 1.4)
    ball("collar", (0, 0, z + .46), .22, (1, 1, .8), 14)
    ball("brass", (0, 0, z + .7), .06, segments=8)
