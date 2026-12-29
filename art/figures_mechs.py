"""Mechs that stand like chess pieces, and drive or fly when they move.

The shapes and colours are an original design. A pawnmove is what a pawn looks
like on its way to another square.
"""

import math


from figures import ball, box, lathe, plate, ring, rod, tube
from figures_robots import armour, around, bolt, core, detail, fist, joint, limb, pauldron, seams, tilt, visor
from machines import track, wheel, wing
from organic import loft

SLOTS = {
    "shell": {"white": "f3efe6", "black": "3b4b47", "rough": .32, "metal": 0},
    "trim": {"white": "e87a26", "black": "a9bf2f", "rough": .32, "metal": 0},
    "alloy": {"white": "a9b2ba", "black": "8b9894", "rough": .32, "metal": .45},
    "dark": {"white": "4a5058", "black": "20292a", "rough": .5, "metal": .15},
    "tyre": {"white": "3a3d43", "black": "191d1f", "rough": .75, "metal": 0},
    "ink": {"white": "26292e", "black": "0e1213", "rough": .6, "metal": 0},
    "glow": {"white": "4ff0a8", "black": "ff3b52", "rough": .3, "metal": 0, "glow": 1},
}
WORN = {"white": "fffaf0", "black": "a9bdb4"}
SIZES = {"pawn": .9}


def plinth():
    lathe("shell", [(.93, 0), (.98, .05), (.98, .15), (.93, .2)], segments=32)
    lathe("dark", [(.92, .18), (.92, .27), (.86, .29)], segments=32)
    lathe("shell", [(.88, .27), (.88, .35), (.82, .42), (.01, .42)], segments=32)
    # A landing place with hazard stripes and arrows.
    for x, y, a in around(20, .982):
        detail(box("trim", (x, y, .1), (.03, .12, .11), (28, 0, math.degrees(a)), 0))
    for x, y, a in around(24, .922):
        detail(box("glow" if round(a * 24 / math.tau) % 3 == 0 else "alloy", (x, y, .235), (.025, .09, .045), (0, 0, math.degrees(a)), 0))
    for r, slot in ((.76, "trim"), (.72, "dark"), (.5, "dark")):
        detail(ring(slot, (0, 0, .42), r, .014))
    for x, y, a in around(4, .61):
        for w in (-1, 1):
            detail(tube("trim", [(x * 1.1, y * 1.1, .422), (x * .9 - w * .1 * math.sin(a), y * .9 + w * .1 * math.cos(a), .422)], [.02] * 2, sides=5))


def vents(at, wide, count, gap=.05, turn=(0, 0, 0), slot="ink"):
    for i in range(count):
        detail(box(slot, (at[0], at[1], at[2] + gap * (i - (count - 1) / 2)), (wide, .03, gap * .42), turn, 0))


def lamp(at, r, way=1):
    """A head light in a ring."""
    x, y, z = at
    rod("alloy", (x, y - .06 * way, z), (x, y + .02 * way, z), r * 1.3, sides=14)
    rod("glow", (x, y - .04 * way, z), (x, y + .04 * way, z), r, sides=12)


def pawn():
    """A small helper: the front of a car is its chest."""
    for x in (-1, 1):
        armour("shell", (x * .25, .08, .54), (.32, .56, .24), taper=.82)
        armour("trim", (x * .25, .25, .6), (.24, .2, .14), taper=.7, bevel=.03)
        limb([(x * .23, 0, .62), (x * .22, 0, .92)], .11)
        wheel((x * .5, -.12, 1.24), .27, .17)
        armour("shell", (x * .5, -.1, 1.5), (.26, .42, .12), (0, x * 14, 0), .8, .04)
        limb([(x * .5, .02, 1.12), (x * .54, .2, .98), (x * .38, .4, .98)], .08)
        fist((x * .34, .43, .98), .11)
        lamp((x * .22, .4, 1.22), .075)
    # The bonnet slopes like the nose of a car.
    plate("shell", [(-.3, .92), (.3, .9), (.4, 1.06), (.4, 1.28), (.22, 1.52), (-.3, 1.56)], .72, 0, .06)
    armour("trim", (0, .33, 1.42), (.2, .3, .06), (-52, 0, 0), .9, .02)
    armour("alloy", (0, .4, 1.02), (.66, .1, .11), bevel=.03)
    vents((0, .405, 1.18), .24, 3, .045)
    armour("dark", (0, -.34, 1.22), (.42, .16, .46), taper=.85)
    for x in (-1, 1):
        rod("alloy", (x * .12, -.42, .98), (x * .12, -.46, 1.5), .05, sides=8)
        detail(ball("ink", (x * .12, -.465, 1.51), .036, segments=6))
    rod("dark", (0, 0, 1.52), (0, 0, 1.64), .17, sides=12)
    armour("shell", (0, 0, 1.86), (.62, .56, .46), taper=.84, bevel=.1)
    armour("dark", (0, .16, 1.88), (.52, .28, .28), taper=.86, bevel=.05)
    for x in (-1, 1):
        ball("glow", (x * .13, .3, 1.88), .085, (1, .5, 1), 12)
        rod("alloy", (x * .28, 0, 1.84), (x * .36, 0, 1.84), .12, .1, 12)
        detail(ring("trim", (x * .355, 0, 1.84), .06, .016, (0, 90, 0)))
    armour("trim", (0, -.02, 2.1), (.2, .46, .08), taper=.8, bevel=.03)
    rod("alloy", (.2, -.16, 2.06), (.24, -.22, 2.44), .022, .014, 6)
    ball("glow", (.24, -.22, 2.46), .045, segments=8)


TRACK = [(-.8, .74), (-.6, .44), (.58, .44), (.84, .76), (.62, 1.08), (-.66, 1.08)]


def tank(barrels, turret):
    """The lower half of a tank: tracks, wheels and a hull."""
    for x in (-1, 1):
        track(TRACK, x * .62, .34)
        plate("shell", [(-.84, 1.02), (.76, 1.02), (.66, 1.18), (-.72, 1.18)], .42, x * .62, .03)
        plate("trim", [(.46, 1.06), (.84, .98), (.92, .84), (.98, .86), (.86, 1.1), (.5, 1.2)], .38, x * .62, .015)
        for y in (-.5, -.17, .17, .5):
            rod("alloy", (x * .78, y, .66), (x * .82, y, .66), .15, sides=12)
            detail(ring("dark", (x * .822, y, .66), .095, .018, (0, 90, 0)))
            detail(ball("trim", (x * .822, y, .66), .04, (.4, 1, 1), 8))
        rod("alloy", (x * .78, .66, .8), (x * .82, .66, .8), .1, sides=10)
        for y in (-.4, 0, .36):
            detail(box("ink", (x * .62, y, 1.182), (.3, .02, .012), (0, 0, 0), 0))
    plate("shell", [(-.7, .66), (.66, .62), (.86, .84), (.52, 1.26), (-.7, 1.26)], .92, 0, .05)
    vents((0, .73, 1.0), .5, 3, .06, (-40, 0, 0))
    for x in (-1, 1):
        lamp((x * .32, .82, .88), .06)
        rod("alloy", (x * .26, -.72, 1.0), (x * .26, -.86, 1.04), .1, .11, 10)
        detail(ball("ink", (x * .26, -.86, 1.04), .075, (1, .3, 1), 8))


def rook():
    """A tank whose tower has battlements, two eyes and two barrels."""
    tank(2, True)
    lathe("dark", [(.52, 1.22), (.52, 1.3), (.01, 1.3)], segments=20)
    armour("shell", (0, -.06, 1.56), (1.16, 1.0, .54), taper=.86, bevel=.08)
    armour("dark", (0, .38, 1.6), (.76, .16, .26), bevel=.03)
    visor_y = .47
    for x in (-1, 1):
        ball("glow", (x * .2, visor_y, 1.62), .1, (1.35, .45, .75), 12)
        rod("alloy", (x * .52, .1, 1.52), (x * .52, .86, 1.56), .1, sides=12)
        rod("dark", (x * .52, .78, 1.555), (x * .52, .98, 1.565), .14, sides=12)
        rod("glow", (x * .52, .9, 1.56), (x * .52, .985, 1.565), .075, sides=10)
        for t in (.3, .42, .54):
            detail(ring("trim", (x * .52, t, 1.535), .1, .014, (90, 0, 0)))
        armour("trim", (x * .56, -.08, 1.58), (.22, .5, .34), taper=.85, bevel=.04)
        for y in (-.4, .02):
            armour("shell", (x * .37, y, 1.94), (.28, .26, .24), taper=.92, bevel=.035)
            detail(box("trim", (x * .515, y, 1.95), (.02, .15, .1), (0, 0, 0), 0))
    armour("shell", (0, -.46, 1.94), (.24, .16, .24), bevel=.035)
    lathe("alloy", [(.24, 1.82), (.24, 1.88), (.18, 1.92), (.01, 1.92)], (0, -.18, 0), 16)
    ball("glow", (0, -.18, 1.92), .1, (1, 1, .7), 10)
    vents((0, -.575, 1.58), .56, 4, .07)
    rod("alloy", (-.3, -.5, 1.8), (-.34, -.56, 2.3), .018, .01, 6)


def knight():
    """A motorcycle on its back wheel, with the head of a horse."""
    wheel((0, -.46, .8), .38, .24, treads=22)
    wheel((0, .66, 1.2), .33, .2, treads=20)
    for x in (-1, 1):
        rod("alloy", (x * .18, -.46, .8), (x * .2, .02, 1.02), .06, .07, 8)
        rod("alloy", (x * .16, .66, 1.2), (x * .16, .28, 1.86), .055, sides=8)
        for t in (.35, .45, .55):
            detail(ring("dark", (x * .16, .66 - .38 * t, 1.2 + .66 * t), .055, .014, (-30, 0, 0)))
        tube("alloy", [(x * .24, .16, .92), (x * .28, -.2, .98), (x * .3, -.62, 1.22), (x * .3, -.94, 1.4)], [.06, .075, .09, .11], 10, 3)
        detail(ball("ink", (x * .3, -.955, 1.41), .08, segments=8))
        for i in range(5):
            detail(box("ink", (x * .285, .06 - .06 * i, .98), (.02, .025, .26), (20, 0, 0), 0))
        plate("trim", [(-.4, 1.36), (.18, 1.24), (.34, 1.42), (.02, 1.56)], .06, x * .245, .015)
    plate("shell", [(-.66, 1.24), (-.3, 1.02), (.3, 1.08), (.46, 1.4), (.08, 1.66), (-.42, 1.5)], .44, 0, .07)
    armour("dark", (0, -.04, .98), (.4, .46, .32), (20, 0, 0), bevel=.04)
    armour("dark", (0, -.3, 1.52), (.36, .5, .12), (-12, 0, 0), .9, .05)
    plate("shell", [(-1.0, 1.72), (-.9, 1.6), (-.5, 1.42), (-.36, 1.5), (-.62, 1.62)], .3, 0, .03)
    rod("glow", (-.1, -.96, 1.66), (.1, -.96, 1.66), .045, sides=8)
    plate("trim", [(.36, 1.5), (.66, 1.62), (.98, 1.5), (1.02, 1.38), (.7, 1.52), (.4, 1.42)], .2, 0, .02)
    # The neck and the head.
    tube("dark", [(0, .08, 1.5), (0, .2, 1.8), (0, .18, 2.1)], [.22, .17, .15], 10, 3)
    for y, z, w, turn in ((.2, 1.62, .44, 12), (.23, 1.81, .39, 2), (.22, 2.0, .35, -8)):
        armour("shell", (0, y, z), (w, .44, .17), (turn, 0, 0), .86, .05)
    armour("shell", (0, .32, 2.24), (.36, .46, .34), (-22, 0, 0), .82, .07)
    armour("shell", (0, .64, 2.08), (.27, .48, .24), (-26, 0, 0), .8, .05)
    armour("dark", (0, .84, 1.95), (.25, .16, .22), (-26, 0, 0), .9, .05)
    armour("alloy", (0, .54, 1.97), (.2, .48, .12), (-26, 0, 0), 1, .03)
    armour("trim", (0, .48, 2.35), (.12, .56, .07), (-25, 0, 0), .8, .02)
    for i, (y, z, turn) in enumerate(((-.02, 2.42, -10), (-.08, 2.2, -24), (-.08, 1.98, -38), (-.08, 1.76, -52))):
        armour("trim", (0, y, z), (.1, .16, .34), (turn + 40, 0, 0), .7, .02)
    for x in (-1, 1):
        ball("glow", (x * .175, .46, 2.27), .08, (.6, 1.3, .8), 10)
        plate("shell", [(.1, 2.36), (.28, 2.38), (.1, 2.76)], .08, x * .13, .02)
        detail(ball("ink", (x * .1, .91, 1.98), .032, segments=6))
        rod("dark", (x * .14, .3, 1.9), (x * .44, .18, 1.98), .035, sides=8)
        rod("trim", (x * .4, .195, 1.97), (x * .48, .165, 1.99), .05, sides=8)
    # A stand holds the front wheel in the air.
    rod("alloy", (0, .1, .42), (0, .06, .9), .1, .07, 10)
    lathe("dark", [(.26, .42), (.24, .48), (.12, .52), (.01, .52)], (0, .1, 0), 16)


def bishop():
    """A rocket whose nose is split by light, with a face behind glass."""
    lathe("glow", [(.16, .44), (.25, .56), (.01, .6)], segments=14)
    lathe("dark", [(.32, .5), (.34, .56), (.22, .76), (.01, .76)], segments=18)
    lathe("shell", [(.27, .72), (.37, .96), (.41, 1.3), (.4, 1.7), (.34, 1.96), (.01, 1.98)], segments=24)
    seams([(.375, .98), (.413, 1.3), (.403, 1.7), (.345, 1.95)], 6, "ink", .3, .01)
    for z, r in ((.9, .355), (1.2, .408), (1.92, .355)):
        lathe("trim", [(r - .02, z - .04), (r + .025, z - .03), (r + .025, z + .03), (r - .02, z + .04)], segments=24)
    for z in (1.04, 1.5):
        detail(ring("ink", (0, 0, z), .39 if z < 1.2 else .411, .01))
    # A window with two eyes.
    armour("alloy", (0, .34, 1.62), (.5, .16, .34), taper=.9, bevel=.07)
    armour("ink", (0, .38, 1.62), (.42, .12, .26), taper=.9, bevel=.05)
    for x in (-1, 1):
        ball("glow", (x * .1, .44, 1.62), .062, (1, .5, 1.25), 10)
        # Arms like clamps.
        joint((x * .43, .02, 1.42), .1)
        limb([(x * .44, .02, 1.42), (x * .56, .14, 1.2), (x * .4, .38, 1.12)], .065)
        fist((x * .34, .42, 1.1), .09)
        # Two halves of the nose.
        part = plate("trim", [(-.3, 1.96), (.3, 1.96), (.31, 2.16), (.21, 2.46), (0, 2.82), (-.21, 2.46), (-.31, 2.16)], .2, x * .16, .07)
        part["panels"] = True
        tilt(part, (0, 0, 1.96), (0, x * 4, 0))
        plate("shell", [(-.2, 1.98), (.2, 1.98), (.2, 2.16), (.1, 2.42), (0, 2.52), (-.1, 2.42), (-.2, 2.16)], .12, x * .28, .04)
    plate("glow", [(-.24, 1.96), (.24, 1.96), (.25, 2.16), (.15, 2.44), (0, 2.72), (-.15, 2.44), (-.25, 2.16)], .16, 0, .02)
    core((0, .43, 1.28), .06)
    for i in range(4):
        a = 45 + 90 * i
        for slot, line, w in (("shell", [(.3, 1.3), (.42, 1.24), (.7, .84), (.72, .46), (.58, .46), (.5, .7), (.26, .78)], .09), ("trim", [(.6, 1.0), (.72, .84), (.76, .43), (.6, .43), (.62, .7)], .115)):
            part = plate(slot, line, w, 0, .02)
            part.rotation_euler.z = math.radians(a)
        c, s = math.cos(math.radians(a + 90)), math.sin(math.radians(a + 90))
        rod("alloy", (.27 * c, .27 * s, .48), (.3 * c, .3 * s, .8), .06, .05, 8)
    armour("dark", (0, -.38, 1.5), (.3, .14, .5), taper=.85)
    for x in (-1, 1):
        rod("alloy", (x * .09, -.44, 1.2), (x * .09, -.44, 1.78), .06, sides=10)
        ball("glow", (x * .09, -.44, 1.18), .05, segments=8)


def queen():
    """A jet that stands on its tail. Its wings are her skirt."""
    lathe("dark", [(.24, .44), (.3, .5), (.26, .66), (.01, .66)], segments=18)
    lathe("shell", [(.28, .6), (.36, .9), (.33, 1.34), (.2, 1.62), (.23, 1.74), (.33, 1.86), (.2, 1.98), (.01, 2.0)], segments=24)
    seams([(.29, .62), (.363, .9), (.333, 1.34), (.204, 1.62)], 8, "ink", math.pi / 8, .009)
    for z, r in ((.98, .362), (1.56, .235)):
        ring("trim", (0, 0, z), r, .03)
    for i in range(8):
        big = i % 2 == 0
        wide = (.94 if i % 4 else .86) if big else .62
        for slot, line, w in (("shell" if big else "trim", [(.2, 1.56), (.44, 1.24), (wide, .78), (wide, .5), (.7 * wide, .6), (.22, .62)], .08),
                              ("trim" if big else "alloy", [(wide * .74, .97), (wide * 1.01, .79), (wide * 1.01, .48), (.88 * wide, .52), (.84 * wide, .78)], .105)):
            part = plate(slot, line, w, 0, .02)
            part.rotation_euler.z = i * math.pi / 4
            part["panels"] = slot == "shell"
        a = i * math.pi / 4 + math.pi / 2
        c, s = math.cos(a), math.sin(a)
        if big:
            ball("glow", (wide * 1.02 * c, wide * 1.02 * s, .64), .05, (1, 1, 2), 8)
            detail(tube("ink", [(.5 * wide * c - q * .045 * s, .5 * wide * s + q * .045 * c, .66) for q in (0,)] + [(.5 * wide * c, .5 * wide * s, 1.1)], [.05] * 2, sides=4))
        else:
            rod("alloy", (.4 * c, .4 * s, .46), (.36 * c, .36 * s, .84), .1, .085, 12)
            rod("glow", (.4 * c, .4 * s, .45), (.4 * c, .4 * s, .5), .075, sides=10)
    core((0, .27, 1.78), .07)
    for x in (-1, 1):
        # Air inlets are her shoulders.
        pauldron(x, (x * .34, 0, 1.8), .17, 30, False)
        plate("trim", [(-.02, 1.9), (-.3, 1.86), (-.56, 2.1), (-.5, 2.22), (-.2, 2.12)], .06, x * .3, .02)
        limb([(x * .4, 0, 1.8), (x * .54, .1, 1.52), (x * .26, .4, 1.44)], .058)
        fist((x * .18, .43, 1.44), .085)
    ball("glow", (0, .5, 1.56), .1, segments=12)
    rod("dark", (0, 0, 1.94), (0, 0, 2.14), .1, sides=12)
    ball("shell", (0, .0, 2.28), .24, (.95, 1.05, 1.08), 16)
    visor(2.29, .235, 1.8, .015, .11)
    armour("trim", (0, -.24, 2.26), (.1, .3, .34), (14, 0, 0), .7, .03)
    lathe("trim", [(.25, 2.4), (.3, 2.42), (.35, 2.54), (.3, 2.56), (.01, 2.52)], segments=22)
    for i, (x, y, a) in enumerate(around(8, 1, math.pi / 2)):
        blade = plate("alloy" if i % 2 else "trim", [(.25, 2.48), (.36, 2.48), (.56, 2.94), (.4, 2.7)], .11, 0, .02)
        blade.rotation_euler.z = a - math.pi / 2
        ball("glow", (.56 * x, .56 * y, 2.96), .06, segments=8)
    rod("shell", (0, 0, 2.5), (0, 0, 3.02), .15, .02, 14)
    ball("glow", (0, 0, 3.04), .07, segments=10)


def king():
    """The front of a truck, with arms, a cape of steel and two exhausts."""
    for x in (-1, 1):
        armour("shell", (x * .32, .12, .56), (.44, .7, .3), taper=.8, bevel=.05)
        armour("trim", (x * .32, .4, .58), (.34, .16, .2), taper=.8, bevel=.03)
        limb([(x * .31, .02, .68), (x * .3, .02, 1.02)], .15)
        armour("shell", (x * .31, .12, .92), (.34, .32, .34), taper=1.1, bevel=.05)
        wheel((x * .62, -.12, .8), .3, .18)
    armour("dark", (0, 0, 1.16), (.78, .56, .22))
    armour("shell", (0, .02, 1.64), (1.16, .8, .84), taper=1.08, bevel=.08)
    # The radiator, the bumper and the lights.
    armour("alloy", (0, .4, 1.58), (.62, .12, .66), bevel=.04)
    armour("ink", (0, .44, 1.58), (.5, .08, .54), bevel=.02)
    for i in range(5):
        box("alloy", (0, .48, 1.38 + .1 * i), (.48, .03, .035), bevel=.01)
    armour("alloy", (0, .46, 1.16), (1.1, .16, .18), taper=.9, bevel=.04)
    for x in (-1, 1):
        lamp((x * .45, .45, 1.42), .1)
        detail(box("trim", (x * .45, .43, 1.68), (.2, .03, .05), (0, 0, x * -8), 0))
        for z in (1.78, 1.86):
            detail(box("ink", (x * .45, .425, z), (.18, .02, .02), (0, 0, 0), 0))
    # The doors hang behind him like a cape.
    for x in (-1, 0, 1):
        part = armour("trim", (x * .4, -.56 + .05 * abs(x), 1.2), (.42, .1, 1.46), (5, 0, x * -14), .9, .03)
        for z in (.66, .84, 1.02):
            vents((x * .4, -.655 + .05 * abs(x) + (z - 1.2) * .08, z), .26, 2, .05, (5, 0, x * -14))
    rod("alloy", (0, -.58, 1.62), (0, -.72, 1.62), .24, .21, 6)
    rod("glow", (0, -.6, 1.62), (0, -.745, 1.62), .13, .11, 6)
    for x in (-1, 1):
        pauldron(x, (x * .68, 0, 1.96), .34)
        rod("alloy", (x * .5, -.42, 1.8), (x * .5, -.46, 2.66), .1, sides=12)
        rod("dark", (x * .5, -.455, 2.54), (x * .5, -.47, 2.78), .13, .14, 12)
        detail(ball("ink", (x * .5, -.47, 2.785), .11, (1, 1, .3), 10))
        for z in (2.1, 2.24, 2.38):
            detail(ring("ink", (x * .5, -.435, z), .102, .012))
        limb([(x * .84, .02, 1.9), (x * .9, .2, 1.56), (x * .66, .56, 1.42)], .12)
        armour("shell", (x * .8, .38, 1.5), (.25, .4, .25), (-20, 0, x * 34), .9, .05)
    fist((-.6, .64, 1.4), .15)
    fist((.6, .64, 1.4), .15)
    # A staff like a drive shaft.
    rod("alloy", (.6, .66, .42), (.6, .66, 2.24), .055, sides=10)
    for z in (.7, 1.0, 1.9):
        lathe("dark", [(.05, z - .06), (.09, z - .04), (.09, z + .04), (.05, z + .06)], (.6, .66, 0), 10)
    wheel_at = (.6, .66, 2.38)
    ring("trim", wheel_at, .18, .05, (90, 0, 0))
    ball("glow", wheel_at, .11, segments=12)
    # The cabin is his head.
    rod("dark", (0, 0, 2.06), (0, 0, 2.24), .2, sides=12)
    armour("shell", (0, 0, 2.46), (.66, .6, .46), taper=.86, bevel=.08)
    armour("ink", (0, .22, 2.5), (.54, .2, .22), (6, 0, 0), .88, .04)
    for x in (-1, 1):
        ball("glow", (x * .14, .325, 2.5), .07, (1.4, .4, .8), 10)
        rod("alloy", (x * .3, .04, 2.42), (x * .38, .04, 2.42), .13, .11, 12)
    armour("alloy", (0, .28, 2.33), (.34, .1, .12), taper=.8, bevel=.03)
    vents((0, .335, 2.33), .22, 2, .04)
    lathe("trim", [(.31, 2.66), (.35, 2.69), (.39, 2.86), (.33, 2.88), (.01, 2.84)], segments=22)
    for i in range(5):
        a = math.radians(30 + 30 * i)
        bolt((.375 * math.cos(a), .375 * math.sin(a), 2.78), .035, "glow")
    for x, y, a in around(6, 1, math.pi / 2):
        spike = plate("trim", [(.26, 2.8), (.39, 2.8), (.49, 3.14), (.35, 2.98)], .16, 0, .02)
        spike.rotation_euler.z = a - math.pi / 2
    ball("shell", (0, 0, 2.88), .22, (1, 1, .9), 14)
    box("glow", (0, 0, 3.26), (.14, .14, .54), bevel=.03)
    box("glow", (0, 0, 3.32), (.42, .135, .14), bevel=.03)


def car(long, wide, high, axles=2, r=.25):
    """A car that looks along +y, on the ground."""
    y = long / 2
    plate("shell", [(-y, .3), (-y, .3 + high * .9), (-y * .5, .3 + high), (y * .45, .3 + high), (y * .95, .3 + high * .62), (y, .24), (-y * .9, .2)], wide, 0, .06)
    armour("alloy", (0, y, .28), (wide * .96, .12, .13), bevel=.03)
    armour("alloy", (0, -y, .3), (wide * .96, .1, .13), bevel=.03)
    armour("trim", (0, y * .68, .3 + high * .84), (wide * .3, long * .24, .05), (-14 if high < .5 else -18, 0, 0), .9, .015)
    vents((0, y + .005, .3 + high * .32), wide * .4, 3, .045)
    for x in (-1, 1):
        for i in range(axles):
            at = y * .66 - (y * 1.3) * i / (axles - 1)
            wheel((x * wide * .5, at, r), r, .17)
            if axles == 2 or i in (0, axles - 1):
                armour("trim", (x * wide * .5, at, r * 1.98 + .02), (.19, r * 1.7, .07), taper=.8, bevel=.03)
        lamp((x * wide * .34, y * .97, .3 + high * .4), .07)
        detail(box("glow", (x * wide * .36, -y - .002, .3 + high * .6), (wide * .18, .02, .05), (0, 0, 0), 0))
        detail(box("ink", (x * wide * .505, 0, .3 + high * .5), (.01, .012, high * .8), (0, 0, 0), 0))


def pawnmove():
    car(1.3, .74, .34)
    plate("ink", [(-.44, .58), (.26, .58), (.06, .92), (-.32, .94)], .56, 0, .05)
    plate("shell", [(-.3, .9), (.04, .9), (.02, .97), (-.28, .98)], .54, 0, .02)
    rod("alloy", (.2, -.4, .62), (.24, -.5, 1.1), .02, .012, 6)
    ball("glow", (.24, -.5, 1.12), .04, segments=8)


def rookmove():
    from figures import parts
    first = len(parts)
    tank(1, False)
    for part in parts[first:]:
        part.location.z -= .4
    lathe("dark", [(.5, .82), (.5, .9), (.01, .9)], segments=20)
    armour("shell", (0, -.08, 1.1), (1.0, .96, .4), taper=.8, bevel=.08)
    armour("trim", (0, -.08, 1.31), (.44, .5, .07), taper=.85, bevel=.02)
    for x in (-1, 1):
        rod("alloy", (x * .2, .3, 1.1), (x * .2, 1.0, 1.16), .085, sides=12)
        rod("dark", (x * .2, .94, 1.155), (x * .2, 1.14, 1.17), .12, sides=12)
        rod("glow", (x * .2, 1.06, 1.165), (x * .2, 1.145, 1.17), .065, sides=10)
        ball("glow", (x * .3, .34, 1.16), .06, segments=8)


def knightmove():
    wheel((0, .66, .36), .36, .2, treads=22)
    wheel((0, -.66, .36), .36, .24, treads=22)
    plate("shell", [(-.8, .84), (-.3, .52), (.3, .56), (.62, .86), (.3, 1.12), (-.24, .92), (-.86, 1.06)], .34, 0, .06)
    armour("dark", (0, 0, .5), (.38, .5, .32), bevel=.04)
    armour("dark", (0, -.42, .98), (.3, .56, .1), (10, 0, 0), .9, .04)
    plate("trim", [(.3, 1.1), (.72, .92), (.76, .8), (.5, .8), (.2, .98)], .28, 0, .03)
    plate("ink", [(.32, 1.1), (.6, 1.0), (.36, 1.34)], .24, 0, .02)
    for x in (-1, 1):
        rod("alloy", (x * .15, .66, .36), (x * .15, .36, 1.1), .045, sides=8)
        rod("alloy", (x * .16, -.66, .36), (x * .18, -.1, .5), .05, sides=8)
        rod("dark", (x * .1, .34, 1.14), (x * .4, .24, 1.18), .032, sides=8)
        tube("alloy", [(x * .22, .16, .4), (x * .25, -.3, .4), (x * .26, -.92, .62)], [.05, .065, .09], 10, 3)
        plate("trim", [(-.3, .86), (.2, .7), (.34, .86), (0, 1.0)], .05, x * .19, .012)
    lamp((0, .76, .86), .09)


def bishopmove():
    """The rocket lies flat and flies."""
    turned = lambda line: [(y, z) for y, z in line]
    line = [(-.72, .26), (-.5, .34), (0, .39), (.4, .36), (.7, .27), (1.0, .13), (1.2, .02)]
    tube("shell", [(0, y, .85) for y, _ in line[:5]], [r for _, r in line[:5]], 20, 2)
    tube("trim", [(0, y, .85) for y, _ in line[4:]], [r + .004 for _, r in line[4:]], 20, 2)
    for y, r in ((-.5, .345), (.42, .365)):
        ring("trim", (0, y, .85), r, .035, (90, 0, 0))
    for y in (-.2, .15):
        detail(ring("ink", (0, y, .85), .385, .01, (90, 0, 0)))
    rod("dark", (0, -.9, .85), (0, -.68, .85), .32, .24, 18)
    rod("glow", (0, -1.2, .85), (0, -.84, .85), .03, .24, 14)
    armour("ink", (0, .3, 1.16), (.3, .34, .14), (-8, 0, 0), .8, .05)
    for x in (-1, 1):
        ball("glow", (x * .07, .44, 1.2), .045, segments=8)
    for i in range(4):
        for slot, shape, w in (("shell", [(-.02, .32), (-.5, .7), (-.86, .72), (-.6, .28)], .08), ("trim", [(-.36, .6), (-.5, .74), (-.9, .75), (-.76, .58)], .1)):
            part = plate(slot, shape, w, 0, .02)
            part.rotation_euler.y, part.location.z = math.pi / 4 + i * math.pi / 2, .85


def queenmove():
    """A jet with swept wings and two fins."""
    loft("shell", [(0, 1.16, .8), (0, .8, .83), (0, .3, .86), (0, -.4, .86), (0, -.92, .85)], [(.03, .03), (.13, .1), (.22, .17), (.28, .17), (.24, .14)], 16, 3)
    loft("ink", [(0, .7, .94), (0, .42, 1.03), (0, .06, 1.02)], [(.06, .03), (.12, .1), (.07, .04)], 10, 3)
    wing("shell", (0, .06, .84), 1.0, .36, .04, .06, .58, .4, "trim")
    wing("trim", (0, -.76, .86), .52, .16, .025, .05, .24, .6)
    for x in (-1, 1):
        plate("trim", [(-.36, .98), (-.86, .98), (-1.04, 1.4), (-.84, 1.42)], .05, x * .2, .015).rotation_euler.y = x * .18
        rod("alloy", (x * .15, -1.0, .85), (x * .15, -.7, .85), .13, .14, 14)
        rod("glow", (x * .15, -1.2, .85), (x * .15, -.96, .85), .03, .11, 12)
        ball("glow", (x * 1.0, -.5, .9), .045, segments=8)
        plate("dark", [(.36, .74), (.36, .94), (-.1, .92), (-.1, .74)], .1, x * .25, .03)


def kingmove():
    """A long truck that carries his sign."""
    car(2.1, 1.02, .42, 4, .27)
    plate("shell", [(.02, .7), (.66, .7), (.6, 1.12), (.46, 1.4), (.04, 1.42)], .94, 0, .06)
    plate("ink", [(.3, 1.02), (.68, 1.0), (.56, 1.3), (.3, 1.3)], .8, 0, .03)
    armour("trim", (0, .26, 1.45), (.86, .4, .07), taper=.9, bevel=.02)
    armour("dark", (0, -.52, .82), (.86, .94, .2), bevel=.03)
    for x in (-1, 1):
        rod("alloy", (x * .42, -.06, .8), (x * .42, -.08, 1.66), .07, sides=10)
        rod("dark", (x * .42, -.08, 1.56), (x * .42, -.085, 1.76), .09, sides=10)
        for y in (-.24, -.58, -.92):
            armour("shell", (x * .4, y, 1.0), (.1, .26, .22), bevel=.02)
    for i in range(3):
        bolt(((i - 1) * .24, .47, 1.44), .045, "glow")
    lathe("trim", [(.28, .9), (.3, .96), (.34, 1.1), (.28, 1.12), (.01, 1.1)], (0, -.52, 0), 18)
    box("glow", (0, -.52, 1.38), (.11, .11, .5), bevel=.02)
    box("glow", (0, -.52, 1.44), (.36, .105, .11), bevel=.02)
