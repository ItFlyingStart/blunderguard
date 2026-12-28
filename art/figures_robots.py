"""The robots: ceramic armour over brushed metal, around a core of light.

All figures look along +y and have an original design. detail() parts only end
up in the pictures of the surface; see sculpt.py.
"""

import math

from mathutils import Matrix, Vector

from figures import ball, box, lathe, mesh_part, plate, ring, rod, tube

SLOTS = {
    "shell": {"white": "f6ecd8", "black": "3d5877", "rough": .34, "metal": 0},
    "trim": {"white": "dfa544", "black": "cc4b3a", "rough": .32, "metal": .3},
    "alloy": {"white": "c3cbd3", "black": "95a2b0", "rough": .36, "metal": .4},
    "dark": {"white": "555a64", "black": "1e2733", "rough": .55, "metal": .1},
    "glow": {"white": "38e0ff", "black": "ff8a2b", "rough": .4, "metal": 0, "glow": 1},
}
WORN = {"white": "fff8e8", "black": "b4c6d8"}
SIZES = {"pawn": .9}


def detail(part):
    part["detail"] = True
    return part


def armour(slot, at, size, turn=(0, 0, 0), taper=1.0, bevel=.045):
    """A plate of armour, with a groove along the edge of each side."""
    part = box(slot, at, size, turn, bevel, taper)
    part["panels"] = True
    return part


def tilt(part, at, turn):
    """Turns a part around a point."""
    x, y, z = (math.radians(t) for t in turn)
    move = Matrix.Translation(Vector(at))
    turned = Matrix.Rotation(z, 4, "Z") @ Matrix.Rotation(y, 4, "Y") @ Matrix.Rotation(x, 4, "X")
    part.matrix_basis = move @ turned @ move.inverted() @ part.matrix_basis
    return part


def pauldron(way, at, r, lean=34, ridge=True):
    """Shoulder armour: two shells over each other, with a rim and a ridge."""
    x, y, z = at
    turn = (0, way * lean, 0)
    low = [(r * .98, -.02), (r * 1.02, .03), (r * .86, r * .5), (.01, r * .62)]
    high = [(r * .84, r * .3), (r * .9, r * .36), (r * .84, r * .62), (r * .5, r * .93), (.01, r * 1.02)]
    tilt(lathe("trim", [(q, z + h) for q, h in low], (x + way * r * .16, y, 0), 18), at, turn)
    tilt(lathe("shell", [(q, z + h) for q, h in high], (x, y, 0), 18), at, turn)
    detail(tilt(ring("dark", (x, y, z + r * .64), r * .84, .018), at, turn))
    if ridge:
        tilt(plate("trim", [(y - r * .86, z + r * .5), (y - r * .5, z + r * 1.06), (y, z + r * 1.24), (y + r * .5, z + r * 1.06), (y + r * .86, z + r * .5)],
                   .09, x, .02), at, turn)


def bolt(at, r=.03, slot="alloy"):
    detail(ball(slot, at, r, segments=6))


def around(count, r, start=0.0):
    """Places around the middle: x, y and the angle."""
    for i in range(count):
        a = math.tau * i / count + start
        yield r * math.cos(a), r * math.sin(a), a


def seams(profile, count, slot="dark", start=0.0, r=.02, at=(0, 0), stretch=(1, 1)):
    """Upright lines over something round."""
    for _, _, a in around(count, 1, start):
        detail(tube(slot, [(at[0] + stretch[0] * q * math.cos(a), at[1] + stretch[1] * q * math.sin(a), z) for q, z in profile],
                    [r] * len(profile), sides=5, steps=2))


def plinth():
    lathe("shell", [(.93, 0), (.98, .05), (.98, .17), (.9, .26), (.84, .26)], segments=32)
    lathe("glow", [(.86, .24), (.86, .31), (.76, .31)], segments=32)
    lathe("alloy", [(.8, .28), (.8, .37), (.73, .42), (.01, .42)], segments=32)
    seams([(.985, .04), (.985, .17), (.9, .265)], 12, r=.02)
    for x, y, a in around(12, .965, math.tau / 24):
        detail(box("trim", (x, y, .11), (.03, .2, .055), (0, 0, math.degrees(a)), .01))
    for r in (.7, .56):
        detail(ring("dark", (0, 0, .42), r, .012))
    for x, y, a in around(16, .63):
        detail(box("dark", (x, y, .42), (.1, .014, .02), (0, 0, math.degrees(a)), 0))


def joint(at, r):
    ball("dark", at, r, segments=10)


def limb(points, r, slot="alloy"):
    """An arm or a leg: a bent tube with rings, like a cable in a sleeve."""
    tube(slot, points, [r] * len(points), sides=8, steps=3)
    for a, b in zip(points, points[1:]):
        for t in (.2, .35, .5, .65, .8):
            at = [p + (q - p) * t for p, q in zip(a, b)]
            detail(ball("dark", at, r * 1.09, (1, 1, .22), 10))


def fist(at, r=.13):
    box("alloy", at, (r * 1.7, r * 1.8, r * 1.8), bevel=.05)
    for i in (-1, 0, 1):
        detail(box("dark", (at[0], at[1] + r * .93, at[2] + i * r * .55), (r * 1.6, .02, .016), (0, 0, 0), 0))


def core(at, r):
    """The light in a chest, behind a ring."""
    x, y, z = at
    rod("trim", (x, y - .12, z), (x, y + .02, z), r * 1.45, r * 1.3, 16)
    rod("glow", (x, y - .1, z), (x, y + .045, z), r, r * .9, 14)
    for px, pz, a in around(3, r * .5, math.pi / 2):
        detail(box("dark", (x + px, y + .05, z + pz), (r * .8, .03, .025), (0, -math.degrees(a), 0), 0))


def visor(z, r, wide=1.9, y=0.0, high=.1):
    """A band of light around the front of a helmet."""
    points = [(r * math.sin(a), y + r * math.cos(a), z) for a in (-wide / 2, -wide / 4, 0, wide / 4, wide / 2)]
    tube("glow", points, [high * .4, high * .55, high * .6, high * .55, high * .4], sides=8, steps=2)


def pawn():
    """A small trooper with a round helmet."""
    for x in (-1, 1):
        armour("shell", (x * .25, .06, .56), (.34, .56, .3), taper=.8)
        limb([(x * .23, 0, .66), (x * .22, 0, .92)], .12)
        pauldron(x, (x * .46, 0, 1.26), .25, ridge=False)
        limb([(x * .52, .02, 1.24), (x * .54, .16, 1.04), (x * .36, .38, 1.0)], .085)
        fist((x * .33, .4, 1.0), .11)
    armour("shell", (0, 0, 1.2), (.66, .5, .6), taper=1.12, bevel=.09)
    armour("trim", (0, .02, .92), (.5, .44, .13))
    core((0, .27, 1.26), .1)
    armour("alloy", (0, -.3, 1.24), (.36, .16, .4), taper=.85)
    for z in (1.12, 1.22, 1.32):
        detail(box("dark", (0, -.385, z), (.24, .02, .035), (0, 0, 0), 0))
    rod("dark", (0, 0, 1.46), (0, 0, 1.6), .17, sides=12)
    helmet = [(.34, 1.56), (.41, 1.64), (.42, 1.82), (.35, 2.02), (.2, 2.14), (.01, 2.18)]
    lathe("shell", helmet, segments=20)
    lathe("trim", [(.41, 1.6), (.45, 1.62), (.45, 1.69), (.42, 1.71)], segments=20)
    visor(1.82, .405, 2.1, .03, .15)
    plate("trim", [(-.44, 1.72), (-.5, 1.98), (-.28, 2.26), (.06, 2.32), (.34, 2.14), (.3, 2.0), (0, 2.1), (-.32, 1.95)], .11, 0, .02)
    for x in (-1, 1):
        rod("alloy", (x * .38, 0, 1.8), (x * .47, 0, 1.8), .14, .12, 12)
        detail(ring("dark", (x * .47, 0, 1.8), .08, .02, (0, 90, 0)))
        armour("shell", (x * .3, .26, 1.68), (.1, .26, .2), (0, 0, x * 32), bevel=.03)


def rook():
    """A fortress with a reactor behind its battlements."""
    body = [(.78, .4), (.8, .54), (.67, .72), (.63, 1.42), (.78, 1.6), (.78, 1.72), (.01, 1.72)]
    lathe("shell", body, segments=8 * 3)
    seams([(.675, .72), (.635, 1.42)], 24, r=.014)
    for z, r in ((.72, .685), (1.42, .655)):
        ring("trim", (0, 0, z), r, .05)
    for x, y, a in around(4, .68, math.pi / 4):
        turn = (0, 0, math.degrees(a))
        armour("shell", (x, y, .92), (.34, .4, 1.02), turn, .72, .05)
        armour("alloy", (x * 1.06, y * 1.06, .56), (.36, .48, .24), turn, .85)
        for z in (.78, .96, 1.14):
            detail(box("dark", (x * 1.26, y * 1.26, z), (.05, .22, .035), turn, 0))
    for x, y, a in around(4, .65):
        turn = (0, 0, math.degrees(a))
        box("dark", (x, y, 1.06), (.1, .3, .56), turn, .03)
        box("glow", (x * 1.06, y * 1.06, 1.06), (.09, .14, .42), turn, .03)
        for z in (.94, 1.06, 1.18):
            detail(box("dark", (x * 1.13, y * 1.13, z), (.05, .18, .025), turn, 0))
    for x, y, a in around(8, .72, math.pi / 8):
        armour("shell", (x, y, 1.86), (.24, .38, .42), (0, 0, math.degrees(a)), .92, .04)
        detail(box("trim", (x * 1.165, y * 1.165, 1.88), (.03, .16, .16), (0, 0, math.degrees(a)), .01))
    lathe("alloy", [(.6, 1.7), (.56, 1.8), (.3, 1.86), (.01, 1.86)], segments=20)
    ball("glow", (0, 0, 1.84), .25, (1, 1, .8), 14)
    for x, y, a in around(4, .22):
        tube("trim", [(x * 2, y * 2, 1.8), (x * 1.35, y * 1.35, 2.02), (0, 0, 2.12)], [.05, .05, .05], sides=6, steps=2)


def knight():
    """A war horse of armour plates that lifts one leg."""
    # The body, and four legs with hooves.
    tube("shell", [(0, -.6, 1.2), (0, -.4, 1.28), (0, 0, 1.24), (0, .34, 1.32), (0, .5, 1.36)], [.2, .34, .3, .36, .2], sides=14, steps=3)
    armour("trim", (0, -.04, 1.5), (.42, .46, .14), taper=.8)
    for y in (-.2, -.08, .04, .16):
        detail(ring("dark", (0, y, 1.25), .312, .014, (90, 0, 0)))
    for x in (-1, 1):
        for y, z, size in ((-.42, 1.18, .3), (.38, 1.24, .25)):
            pauldron(x, (x * .16, y, z), size, 72, False)
            rod("dark", (x * .36, y, z), (x * (.2 + size), y, z), size * .4, size * .36, 12)
            ball("glow", (x * (.19 + size), y, z), size * .24, (.5, 1, 1), 8)
        limb([(x * .27, -.44, 1.04), (x * .28, -.34, .82), (x * .28, -.5, .54)], .085)
        armour("shell", (x * .28, -.42, .7), (.17, .2, .26), (-24, 0, 0), .9, .04)
        armour("dark", (x * .28, -.47, .49), (.21, .28, .17), taper=.8)
        joint((x * .28, -.34, .84), .1)
    limb([(-.27, .4, 1.06), (-.27, .44, .8), (-.27, .4, .54)], .08)
    armour("shell", (-.27, .43, .72), (.17, .2, .24), taper=.9, bevel=.04)
    armour("dark", (-.27, .42, .49), (.21, .27, .17), taper=.8)
    joint((-.27, .45, .86), .1)
    limb([(.27, .42, 1.1), (.28, .78, 1.12), (.28, .74, .84)], .08)
    armour("shell", (.28, .77, .98), (.17, .2, .24), (12, 0, 0), .9, .04)
    armour("dark", (.28, .72, .78), (.2, .24, .16), (20, 0, 0), .85)
    joint((.28, .78, 1.14), .11)
    # The neck, with a blade for each part of the mane.
    tube("dark", [(0, .3, 1.42), (0, .42, 1.8), (0, .36, 2.16)], [.26, .2, .17], sides=10)
    for y, z, w, turn in ((.42, 1.52, .5, 10), (.45, 1.74, .43, 0), (.43, 1.95, .38, -10)):
        armour("shell", (0, y, z), (w, .5, .19), (turn, 0, 0), .86, .05)
    for y, z, turn, long in ((.08, 1.7, 48, .36), (.08, 1.92, 34, .4), (.08, 2.14, 18, .42), (.14, 2.36, 0, .4)):
        plate("trim", [(y + .16, z - .12), (y - long * .7, z + .04 - long * .1), (y - long * .3, z + long * .42), (y + .16, z + .16)], .09, bevel=.02)
    # A long head that looks down a little.
    armour("shell", (0, .5, 2.22), (.36, .46, .36), (-22, 0, 0), .82, .07)
    armour("shell", (0, .82, 2.06), (.27, .5, .25), (-26, 0, 0), .8, .05)
    armour("alloy", (0, 1.03, 1.93), (.25, .16, .23), (-26, 0, 0), .9, .05)
    armour("alloy", (0, .72, 1.95), (.2, .5, .12), (-26, 0, 0), 1, .03)
    armour("trim", (0, .66, 2.33), (.12, .56, .07), (-25, 0, 0), .8, .02)
    for x in (-1, 1):
        ball("glow", (x * .175, .64, 2.24), .075, (.6, 1.3, .8), 10)
        plate("shell", [(.28, 2.34), (.46, 2.36), (.32, 2.72)], .08, x * .13, .02)
        detail(ball("dark", (x * .1, 1.1, 1.97), .035, segments=6))
        detail(tube("dark", [(x * .14, .7, 1.98), (x * .13, 1.02, 1.86)], [.014, .014], sides=5))
    core((0, .67, 1.38), .1)
    tube("trim", [(0, -.72, 1.28), (0, -.92, 1.2), (0, -.9, .84)], [.07, .09, .03], sides=8, steps=3)


def robe(profile, count, start=0.0):
    """A long coat of armour plates, narrow at the top."""
    lathe("shell", profile, segments=count * 3)
    seams([(r + .004, z) for r, z in profile[1:-1]], count, start=start, r=.02)
    low, high = profile[1], profile[-2]
    for t in (.3, .62):
        r, z = (low[i] + (high[i] - low[i]) * t for i in (0, 1))
        detail(ring("dark", (0, 0, z), r + .003, .011))


def bishop():
    """A tall priest whose split mitre holds the light, with a staff."""
    robe([(.6, .4), (.6, .5), (.44, .8), (.33, 1.24), (.26, 1.5), (.01, 1.52)], 8)
    lathe("trim", [(.6, .42), (.65, .44), (.63, .56), (.58, .58)], segments=24)
    armour("trim", (0, .41, .92), (.17, .06, .74), (15, 0, 0), .8, .02)
    lathe("alloy", [(.27, 1.44), (.31, 1.47), (.31, 1.54), (.26, 1.57)], segments=20)
    armour("shell", (0, 0, 1.76), (.6, .42, .44), taper=1.08, bevel=.1)
    core((0, .22, 1.78), .09)
    armour("alloy", (0, -.24, 1.78), (.24, .12, .34), taper=.85)
    detail(box("glow", (0, -.305, 1.78), (.05, .02, .24), (0, 0, 0), 0))
    for x in (-1, 1):
        pauldron(x, (x * .34, 0, 1.84), .22, 30, False)
        limb([(x * .42, 0, 1.86), (x * .5, .1, 1.56), (x * .42, .36, 1.46)], .075)
    fist((-.42, .38, 1.46), .1)
    fist((.44, .4, 1.46), .1)
    rod("dark", (0, 0, 1.96), (0, 0, 2.12), .13, sides=12)
    ball("alloy", (0, .02, 2.24), .22, (1, 1, 1.05), 14)
    visor(2.25, .2, 1.9, .04, .1)
    # Two halves of a mitre with light between them.
    lathe("trim", [(.25, 2.32), (.29, 2.34), (.29, 2.44), (.25, 2.46)], segments=20)
    for way in (-1, 1):
        for name in ("shell",):
            part = plate(name, [(-.27, 2.42), (.27, 2.42), (.33, 2.66), (.2, 2.92), (0, 3.14), (-.2, 2.92), (-.33, 2.66)], .15, way * .15, .05)
            tilt(part, (0, 0, 2.42), (0, way * 5, 0))
            part["panels"] = True
        detail(tube("trim", [(way * .235, -.2, 2.6), (way * .24, 0, 2.94), (way * .235, .2, 2.6)], [.016] * 3, sides=5))
    plate("glow", [(-.2, 2.42), (.2, 2.42), (.24, 2.66), (.14, 2.86), (0, 3.0), (-.14, 2.86), (-.24, 2.66)], .12, 0, .02)
    rod("alloy", (.46, .46, .42), (.46, .46, 2.42), .042, sides=8)
    for z in (.9, 1.3, 1.9, 2.3):
        detail(ring("trim", (.46, .46, z), .045, .014))
    ring("trim", (.46, .46, 2.6), .17, .042, (90, 0, 0))
    ball("glow", (.46, .46, 2.6), .1, segments=10)


def queen():
    """A narrow waist over a wide skirt of plates, and a broad crown."""
    lathe("dark", [(.72, .4), (.66, .6), (.42, 1.04), (.2, 1.44), (.01, 1.46)], segments=20)
    for i, (x, y, a) in enumerate(around(8, 1, math.pi / 8)):
        c, s = math.cos(a), math.sin(a)
        # Each plate of the skirt is a bent leaf.
        rows = [(.84, .44, .3), (.83, .58, .315), (.62, .94, .24), (.4, 1.24, .16), (.25, 1.46, .1)]
        verts, faces = [], []
        for r, z, w in rows:
            for side, out in ((-1, 0), (0, .05), (1, 0)):
                verts.append(((r + out) * c - side * w * s, (r + out) * s + side * w * c, z))
        for k in range(len(rows) - 1):
            for m in range(2):
                p = k * 3 + m
                faces.append((p, p + 1, p + 4, p + 3))
        leaf = mesh_part("shell", verts, faces)
        solid = leaf.modifiers.new("solid", "SOLIDIFY")
        solid.thickness, solid.offset = .05, -1
        leaf["panels"] = True
        detail(tube("trim", [((r + .055) * c, (r + .055) * s, z) for r, z, _ in rows], [.022, .022, .018, .014, .01], sides=6, steps=2))
        bolt((.9 * c, .9 * s, .54), .045, "glow")
    lathe("trim", [(.25, 1.4), (.3, 1.43), (.3, 1.51), (.24, 1.54)], segments=20)
    armour("shell", (0, 0, 1.72), (.4, .34, .42), taper=1.42, bevel=.08)
    armour("shell", (0, .1, 1.86), (.48, .28, .2), taper=.8, bevel=.07)
    core((0, .25, 1.84), .075)
    armour("alloy", (0, -.2, 1.76), (.2, .12, .34), taper=1.1)
    detail(box("glow", (0, -.265, 1.76), (.04, .02, .24), (0, 0, 0), 0))
    for x in (-1, 1):
        pauldron(x, (x * .36, 0, 1.86), .17, 30, False)
        tilt(plate("trim", [(-.02, 1.96), (-.2, 1.94), (-.42, 2.16), (-.46, 2.5), (-.26, 2.24)], .07, x * .28, .02), (x * .28, 0, 1.96), (0, x * 16, 0))
        limb([(x * .42, 0, 1.86), (x * .54, .08, 1.56), (x * .3, .4, 1.5)], .062)
        fist((x * .22, .42, 1.5), .09)
    rod("trim", (0, .46, 1.24), (0, .46, 1.92), .034, sides=8)
    ball("glow", (0, .46, 2.0), .1, segments=10)
    rod("dark", (0, 0, 1.94), (0, 0, 2.14), .1, sides=12)
    ball("shell", (0, .02, 2.3), .23, (.95, 1, 1.12), 16)
    visor(2.31, .215, 1.7, .04, .09)
    armour("shell", (0, -.22, 2.2), (.3, .14, .4), (12, 0, 0), .8, .05)
    lathe("trim", [(.25, 2.42), (.3, 2.44), (.36, 2.58), (.3, 2.6), (.01, 2.56)], segments=20)
    for i, (x, y, a) in enumerate(around(9, 1, math.pi / 2)):
        blade = plate("trim", [(.24, 2.5), (.36, 2.5), (.6, 3.0), (.42, 2.74)], .11, 0, .02)
        blade.rotation_euler.z = a - math.pi / 2
        ball("glow", (.6 * x, .6 * y, 3.02), .065, segments=8)
    ball("glow", (0, 0, 2.64), .17, (1, 1, .9), 12)


def king():
    """Broad armour with a cape, both hands on a sword, and a cross on the crown."""
    for x in (-1, 1):
        armour("shell", (x * .31, .1, .58), (.42, .66, .34), taper=.78, bevel=.06)
        limb([(x * .3, .02, .7), (x * .28, .02, 1.16)], .15)
        armour("shell", (x * .3, .1, .92), (.34, .34, .42), taper=1.1, bevel=.05)
        armour("trim", (x * .3, .27, 1.12), (.22, .1, .18), taper=.7, bevel=.03)
        armour("shell", (x * .34, .14, 1.36), (.34, .28, .34), (0, x * -8, 0), .8, .04)
    armour("trim", (0, .02, 1.42), (.74, .5, .16))
    armour("shell", (0, .22, 1.24), (.24, .12, .46), taper=1.2, bevel=.04)
    armour("dark", (0, 0, 1.56), (.6, .42, .24))
    armour("shell", (0, .02, 1.88), (.88, .6, .56), taper=1.16, bevel=.1)
    for x in (-1, 1):
        armour("shell", (x * .25, .3, 1.98), (.4, .16, .32), (-10, 0, x * -8), .85, .04)
        for z in (1.68, 1.75):
            detail(box("dark", (x * .24, .335, z), (.24, .03, .024), (0, 0, 0), 0))
    core((0, .36, 1.84), .13)
    # A cape in stiff folds. It leaves the shoulders free.
    rows = [(.84, .44, -.16), (.8, .9, -.14), (.74, 1.5, -.12), (.62, 2.0, -.08), (.46, 2.2, -.02)]
    verts, faces, n = [], [], 13
    for r, z, dy in rows:
        for k in range(n):
            a = math.pi + math.pi * (k / (n - 1)) * 1.0
            fold = 1 + (.055 if k % 2 else -.03) * min(1, (2.3 - z) / 1.2)
            verts.append((r * .94 * fold * math.cos(a), dy + r * .8 * fold * math.sin(a), z))
    for i in range(len(rows) - 1):
        for k in range(n - 1):
            p = i * n + k
            faces.append((p, p + 1, p + n + 1, p + n))
    cape = mesh_part("trim", verts, faces)
    solid = cape.modifiers.new("solid", "SOLIDIFY")
    solid.thickness, solid.offset = .06, 0
    out = lambda v, by: (v[0] * by, (v[1] + .1) * by - .1, v[2])
    for k in range(1, n - 1, 2):
        detail(tube("dark", [out(verts[i * n + k + 1], 1.04) for i in range(len(rows) - 1)], [.024] * (len(rows) - 1), sides=5, steps=3))
    # Rows of plates, and a mark in the middle that shows from behind.
    for i, by in ((0, 1.03), (1, 1.05), (2, 1.05)):
        detail(tube("dark" if i else "alloy", [out(verts[i * n + k], by) for k in range(n)], [.028 if i else .05] * n, sides=6, steps=2))
    rod("alloy", (0, -.64, 1.62), (0, -.82, 1.6), .27, .24, 6)
    rod("dark", (0, -.7, 1.61), (0, -.835, 1.6), .2, .19, 6)
    rod("glow", (0, -.7, 1.61), (0, -.86, 1.6), .12, .1, 6)
    for x in (-1, 1):
        # Three plates on each shoulder.
        pauldron(x, (x * .62, 0, 1.96), .37)
        limb([(x * .8, .04, 1.92), (x * .84, .22, 1.6), (x * .4, .62, 1.52)], .11)
        armour("shell", (x * .64, .42, 1.56), (.24, .42, .24), (0, 0, x * 48), .9, .05)
    fist((-.12, .7, 1.54), .15)
    fist((.12, .7, 1.48), .15)
    # The sword stands on the plinth.
    plate("alloy", [(.63, 1.3), (.8, 1.3), (.76, .62), (.715, .42), (.67, .62)], .07, 0, .02)
    detail(box("glow", (0, .715, 1.0), (.09, .02, .5), (0, 0, 0), 0))
    armour("trim", (0, .715, 1.34), (.52, .13, .11), taper=.9, bevel=.03)
    rod("dark", (0, .715, 1.36), (0, .715, 1.74), .05, sides=8)
    ball("trim", (0, .715, 1.78), .09, segments=10)
    rod("dark", (0, 0, 2.1), (0, 0, 2.32), .19, sides=12)
    # The helmet has cheeks, a brow and a crown that opens towards the cross.
    armour("shell", (0, 0, 2.52), (.52, .54, .5), taper=.94, bevel=.12)
    armour("alloy", (0, .24, 2.42), (.24, .16, .26), taper=.8, bevel=.04)
    for z in (2.36, 2.42, 2.48):
        detail(box("dark", (0, .325, z), (.13, .02, .022), (0, 0, 0), 0))
    visor(2.58, .285, 1.5, .02, .1)
    armour("trim", (0, .2, 2.7), (.5, .2, .1), (-12, 0, 0), .8, .03)
    lathe("trim", [(.3, 2.72), (.34, 2.75), (.38, 2.92), (.32, 2.94), (.01, 2.9)], segments=20)
    for x, y, a in around(6, 1, math.pi / 2):
        spike = plate("trim", [(.26, 2.86), (.38, 2.86), (.48, 3.2), (.34, 3.02)], .16, 0, .02)
        spike.rotation_euler.z = a - math.pi / 2
        bolt((.375 * x, .375 * y, 2.84), .035, "glow")
    ball("shell", (0, 0, 2.94), .22, (1, 1, .9), 14)
    box("glow", (0, 0, 3.3), (.13, .13, .5), bevel=.03)
    box("glow", (0, 0, 3.34), (.4, .125, .13), bevel=.03)
