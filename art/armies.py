"""The Viking and robot armies. All figures look along +y and have an original design."""

import math

from figures import ball, box, lathe, mesh_part, plate, ring, rod, tube


def foot():
    lathe("side", [(.96, 0), (.98, .06), (.98, .2), (.9, .28), (.01, .28)], segments=32)
    lathe("accent", [(.88, .28), (.88, .37), (.8, .42), (.01, .42)], segments=32)


# --- Vikings ---

def shield(at, radius, out=(-1, .35)):
    size = math.hypot(*out)
    dx, dy = out[0] / size, out[1] / size
    point = lambda far: (at[0] + dx * far, at[1] + dy * far, at[2])
    rod("metal", point(-.03), point(.05), radius * 1.1, sides=20)
    rod("accent", point(-.05), point(.08), radius, sides=20)
    rod("side", point(.02), point(.1), radius * .62, sides=20)
    ball("metal", point(.1), radius * .26, segments=10)


def axe(x, y, low, high, size=1.0, double=False):
    rod("wood", (x, y, low), (x, y, high), .055, sides=8)
    z = high - .22 * size
    for way in (1, -1) if double else (1,):
        plate("metal", [(y + way * a * size, z + b * size) for a, b in
                        ((.0, -.09), (.22, -.24), (.38, -.3), (.43, 0), (.38, .3), (.22, .2), (0, .09))], .07, x, bevel=.015)


def face(z, radius, beard):
    ball("skin", (0, .03, z), radius)
    if beard:
        tube("wood", [(0, radius * .75, z - .02), (0, radius * 1.1, z - beard * .5), (0, radius * .95, z - beard)],
             [radius * .72, radius * .62, .04], sides=10)


def viking_pawn():
    foot()
    lathe("side", [(.58, .42), (.52, .72), (.38, 1.1), (.33, 1.28), (.01, 1.36)])
    lathe("wood", [(.535, .7), (.55, .72), (.52, .84), (.48, .85)])
    face(1.5, .28, .42)
    lathe("metal", [(.32, 1.53), (.33, 1.62), (.27, 1.82), (.13, 1.98), (.01, 2.1)])
    box("metal", (0, .31, 1.52), (.08, .06, .22), bevel=.01)
    shield((-.5, .1, 1.0), .4)
    rod("side", (.28, 0, 1.2), (.52, .2, 1.0), .11, .1)
    axe(.52, .24, .45, 1.7, .85)


def viking_rook():
    foot()
    box("side", (0, 0, .98), (1.15, 1.15, 1.15), taper=.88)
    for x in (-1, 1):
        for y in (-1, 1):
            rod("wood", (x * .56, y * .56, .42), (x * .5, y * .5, 1.7), .09, sides=8)
    box("wood", (0, 0, 1.6), (1.4, 1.4, .14))
    box("side", (0, 0, 1.8), (1.24, 1.24, .3))
    for y in (-1, 1):
        box("wood", (0, y * .6, .8), (.44, .08, .72))
        ball("metal", (0, y * .64, 1.33), .13, (1, .5, 1), 10)
    # A steep roof with crossed beams at both ends.
    for way in (1, -1):
        box("accent", (way * .37, 0, 2.18), (.12, 1.55, 1.0), (0, -way * 45, 0), bevel=.02)
        for y in (-.74, .74):
            box("wood", (way * .22, y, 2.33), (.1, .09, 1.45), (0, -way * 45, 0), bevel=.02)
    plate("side", [(-.6, 1.95), (.6, 1.95), (.6, 2.0), (-.6, 2.0)], 1.1)
    for y in (-.58, .58):
        part = plate("side", [(-.62, 1.9), (.62, 1.9), (0, 2.5)], .06)
        part.rotation_euler.z = math.pi / 2
        part.location.y = y


def viking_knight():
    """The dragon at the front of a longship."""
    foot()
    neck = [(0, -.1, .4), (0, -.36, .85), (0, -.4, 1.35), (0, -.12, 1.85), (0, .2, 2.05)]
    tube("side", neck, [.55, .44, .35, .3, .29], sides=14, steps=6)
    tube("side", [(0, .02, 2.05), (0, .4, 2.06), (0, .78, 1.93), (0, 1.0, 1.84)], [.27, .29, .21, .13], sides=14)
    tube("side", [(0, .2, 1.84), (0, .55, 1.68), (0, .82, 1.58)], [.16, .13, .06], sides=10)
    tube("accent", [(0, .4, 1.78), (0, .7, 1.72), (0, .98, 1.7), (0, 1.12, 1.78)], [.09, .08, .05, .01], sides=8)
    for x in (-1, 1):
        ball("metal", (x * .22, .46, 2.17), .09, segments=10)
        ball("side", (x * .09, .97, 1.93), .07, segments=8)
        tube("wood", [(x * .16, .15, 2.2), (x * .25, -.15, 2.42), (x * .24, -.42, 2.44)], [.1, .07, .01], sides=8)
        shield((x * .46, -.02, .78), .3, (x, .25))
    for y, z, size in ((-.02, 2.34, .3), (-.36, 2.08, .34), (-.64, 1.72, .36), (-.76, 1.3, .36), (-.76, .9, .32)):
        plate("accent", [(y + .18, z + size * .4), (y + .16, z - size * .5), (y - size * .55, z + size * .3)], .1, bevel=.015)


def viking_bishop():
    """The seer, with a tall hood and a staff."""
    foot()
    lathe("side", [(.72, .42), (.62, .7), (.44, 1.25), (.38, 1.65), (.01, 1.8)])
    lathe("accent", [(.46, 1.5), (.48, 1.56), (.36, 1.8), (.01, 1.85)])
    face(1.98, .26, .75)
    lathe("side", [(.34, 1.78), (.38, 1.95), (.35, 2.15), (.22, 2.5), (.07, 2.86), (.01, 2.95)], (0, -.09, 0))
    rod("side", (.3, 0, 1.5), (.58, .24, 1.32), .14, .11)
    rod("wood", (.6, .26, .42), (.6, .26, 2.45), .055, sides=8)
    ring("metal", (.6, .26, 2.64), .2, .045, (90, 0, 35))
    ball("accent", (.6, .26, 2.64), .12, segments=10)


def viking_queen():
    """The shield queen."""
    foot()
    lathe("side", [(.82, .42), (.74, .6), (.46, 1.15), (.29, 1.5), (.37, 1.8), (.33, 1.95), (.01, 2.06)])
    lathe("accent", [(.33, 1.42), (.35, 1.45), (.32, 1.58), (.28, 1.6)])
    face(2.28, .27, 0)
    ball("wood", (0, -.07, 2.32), .3, (1, .95, 1))
    tube("wood", [(0, -.3, 2.3), (0, -.46, 1.95), (0, -.44, 1.5), (0, -.5, 1.15)], [.13, .12, .1, .03], sides=10)
    lathe("metal", [(.29, 2.42), (.31, 2.44), (.34, 2.58), (.3, 2.58)], (0, -.02, 0))
    for i in range(8):
        a = math.tau * i / 8
        rod("metal", (.31 * math.cos(a), .31 * math.sin(a) - .02, 2.56), (.4 * math.cos(a), .4 * math.sin(a) - .02, 2.9), .08, .01, 6)
    shield((-.52, .12, 1.32), .52)
    rod("side", (.28, 0, 1.82), (.56, .24, 1.5), .11, .09)
    rod("wood", (.58, .26, .42), (.58, .26, 2.75), .045, sides=8)
    rod("metal", (.58, .26, 2.7), (.58, .26, 3.15), .11, .005, 6)


def viking_king():
    """The chieftain, with a fur collar and a great axe."""
    foot()
    lathe("side", [(.76, .42), (.7, .8), (.55, 1.5), (.5, 1.85), (.01, 2.12)])
    lathe("wood", [(.68, .98), (.7, 1.0), (.66, 1.16), (.62, 1.17)])
    ball("metal", (0, .66, 1.08), .13, (1, .5, 1), 10)
    lathe("accent", [(.86, .44), (.76, 1.0), (.62, 1.6), (.5, 2.02), (.01, 2.06)], (0, -.16, 0))
    ball("wood", (0, -.05, 2.0), .3, (2.2, 1.7, .72))
    face(2.4, .31, .85)
    lathe("metal", [(.34, 2.5), (.36, 2.52), (.39, 2.72), (.3, 2.72), (.01, 2.8)])
    for i in range(6):
        a = math.tau * i / 6 + math.pi / 2
        rod("metal", (.35 * math.cos(a), .35 * math.sin(a), 2.68), (.45 * math.cos(a), .45 * math.sin(a), 3.12), .1, .01, 6)
    ball("accent", (0, 0, 2.98), .2, segments=12)
    rod("side", (.42, 0, 1.85), (.72, .22, 1.5), .15, .12)
    axe(.76, .24, .42, 3.35, 1.1, double=True)


# --- Robots ---

def dock():
    lathe("side", [(.96, 0), (.98, .06), (.98, .2), (.9, .28), (.01, .28)], segments=32)
    lathe("glow", [(.86, .28), (.86, .34), (.01, .34)], segments=32)
    lathe("metal", [(.78, .34), (.78, .4), (.72, .44), (.01, .44)], segments=32)


def robot_pawn():
    """A drone."""
    dock()
    lathe("metal", [(.3, .44), (.14, .6), (.11, .85), (.24, 1.0), (.01, 1.0)], segments=16)
    ball("side", (0, 0, 1.4), .5, segments=20)
    lathe("accent", [(.505, 1.34), (.53, 1.36), (.53, 1.44), (.505, 1.46)])
    rod("metal", (0, .4, 1.43), (0, .5, 1.44), .27, .25, 16)
    rod("glow", (0, .44, 1.43), (0, .53, 1.44), .18, .16, 16)
    for x in (-1, 1):
        rod("metal", (x * .46, 0, 1.4), (x * .62, 0, 1.4), .13)
        box("accent", (x * .68, -.02, 1.44), (.1, .5, .56), bevel=.04, taper=.7)
    rod("metal", (.12, -.1, 1.84), (.12, -.1, 2.1), .03, sides=6)
    ball("glow", (.12, -.1, 2.12), .07, segments=8)


def robot_rook():
    """The heavy unit, as broad as a tower."""
    dock()
    for x in (-1, 1):
        box("metal", (x * .42, 0, .68), (.36, 1.1, .5), bevel=.1)
        box("accent", (x * .62, 0, 1.55), (.3, .84, .72), bevel=.06)
        rod("metal", (x * .62, .3, 1.72), (x * .62, .92, 1.8), .11)
        rod("glow", (x * .62, .9, 1.8), (x * .62, .95, 1.805), .075)
        for y in (-1, 1):
            box("side", (x * .4, y * .4, 2.05), (.3, .3, .34), bevel=.03)
    box("side", (0, 0, 1.42), (1.02, 1.08, 1.1), bevel=.08)
    box("metal", (0, .53, 1.66), (.7, .08, .26), bevel=.02)
    box("glow", (0, .57, 1.66), (.56, .05, .11), bevel=0)
    for z in (1.2, 1.35, 1.5):
        box("metal", (0, -.55, z), (.56, .06, .07), bevel=0)
    rod("glow", (0, 0, 1.96), (0, 0, 2.04), .2, .17, 16)


def robot_knight():
    """The agile mech: a steel horse."""
    dock()
    plate("metal", [(-.5, .42), (.4, .42), (.34, 1.0), (.2, 1.5), (-.1, 2.0), (-.4, 1.8), (-.55, 1.1)], .3)
    plate("side", [(-.56, .42), (.44, .42), (.4, .85), (-.58, .98)], .72, bevel=.05)
    plate("side", [(-.6, 1.06), (.38, .94), (.3, 1.32), (-.55, 1.52)], .6, bevel=.05)
    plate("side", [(-.52, 1.6), (.26, 1.4), (.1, 1.8), (-.34, 2.02)], .5, bevel=.05)
    plate("side", [(-.32, 2.1), (.1, 2.3), (.42, 2.12), (.95, 1.72), (.95, 1.55), (.62, 1.52), (.12, 1.72)], .46, bevel=.05)
    plate("metal", [(.16, 1.64), (.6, 1.46), (.86, 1.46), (.8, 1.33), (.5, 1.32), (.14, 1.5)], .3, bevel=.02)
    for x in (-1, 1):
        plate("accent", [(-.2, 2.2), (.04, 2.26), (-.12, 2.7)], .09, x * .16, bevel=.01)
        rod("glow", (x * .2, .32, 2.0), (x * .25, .32, 2.0), .085)
        rod("metal", (x * .2, .02, 1.85), (x * .29, .02, 1.85), .17)
        box("glow", (x * .36, -.06, .7), (.04, .5, .08), bevel=0)
    for y, z, turn in ((-.36, 2.2, 38), (-.58, 1.85, 62), (-.72, 1.42, 80), (-.74, .98, 92)):
        box("accent", (0, y, z), (.12, .16, .4), (turn - 75, 0, 0), bevel=.03)


def robot_bishop():
    """The support unit, with a split head and a halo."""
    dock()
    lathe("side", [(.62, .44), (.56, .6), (.3, 1.15), (.24, 1.4), (.01, 1.4)])
    lathe("metal", [(.17, 1.38), (.17, 1.55), (.01, 1.55)], segments=16)
    lathe("side", [(.22, 1.52), (.5, 1.72), (.46, 1.86), (.24, 1.98), (.01, 2.0)])
    lathe("accent", [(.51, 1.70), (.53, 1.72), (.52, 1.78), (.49, 1.8)])
    lathe("metal", [(.14, 1.96), (.14, 2.1), (.01, 2.1)], segments=16)
    lathe("side", [(.2, 2.06), (.36, 2.2), (.39, 2.38), (.26, 2.7), (.06, 2.95), (.01, 2.97)])
    box("glow", (.13, .16, 2.55), (.09, .5, .52), (0, 32, 0), bevel=0)
    ring("accent", (0, -.24, 2.45), .55, .05, (90, 0, 0))
    for i in range(5):
        a = math.radians(18 + 36 * i)
        ball("glow", (.55 * math.cos(a), -.24, 2.45 + .55 * math.sin(a)), .075, segments=8)
    for x in (-1, 1):
        tube("metal", [(x * .44, 0, 1.75), (x * .64, .1, 1.45), (x * .5, .38, 1.22)], [.09, .07, .06], sides=8)
        ball("glow", (x * .5, .42, 1.22), .1, segments=8)


def robot_queen():
    """The elite android, with a crown of lights."""
    dock()
    lathe("side", [(.78, .44), (.72, .58), (.4, 1.15), (.24, 1.5), (.01, 1.5)])
    lathe("accent", [(.74, .56), (.76, .58), (.63, .8), (.58, .82)])
    lathe("metal", [(.2, 1.46), (.18, 1.6), (.2, 1.66), (.01, 1.66)], segments=16)
    lathe("side", [(.22, 1.62), (.44, 1.92), (.4, 2.05), (.2, 2.14), (.01, 2.16)])
    ball("glow", (0, .36, 1.88), .1, segments=10)
    lathe("metal", [(.12, 2.12), (.12, 2.24), (.01, 2.24)], segments=16)
    ball("side", (0, 0, 2.46), .31, (1, 1, 1.05), 20)
    ball("glow", (0, .08, 2.47), .26, (1.05, 1, .35), 16)
    lathe("accent", [(.28, 2.62), (.33, 2.64), (.3, 2.72), (.2, 2.74)])
    for i in range(8):
        a = math.tau * i / 8
        x, y = math.cos(a), math.sin(a)
        rod("metal", (.24 * x, .24 * y, 2.68), (.46 * x, .46 * y, 3.02), .045, .03, 6)
        ball("glow", (.47 * x, .47 * y, 3.05), .085, segments=8)
    for x in (-1, 1):
        ball("accent", (x * .48, 0, 1.96), .16, segments=12)
        tube("side", [(x * .5, 0, 1.92), (x * .66, .06, 1.55), (x * .6, .22, 1.2)], [.1, .08, .06], sides=10)


def robot_king():
    """The commander, with an antenna like the cross of a king."""
    dock()
    for x in (-1, 1):
        box("side", (x * .28, 0, .82), (.36, .48, .8), bevel=.05, taper=.8)
        box("metal", (x * .28, .06, .54), (.42, .6, .2), bevel=.04)
        box("accent", (x * .7, 0, 2.06), (.46, .6, .36), (0, x * 14, 0), bevel=.06)
        tube("metal", [(x * .72, 0, 1.95), (x * .82, .02, 1.6), (x * .74, .22, 1.28)], [.13, .11, .1], sides=10)
        box("side", (x * .77, .16, 1.38), (.26, .32, .44), (-22, 0, 0), bevel=.04)
    box("metal", (0, 0, 1.3), (.6, .42, .3), bevel=.04)
    box("side", (0, 0, 1.78), (.8, .58, .8), bevel=.07)
    rod("glow", (0, .27, 1.86), (0, .33, 1.86), .15, sides=16)
    # A cape of steel plates.
    for i, (z, w) in enumerate(((1.95, .86), (1.55, .98), (1.13, 1.1), (.72, 1.2))):
        box("accent", (0, -.38 - i * .06, z), (w, .07, .44), (-9, 0, 0), bevel=.02)
    rod("metal", (0, 0, 2.15), (0, 0, 2.3), .15)
    box("side", (0, 0, 2.48), (.5, .5, .42), bevel=.06)
    box("glow", (0, .25, 2.5), (.38, .05, .1), bevel=0)
    lathe("accent", [(.3, 2.68), (.34, 2.7), (.36, 2.82), (.3, 2.82), (.01, 2.78)], segments=8)
    box("glow", (0, 0, 3.12), (.13, .13, .64), bevel=.02)
    box("glow", (0, 0, 3.18), (.48, .13, .13), bevel=.02)


# --- People, for the other armies. ---

LEVELS = {"pawn": 1.28, "bishop": 1.78, "queen": 2.0, "king": 2.12}


def person(role, waist=.62, skirt=.6, sash=True, slot="side", skin="skin"):
    """A robe with a head on it. Returns how high the middle of the head is."""
    foot()
    top = LEVELS[role]
    wide = {"pawn": .84, "bishop": .9, "queen": 1.12, "king": 1.12}[role]
    at = lambda part: .42 + (top - .42) * part
    lathe(slot, [(skirt * wide, .42), (skirt * wide * .92, at(.2)), (skirt * wide * waist, at(.62)),
                 (.4 * wide, at(.86)), (.33 * wide, at(.95)), (.01, at(1.02))])
    if sash:
        r = skirt * wide * waist
        lathe("accent", [(r * 1.06, at(.55)), (r * 1.1, at(.57)), (r * 1.06, at(.66)), (r * .98, at(.67))])
    lathe(skin, [(.12, at(.95)), (.12, top + .12), (.01, top + .12)], segments=12)
    size = .25 + .02 * (role in ("queen", "king"))
    ball(skin, (0, 0, top + .24), size)
    return top + .24


def arm(x, y, z, shoulder, slot="side", hand="skin"):
    side = 1 if x > 0 else -1
    rod(slot, (side * .3, 0, shoulder), (x * .96, y * .9, z), .12, .09, 10)
    ball(hand, (x, y, z), .09, segments=8)


def spear(x, y, high, tip="metal", low=.42):
    rod("wood", (x, y, low), (x, y, high), .045, sides=8)
    rod(tip, (x, y, high - .04), (x, y, high + .1), .03, .11, 6)
    rod(tip, (x, y, high + .1), (x, y, high + .42), .11, .005, 6)


def sword(x, y, z, long=.95):
    box("wood", (x, y, z - .02), (.09, .09, .24), bevel=.01)
    box("metal", (x, y, z + .12), (.34, .1, .07), bevel=.01)
    box("metal", (x, y, z + .14 + long / 2), (.12, .05, long), bevel=.01, taper=.5)


def cape(top, wide=.8):
    lathe("accent", [(wide, .44), (wide * .84, .9), (wide * .66, top * .72), (.5, top - .1), (.01, top - .02)], (0, -.15, 0))


def crown(z, r=.28, points=6, high=.32, slot="metal", gem=None):
    lathe(slot, [(r, z), (r * 1.06, z + .02), (r * 1.14, z + .16), (r, z + .16), (.01, z + .1)])
    for i in range(points):
        a = math.tau * i / points + math.pi / 2
        c, s = math.cos(a), math.sin(a)
        rod(slot, (r * 1.05 * c, r * 1.05 * s, z + .12), (r * 1.4 * c, r * 1.4 * s, z + .14 + high), .085, .02, 6)
        if gem:
            ball(gem, (r * 1.4 * c, r * 1.4 * s, z + .16 + high), .055, segments=8)


def beard(z, long, slot="wood"):
    tube(slot, [(0, .18, z - .06), (0, .29, z - long * .5), (0, .24, z - long)], [.18, .15, .03], sides=10)


def hair(z, slot="wood", tail=.5):
    ball(slot, (0, -.06, z + .04), .28, (1, .95, 1), 14)
    if tail:
        tube(slot, [(0, -.2, z), (0, -.36, z - tail * .5), (0, -.34, z - tail)], [.17, .15, .04], sides=10)


def horse(neck="side", armour="accent", mane="wood", plume=None, high=2.0):
    """The head and neck of a horse, with a bridle or armour."""
    k = high / 2.0
    tube(neck, [(0, -.08, .4), (0, -.3, .85 * k), (0, -.26, 1.35 * k), (0, .02, 1.85 * k)], [.56, .46, .35, .27], sides=14, steps=5)
    tube(neck, [(0, -.08, 1.86 * k), (0, .2, 1.94 * k), (0, .56, 1.62 * k), (0, .8, 1.36 * k)], [.25, .28, .2, .17], sides=12)
    for x in (-1, 1):
        rod(neck, (x * .13, -.06, 2.0 * k), (x * .19, -.1, 2.36 * k), .09, .01, 6)
        ball("metal", (x * .22, .27, 1.88 * k), .055, segments=8)
    for y, z, size in ((-.12, 2.14, .3), (-.36, 1.96, .32), (-.55, 1.66, .34), (-.68, 1.32, .34), (-.76, .98, .3)):
        plate(mane, [(y + .2, z * k + size * .5), (y + .2, z * k - size * .6), (y - .1, z * k - size * .5), (y - .06, z * k + size * .25)], .13, bevel=.02)
    lathe(armour, [(.64, .42), (.66, .5), (.56, .78), (.5, .8)], (0, -.12, 0))
    ring(armour, (0, .5, 1.68 * k), .21, .035, (-52, 0, 0))
    if plume:
        tube(plume, [(0, .08, 2.12 * k), (0, .02, 2.42 * k), (0, -.22, 2.56 * k), (0, -.42, 2.4 * k)], [.06, .13, .12, .02], sides=8)


def crest(z, slot="accent", across=False, size=1.0):
    """The brush on a Greek or Roman helmet."""
    points = [(-.42, -.12), (-.4, .14), (-.24, .36), (0, .44), (.22, .36), (.32, .16), (.26, .1), (0, .24), (-.22, .1), (-.3, -.14)]
    part = plate(slot, [(y * size, b * size) for y, b in points], .11, bevel=.02)
    part.location.z = z
    if across:
        part.rotation_euler.z = math.pi / 2


def helmet(z, r=.29, slot="metal"):
    lathe(slot, [(r, z - .1), (r * 1.04, z - .06), (r * .98, z + .12), (r * .7, z + .27), (.01, z + .34)], segments=20)


def roof(z, wide, tall, slot="accent"):
    """A roof with four corners that turn up."""
    lathe(slot, [(wide, z), (wide * 1.02, z + .05), (wide * .62, z + tall * .4), (wide * .25, z + tall), (.01, z + tall)], segments=4)
    for i in range(4):
        a = i * math.tau / 4
        c, s = math.cos(a), math.sin(a)
        rod(slot, (wide * .92 * c, wide * .92 * s, z + .04), (wide * 1.12 * c, wide * 1.12 * s, z + .2), .07, .02, 6)


def disc(slot, at, r, thick=.06, sides=20, turn=0):
    """A flat round shape that faces the opponent."""
    x, y, z = at
    rod(slot, (x, y - thick / 2, z), (x, y + thick / 2, z), r, sides=sides)


def rays(slot, at, r, long, count=12, thick=.05):
    x, y, z = at
    for i in range(count):
        a = math.tau * i / count
        c, s = math.cos(a), math.sin(a)
        rod(slot, (x + r * c, y, z + r * s), (x + (r + long) * c, y, z + (r + long) * s), thick * 1.6, .01, 5)


# --- Medieval ---

def medieval_pawn():
    z = person("pawn")
    lathe("metal", [(.42, z + .02), (.42, z + .06), (.28, z + .1), (.22, z + .28), (.01, z + .34)])
    plate("accent", [(.0, 1.25), (.0, .75), (-.26, .5), (-.52, .75), (-.52, 1.25)], .09, bevel=.02)
    from figures import parts
    parts[-1].rotation_euler.z, parts[-1].location = math.pi / 2, (-.62, .42, 0)
    arm(.52, .2, 1.0, 1.15)
    spear(.5, .26, 1.5)


def medieval_rook():
    foot()
    lathe("side", [(.74, .42), (.66, .6), (.58, 1.0), (.56, 1.5), (.72, 1.68), (.72, 1.84), (.01, 1.84)])
    for i in range(8):
        a = math.tau * i / 8
        box("side", (.6 * math.cos(a), .6 * math.sin(a), 1.97), (.24, .26, .28), (0, 0, 45 * i), bevel=.02)
    for z in (.95, 1.4):
        lathe("accent", [(.6, z), (.62, z + .02), (.62, z + .08), (.6, z + .1)])
    for y in (-1, 1):
        box("wood", (0, y * .6, .68), (.32, .12, .48), bevel=.03)
        box("wood", (0, y * .56, 1.24), (.1, .06, .26), bevel=.01)
    rod("wood", (0, 0, 1.8), (0, 0, 2.62), .035, sides=6)
    plate("accent", [(0, 2.6), (-.5, 2.46), (0, 2.28)], .04, bevel=0)


def medieval_knight():
    foot()
    horse("side", "accent", "metal", "accent")
    plate("metal", [(.14, 2.24), (.36, 2.16), (.78, 1.66), (.72, 1.6), (.3, 2.0), (.1, 2.12)], .3, bevel=.03)


def medieval_bishop():
    z = person("bishop")
    beard(z, .4)
    lathe("side", [(.25, z + .1), (.3, z + .3), (.26, z + .52), (.02, z + .9)], segments=20, stretch=(1, .8, 1))
    lathe("accent", [(.265, z + .1), (.285, z + .12), (.3, z + .22), (.28, z + .24)], segments=20, stretch=(1, .85, 1))
    for y in (-1, 1):
        box("accent", (0, y * .2, z + .42), (.07, .06, .5), (y * 12, 0, 0), bevel=0)
    arm(.56, .24, 1.35, 1.55)
    rod("wood", (.6, .26, .42), (.6, .26, 2.5), .05, sides=8)
    tube("metal", [(.6, .26, 2.45), (.6, .3, 2.75), (.6, .5, 2.86), (.6, .62, 2.68), (.6, .48, 2.56)], [.055] * 5, sides=8)


def medieval_queen():
    z = person("queen", .42, .72)
    hair(z, tail=.8)
    crown(z + .1, .26, 8, .24, gem="accent")
    rod("accent", (0, -.03, z + .16), (0, -.22, z + .86), .2, .02, 14)
    for x in (-1, 1):
        arm(x * .3, .42, 1.5, 1.75)
    ball("metal", (0, .48, 1.52), .13, segments=12)


def medieval_king():
    z = person("king", .78, .68)
    cape(2.05)
    beard(z, .5)
    crown(z + .1, .3, 6, .28, gem="accent")
    box("metal", (0, 0, z + .66), (.1, .1, .42), bevel=.01)
    box("metal", (0, 0, z + .72), (.3, .1, .1), bevel=.01)
    arm(.7, .24, 1.5, 1.85)
    sword(.74, .26, 1.5, 1.25)
    arm(-.52, .42, 1.42, 1.8)
    ball("metal", (-.54, .48, 1.6), .15, segments=12)


# --- Imperial China ---

def china_pawn():
    z = person("pawn")
    lathe("accent", [(.5, z + .02), (.48, z + .05), (.2, z + .28), (.05, z + .4), (.01, z + .5)])
    arm(.52, .2, 1.0, 1.15)
    spear(.5, .26, 1.5)
    plate("metal", [(.24, 1.85), (.52, 1.72), (.6, 2.0), (.48, 2.2), (.44, 1.98)], .05, .55, bevel=.01)


def china_rook():
    foot()
    box("side", (0, 0, .74), (1.2, 1.2, .66), taper=.88)
    for y in (-1, 1):
        box("wood", (0, y * .56, .66), (.36, .1, .44), bevel=.02)
    lathe("accent", [(1.0, 1.06), (1.02, 1.1), (.6, 1.34), (.01, 1.34)], segments=4)
    for part in _last():
        part.rotation_euler.z = math.pi / 4
    box("side", (0, 0, 1.48), (.84, .84, .36))
    for x in (-.36, .36):
        for y in (-.36, .36):
            rod("wood", (x, y, 1.3), (x, y, 1.68), .05, sides=6)
    roof(1.66, .86, .55)
    for part in _last(5):
        part.rotation_mode = "XYZ"
    ball("metal", (0, 0, 2.28), .1, segments=8)


def _last(count=1):
    from figures import parts
    return parts[-count:]


def china_knight():
    foot()
    horse("side", "accent", "wood", "accent")
    for x in (-1, 1):
        ball("metal", (x * .5, .1, .9), .11, segments=8)
    ball("metal", (0, .5, .92), .13, segments=8)


def china_bishop():
    """The scholar, with the long wings of his hat and a scroll."""
    z = person("bishop", .66)
    beard(z, .6)
    lathe("accent", [(.27, z + .08), (.28, z + .12), (.27, z + .34), (.01, z + .36)], segments=16)
    box("accent", (0, -.1, z + .46), (.38, .26, .3), bevel=.04)
    for x in (-1, 1):
        box("accent", (x * .56, -.14, z + .3), (.62, .05, .1), (0, x * 6, 0), bevel=.02)
        arm(x * .24, .44, 1.3, 1.55)
    rod("foam", (-.36, .5, 1.36), (.36, .5, 1.36), .1, sides=12)
    for x in (-.38, .38):
        rod("wood", (x - .06, .5, 1.36), (x + .06, .5, 1.36), .05, sides=8)


def china_queen():
    """The empress, with a phoenix crown and a fan."""
    z = person("queen", .46, .72)
    hair(z, "wood", 0)
    ball("wood", (0, -.08, z + .32), .2, segments=12)
    crown(z + .1, .27, 9, .3, gem="accent")
    for x in (-1, 1):
        rod("metal", (x * .3, 0, z + .16), (x * .62, 0, z + .3), .03, sides=6)
        rod("accent", (x * .6, 0, z + .3), (x * .6, 0, z - .1), .045, .01, 6)
    arm(.46, .36, 1.62, 1.75)
    rod("wood", (.5, .4, 1.5), (.56, .44, 1.95), .03, sides=6)
    disc("accent", (.58, .46, 2.16), .3)
    disc("metal", (.58, .46, 2.16), .1, .09)
    arm(-.3, .4, 1.45, 1.75)


def china_king():
    """The emperor. His flat hat has strings of beads in front and behind."""
    z = person("king", .8, .7)
    cape(2.05, .82)
    beard(z, .62)
    lathe("metal", [(.29, z + .08), (.3, z + .1), (.29, z + .4), (.01, z + .4)], segments=16)
    box("accent", (0, 0, z + .5), (.62, 1.0, .1), bevel=.02)
    ball("metal", (0, 0, z + .62), .11, segments=10)
    for y in (-.45, .45):
        for x in (-.24, -.08, .08, .24):
            rod("metal", (x, y, z + .46), (x, y, z + .12), .032, .022, 5)
    for x in (-1, 1):
        arm(x * .3, .5, 1.5, 1.85)
    box("metal", (0, .56, 1.66), (.14, .05, .5), bevel=.01)
    box("metal", (0, .52, .95), (.24, .08, .7), (-7, 0, 0), bevel=.01)


# --- Greece and Rome ---

def round_shield(x, z, r):
    shield((x, .12, z), r)


def greek_pawn():
    z = person("pawn", .7)
    helmet(z)
    crest(z + .06)
    box("metal", (0, .27, z - .04), (.07, .06, .26), bevel=.01)
    round_shield(-.5, 1.0, .44)
    arm(.52, .2, 1.0, 1.15)
    spear(.5, .26, 1.5)


def temple(columns, high=1.0, wide=.62):
    foot()
    box("side", (0, 0, .5), (wide * 2.2, wide * 2.2, .16), bevel=.02)
    for i in range(columns):
        for j in range(columns):
            if 0 < i < columns - 1 and 0 < j < columns - 1:
                continue
            x, y = ((k / (columns - 1) * 2 - 1) * wide * .86 for k in (i, j))
            rod("side", (x, y, .56), (x, y, .56 + high), .125, .1, 10)
    box("wood", (0, 0, .56 + high / 2), (wide, wide, high), bevel=0)


def greek_rook():
    temple(3)
    box("accent", (0, 0, 1.64), (1.36, 1.36, .16), bevel=.02)
    for y in (-.6, 0, .6):
        plate("side", [(-.72, 1.72), (.72, 1.72), (0, 2.2)], .12, bevel=.01)
        part = _last()[0]
        part.rotation_euler.z, part.location.y = math.pi / 2, y
    for way in (1, -1):
        box("accent", (way * .37, 0, 1.99), (.88, 1.4, .08), (0, way * 33.5, 0), bevel=.01)
    ball("metal", (0, .68, 1.88), .1, (1, .5, 1), 8)


def greek_knight():
    """The centaur, with a bow."""
    foot()
    tube("wood", [(0, -.72, .98), (0, -.35, 1.05), (0, .12, 1.05)], [.3, .33, .32], sides=12)
    for x in (-.2, .2):
        for y in (-.62, .16):
            tube("wood", [(x, y, 1.0), (x, y + .04, .72), (x, y - .03, .42)], [.14, .09, .1], sides=8, steps=2)
    tube("accent", [(0, -.95, 1.15), (0, -1.0, .85), (0, -.92, .6)], [.09, .13, .02], sides=8)
    tube("side", [(0, .16, 1.05), (0, .2, 1.45), (0, .16, 1.85)], [.31, .28, .34], sides=14)
    ball("skin", (0, .2, 2.2), .25)
    hair(2.24, "wood", 0)
    _last()[0].location.y = .14
    ring("metal", (0, .18, 2.32), .27, .035)
    lathe("accent", [(.36, 1.06), (.38, 1.1), (.35, 1.24), (.31, 1.25)], (0, .17, 0))
    tube("side", [(-.3, .2, 1.78), (-.5, .45, 1.65), (-.55, .75, 1.6)], [.11, .09, .07], sides=8)
    tube("metal", [(-.56, .52, 2.4), (-.56, .82, 2.1), (-.56, .86, 1.6), (-.56, .82, 1.1), (-.56, .52, .85)], [.02, .045, .05, .045, .02], sides=6)
    rod("foam", (-.56, .52, 2.4), (-.56, .52, .85), .012, sides=4)
    tube("side", [(.3, .16, 1.78), (.5, .1, 1.55), (.25, .42, 1.55)], [.11, .09, .07], sides=8)


def greek_bishop():
    """The oracle, with a veil and a bowl of fire."""
    z = person("bishop", .55, .66)
    lathe("accent", [(.46, z - .62), (.34, z - .2), (.31, z + .06), (.22, z + .3), (.01, z + .4)], (0, -.09, 0))
    ring("metal", (0, -.02, z + .2), .29, .035)
    for x in (-1, 1):
        arm(x * .3, .46, 1.5, 1.6)
    lathe("metal", [(.08, 1.4), (.1, 1.5), (.34, 1.62), (.36, 1.72), (.01, 1.68)], (0, .56, 0), 16)
    tube("glow", [(0, .56, 1.68), (.05, .56, 1.95), (-.05, .56, 2.25), (.02, .56, 2.5)], [.2, .19, .1, .01], sides=8)


def greek_queen(shape="round"):
    z = person("queen", .44, .7)
    hair(z, tail=.7)
    helmet(z + .04, .3)
    crest(z + .22, across=shape != "round", size=1.25)
    if shape == "round":
        shield((-.52, .14, 1.32), .52)
    else:
        plate("side", [(-.34, .62), (.34, .62), (.34, 1.92), (-.34, 1.92)], .1, -.62)
        plate("accent", [(-.27, .72), (.27, .72), (.27, 1.82), (-.27, 1.82)], .14, -.63)
        ball("metal", (-.72, 0, 1.27), .14, segments=8)
    arm(.56, .24, 1.5, 1.78)
    spear(.58, .26, 2.8)


def wreath(z, r=.28):
    for i in range(12):
        a = math.tau * i / 12
        rod("metal", (r * math.cos(a), r * math.sin(a), z), (r * 1.2 * math.cos(a + .35), r * 1.2 * math.sin(a + .35), z + .16), .07, .01, 5)


def greek_king():
    """Inspired by Zeus, with a bolt of lightning."""
    z = person("king", .8, .68)
    cape(2.0, .74)
    hair(z, "foam", .35)
    beard(z, .62, "foam")
    wreath(z + .16)
    arm(.7, .1, 2.35, 1.9, hand="skin")
    plate("glow", [(-.2, 3.45), (.16, 3.4), (.02, 2.98), (.22, 2.95), (-.08, 2.2), (-.04, 2.72), (-.24, 2.74)], .1, .72, bevel=.01)
    arm(-.6, .3, 1.5, 1.85)
    rod("wood", (-.64, .32, .42), (-.64, .32, 2.7), .05, sides=8)
    ball("metal", (-.64, .32, 2.78), .13, segments=10)


def roman_pawn():
    z = person("pawn", .72)
    helmet(z)
    crest(z + .06, across=True)
    for x in (-1, 1):
        box("metal", (x * .25, .06, z - .12), (.05, .2, .26), bevel=.01)
    plate("accent", [(-.28, .5), (.28, .5), (.28, 1.42), (-.28, 1.42)], .1, -.56)
    ball("metal", (-.63, 0, .96), .12, segments=8)
    arm(.52, .2, 1.0, 1.15)
    sword(.55, .22, 1.0, .7)


def roman_rook():
    """A gate with arches."""
    foot()
    box("side", (0, 0, 1.0), (1.3, 1.1, 1.16), bevel=.03)
    for y in (-1, 1):
        for x in (-.32, .32):
            box("wood", (x, y * .54, .78), (.34, .08, .62), bevel=0)
            rod("wood", (x, y * .5, 1.08), (x, y * .58, 1.08), .17, sides=16)
        for x in (-.6, 0, .6):
            rod("side", (x, y * .57, .46), (x, y * .57, 1.52), .075, sides=8)
    box("accent", (0, 0, 1.64), (1.42, 1.22, .14), bevel=.02)
    box("side", (0, 0, 1.82), (1.24, 1.04, .26), bevel=.02)
    for x in (-.52, 0, .52):
        for y in (-.42, .42):
            box("side", (x, y, 2.04), (.24, .22, .24), bevel=.02)
    ball("metal", (0, .55, 1.82), .11, (1, .5, 1), 8)


def roman_knight():
    foot()
    horse("side", "accent", "accent")
    rod("wood", (.5, -.1, .42), (.5, -.1, 2.2), .04, sides=6)
    box("accent", (.5, -.06, 1.92), (.42, .04, .4), bevel=0)
    for x in (-1, 1):
        plate("metal", [(-.05, 2.2), (.12, 2.28), (.05, 2.5)], .05, .5 + x * .1, bevel=0)
    ball("metal", (.5, -.1, 2.28), .09, segments=8)


def roman_bishop():
    """The augur, with a hood and a curved staff."""
    z = person("bishop", .66, .64)
    lathe("accent", [(.56, z - .75), (.42, z - .3), (.33, z), (.24, z + .32), (.01, z + .44)], (0, -.1, 0))
    arm(.56, .24, 1.35, 1.55)
    rod("wood", (.6, .26, .42), (.6, .26, 2.3), .05, sides=8)
    tube("metal", [(.6, .26, 2.25), (.6, .24, 2.6), (.6, .4, 2.85), (.6, .58, 2.75), (.6, .55, 2.55), (.6, .42, 2.58)], [.055, .055, .055, .05, .045, .03], sides=8)
    arm(-.4, .42, 1.4, 1.55)
    lathe("metal", [(.05, 1.44), (.24, 1.54), (.24, 1.6), (.01, 1.56)], (-.42, .5, 0), 14)


def roman_queen():
    greek_queen("tall")


def roman_king():
    """Inspired by Jupiter, with an eagle on his staff."""
    z = person("king", .8, .7)
    cape(2.05, .8)
    tube("accent", [(-.36, .2, 1.9), (0, .48, 1.5), (.42, .34, 1.0)], [.14, .15, .12], sides=8)
    hair(z, "wood", 0)
    beard(z, .35)
    wreath(z + .16, .29)
    arm(.7, .24, 1.55, 1.85)
    rod("wood", (.74, .26, .42), (.74, .26, 2.95), .05, sides=8)
    ball("metal", (.74, .26, 3.1), .13, (.8, 1, 1.2), 8)
    ball("metal", (.74, .32, 3.28), .08, segments=8)
    for x in (-1, 1):
        plate("metal", [(-.12, 0), (.1, 0), (.02, .42), (-.18, .3)], .05, bevel=0)
        part = _last()[0]
        part.location, part.rotation_euler.y = (.74 + x * .1, .24, 3.06), x * .75
    crown(z + .22, .27, 5, .3)


# --- Mythical courts, all freely invented ---

def cloud(r=.62, slot="foam"):
    for i in range(7):
        a = math.tau * i / 7
        ball(slot, (r * math.cos(a), r * math.sin(a), .52), .24, (1, 1, .75), 8)


def heaven_pawn():
    """A spirit with a flame on its head."""
    z = person("pawn", .6, slot="side", skin="foam")
    cloud(.55)
    tube("glow", [(0, 0, z + .16), (0, -.06, z + .36), (0, .03, z + .62)], [.17, .13, .01], sides=8)
    for x in (-1, 1):
        ball("accent", (x * .1, .22, z + .02), .05, segments=6)
        arm(x * .46, .28, 1.02, 1.14, hand="foam")
    ring("glow", (0, .3, 1.02), .24, .03, (90, 0, 0))


def heaven_rook():
    """A pagoda with lanterns."""
    foot()
    for i, (z, w) in enumerate(((.42, .62), (1.06, .5), (1.62, .38))):
        lathe("side", [(w, z), (w * .94, z + .42), (.01, z + .42)], segments=8)
        lathe("accent", [(w * 1.42, z + .4), (w * 1.44, z + .44), (w * .8, z + .64), (.01, z + .64)], segments=8)
        for k in range(8):
            a = math.tau * k / 8
            c, s = math.cos(a), math.sin(a)
            rod("accent", (w * 1.36 * c, w * 1.36 * s, z + .44), (w * 1.56 * c, w * 1.56 * s, z + .56), .05, .01, 5)
            if k % 2 == i % 2:
                ball("glow", (w * 1.4 * c, w * 1.4 * s, z + .3), .06, segments=6)
    lathe("metal", [(.1, 2.24), (.13, 2.34), (.05, 2.42), (.09, 2.5), (.01, 2.7)], segments=10)


def heaven_knight():
    """A dragon that rises from a cloud."""
    foot()
    cloud(.6)
    body = [(.3, -.3, .5), (-.25, -.45, .85), (-.35, .05, 1.1), (.2, .15, 1.35), (.15, -.25, 1.7), (0, 0, 2.05)]
    tube("side", body, [.3, .3, .28, .26, .24, .24], sides=12, steps=5)
    tube("side", [(0, -.04, 2.05), (0, .28, 2.12), (0, .62, 1.98), (0, .8, 1.92)], [.23, .26, .19, .14], sides=12)
    tube("side", [(0, .15, 1.95), (0, .5, 1.76), (0, .68, 1.72)], [.14, .1, .05], sides=8)
    for x in (-1, 1):
        ball("glow", (x * .19, .36, 2.22), .075, segments=8)
        tube("metal", [(x * .12, .05, 2.25), (x * .24, -.15, 2.5), (x * .2, -.32, 2.68)], [.06, .045, .01], sides=6)
        tube("accent", [(x * .13, .76, 1.92), (x * .34, .85, 1.75), (x * .4, .7, 1.45)], [.035, .03, .01], sides=5)
        tube("accent", [(x * .2, .05, 2.0), (x * .36, -.18, 1.95), (x * .4, -.36, 2.1)], [.1, .08, .01], sides=6)
    tube("accent", [(0, .05, 2.34), (0, -.25, 2.2), (0, -.42, 1.85)], [.1, .13, .03], sides=6)


def heaven_bishop():
    """The sage, with a long beard and a gourd on his staff."""
    z = person("bishop", .68)
    ball("skin", (0, -.02, z + .17), .22, segments=12)
    beard(z, .95, "foam")
    for x in (-1, 1):
        ball("foam", (x * .1, .23, z + .1), .06, (1.5, .6, .6), 6)
        arm(x * .5 if x > 0 else -.28, .3 if x > 0 else .44, 1.35, 1.55)
    tube("wood", [(.54, .32, .42), (.58, .32, 1.4), (.5, .32, 2.2), (.62, .34, 2.75)], [.055, .05, .05, .06], sides=8)
    ball("accent", (.76, .36, 2.4), .15, segments=10)
    ball("accent", (.74, .36, 2.62), .09, segments=8)
    ball("glow", (.62, .34, 2.86), .1, segments=8)


def halo(z, r, slot="glow"):
    ring(slot, (0, -.22, z), r, .045, (90, 0, 0))


def heaven_queen():
    z = person("queen", .42, .72)
    hair(z, "wood", .5)
    for x in (-1, 1):
        ball("wood", (x * .2, -.04, z + .34), .14, segments=10)
        tube("accent", [(x * .4, -.2, 1.85), (x * .75, -.3, 1.5), (x * .6, -.4, 1.0), (x * .85, -.35, .6)], [.05, .08, .07, .02], sides=6)
    halo(z + .1, .5)
    crown(z + .12, .24, 7, .28, gem="glow")
    arm(.4, .42, 1.6, 1.75)
    arm(-.3, .42, 1.5, 1.75)
    for i in range(6):
        a = math.tau * i / 6
        ball("accent", (.42 + .13 * math.cos(a), .5 + .13 * math.sin(a), 1.76), .09, (1, 1, .8), 6)
    ball("glow", (.42, .5, 1.8), .07, segments=6)


def heaven_king():
    z = person("king", .8, .7)
    cape(2.05, .82)
    beard(z, .7, "foam")
    halo(z + .1, .62)
    rays("metal", (0, -.24, z + .1), .62, .22, 14)
    lathe("metal", [(.28, z + .1), (.3, z + .12), (.24, z + .42), (.32, z + .5), (.01, z + .52)], segments=16)
    ball("glow", (0, 0, z + .62), .13, segments=10)
    arm(.66, .26, 1.5, 1.85)
    tube("metal", [(.7, .3, 1.0), (.7, .3, 1.6), (.7, .38, 1.95), (.7, .54, 2.0)], [.05, .05, .06, .05], sides=8)
    ball("glow", (.7, .56, 2.05), .13, segments=10)
    arm(-.4, .44, 1.45, 1.82)


def star(slot, at, r, points=8, thick=.07):
    rays(slot, at, r * .3, r * .7, points, thick)
    disc(slot, at, r * .42, thick)


# Every piece of this court has a body of its own, and a sign on its head that
# can be read from above, from behind and from the front. Seen from the game's
# camera a head is small, so the signs are large. Heights: king 1, queen .9,
# bishop .78, knight .7, rook .62, pawn .48.

def stars_pawn():
    """The court of the stars belongs to no real people or belief."""
    foot()
    lathe("side", [(.5, .42), (.44, .58), (.27, .86), (.24, .98), (.01, 1.02)])
    lathe("accent", [(.3, .92), (.37, .95), (.35, 1.02), (.2, 1.05)])
    ball("skin", (0, .05, 1.24), .25)
    lathe("metal", [(.35, 1.2), (.38, 1.24), (.36, 1.38), (.25, 1.55), (.01, 1.64)], (0, -.03, 0))
    star("glow", (0, .42, .72), .17, 5, .05)


def stars_rook():
    """An observatory: a wide, straight tower with a telescope in its dome."""
    foot()
    lathe("side", [(.82, .42), (.8, .5), (.78, 1.3), (.88, 1.38), (.88, 1.5), (.01, 1.5)])
    for z in (.56, 1.4):
        ring("accent", (0, 0, z), .83 if z < 1 else .89, .05)
    lathe("accent", [(.76, 1.5), *[(.76 * math.cos(math.radians(a)), 1.5 + .68 * math.sin(math.radians(a))) for a in range(15, 90, 15)], (.01, 2.18)])
    for i in range(8):
        a = math.tau * (i + .5) / 8
        box("glow", (.78 * math.cos(a), .78 * math.sin(a), 1.0), (.08, .18, .4), (0, 0, 360 * (i + .5) / 8), bevel=0)
    # The dome is open where the telescope looks out.
    box("wood", (0, .42, 1.86), (.34, .62, .42), (38, 0, 0), bevel=.02)
    rod("metal", (0, .25, 1.75), (0, 1.0, 2.2), .15, .19, 12)
    ring("accent", (0, .95, 2.17), .19, .04, (-59, 0, 0))
    rod("glow", (0, .99, 2.19), (0, 1.02, 2.21), .16, sides=12)


def stars_knight():
    """An antelope that leaps forward, with long horns."""
    foot()
    tube("side", [(0, -.42, .5), (0, -.3, .95), (0, .1, 1.25), (0, .3, 1.7)], [.4, .46, .36, .2], sides=14, steps=5)
    tube("side", [(0, .2, 1.72), (0, .45, 1.8), (0, .8, 1.62), (0, 1.0, 1.46)], [.22, .25, .17, .12], sides=12)
    for x in (-1, 1):
        # The front legs are folded for the jump.
        tube("side", [(x * .22, .1, .98), (x * .26, .56, .98), (x * .25, .72, .72), (x * .24, .5, .6)], [.17, .12, .09, .07], sides=8)
        tube("side", [(x * .24, -.45, .8), (x * .34, -.2, .6), (x * .32, -.35, .42)], [.24, .16, .12], sides=8)
        ball("glow", (x * .2, .52, 1.86), .06, segments=8)
        rod("side", (x * .17, .3, 1.88), (x * .5, .2, 1.96), .1, .01, 6)
        tube("metal", [(x * .1, .36, 1.95), (x * .2, .12, 2.36), (x * .34, -.28, 2.52), (x * .46, -.74, 2.45)], [.1, .09, .07, .02], sides=8)
    tube("accent", [(0, -.72, .9), (0, -.92, 1.05), (0, -.98, 1.3)], [.1, .12, .02], sides=8)
    ring("accent", (0, .16, 1.38), .33, .07, (-26, 0, 0))
    star("glow", (0, .5, 1.24), .16, 5, .05)


def stars_bishop():
    """The stargazer: slim, in a tall pointed hood."""
    foot()
    lathe("side", [(.5, .42), (.44, .6), (.36, 1.1), (.4, 1.5), (.3, 1.68), (.01, 1.72)])
    lathe("accent", [(.37, .98), (.41, 1.0), (.4, 1.08), (.36, 1.1)])
    ball("skin", (0, .16, 1.84), .23)
    lathe("accent", [(.44, 1.56), (.46, 1.62), (.41, 1.85), (.27, 2.2), (.1, 2.62), (.01, 2.72)], (0, -.06, 0))
    arm(.3, .42, 1.28, 1.5)
    arm(-.3, .42, 1.28, 1.5)
    # A planet with its ring, close to the chest.
    ball("glow", (0, .52, 1.36), .17, segments=12)
    ring("metal", (0, .52, 1.36), .27, .035, (64, 16, 0))


def stars_queen():
    """The queen of the moon: a narrow waist, a wide skirt and a crescent."""
    foot()
    lathe("side", [(.95, .42), (.93, .52), (.74, .86), (.42, 1.26), (.25, 1.5), (.25, 1.6), (.38, 1.76), (.36, 1.88), (.13, 1.98), (.01, 2.0)])
    lathe("accent", [(.94, .42), (.99, .44), (.97, .54), (.9, .57)])
    lathe("accent", [(.27, 1.46), (.31, 1.48), (.31, 1.6), (.27, 1.62)])
    ball("skin", (0, .02, 2.14), .26)
    hair(2.14, "accent", 0)
    arm(.42, .34, 1.32, 1.76)
    arm(-.42, .34, 1.32, 1.76)
    # A crescent that opens upwards, thick enough for a phone.
    points = []
    for k in range(17):
        a = math.radians(128 + 17.75 * k)
        thick = .03 + .27 * math.sin(math.pi * k / 16) ** .8
        points.append([(r * math.cos(a), y, 2.86 + r * math.sin(a)) for r, y in
                       ((.5, 0), (.5 - thick / 2, .12), (.5 - thick, 0), (.5 - thick / 2, -.12))])
    faces = [(4 * k + m, 4 * k + (m + 1) % 4, 4 * k + 4 + (m + 1) % 4, 4 * k + 4 + m) for k in range(16) for m in range(4)]
    mesh_part("glow", [q for four in points for q in four], [*faces, (3, 2, 1, 0), (64, 65, 66, 67)])


def stars_king():
    """The king of the sun: broad shoulders, a heavy cape and the sun as a crown."""
    foot()
    # A heavy robe that is open at the front.
    box("side", (0, .1, 1.18), (1.34, 1.0, 1.56), bevel=.2, taper=.76)
    for x in (-1, 1):
        rod("accent", (x * .24, .64, .5), (x * .15, .5, 1.94), .1, .08, 8)
        rod("side", (x * .52, .52, .46), (x * .42, .4, 1.9), .2, .14, 10)
    box("accent", (0, -.42, 1.22), (1.74, .26, 1.66), (-9, 0, 0), bevel=.08, taper=.84)
    for x in (-.66, -.24, .24, .66):
        rod("accent", (x * 1.1, -.62, .44), (x * .86, -.4, 1.98), .15, .1, 8)
    star("metal", (0, -.62, 1.34), .4, 8, .08)
    box("accent", (0, -.08, 2.04), (1.72, .84, .3), bevel=.12, taper=.8)
    box("metal", (0, .62, 1.08), (.98, .14, .15), bevel=.03)
    star("glow", (0, .66, 1.12), .2, 8, .08)
    for x in (-1, 1):
        ball("metal", (x * .74, -.06, 2.08), .24, (1, 1.2, .7), 12)
        arm(x * .56, .6, 1.42, 1.9)
    ball("skin", (0, .06, 2.48), .3)
    beard(2.5, .5, "accent")
    lathe("metal", [(.32, 2.6), (.36, 2.63), (.42, 2.86), (.01, 2.86)], segments=16)
    # The sun lies on his head, so that it is round from above.
    lathe("glow", [(.4, 2.84), (.42, 2.88), (.34, 3.04), (.01, 3.1)], segments=20)
    for i in range(10):
        a = math.tau * (i + .5) / 10
        c, s = math.cos(a), math.sin(a)
        rod("metal", (.36 * c, .36 * s, 2.82), (.86 * c, .86 * s, 3.3), .15, .02, 6)
    rod("metal", (0, 0, 3.0), (0, 0, 3.52), .13, .02, 8)


# --- The Andes: stepped walls, a llama, feathers and a golden sun ---

def feathers(z, r, count=7, long=.42, fan=150):
    for i in range(count):
        a = math.radians(90 + fan * (i / (count - 1) - .5))
        c, s = math.cos(a), math.sin(a)
        rod("accent" if i % 2 else "cloth", (r * .7 * c, -.06, z + r * .5 * s), (r * .7 * c + long * c, -.1, z + r * .5 * s + long * s), .05, .085, 6)


def andes_pawn():
    z = person("pawn", .74)
    lathe("cloth", [(.27, z + .04), (.29, z + .06), (.29, z + .16), (.27, z + .18)])
    hair(z, "wood", 0)
    feathers(z + .18, .1, 3, .3, 40)
    box("accent", (0, .4, 1.0), (.4, .06, .34), (-14, 0, 0), bevel=.01)
    shield((-.5, .1, .98), .34)
    arm(.52, .2, 1.0, 1.15)
    rod("wood", (.55, .22, .5), (.55, .22, 1.75), .045, sides=8)
    ball("metal", (.55, .22, 1.8), .16, (1, 1, .8), 7)


def andes_rook():
    foot()
    for i in range(3):
        box("side", (0, 0, .62 + i * .42), (1.34 - i * .26, 1.34 - i * .26, .42), bevel=.03, taper=.94)
        box("accent", (0, 0, .84 + i * .42), (1.3 - i * .26, 1.3 - i * .26, .06), bevel=.01)
    for y in (-1, 1):
        box("side", (0, y * .5, .9), (.36, .5, .95), (-y * 22, 0, 0), bevel=.01)
        box("wood", (0, y * .3, 1.92), (.24, .06, .34), bevel=0, taper=.8)
    box("side", (0, 0, 1.9), (.64, .56, .48), bevel=.03, taper=.9)
    box("accent", (0, 0, 2.18), (.76, .68, .12), bevel=.02)
    disc("metal", (0, 0, 2.42), .18, .08)
    rays("metal", (0, 0, 2.42), .18, .13, 10, .035)


def andes_knight():
    """A llama."""
    foot()
    tube("side", [(0, -.18, .4), (0, -.24, .8), (0, -.06, 1.3), (0, .06, 1.85)], [.58, .48, .32, .26], sides=12, steps=4)
    tube("side", [(0, .0, 1.92), (0, .18, 1.98), (0, .46, 1.86), (0, .62, 1.8)], [.24, .26, .17, .13], sides=12)
    ball("side", (0, -.04, 2.14), .2, segments=10)
    for x in (-1, 1):
        tube("side", [(x * .13, 0, 2.1), (x * .2, -.02, 2.35), (x * .13, .02, 2.58)], [.08, .08, .01], sides=7)
        ball("rock", (x * .21, .24, 2.05), .05, segments=8)
        for z, y in ((1.2, -.1), (.95, -.18)):
            rod("cloth", (x * .36, y, z), (x * .44, y, z - .22), .07, .03, 6)
    ball("rock", (0, .73, 1.82), .06, segments=6)
    lathe("cloth", [(.62, .5), (.6, .62), (.55, .8), (.5, .82)], (0, -.2, 0))
    lathe("accent", [(.57, .8), (.58, .84), (.5, .98), (.46, 1.0)], (0, -.2, 0))
    ring("accent", (0, .0, 1.52), .31, .05, (-12, 0, 0))
    ring("cloth", (0, .42, 1.88), .19, .03, (-76, 0, 0))


def andes_bishop():
    z = person("bishop", .66, .66)
    lathe("metal", [(.27, z + .04), (.29, z + .06), (.3, z + .2), (.27, z + .22)])
    feathers(z + .22, .2, 5, .56, 100)
    box("cloth", (0, .42, 1.2), (.44, .06, .8), (-12, 0, 0), bevel=.01)
    arm(.56, .24, 1.35, 1.55)
    rod("wood", (.6, .26, .42), (.6, .26, 2.3), .05, sides=8)
    disc("metal", (.6, .26, 2.5), .2, .08)
    rays("metal", (.6, .26, 2.5), .2, .14, 10, .035)


def andes_queen():
    z = person("queen", .46, .74)
    hair(z, tail=1.0)
    crown(z + .08, .27, 5, .12)
    disc("metal", (0, .02, z + .5), .2, .07)
    feathers(z + .3, .3, 7, .5, 150)
    lathe("cloth", [(.62, .86), (.64, .88), (.58, 1.06), (.54, 1.08)])
    arm(.3, .44, 1.55, 1.75)
    arm(-.3, .44, 1.55, 1.75)
    lathe("metal", [(.1, 1.5), (.17, 1.6), (.13, 1.74), (.19, 1.84), (.01, 1.8)], (0, .54, 0), 12)


def andes_king():
    """Inspired by the sun of the Andes."""
    z = person("king", .82, .7)
    cape(2.05, .82)
    crown(z + .06, .28, 4, .06)
    disc("metal", (0, -.12, z + .4), .5, .08, 24)
    rays("metal", (0, -.12, z + .4), .48, .3, 16, .06)
    disc("accent", (0, -.18, z + .4), .32, .08, 20)
    box("cloth", (0, .56, 1.4), (.5, .06, 1.0), (-11, 0, 0), bevel=.01)
    disc("metal", (0, .55, 1.86), .15, .08)
    arm(.68, .24, 1.5, 1.85)
    rod("wood", (.72, .26, .42), (.72, .26, 2.5), .055, sides=8)
    for i in range(6):
        a = math.tau * i / 6
        rod("metal", (.72, .26, 2.52), (.72 + .24 * math.cos(a), .26 + .24 * math.sin(a), 2.56), .09, .03, 5)
    ball("metal", (.72, .26, 2.62), .1, segments=8)


# --- Mechs that drive or fly when they move ---

def wheel(x, y, z, r=.2, wide=.14):
    rod("rock", (x - wide / 2, y, z), (x + wide / 2, y, z), r, sides=14)
    rod("metal", (x - wide / 2 - .02, y, z), (x + wide / 2 + .02, y, z), r * .5, sides=8)


def mech(high, wide, helm=1.0):
    """Legs, body, arms and a head of a mech. Returns the middle of the head."""
    dock()
    hip = .42 + high * .36
    for x in (-1, 1):
        box("side", (x * wide * .3, .02, .42 + high * .1), (wide * .32, wide * .5, high * .22), bevel=.04)
        box("metal", (x * wide * .28, 0, .42 + high * .28), (wide * .2, wide * .24, high * .2), bevel=.02)
        box("accent", (x * wide * .66, 0, .42 + high * .74), (wide * .3, wide * .46, high * .2), (0, x * 10, 0), bevel=.05)
        box("metal", (x * wide * .68, .03, .42 + high * .55), (wide * .16, wide * .18, high * .22), bevel=.02)
        box("side", (x * wide * .69, .12, .42 + high * .4), (wide * .24, wide * .34, high * .18), (-25, 0, 0), bevel=.04)
    box("metal", (0, 0, hip + high * .06), (wide * .5, wide * .36, high * .12), bevel=.02)
    box("side", (0, 0, .42 + high * .67), (wide * .92, wide * .52, high * .36), bevel=.06, taper=1.12)
    head = .42 + high * .95
    box("side", (0, 0, head), (.34 * helm, .34 * helm, .32 * helm), bevel=.05)
    box("glow", (0, .17 * helm, head + .02), (.26 * helm, .04, .07), bevel=0)
    return head


def mech_pawn():
    z = mech(1.35, .8, .85)
    for x in (-1, 1):
        wheel(x * .3, -.28, .95, .17)
    rod("metal", (0, 0, z + .1), (0, 0, z + .32), .025, sides=6)
    ball("glow", (0, 0, z + .34), .06, segments=8)


def mech_rook():
    z = mech(1.55, 1.12, 1.0)
    for x in (-1, 1):
        for y in (-.36, .36):
            wheel(x * .64, y, .62, .21, .16)
        rod("metal", (x * .62, -.1, 1.9), (x * .62, .55, 1.98), .1)
        for y in (-.2, .2):
            box("side", (x * .36, y, 2.0), (.26, .24, .24), bevel=.02)
    box("metal", (0, -.36, 1.35), (.8, .2, .7), bevel=.03)


def mech_knight():
    dock()
    wheel(0, .46, .72, .32, .2)
    wheel(0, -.52, .72, .32, .24)
    plate("side", [(-.7, 1.0), (.1, .72), (.46, 1.05), (.36, 1.42), (-.2, 1.5), (-.62, 1.34)], .42, bevel=.06)
    plate("metal", [(-.2, 1.44), (.24, 1.36), (.12, 2.0), (-.24, 1.9)], .28, bevel=.03)
    plate("side", [(-.34, 1.92), (-.04, 2.26), (.3, 2.14), (.86, 1.76), (.82, 1.58), (.4, 1.62), (.04, 1.76)], .42, bevel=.05)
    plate("metal", [(.12, 1.68), (.7, 1.52), (.64, 1.42), (.2, 1.5)], .26, bevel=.02)
    for x in (-1, 1):
        rod("glow", (x * .18, .3, 1.98), (x * .23, .3, 1.98), .075)
        plate("accent", [(-.2, 2.1), (.02, 2.2), (-.2, 2.62)], .08, x * .15, bevel=.01)
        plate("accent", [(-.6, 1.36), (.2, 1.46), (-.1, 1.1)], .08, x * .24, bevel=.01)
        rod("metal", (x * .16, .46, .72), (x * .16, .2, 1.3), .05)
    for y, z in ((-.36, 1.98), (-.46, 1.68)):
        box("accent", (0, y, z), (.1, .14, .32), (-22, 0, 0), bevel=.02)


def mech_bishop():
    z = mech(2.0, .82, 1.0)
    lathe("side", [(.18, z + .12), (.22, z + .2), (.12, z + .5), (.01, z + .66)], segments=12)
    box("glow", (0, .13, z + .34), (.05, .1, .3), (14, 0, 0), bevel=0)
    for a in range(4):
        c, s = math.cos(a * math.tau / 4 + .5), math.sin(a * math.tau / 4 + .5)
        rod("accent", (.1 * c, -.38 + .1 * s, 2.3), (.72 * c, -.38 + .72 * s, 2.34), .05, .07, 5)
    rod("metal", (0, -.38, 1.7), (0, -.38, 2.4), .06)


def wings(z, y, span, slot="accent"):
    for x in (-1, 1):
        mesh = plate(slot, [(-.3, 0), (.26, 0), (-.12, span), (-.4, span * .94)], .06, bevel=.01)
        mesh.location, mesh.rotation_euler.y = (x * .2, y, z), x * math.radians(58)


def mech_queen():
    z = mech(2.2, .86, 1.0)
    wings(1.55, -.34, 1.05)
    wings(1.3, -.4, .62, "side")
    crown(z + .12, .17, 7, .3, "metal", "glow")
    for x in (-1, 1):
        rod("metal", (x * .2, -.42, 1.2), (x * .2, -.42, 1.75), .13, .1)
        rod("glow", (x * .2, -.42, 1.16), (x * .2, -.42, 1.21), .1)


def mech_king():
    z = mech(2.35, 1.12, 1.2)
    for x in (-1, 1):
        wheel(x * .44, -.36, .75, .24, .16)
        rod("metal", (x * .4, -.36, 1.7), (x * .4, -.36, 2.7), .07)
    box("accent", (0, -.36, 1.6), (.8, .2, 1.0), bevel=.04)
    rod("glow", (0, .28, 2.0), (0, .34, 2.0), .14, sides=16)
    crown(z + .18, .2, 5, .16, "metal")
    box("glow", (0, 0, z + .56), (.1, .1, .56), bevel=.01)
    box("glow", (0, 0, z + .62), (.4, .1, .1), bevel=.01)


def car(length, wide, high, wheels=2, cab=True):
    box("side", (0, 0, .34 + high / 2), (wide, length, high), bevel=.07, taper=.9)
    for x in (-1, 1):
        for i in range(wheels):
            wheel(x * wide * .5, length * (.36 - .72 * i / (wheels - 1)), .26, .25)
        ball("glow", (x * wide * .3, length * .49, .34 + high * .55), .08, segments=8)
    box("accent", (0, 0, .36 + high), (wide * .5, length * .92, .06), bevel=.01)
    if cab:
        box("metal", (0, -length * .05, .34 + high * 1.3), (wide * .8, length * .42, high * .6), bevel=.06, taper=.75)


def mech_pawnmove():
    car(1.2, .7, .32)


def mech_rookmove():
    car(1.7, 1.0, .5, 4, False)
    box("side", (0, -.1, 1.1), (.8, .9, .4), bevel=.07)
    rod("metal", (0, .3, 1.12), (0, 1.1, 1.16), .1)


def mech_knightmove():
    wheel(0, .62, .34, .34, .2)
    wheel(0, -.62, .34, .34, .24)
    plate("side", [(-.72, .72), (-.2, .5), (.4, .62), (.62, .98), (.24, 1.06), (-.2, .86), (-.76, 1.0)], .32, bevel=.06)
    plate("accent", [(.3, 1.04), (.64, .96), (.5, 1.3)], .26, bevel=.02)
    rod("metal", (-.34, .42, 1.1), (.34, .42, 1.1), .04)
    ball("glow", (0, .68, .86), .1, segments=8)


def mech_bishopmove():
    tube("side", [(0, .6, .8), (0, .1, .85), (0, -.4, .85), (0, -1.0, 1.0)], [.18, .36, .24, .07], sides=12)
    ball("metal", (0, .42, .9), .26, segments=12)
    rod("metal", (0, 0, 1.1), (0, 0, 1.45), .05)
    for a in range(4):
        c, s = math.cos(a * math.tau / 4 + .5), math.sin(a * math.tau / 4 + .5)
        rod("accent", (0, 0, 1.42), (1.0 * c, 1.0 * s, 1.42), .05, .07, 5)
    for x in (-1, 1):
        rod("metal", (x * .3, -.4, .36), (x * .3, .5, .36), .05)
    ball("glow", (0, -1.02, 1.0), .08, segments=8)


def mech_queenmove():
    tube("side", [(0, 1.05, .8), (0, .4, .85), (0, -.4, .85), (0, -.9, .85)], [.04, .22, .26, .2], sides=12)
    mesh = plate("accent", [(.35, 0), (-.5, 0), (-.75, 1.0), (-.45, 1.0)], .07, bevel=.01)
    mesh.rotation_euler.y, mesh.location.z = math.pi / 2, .84
    mesh = plate("accent", [(.35, 0), (-.5, 0), (-.75, 1.0), (-.45, 1.0)], .07, bevel=.01)
    mesh.rotation_euler.y, mesh.location.z = -math.pi / 2, .84
    plate("side", [(-.4, 1.0), (-.85, 1.0), (-.98, 1.45), (-.8, 1.45)], .06, bevel=.01)
    ball("glow", (0, -.92, .85), .15, segments=8)
    ball("metal", (0, .3, 1.02), .15, (1, 2, .8), 10)


def mech_kingmove():
    car(2.0, 1.05, .55, 4)
    for x in (-1, 1):
        rod("metal", (x * .42, -.5, .8), (x * .42, -.5, 1.6), .06)
    box("glow", (0, .1, 1.5), (.09, .09, .4), bevel=0)
    box("glow", (0, .1, 1.54), (.3, .09, .09), bevel=0)


# --- Two wars, as toy figures without any emblems ---

def brim_helmet(z, wide, high):
    lathe("accent", [(wide, z + .04), (wide, z + .08), (.29, z + .12), (.25, z + high), (.01, z + high + .1)], segments=20)


def peaked_cap(z, big=1.0):
    lathe("accent", [(.27, z + .08), (.28, z + .2), (.4 * big, z + .3), (.38 * big, z + .38), (.01, z + .42)], segments=20)
    box("rock", (0, .3, z + .1), (.4, .22, .04), (-14, 0, 0), bevel=.01)
    ball("metal", (0, .32, z + .24), .06, segments=8)


def soldier(helm):
    z = person("pawn", .82)
    helm(z)
    box("wood", (0, -.38, 1.0), (.42, .24, .42), bevel=.05)
    arm(.4, .34, 1.0, 1.15)
    rod("wood", (.42, .36, .6), (.42, .36, 1.35), .06, sides=6)
    rod("rock", (.42, .36, 1.3), (.42, .36, 1.95), .03, sides=6)


def first_pawn():
    soldier(lambda z: brim_helmet(z, .44, .24))


def second_pawn():
    soldier(lambda z: lathe("accent", [(.34, z - .02), (.35, z + .04), (.31, z + .22), (.18, z + .36), (.01, z + .4)], segments=20))


def first_rook():
    """An early tank."""
    foot()
    for x in (-1, 1):
        plate("side", [(-.85, .66), (-.55, .44), (.5, .44), (.92, 1.0), (.7, 1.3), (-.5, 1.12)], .3, x * .44, bevel=.03)
        plate("rock", [(-.92, .66), (-.58, .4), (.52, .4), (1.0, 1.0), (.73, 1.37), (-.52, 1.18)], .18, x * .44, bevel=.02)
        box("accent", (x * .68, .05, .9), (.26, .5, .36), bevel=.03)
        rod("metal", (x * .74, .25, .92), (x * .74, .8, .94), .06)
    box("side", (0, 0, .98), (.6, 1.1, .7), bevel=.04)
    box("side", (0, .12, 1.5), (.72, .62, .4), bevel=.04)
    for x in (-.24, .24):
        for y in (-.1, .34):
            box("side", (x, y, 1.8), (.22, .2, .22), bevel=.02)
    rod("rock", (0, -.36, 1.2), (0, -.36, 1.75), .07)


def second_rook():
    """A tank with a turret."""
    foot()
    for x in (-1, 1):
        box("rock", (x * .5, 0, .64), (.3, 1.6, .42), bevel=.12)
        for y in (-.5, -.17, .17, .5):
            wheel(x * .64, y, .6, .15, .08)
    box("side", (0, 0, .94), (1.0, 1.4, .38), bevel=.06, taper=.88)
    lathe("side", [(.5, 1.1), (.52, 1.16), (.46, 1.5), (.01, 1.55)], segments=12)
    lathe("accent", [(.53, 1.2), (.55, 1.22), (.52, 1.32), (.49, 1.33)], segments=12)
    rod("metal", (0, .4, 1.34), (0, 1.15, 1.42), .08)
    rod("metal", (0, 1.05, 1.41), (0, 1.22, 1.43), .11)
    for i in range(4):
        a = math.tau * i / 4 + math.pi / 4
        box("side", (.26 * math.cos(a), .26 * math.sin(a), 1.66), (.2, .2, .24), (0, 0, 45), bevel=.02)
    rod("metal", (-.3, -.3, 1.5), (-.3, -.3, 2.3), .02, sides=5)


def first_knight():
    foot()
    horse("side", "accent", "wood")
    for x in (-1, 1):
        tube("wood", [(x * .2, .48, 1.62), (x * .3, .1, 1.35), (x * .4, -.3, 1.1)], [.03, .03, .03], sides=5)
        box("wood", (x * .5, -.25, .78), (.2, .4, .3), bevel=.04)


def second_knight():
    """A motorcycle that jumps."""
    foot()
    ball("accent", (0, -.3, .5), .5, (1, 1.2, .55), 12)
    from figures import parts
    first = len(parts)
    wheel(0, .62, .34, .34, .16)
    wheel(0, -.62, .34, .34, .16)
    plate("side", [(-.7, .62), (-.2, .44), (.3, .5), (.5, .98), (.2, 1.0), (-.2, .82), (-.7, .86)], .3, bevel=.05)
    box("wood", (0, -.35, .9), (.26, .56, .12), bevel=.04)
    rod("metal", (0, .62, .34), (0, .36, 1.14), .05)
    rod("metal", (-.36, .34, 1.16), (.36, .34, 1.16), .04)
    ball("metal", (0, .54, .98), .13, segments=10)
    tube("metal", [(.2, .1, .4), (.22, -.4, .36), (.22, -.85, .42)], [.05, .06, .05], sides=6)
    tube("side", [(0, -.3, .95), (0, -.1, 1.25), (0, .02, 1.5)], [.2, .22, .16], sides=10)
    ball("skin", (0, .08, 1.7), .17, segments=12)
    lathe("accent", [(.2, 1.7), (.21, 1.76), (.12, 1.92), (.01, 1.94)], (0, .06, 0), 14)
    for x in (-1, 1):
        tube("side", [(x * .18, 0, 1.42), (x * .32, .18, 1.25), (x * .3, .34, 1.16)], [.08, .07, .05], sides=7)
    from mathutils import Matrix
    import bpy
    bpy.context.view_layer.update()
    tilt = Matrix.Translation((0, .05, .62)) @ Matrix.Rotation(math.radians(24), 4, "X")
    for part in parts[first:]:
        part.matrix_world = tilt @ part.matrix_world


def radio(z):
    """Someone who calls for help."""
    box("wood", (0, -.44, 1.35), (.56, .32, .72), bevel=.04)
    rod("metal", (.2, -.44, 1.7), (.2, -.44, 3.0), .025, .015, 5)
    ball("glow", (.2, -.44, 3.0), .06, segments=8)
    for x in (-1, 1):
        ball("rock", (x * .27, 0, z), .1, segments=8)
    ring("rock", (0, 0, z + .02), .28, .03, (90, 0, 0))
    arm(.3, .42, 1.6, 1.58)
    box("rock", (.28, .42, 1.76), (.1, .1, .3), (20, 0, 0), bevel=.02)
    arm(-.4, .38, 1.3, 1.55)


def first_bishop():
    z = person("bishop", .74)
    lathe("accent", [(.26, z + .1), (.29, z + .2), (.27, z + .36), (.01, z + .4)], segments=16)
    radio(z)


def second_bishop():
    z = person("bishop", .74)
    ball("accent", (.06, -.02, z + .2), .28, (1.1, 1.05, .5), 12)
    radio(z)


def plane(wings_at, span, body=.24):
    foot()
    rod("metal", (0, 0, .42), (0, -.1, 1.75), .09, .07)
    tube("side", [(0, .85, 2.1), (0, .4, 2.05), (0, -.2, 1.98), (0, -.95, 1.9)], [body * .9, body, body * .85, body * .3], sides=12)
    for z in wings_at:
        box("accent", (0, .3, z), (span, .46, .06), bevel=.02)
    box("accent", (0, -.88, 1.94), (.8, .28, .05), bevel=.01)
    plate("accent", [(-.72, 1.95), (-1.05, 1.95), (-1.1, 2.4), (-.92, 2.4)], .05, bevel=.01)
    rod("rock", (0, .84, 2.1), (0, .98, 2.11), .1, .03)
    box("wood", (0, .95, 2.11), (.1, .04, 1.0), (0, 35, 0), bevel=.01)
    ball("skin", (0, -.05, 2.32), .14, segments=10)
    ball("wood", (0, -.07, 2.36), .15, (1, 1, .85), 10)


def first_queen():
    """An early aeroplane with two pairs of wings."""
    plane((1.88, 2.62), 1.7)
    for x in (-.7, -.25, .25, .7):
        rod("wood", (x, .3, 1.9), (x, .3, 2.6), .03, sides=5)
    crown(2.68, .16, 5, .2)


def second_queen():
    plane((1.96,), 1.9, .28)
    ball("metal", (0, .0, 2.3), .2, (1, 1.7, .85), 12)
    crown(2.5, .16, 5, .24)


def general(z, moustache=True):
    cape(2.05, .74)
    if moustache:
        for x in (-1, 1):
            rod("wood", (0, .27, z - .06), (x * .2, .24, z - .02), .055, .01, 6)
    for x in (-1, 1):
        box("metal", (x * .4, 0, 1.96), (.26, .24, .07), (0, x * 12, 0), bevel=.02)
        ball("metal", (x * .14, .46, 1.5), .04, segments=6)
        ball("metal", (x * .14, .42, 1.7), .04, segments=6)
    arm(.62, .3, 1.5, 1.85)
    rod("wood", (.66, .34, .42), (.66, .34, 1.62), .045, sides=8)
    ball("metal", (.66, .34, 1.64), .09, segments=8)
    arm(-.5, .3, 1.42, 1.85)
    rod("wood", (-.5, .4, 2.62), (-.5, .4, 1.4), .04, sides=6)
    plate("accent", [(.02, 2.6), (-.6, 2.5), (-.55, 2.2), (.02, 2.12)], .04, -.5, bevel=0)


def first_king():
    z = person("king", .82, .66)
    general(z)
    helmet(z + .08, .29, "accent")
    rod("metal", (0, 0, z + .38), (0, 0, z + .62), .06, .05, 8)
    tube("cloth", [(0, 0, z + .58), (0, -.08, z + .9), (0, -.3, z + .82), (0, -.42, z + .5)], [.08, .15, .13, .03], sides=8)


def second_king():
    z = person("king", .82, .66)
    general(z, False)
    peaked_cap(z, 1.15)
    crown(z + .42, .2, 5, .2)


# --- Animals ---

def beast(high, wide=.5, head=.36):
    """A sitting animal, seen best from the front and the side. Returns the middle of its head."""
    foot()
    top = .42 + high
    tube("side", [(0, -.3, .45), (0, -.24, .42 + high * .42), (0, .02, top - head * .8)], [wide, wide * .92, wide * .56], sides=14, steps=5)
    for x in (-1, 1):
        tube("side", [(x * wide * .42, .12, .42 + high * .52), (x * wide * .44, .34, .42 + high * .25), (x * wide * .42, .4, .45)], [wide * .34, wide * .24, wide * .22], sides=9)
        ball("side", (x * wide * .42, .5, .5), wide * .28, (1, 1.4, .7), 8)
        ball("side", (x * wide * .8, -.18, .62), wide * .5, (.7, 1.1, .9), 10)
    ball("side", (0, .12, top), head, (1, .95, .95), 16)
    return top


def snout(z, y, r, nose="rock"):
    ball("foam", (0, y, z - r * .5), r, (1.1, 1, .8), 10)
    ball(nose, (0, y + r * .85, z - r * .1), r * .35, segments=8)


def eyes(z, y, apart, r=.05, slot="rock"):
    for x in (-1, 1):
        ball(slot, (x * apart, y, z), r, segments=8)


def ears(z, x, r, slot="side"):
    for way in (-1, 1):
        ball(slot, (way * x, .02, z), r, (1, .5, 1.1), 10)
        ball("accent", (way * x, .02 + r * .4, z), r * .55, (1, .4, 1.1), 8)


def tail(points, tip="accent"):
    tube("side", points, [.07] * len(points), sides=7)
    ball(tip, points[-1], .13, segments=8)


def animal_pawn():
    """A rabbit."""
    z = beast(1.0, .42, .31)
    snout(z - .02, .36, .13)
    eyes(z + .06, .36, .15)
    for x in (-1, 1):
        tube("side", [(x * .12, .04, z + .22), (x * .17, 0, z + .5), (x * .2, -.04, z + .76)], [.08, .11, .02], sides=8)
        tube("accent", [(x * .12, .1, z + .3), (x * .17, .08, z + .5), (x * .2, .01, z + .68)], [.03, .055, .01], sides=6)
    ball("foam", (0, -.72, .66), .17, segments=8)
    lathe("accent", [(.27, z - .36), (.3, z - .34), (.28, z - .25), (.25, z - .24)], (0, .06, 0))


def animal_rook():
    """An elephant with a tower on its back."""
    foot()
    ball("side", (0, -.1, 1.05), .62, (1, 1.15, .95), 18)
    for x in (-1, 1):
        for y in (-.5, .28):
            rod("side", (x * .34, y, .42), (x * .34, y, .95), .2, .22, 10)
        ball("side", (x * .46, .46, 1.36), .36, (.85, .25, 1), 12)
        ball("accent", (x * .46, .5, 1.34), .24, (.85, .2, 1), 10)
        tube("foam", [(x * .17, .8, 1.14), (x * .2, 1.0, 1.0), (x * .18, 1.14, 1.08)], [.06, .05, .01], sides=7)
    ball("side", (0, .62, 1.38), .36, segments=14)
    tube("side", [(0, .86, 1.32), (0, 1.04, 1.0), (0, 1.02, .68), (0, 1.16, .56)], [.17, .13, .1, .08], sides=9)
    eyes(1.5, .9, .17)
    box("accent", (0, -.16, 1.58), (.94, .94, .1), bevel=.02)
    box("side", (0, -.16, 1.84), (.72, .72, .46), bevel=.03)
    for x in (-.27, .27):
        for y in (-.43, .11):
            box("side", (x, y, 2.16), (.2, .2, .2), bevel=.02)


def animal_knight():
    """A tiger."""
    foot()
    tube("side", [(0, -.45, .5), (0, -.3, 1.0), (0, .05, 1.5)], [.52, .46, .36], sides=14, steps=5)
    for x in (-1, 1):
        tube("side", [(x * .26, .1, 1.3), (x * .32, .5, 1.35), (x * .3, .72, 1.12)], [.17, .13, .13], sides=9)
        ball("side", (x * .4, -.3, .62), .27, (.7, 1.2, .9), 10)
    ball("side", (0, .2, 1.95), .4, (1, .95, .92), 16)
    snout(1.9, .54, .18)
    eyes(2.06, .52, .18, .06, "glow")
    ears(2.3, .28, .14)
    for y, z, r in ((-.42, .72, .5), (-.36, .98, .47), (-.2, 1.24, .42)):
        ring("accent", (0, y, z), r, .05, (28, 0, 0))
    for x in (-.14, 0, .14):
        box("accent", (x, .14, 2.31), (.05, .34, .06), bevel=0)
    tail([(0, -.85, .5), (0, -1.0, .95), (0, -.8, 1.4), (0, -.92, 1.75)])


def animal_bishop():
    """An owl with a pointed hat."""
    foot()
    lathe("side", [(.4, .42), (.62, .8), (.62, 1.25), (.5, 1.65), (.01, 1.75)])
    ball("foam", (0, .24, 1.05), .5, (.85, .9, 1.1), 14)
    ball("side", (0, .02, 1.9), .5, (1, .9, .86), 16)
    for x in (-1, 1):
        ball("side", (x * .58, -.06, 1.1), .36, (.4, .9, 1.45), 12)
        rod("foam", (x * .2, .36, 1.96), (x * .2, .45, 1.97), .21, .19, 14)
        rod("rock", (x * .2, .44, 1.97), (x * .2, .49, 1.975), .1, sides=10)
        rod("side", (x * .32, 0, 2.2), (x * .46, -.02, 2.52), .13, .01, 6)
        ball("glow", (x * .2, .46, .48), .13, (1, 1.3, .6), 8)
    rod("glow", (0, .44, 1.86), (0, .62, 1.76), .09, .01, 6)
    lathe("accent", [(.42, 2.2), (.44, 2.23), (.24, 2.32), (.12, 2.72), (.01, 2.98)])
    lathe("metal", [(.245, 2.32), (.255, 2.34), (.23, 2.42), (.215, 2.43)])


def animal_queen():
    """A lioness."""
    z = beast(1.85, .54, .38)
    snout(z - .02, .46, .18)
    eyes(z + .12, .44, .17, .055, "glow")
    ears(z + .32, .29, .15)
    lathe("metal", [(.32, z - .5), (.36, z - .48), (.34, z - .36), (.3, z - .35)], (0, .03, 0))
    ball("accent", (0, .4, z - .46), .1, segments=8)
    crown(z + .3, .24, 8, .32, gem="accent")
    tail([(0, -.75, .5), (0, -1.0, .8), (0, -.86, 1.25), (0, -.95, 1.6)])


def animal_king():
    """A lion."""
    z = beast(1.95, .62, .4)
    snout(z - .04, .5, .2)
    eyes(z + .12, .47, .18, .06, "glow")
    for i in range(14):
        a = math.tau * i / 14
        ball("accent", (.42 * math.cos(a), -.04, z - .04 + .44 * math.sin(a)), .23, (1, 1.1, 1), 8)
    ball("accent", (0, -.2, z - .3), .56, (1, .8, 1.15), 14)
    ears(z + .38, .3, .14)
    crown(z + .4, .3, 6, .36, gem="cloth")
    box("metal", (0, 0, z + .92), (.1, .1, .4), bevel=.01)
    box("metal", (0, 0, z + .97), (.28, .1, .1), bevel=.01)
    tail([(0, -.85, .5), (0, -1.02, .85), (0, -.92, 1.4), (0, -.98, 1.8)])


ROLES = ("pawn", "knight", "bishop", "rook", "queen", "king")
PREFIXES = {"medieval": "medieval", "china": "china", "vikings": "viking", "greece": "greek", "rome": "roman",
            "heaven": "heaven", "stars": "stars", "andes": "andes", "robots": "robot", "mechs": "mech",
            "first": "first", "second": "second", "animals": "animal"}
# A mech also has a shape for driving or flying, such as pawnmove.
ARMIES = {name: {role: globals()[f"{prefix}_{role}"] for role in (*ROLES, *(f"{r}move" for r in ROLES))
                 if f"{prefix}_{role}" in globals()}
          for name, prefix in PREFIXES.items()}
