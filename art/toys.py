"""Toy soldiers in the clothes of two times. They belong to no country."""

import math

import numpy as np

import people
from figures import ball, box, lathe, ring, rod, tube
from organic import Robe, around, clay, detail, loft
from people import aim, arm, face, flat, out


def plinth(sign, count):
    people.plinth("wood", "cloth", "brass", "wood", sign, count)
    for i in range(-4, 5):
        # Boards, like the floor of a toy box.
        w = math.sqrt(.72 ** 2 - (i * .155) ** 2)
        detail(tube("ink", [(i * .155, -w, .42), (i * .155, w, .42)], [.008] * 2, sides=5))
        for y in (-w * .85, w * .85):
            detail(ball("brass", (i * .155 + .07, y, .42), .016, segments=6))


def legs(hip, wide, slot="cloth", wraps=False):
    """Trousers and boots."""
    for x in (-1, 1):
        s = x * .19 * wide
        knee = .42 + (hip - .42) * .55
        loft(slot, [(s * .9, 0, hip + .1), (s, .02, knee + .08), (s, .01, knee - .1)], [(.18 * wide, .17 * wide), (.17 * wide, .17 * wide), (.12 * wide, .12 * wide)], 12, 3)
        clay("leather", lambda: [tube("leather", [(s, 0, knee), (s, -.01, .6), (s, .01, .5)], [.115 * wide, .1 * wide, .12 * wide], 10, 3), ball("leather", (s, .14, .49), .11 * wide, (1, 1.5, .75), 10)], .025, 2, 110)
        detail(box("ink", (s, .06, .432), (.2 * wide, .44 * wide, .03), (0, 0, 0), 0))
        ring("brass", (s, 0, knee - .02), .118 * wide, .014)
        if wraps:
            for i in range(6):
                detail(tube("strap", [(s + .125 * wide * math.cos(a), -.005 + .125 * wide * math.sin(a), .6 + (knee - .64) * i / 5 + .02 * math.sin(a)) for a in np.linspace(0, math.tau, 13)], [.013] * 13, sides=5))
        else:
            for i in range(4):
                z = .6 + .06 * i
                detail(tube("ink", [(s - .06 * wide, .115 * wide, z), (s + .06 * wide, .115 * wide, z + .03)], [.009] * 2, sides=5))


def jacket(rows, buttons=4, pockets=True, skirt=.1):
    """A coat with a belt, a collar, buttons and four pockets."""
    robe = Robe(rows)
    low, top = rows[0][0], rows[-1][0]
    robe.cloth("cloth", low, top, 6, .02, around=20, rows=8)
    waist = low + (top - low) * .3
    robe.band("leather", waist, .085, .03, 20)
    x, y, z = robe.at(90, waist, .06)
    box("brass", (x, y, z), (.12, .04, .1), bevel=.01)
    detail(box("leather", (x, y + .02, z), (.06, .01, .05), (0, 0, 0), 0))
    for i in range(buttons):
        z = waist + (top - .22 - waist) * (i + .8) / buttons
        detail(ball("brass", robe.at(90, z, .02), .026, segments=8))
    detail(tube("ink", [robe.at(86, z, .004) for z in np.linspace(low + .02, top - .16, 6)], [.007] * 6, sides=5))
    if pockets:
        for a in (52, 128):
            for z, s in ((waist + (top - waist) * .48, .075), (waist - (waist - low) * .52, .085)):
                robe.sewn("ink", [(-1, .9), (-1, -1), (1, -1), (1, .9), (-1, .9)], a, z, s, .008, .008)
                robe.sewn("ink", [(-1, .4), (0, .1), (1, .4)], a, z, s, .008, .01)
                detail(ball("brass", robe.at(a, z + s * .1, .012), .016, segments=6))
    lathe("collar", [(.19, top - .15), (.2, top - .12), (.15, top - .01), (.12, top)], segments=16)
    for way in (-1, 1):
        flat("collar", [(0, 0), (way * .13, .06), (way * .11, -.1)], .03, (0, robe.at(90, top - .13, .02)[1], top - .1), 90, .008, 20)
    return robe, waist


def wrinkles(z, r):
    """Lines of leather goggles pushed up over a cap."""
    for x in (-1, 1):
        aim(lathe("brass", [(.075, -.03), (.08, .02), (.06, .03), (.01, .03)], segments=12), (x * .09, r * .94, z), (x * .2, 1, .35))
        detail(aim(ring("ink", (0, 0, 0), .05, .01), (x * .095, r * .94 + .03, z + .012), (x * .2, 1, .35)))
    tube("strap", [((r + .012) * math.cos(a), (r + .012) * math.sin(a), z) for a in np.linspace(0, math.tau, 15)], [.022] * 15, 6, 1)


def radio(z):
    """A box on the back with an aerial, and a receiver at the ear."""
    box("strap", (0, -.44, 1.34), (.52, .28, .68), bevel=.03)
    box("leather", (0, -.44, 1.68), (.54, .3, .06), bevel=.02)
    for x in (-.16, .16):
        detail(box("leather", (x, -.585, 1.34), (.05, .012, .64), (0, 0, 0), 0))
        detail(box("brass", (x, -.592, 1.46), (.075, .012, .06), (0, 0, 0), 0))
        ring("brass", (x, -.585, 1.6), .035, .012, (90, 0, 0))
    for i in range(5):
        detail(box("ink", (0, -.585, 1.14 + .035 * i), (.16, .012, .014), (0, 0, 0), 0))
    rod("steel", (.18, -.46, 1.7), (.18, -.5, 2.76), .034, .018, 6)
    for i in range(4):
        detail(ring("brass", (.18, -.47 - .01 * i, 1.86 + .22 * i), .034, .008))
    ball("glow", (.18, -.5, 2.8), .085, segments=10)
    for r, h in ((.16, .0), (.24, .0)):
        for way in (-1, 1):
            tube("brass", [(.18 + way * r * math.cos(a), -.5, 2.8 + r * math.sin(a)) for a in (-.7, -.35, 0, .35, .7)], [.016] * 5, 5, 2)
    for x in (-1, 1):
        aim(lathe("strap", [(.1, -.03), (.105, .02), (.08, .05), (.01, .05)], segments=12), (x * .235, 0, z), (x, 0, 0))
    tube("steel", [(.25 * math.cos(a), 0, z + .25 * math.sin(a)) for a in np.linspace(0, math.pi, 9)], [.022] * 9, 6, 1)
    tube("ink", [(-.25, 0, z - .08), (-.42, -.16, z - .3), (-.26, -.42, 1.62)], [.018] * 3, 5, 3)


def straps(robe, low, high):
    """Braces over the shoulders."""
    for a, b in ((60, 66), (120, 114)):
        detail(tube("strap", [robe.at(a + (b - a) * t, low + (high - low) * t, .012) for t in np.linspace(0, 1, 5)], [.026] * 5, sides=6))
        detail(tube("strap", [robe.at(360 - a, low + (high - low) * t, .012) for t in np.linspace(0, 1, 5)], [.026] * 5, sides=6))


def soldier():
    """Someone who holds a lantern and keeps watch. Returns the head's height."""
    legs(.84, .95, wraps=True)
    robe, waist = jacket([(.78, .37, .32, 0), (.92, .33, .28, 0), (1.12, .35, .29, 0), (1.34, .36, .28, 0), (1.46, .29, .22, 0), (1.55, .13, .13, 0)])
    straps(robe, waist, 1.44)
    for a in (40, 140):
        x, y, z = robe.at(a, waist, .04)
        box("strap", (x, y, z), (.15, .1, .13), (0, 0, a - 90), .02)
        detail(ball("brass", tuple(np.add((x, y, z), out(a, .055))), .016, segments=6))
    box("strap", (0, -.38, 1.2), (.44, .22, .4), bevel=.05)
    aim(lathe("collar", [(.09, -.26), (.09, .26), (.01, .26)], segments=12), (0, -.36, 1.46), (1, 0, 0))
    for x in (-.13, .13):
        detail(aim(ring("leather", (0, 0, 0), .093, .012), (x, -.36, 1.46), (1, 0, 0)))
        detail(box("leather", (x, -.492, 1.2), (.035, .01, .36), (0, 0, 0), 0))
        detail(box("brass", (x, -.497, 1.24), (.055, .01, .045), (0, 0, 0), 0))
    arm("cloth", (.34, 0, 1.38), (.47, .1, 1.14), (.4, .36, 1.12), .1, "collar")
    arm("cloth", (-.34, 0, 1.38), (-.47, .1, 1.14), (-.16, .34, 1.12), .1, "collar")
    # The lantern.
    ring("steel", (.42, .47, 1.1), .07, .014, (90, 0, 0))
    lathe("steel", [(.02, 1.06), (.1, 1.0), (.1, .97), (.01, .97)], (.42, .47, 0), 12)
    ball("glow", (.42, .47, .88), .085, (1, 1, 1.15), 10)
    lathe("steel", [(.09, .8), (.11, .77), (.11, .72), (.01, .72)], (.42, .47, 0), 12)
    for x, y, a in around(4, .098, .78):
        rod("steel", (.42 + x, .47 + y, .76), (.42 + x, .47 + y, .98), .012, sides=5)
    face(1.79, .24, 340)
    return 1.79


def operator():
    """Someone who sends and hears messages. Returns the head's height."""
    legs(1.0, .9)
    robe, waist = jacket([(.86, .39, .34, 0), (1.06, .33, .28, 0), (1.34, .34, .28, 0), (1.64, .36, .28, 0), (1.8, .29, .22, 0), (1.92, .13, .13, 0)], 5)
    straps(robe, waist, 1.78)
    arm("cloth", (-.34, 0, 1.74), (-.54, .12, 1.6), (-.32, .14, 1.98), .1, "collar")
    arm("cloth", (.34, 0, 1.74), (.47, .12, 1.46), (.18, .42, 1.42), .1, "collar")
    tube("ink", [(-.27, .14, 2.02), (-.26, .16, 2.12), (-.2, .24, 2.06)], [.045, .03, .045], 8, 2)
    # A map with a route on it.
    flat("collar", [(-.22, -.15), (.22, -.15), (.22, .15), (-.22, .15)], .02, (.1, .5, 1.42), 90, .005, -50)
    people.drawn("glow", [(-.8, -.4), (-.3, .2), (.2, -.1), (.8, .4)], (.1, .492, 1.436), 90, .2, .014, -50)
    face(2.16, .24, 360)
    radio(2.16)
    return 2.16


def officer():
    """An officer in a long coat with a cane. Returns the head's height."""
    legs(1.1, 1.2)
    robe, waist = jacket([(.74, .62, .56, -.02), (1.0, .56, .49, 0), (1.3, .5, .42, 0), (1.66, .56, .42, 0), (2.02, .58, .38, 0), (2.18, .42, .28, 0), (2.3, .16, .16, 0)], 3)
    # Lapels, two rows of buttons and cords.
    for way in (-1, 1):
        plate_line = [(way * .02, -.5), (way * .2, .1), (way * .3, .06), (way * .22, .24), (way * .12, .3)]
        flat("collar", plate_line, .035, (0, .425, 1.9), 90, .01, 4)
        for z in (1.36, 1.5, 1.64):
            detail(ball("brass", robe.at(90 + way * 19, z, .02), .032, segments=8))
        x, y, z = way * .56, 0, 2.08
        lathe("brass", [(.2, z - .02), (.21, z + .02), (.16, z + .07), (.01, z + .08)], (x, y, 0), 16)
        for px, py, a in around(12, .2):
            tube("brass", [(x + px, py, z), (x + px * 1.15, py * 1.15, z - .12)], [.024, .018], 5, 1)
        robe.sewn("collar", [(-.6, 0), (.6, 0)], 90 + way * 50, .82, .3, .02)
    cord = [robe.at(a, z, .05) for a, z in ((38, 2.0), (52, 1.74), (70, 1.68), (86, 1.8))]
    tube("brass", cord, [.022] * 4, 6, 3)
    tube("brass", [tuple(np.add(p, (0, .01, .07 * (i > 0)))) for i, p in enumerate(cord)], [.018] * 4, 6, 3)
    # A medal like a flower, and a short cape.
    for i in range(6):
        a = math.tau * i / 6
        detail(ball("brass", tuple(np.add(robe.at(125, 1.78, .03), (.045 * math.cos(a), 0, .045 * math.sin(a)))), .026, segments=6))
    detail(ball("glow", robe.at(125, 1.78, .045), .026, segments=8))
    cape = Robe([(.6, .8, .78, -.06), (1.1, .74, .68, -.06), (1.6, .68, .56, -.05), (2.0, .64, .46, -.03), (2.2, .46, .34, 0), (2.28, .3, .26, 0)])
    cape.cloth("collar", .62, 2.26, 9, .05, start=186, end=354, thick=.04, around=17, rows=8)
    tube("brass", [cape.at(a, .67, .04) for a in np.linspace(186, 354, 13)], [.03] * 13, 6, 1)
    for a in range(196, 352, 14):
        cape.sewn("brass", [(-.5, 0), (0, .5), (.5, 0), (0, -.5), (-.5, 0)], a, .84, .08, .014, .045)
    for a in (186, 354):
        tube("brass", [cape.at(a, z, .03) for z in np.linspace(.7, 2.16, 6)], [.03] * 6, 6, 2)
    arm("cloth", (.54, .04, 1.98), (.76, .2, 1.66), (.66, .56, 1.56), .145, "brass")
    arm("cloth", (-.54, .04, 1.98), (-.76, .2, 1.66), (-.3, .52, 1.42), .145, "brass")
    rod("leather", (.66, .64, .42), (.66, .64, 1.7), .042, sides=8)
    ball("brass", (.66, .64, 1.74), .09, segments=10)
    tube("strap", [(-.44, .6, 1.34), (-.18, .62, 1.5)], [.06, .06], 8, 1)
    face(2.56, .265, 440, True)
    for x in (-1, 1):
        clay("hair", lambda: [tube("hair", [(0, .275, 2.47), (x * .1, .275, 2.45), (x * .2, .22, 2.5)], [.04, .035, .006], 7, 3)], .016, 1, 60)
    clay("hair", lambda: [ball("hair", (0, -.06, 2.56), .245, segments=12)], .03, 2, 120)
    return 2.56


def cap(z, tall=.2, wide=.4, slot="cloth", band="collar"):
    """A peaked cap with a flower of brass."""
    lathe(band, [(.27, z), (.28, z + .02), (.28, z + .1), (.27, z + .12)], segments=22)
    lathe(slot, [(.28, z + .1), (wide, z + tall), (wide * .97, z + tall + .07), (.01, z + tall + .13)], segments=22)
    loft("ink", [(-.2, .17, z + .01), (-.12, .32, z - .02), (0, .37, z - .03), (.12, .32, z - .02), (.2, .17, z + .01)], [(.03, .012), (.07, .014), (.085, .015), (.07, .014), (.03, .012)], 8, 2)
    tube("brass", [(-.25, .13, z + .03), (-.14, .25, z + .03), (0, .29, z + .03), (.14, .25, z + .03), (.25, .13, z + .03)], [.018] * 5, 6, 2)
    for i in range(6):
        a = math.tau * i / 6
        ball("brass", (.045 * math.cos(a), .3 + .1 * (wide - .28), z + tall * .75 + .045 * math.sin(a)), .03, segments=6)


def propeller(at, r):
    x, y, z = at
    for way in (-1, 1):
        a = math.radians(34)
        tip = lambda t: (x + way * r * t * math.sin(a), y, z + way * r * t * math.cos(a))
        loft("wood", [tip(.05), tip(.4), tip(.8), tip(1)], [(.05, .03), (.075, .022), (.07, .016), (.02, .01)], 8, 2)
    aim(lathe("brass", [(.09, -.05), (.085, .03), (.05, .1), (.01, .13)], segments=14), at, (0, 1, .08))


def pilot(at):
    """Head and shoulders of someone who flies, with goggles and a scarf."""
    from figures import parts
    x, y, z = at
    first = len(parts)
    ball("leather", (0, -.02, 0), .165, (1, 1, .95), 12)
    face(.0, .15, 170)
    clay("leather", lambda: [ball("leather", (0, -.035, .03), .158, segments=12), tube("leather", [(-.14, .02, .06), (-.15, .01, -.08), (-.09, .05, -.15)], [.04, .04, .02], 7, 2), tube("leather", [(.14, .02, .06), (.15, .01, -.08), (.09, .05, -.15)], [.04, .04, .02], 7, 2)], .018, 2, 160)
    for w in (-1, 1):
        aim(lathe("brass", [(.05, -.02), (.055, .015), (.01, .02)], segments=10), (w * .055, .125, .085), (w * .2, 1, .4))
    lathe("collar", [(.13, -.2), (.15, -.16), (.13, -.11), (.1, -.1)], segments=14)
    loft("collar", [(.06, -.12, -.15), (.1, -.36, -.1), (.04, -.62, -.12)], [(.05, .02), (.06, .02), (.05, .015)], 7, 3)
    for part in parts[first:]:
        part.location.x += x
        part.location.y += y
        part.location.z += z


def stand(low=.42, high=1.86):
    """A cloud on a brass rod carries the aeroplane."""
    def puffs():
        for a, r in ((20, .2), (100, .22), (170, .2), (250, .22), (320, .2)):
            ball("collar", out(a, .3, low + .1), r, (1, 1, .85), 10)
        ball("collar", (0, 0, low + .24), .25, (1, 1, .8), 10)
    clay("collar", puffs, .032, 2, 240)
    rod("brass", (0, 0, low + .3), (0, -.04, high), .055, .045, 10)
