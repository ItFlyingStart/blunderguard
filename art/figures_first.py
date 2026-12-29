"""Toy figures from the years of the first aeroplanes and tanks.

They carry lanterns, maps and a crown, and no sign of any country.
"""


import numpy as np

import people
import toys
from figures import ball, box, lathe, parts, plate, ring, rod, tube
from machines import track, wheel, wing
from organic import Robe, around, clay, detail, loft
from people import aim, bridle, crown, horse, leaf

SLOTS = {
    "cloth": {"white": "cdbb8c", "black": "4d5f75", "rough": .65, "metal": 0},
    "collar": {"white": "f4ead2", "black": "8593a3", "rough": .65, "metal": 0},
    "strap": {"white": "a8834f", "black": "6d5a50", "rough": .6, "metal": 0},
    "leather": {"white": "8a5a35", "black": "46342f", "rough": .45, "metal": 0},
    "wood": {"white": "e6d3a8", "black": "39434f", "rough": .5, "metal": 0},
    "brass": {"white": "ddaa48", "black": "c98a58", "rough": .28, "metal": .4},
    "steel": {"white": "a9aaa4", "black": "76828e", "rough": .38, "metal": .35},
    "coat": {"white": "f2e6cc", "black": "4b4a53", "rough": .5, "metal": 0},
    "hair": {"white": "7a4f30", "black": "2a2528", "rough": .5, "metal": 0},
    "skin": {"white": "efc4a0", "black": "d09c7c", "rough": .55, "metal": 0},
    "lip": {"white": "bd7462", "black": "94584c", "rough": .5, "metal": 0},
    "ink": {"white": "40362e", "black": "171a20", "rough": .5, "metal": 0},
    "glow": {"white": "ffcf5a", "black": "ff9a3c", "rough": .3, "metal": 0, "glow": 1},
}
WORN = {"white": "fff6e0", "black": "a5afba"}
SIZES = {"pawn": .9}


def plinth():
    toys.plinth(leaf, 16)


def pawn():
    """A soldier under a wide brim."""
    z = toys.soldier()
    people.hair("hair", z, .24, 0)
    lathe("cloth", [(.43, z + .06), (.445, z + .085), (.3, z + .14), (.265, z + .28), (.17, z + .35), (.01, z + .37)], segments=24)
    detail(ring("ink", (0, 0, z + .068), .43, .012))
    lathe("strap", [(.298, z + .14), (.306, z + .15), (.292, z + .2), (.28, z + .2)], segments=24)


def rook():
    """An early tank: tracks all the way around, and a tower on top."""
    line = [(-.92, .72), (-.62, .43), (.5, .43), (.98, 1.0), (.98, 1.12), (.7, 1.36), (-.52, 1.2), (-.92, .9)]
    for x in (-1, 1):
        track(line, x * .54, .2, "ink", "steel")
        inner = [(y * .88, .9 + (z - .9) * .82) for y, z in line]
        plate("cloth", inner, .3, x * .54, .02)
        for y, z in ((-.6, .8), (-.3, .62), (0, .6), (.3, .66), (.6, 1.0), (.4, 1.16), (0, 1.12), (-.4, 1.04)):
            detail(ball("brass", (x * .692, y, z), .022, segments=6))
        # A side tower with a lamp instead of a gun.
        box("cloth", (x * .76, .08, .92), (.26, .46, .36), bevel=.03, taper=.92)
        rod("steel", (x * .8, .24, .95), (x * .8, .5, .97), .09, .11, 12)
        rod("glow", (x * .8, .46, .97), (x * .8, .515, .97), .085, sides=12)
        detail(box("ink", (x * .892, .04, .98), (.01, .2, .04), (0, 0, 0), 0))
        for y in (-.1, .26):
            for z in (.8, 1.04):
                detail(ball("brass", (x * .892, y - .02, z), .018, segments=6))
    box("cloth", (0, 0, .98), (.8, 1.2, .72), bevel=.03)
    for y in (-.4, .0, .4):
        detail(box("ink", (0, y, 1.342), (.8, .014, .01), (0, 0, 0), 0))
    for x in (-.25, 0, .25):
        detail(box("ink", (x, .602, 1.02), (.14, .012, .05), (0, 0, 0), 0))
        for z in (.8, 1.2):
            detail(ball("brass", (x, .602, z), .02, segments=6))
    box("cloth", (0, .1, 1.52), (.86, .72, .38), bevel=.03, taper=.96)
    for x in (-.2, .2):
        box("ink", (x, .455, 1.56), (.2, .04, .07), bevel=.01)
        box("steel", (x, .47, 1.63), (.24, .06, .03), (-20, 0, 0), .008)
    box("brass", (0, .1, 1.7), (.9, .76, .04), bevel=.01)
    for x in (-.33, 0, .33):
        for y in (-.17, .37):
            box("cloth", (x, y, 1.82), (.21, .2, .22), bevel=.02)
            detail(ball("brass", (x, y + (.102 if y > 0 else -.102), 1.82), .022, segments=6))
    for x in (-.33, .33):
        box("cloth", (x, .1, 1.82), (.21, .18, .22), bevel=.02)
    rod("steel", (0, -.42, 1.3), (0, -.42, 1.86), .08, sides=10)
    rod("ink", (0, -.42, 1.8), (0, -.42, 1.9), .1, sides=10)
    plate("wood", [(-.96, .84), (-.7, .56), (-.64, .6), (-.9, .92)], .6, 0, .02)


def knight():
    """A scout's horse with a rolled blanket and two bags."""
    turn = horse("coat", "hair", "leather", 24, faces=1800)
    bridle(turn, "leather", "brass")
    first = len(parts)
    # The saddle sits on the horse and leans with it.
    seat = Robe([(.78, .43, .4, -.14), (1.0, .42, .38, -.14), (1.24, .37, .34, -.14), (1.42, .26, .3, -.14), (1.52, .08, .26, -.14)])
    for way in (0, 180):
        seat.cloth("cloth", .86, 1.51, 0, 0, start=way - 52, end=way + 52, lift=.03, thick=.03, around=8, rows=5)
        detail(tube("brass", [seat.at(way + d, .89, .06) for d in np.linspace(-50, 50, 8)], [.018] * 8, sides=6))
        side = 1 if way == 0 else -1
        box("leather", (side * .5, -.36, 1.02), (.16, .34, .32), bevel=.04)
        box("strap", (side * .53, -.36, 1.12), (.14, .36, .14), bevel=.03)
        for y in (-.44, -.28):
            detail(box("leather", (side * .605, y, 1.08), (.012, .035, .2), (0, 0, 0), 0))
            detail(ball("brass", (side * .608, y, 1.04), .022, segments=6))
        tube("leather", [(side * .4, .02, 1.24), (side * .46, .04, .98)], [.022] * 2, 6, 1)
        ring("brass", (side * .47, .04, .92), .06, .016, (90, 0, 90))
    clay("leather", lambda: [tube("leather", [(0, .16, 1.58), (0, 0, 1.52), (0, -.24, 1.54), (0, -.34, 1.64)], [.13, .17, .19, .12], 12, 3)], .03, 2, 180)
    aim(lathe("collar", [(.1, -.34), (.11, -.3), (.11, .3), (.1, .34), (.01, .34)], segments=14), (0, -.48, 1.6), (1, 0, 0))
    for x in (-.18, .18):
        aim(ring("leather", (0, 0, 0), .112, .018), (x, -.48, 1.6), (1, 0, 0))
    aim(lathe("cloth", [(.07, -.3), (.07, .3), (.01, .3)], segments=12), (0, -.38, 1.74), (1, 0, 0))
    lean = turn_matrix(turn)
    for part in parts[first:]:
        part.matrix_basis = lean @ part.matrix_basis


def turn_matrix(turn):
    """The movement of a horse that stands up, as a matrix."""
    o = np.array(turn((0, 0, 0)))
    cols = [np.array(turn(e)) - o for e in ((1, 0, 0), (0, 1, 0), (0, 0, 1))]
    return people.Matrix([[*(float(c[i]) for c in cols), float(o[i])] for i in range(3)] + [[0, 0, 0, 1]])


def bishop():
    """A radio operator in a round cap."""
    z = toys.operator()
    lathe("cloth", [(.255, z + .1), (.27, z + .12), (.28, z + .26), (.25, z + .34), (.01, z + .38)], segments=22)
    lathe("strap", [(.272, z + .11), (.285, z + .12), (.285, z + .17), (.274, z + .18)], segments=22)
    loft("ink", [(-.16, .2, z + .12), (0, .33, z + .08), (.16, .2, z + .12)], [(.03, .012), (.08, .014), (.03, .012)], 8, 3)
    ball("brass", (0, .275, z + .24), .04, (1, .6, 1), 8)


def queen():
    """An early aeroplane with two pairs of wings and a crown."""
    toys.stand()
    loft("cloth", [(0, .78, 2.1), (0, .4, 2.06), (0, -.2, 1.99), (0, -.95, 1.92)], [(.2, .2), (.22, .22), (.18, .19), (.05, .07)], 14, 3)
    rod("steel", (0, .7, 2.09), (0, .86, 2.11), .2, .17, 16)
    for x, y, a in around(8, .13):
        detail(ball("ink", (x, .865, 2.11 + y), .03, segments=6))
    toys.propeller((0, .9, 2.115), .5)
    for y in np.linspace(-.8, .3, 7):
        r = np.interp(y, (-.95, -.2, .4), (.07, .19, .222))
        detail(aim(ring("ink", (0, 0, 0), r, .007), (0, y, np.interp(y, (-.95, -.2, .4), (1.92, 1.99, 2.06))), (0, 1, .09)))
    for z, span in ((1.82, .88), (2.5, 1.0)):
        wing("collar", (0, .32, z), span, .21, .032, .03, 0, .95, "strap", 6)
    for x in (-1, 1):
        for y in (.2, .45):
            rod("wood", (x * .72, y, 1.86), (x * .8, y, 2.5), .024, sides=6)
            rod("wood", (x * .16, y, 2.2), (x * .22, y, 2.49), .022, sides=6)
        tube("steel", [(x * .74, .32, 1.86), (x * .2, .32, 2.48)], [.009] * 2, 5, 1)
        tube("steel", [(x * .78, .32, 2.48), (x * .2, .32, 1.9)], [.009] * 2, 5, 1)
        # The wheels of the aeroplane.
        rod("wood", (x * .1, .42, 1.88), (x * .24, .46, 1.56), .024, sides=6)
        wheel((x * .28, .46, 1.52), .13, .07, "ink", "steel", "brass", 0, 0)
    rod("wood", (-.28, .46, 1.52), (.28, .46, 1.52), .02, sides=6)
    wing("collar", (0, -.86, 1.95), .42, .14, .022, 0, 0, .8, None, 3)
    plate("strap", [(-.7, 1.97), (-1.04, 1.95), (-1.1, 2.24), (-1.0, 2.4), (-.84, 2.32)], .035, 0, .012)
    lathe("leather", [(.17, 2.12), (.18, 2.17), (.14, 2.19)], (0, -.12, 0), 16)
    toys.pilot((0, -.12, 2.36))
    lathe("strap", [(.13, 2.52), (.13, 2.56), (.01, 2.56)], (0, .32, 0), 14)
    crown("brass", 2.55, .2, 6, .3, "glow", 1.55, .32)


def king():
    """An officer with a tall cap, a crown around it and a plume."""
    z = toys.officer()
    lathe("collar", [(.28, z + .1), (.295, z + .12), (.3, z + .2), (.28, z + .22)], segments=22)
    lathe("cloth", [(.285, z + .2), (.27, z + .6), (.24, z + .64), (.01, z + .66)], segments=22)
    loft("ink", [(-.2, .18, z + .12), (0, .39, z + .08), (.2, .18, z + .12)], [(.03, .013), (.09, .016), (.03, .013)], 8, 3)
    crown("brass", z + .22, .3, 7, .3, "glow", 1.25, 0, 0)
    ball("glow", (0, .28, z + .44), .07, (1, .6, 1), 10)
    ball("brass", (0, .2, z + .66), .06, segments=8)
    for x in (-.07, 0, .07):
        people.feather("collar", [(x * .6, .18, z + .64), (x * 1.6, .08, z + .98), (x * 3, -.2, z + 1.08), (x * 3.6, -.42, z + .84)], .13, "strap", .05)
