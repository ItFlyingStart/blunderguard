"""The Viking and robot armies. All figures look along +y and have an original design."""

import math

from figures import ball, box, lathe, plate, ring, rod, tube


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
    axe(.55, .22, .45, 1.95, .85)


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


ARMIES = {
    "vikings": {"pawn": viking_pawn, "knight": viking_knight, "bishop": viking_bishop,
                "rook": viking_rook, "queen": viking_queen, "king": viking_king},
    "robots": {"pawn": robot_pawn, "knight": robot_knight, "bishop": robot_bishop,
               "rook": robot_rook, "queen": robot_queen, "king": robot_king},
}
