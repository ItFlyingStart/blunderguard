"""The Viking and robot armies. All figures look along +y and have an original design."""

import math

import bmesh

from figures import ball, box, lathe, mesh_part, parts, plate, ring, rod, tube


def base(slot, profile):
    """A ring of the round foot, without the faces that nobody can see."""
    mesh = lathe(slot, profile, segments=32).data
    shape = bmesh.new()
    shape.from_mesh(mesh)
    bmesh.ops.delete(shape, geom=[f for f in shape.faces if len(f.verts) > 4], context="FACES_ONLY")
    shape.to_mesh(mesh)
    shape.free()


def foot():
    base("side", [(.96, 0), (.98, .06), (.98, .2), (.9, .28), (.86, .28)])
    base("accent", [(.88, .28), (.88, .37), (.8, .42), (.01, .42)])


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
    z = person("pawn")
    face(z, .27, .36)
    lathe("metal", [(.32, z + .03), (.33, z + .1), (.27, z + .28), (.13, z + .42), (.01, z + .5)])
    for x in (-1, 1):
        tube("wood", [(x * .28, 0, z + .14), (x * .44, 0, z + .2), (x * .46, 0, z + .42)], [.08, .07, .01], sides=7)
    shield((-.44, .16, .86), .36)


def viking_rook():
    """A low, wide longhouse."""
    foot()
    box("side", (0, 0, .82), (1.3, 1.3, .84), taper=.96)
    for x in (-1, 1):
        for y in (-1, 1):
            rod("wood", (x * .64, y * .64, .42), (x * .62, y * .62, 1.3), .1, sides=8)
    for y in (-1, 1):
        box("wood", (0, y * .66, .74), (.44, .08, .66))
        shield((-.4, y * .62, .92), .17, (0, y))
        shield((.4, y * .62, .92), .17, (0, y))
        part = plate("side", [(-.66, 1.22), (.66, 1.22), (0, 1.84)], .08)
        part.rotation_euler.z, part.location.y = math.pi / 2, y * .6
    # A steep roof with crossed beams at both ends.
    for way in (1, -1):
        box("accent", (way * .42, 0, 1.52), (.14, 1.6, 1.16), (0, -way * 47, 0), bevel=.02)
        for y in (-.78, .78):
            box("wood", (way * .3, y, 1.66), (.12, .1, 1.6), (0, -way * 47, 0), bevel=.02)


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
    z = person("bishop")
    hood(z)
    beard(z + .02, .6)
    arm(.42, .28, 1.32, 1.5)
    rod("wood", (.46, .3, .42), (.46, .3, 2.2), .06, sides=8)
    ring("metal", (.46, .3, 2.38), .2, .055, (90, 0, 35))


def viking_queen():
    """The shield queen."""
    z = person("queen")
    ball("wood", (0, -.07, z + .04), .3, (1, .95, 1))
    tube("wood", [(0, -.3, z), (0, -.46, 1.95), (0, -.44, 1.5), (0, -.6, 1.15)], [.13, .12, .1, .03], sides=10)
    lathe("metal", [(.29, z + .12), (.33, z + .14), (.36, z + .3), (.28, z + .32)])
    # The wings on her helmet.
    for x in (-1, 1):
        for i, (tall, back) in enumerate(((.78, 0), (.62, -.14), (.44, -.28))):
            rod("metal", (x * .3, back * .4, z + .16), (x * (.52 + .08 * i), back, z + .2 + tall), .11, .03, 6)
    shield((-.42, .34, 1.36), .46)
    arm(.44, .3, 1.42, 1.76)


def viking_king():
    """The chieftain, with a fur collar and a great axe."""
    z = person("king")
    cape()
    ball("wood", (0, -.06, 2.08), .34, (2.5, 1.6, .7), 14)
    face(z, .31, .8)
    lathe("metal", [(.34, z + .08), (.38, z + .1), (.42, z + .32), (.3, z + .34), (.01, z + .4)])
    for x in (-1, 1):
        tube("wood", [(x * .34, 0, z + .24), (x * .66, 0, z + .28), (x * .78, 0, z + .56), (x * .66, 0, z + .86)], [.14, .13, .09, .02], sides=8)
    rod("accent", (0, 0, z + .3), (0, 0, z + .76), .17, .02, 8)
    arm(.66, .5, 1.42, 1.9)
    axe(.7, .52, .42, 2.5, .95, double=True)


# --- Robots ---

def dock():
    base("side", [(.96, 0), (.98, .06), (.98, .2), (.9, .28), (.84, .28)])
    base("glow", [(.86, .28), (.86, .34), (.76, .34)])
    base("metal", [(.78, .34), (.78, .4), (.72, .44), (.01, .44)])


def robot_pawn():
    """A ball with one big eye."""
    dock()
    lathe("metal", [(.34, .44), (.2, .58), (.24, .72), (.01, .74)], segments=16)
    ball("side", (0, 0, 1.12), .48, segments=20)
    lathe("accent", [(.485, 1.03), (.52, 1.05), (.52, 1.15), (.485, 1.17)])
    rod("metal", (0, .36, 1.18), (0, .5, 1.2), .27, .25, 16)
    ball("glow", (0, .47, 1.2), .19, (1, .5, 1), 12)
    rod("metal", (0, -.04, 1.55), (0, -.04, 1.76), .035, sides=6)
    ball("accent", (0, -.04, 1.8), .1, segments=8)


def robot_rook():
    """A wide boiler with a dome, as strong as a tower."""
    dock()
    lathe("side", [(.74, .44), (.86, .56), (.88, 1.3), (.8, 1.42), (.01, 1.42)])
    for z in (.62, 1.3):
        ring("accent", (0, 0, z), .87, .06)
    lathe("metal", [(.62, 1.42), (.6, 1.6), (.46, 1.82), (.24, 1.95), (.01, 1.98)], segments=20)
    for i in range(8):
        a = math.tau * (i + .5) / 8
        ball("metal", (.88 * math.cos(a), .88 * math.sin(a), .96), .07, segments=6)
        rod("accent", (.74 * math.cos(a), .74 * math.sin(a), 1.4), (.74 * math.cos(a), .74 * math.sin(a), 1.64), .13, .12, 8)
    for x in (-1, 1):
        rod("metal", (x * .28, .78, 1.0), (x * .28, .94, 1.0), .2, .18, 14)
        ball("glow", (x * .28, .92, 1.0), .14, (1, .5, 1), 10)
    ball("glow", (0, 0, 2.0), .13, segments=10)


def robot_knight():
    """A round horse on one wheel."""
    dock()
    rod("metal", (-.13, .02, .74), (.13, .02, .74), .34, sides=20)
    rod("accent", (-.17, .02, .74), (.17, .02, .74), .17, sides=12)
    tube("side", [(0, -.62, 1.0), (0, -.35, 1.18), (0, .1, 1.24), (0, .36, 1.2)], [.2, .37, .4, .28], sides=14)
    tube("metal", [(0, .22, 1.3), (0, .3, 1.6), (0, .28, 1.95)], [.17, .15, .17], sides=10)
    tube("side", [(0, .1, 2.06), (0, .36, 2.1), (0, .72, 1.92), (0, .92, 1.8)], [.24, .3, .22, .2], sides=14)
    rod("accent", (0, .84, 1.84), (0, .98, 1.77), .23, .22, 14)
    for x in (-1, 1):
        ball("glow", (x * .26, .42, 2.16), .13, segments=10)
        rod("accent", (x * .15, .14, 2.28), (x * .22, .06, 2.62), .09, .02, 8)
        tube("metal", [(x * .3, .24, 1.14), (x * .36, .62, 1.18), (x * .34, .72, .88)], [.09, .08, .08], sides=8)
        ball("accent", (x * .34, .72, .84), .13, segments=8)
    for y, z in ((.02, 2.2), (-.02, 1.94), (.0, 1.68)):
        ball("accent", (0, y, z), .13, (.7, 1, 1), 8)
    tube("metal", [(0, -.72, 1.06), (0, -.92, 1.2), (0, -.9, 1.5)], [.05, .05, .04], sides=6)
    ball("glow", (0, -.9, 1.56), .1, segments=8)


def robot_bishop():
    """Tall and slim, with one eye and a funnel for a hat."""
    dock()
    rod("metal", (-.12, 0, .68), (.12, 0, .68), .28, sides=18)
    lathe("side", [(.16, .78), (.34, .94), (.36, 1.5), (.24, 1.68), (.01, 1.7)], segments=20)
    lathe("accent", [(.36, 1.2), (.39, 1.22), (.39, 1.32), (.36, 1.34)], segments=20)
    lathe("metal", [(.13, 1.66), (.13, 1.8), (.01, 1.8)], segments=12)
    ball("side", (0, 0, 2.0), .3, segments=18)
    rod("metal", (0, .22, 2.0), (0, .34, 2.0), .2, .18, 14)
    ball("glow", (0, .32, 2.0), .15, (1, .5, 1), 10)
    lathe("accent", [(.42, 2.16), (.42, 2.2), (.2, 2.34), (.1, 2.62), (.01, 2.66)], segments=20)
    ball("glow", (0, 0, 2.72), .1, segments=8)
    for x in (-1, 1):
        tube("metal", [(x * .34, 0, 1.46), (x * .5, .12, 1.2), (x * .38, .36, 1.12)], [.07, .06, .06], sides=8)


def robot_queen():
    """A bell on wheels, with a crown of lights."""
    dock()
    lathe("side", [(.94, .46), (.95, .56), (.78, .9), (.42, 1.26), (.24, 1.46), (.24, 1.56), (.38, 1.74), (.34, 1.9), (.01, 1.96)])
    lathe("accent", [(.95, .46), (.99, .48), (.97, .6), (.9, .62)])
    for i in range(6):
        a = math.tau * (i + .5) / 6
        ball("glow", (.79 * math.cos(a), .79 * math.sin(a), .9), .09, segments=8)
    lathe("metal", [(.12, 1.92), (.12, 2.04), (.01, 2.04)], segments=12)
    ball("side", (0, 0, 2.3), .34, (1.1, 1, .95), 20)
    for x in (-1, 1):
        ball("glow", (x * .15, .29, 2.32), .1, (1, .6, 1), 10)
        tube("metal", [(x * .36, 0, 1.78), (x * .56, .1, 1.5), (x * .42, .36, 1.36)], [.08, .06, .06], sides=8)
        ball("accent", (x * .42, .38, 1.36), .1, segments=8)
    lathe("accent", [(.3, 2.52), (.36, 2.54), (.34, 2.64), (.01, 2.66)], segments=20)
    for i in range(7):
        a = math.tau * i / 7 + math.pi / 2
        x, y = math.cos(a), math.sin(a)
        rod("metal", (.26 * x, .26 * y, 2.6), (.5 * x, .5 * y, 2.98), .05, .04, 6)
        ball("glow", (.51 * x, .51 * y, 3.02), .12, segments=8)


def robot_king():
    """A broad boiler man with a cape. His antenna is the cross of a king."""
    dock()
    lathe("side", [(.56, .46), (.7, .62), (.76, 1.2), (.78, 1.7), (.6, 1.98), (.01, 2.04)], stretch=(1, .84, 1))
    lathe("metal", [(.74, 1.0), (.79, 1.02), (.79, 1.12), (.75, 1.14)], stretch=(1, .84, 1))
    rod("metal", (0, .58, 1.5), (0, .7, 1.5), .24, .22, 16)
    ball("glow", (0, .68, 1.5), .16, (1, .5, 1), 10)
    # A cape of rounded steel.
    lathe("accent", [(.96, .5), (.9, 1.2), (.86, 1.9), (.7, 2.06), (.01, 2.1)], (0, -.16, 0), stretch=(1, .72, 1))
    for x in (-1, 1):
        ball("accent", (x * .82, 0, 1.92), .28, (1, 1, .9), 12)
        tube("metal", [(x * .86, .04, 1.8), (x * .9, .16, 1.4), (x * .66, .56, 1.2)], [.11, .1, .1], sides=8)
        ball("side", (x * .64, .58, 1.18), .17, segments=10)
    lathe("metal", [(.2, 2.02), (.2, 2.16), (.01, 2.16)], segments=14)
    lathe("side", [(.42, 2.14), (.45, 2.2), (.45, 2.42), (.38, 2.64), (.2, 2.8), (.01, 2.84)], segments=20)
    for x in (-1, 1):
        rod("metal", (x * .19, .34, 2.42), (x * .19, .47, 2.42), .16, .15, 12)
        ball("glow", (x * .19, .46, 2.42), .11, (1, .5, 1), 10)
    lathe("accent", [(.44, 2.54), (.48, 2.56), (.46, 2.66), (.38, 2.67)], segments=20)
    rod("metal", (0, 0, 2.8), (0, 0, 3.46), .09, sides=8)
    rod("metal", (-.3, 0, 3.2), (.3, 0, 3.2), .08, sides=8)
    for x, z in ((-.32, 3.2), (.32, 3.2), (0, 3.5)):
        ball("glow", (x, 0, z), .13, segments=8)


# --- People, for the other armies. ---

LEVELS = {"pawn": 1.12, "bishop": 1.74, "queen": 1.9, "king": 2.24}


def person(role, slot="side", skin="skin"):
    """A dressed figure. Each piece has a body of its own: a small pawn, a slim
    bishop, a queen with a wide skirt and a broad king. Returns how high the
    middle of the head is."""
    foot()
    top = LEVELS[role]
    if role == "king":
        broad_robe()
        box("accent", (0, .62, 1.08), (.98, .12, .15), bevel=.03)
        ball(skin, (0, .06, top + .24), .3)
        return top + .24
    if role == "queen":
        lathe(slot, [(.95, .42), (.93, .52), (.74, .86), (.42, 1.26), (.25, 1.5), (.25, 1.6), (.38, 1.76), (.36, 1.88), (.13, 1.98), (.01, 2.0)])
        lathe("accent", [(.94, .42), (.99, .44), (.97, .54), (.9, .57)])
        lathe("accent", [(.27, 1.46), (.31, 1.48), (.31, 1.6), (.27, 1.62)])
    elif role == "bishop":
        lathe(slot, [(.52, .42), (.46, .6), (.36, 1.1), (.4, 1.45), (.32, 1.64), (.01, 1.72)])
        lathe("accent", [(.37, .98), (.41, 1.0), (.4, 1.08), (.36, 1.1)])
    else:
        lathe(slot, [(.5, .42), (.45, .58), (.32, .86), (.3, 1.02), (.01, 1.12)])
        lathe("accent", [(.4, .68), (.43, .7), (.38, .8), (.34, .81)])
    lathe(skin, [(.12, top - .1), (.12, top + .12), (.01, top + .12)], segments=12)
    ball(skin, (0, .02, top + .24), .27 if role == "queen" else .25)
    return top + .24


def broad_robe():
    """A heavy robe that is open at the front."""
    box("side", (0, .1, 1.18), (1.34, 1.0, 1.56), bevel=.2, taper=.76)
    for x in (-1, 1):
        rod("accent", (x * .24, .64, .5), (x * .15, .5, 1.94), .1, .08, 8)
        rod("side", (x * .52, .52, .46), (x * .42, .4, 1.9), .2, .14, 10)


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


def cape():
    """Only a king wears one."""
    box("accent", (0, -.42, 1.22), (1.74, .26, 1.66), (-9, 0, 0), bevel=.08, taper=.84)
    for x in (-.66, -.24, .24, .66):
        rod("accent", (x * 1.1, -.62, .44), (x * .86, -.4, 1.98), .15, .1, 8)
    box("accent", (0, -.08, 2.04), (1.72, .84, .3), bevel=.12, taper=.8)


def crown(z, r=.28, points=6, high=.32, slot="metal", gem=None):
    lathe(slot, [(r, z), (r * 1.06, z + .02), (r * 1.14, z + .16), (r, z + .16), (.01, z + .1)])
    for i in range(points):
        a = math.tau * i / points + math.pi / 2
        c, s = math.cos(a), math.sin(a)
        rod(slot, (r * 1.05 * c, r * 1.05 * s, z + .12), (r * 1.4 * c, r * 1.4 * s, z + .14 + high), .085, .02, 6)
        if gem:
            ball(gem, (r * 1.4 * c, r * 1.4 * s, z + .16 + high), .055, segments=8)


def beard(z, long, slot="wood"):
    # A king's beard lies on his broad chest.
    out = .28 if z > 2.4 and long > .5 else 0
    tube(slot, [(0, .2, z - .06), (0, .31 + out * .6, z - long * .5), (0, .26 + out, z - long)], [.18, .15, .03], sides=10)


def hair(z, slot="wood", tail=.5):
    ball(slot, (0, -.06, z + .04), .28, (1, .95, 1), 14)
    if tail:
        tube(slot, [(0, -.2, z), (0, -.36, z - tail * .5), (0, -.34, z - tail)], [.17, .15, .04], sides=10)


def hood(z):
    """A cape over the shoulders and a hood whose point falls back."""
    lathe("accent", [(.5, z - .74), (.47, z - .64), (.34, z - .26), (.01, z - .2)])
    tube("accent", [(0, -.08, z - .2), (0, -.09, z + .12), (0, -.14, z + .46), (0, -.4, z + .74)], [.3, .33, .19, .02], sides=14)
    ball("skin", (0, .11, z), .25)


def horse(neck="side", armour="accent", mane="wood", plume=None, mask=None):
    """A horse that rears, with its front legs in the air."""
    tube(neck, [(0, -.42, .42), (0, -.42, .85), (0, -.12, 1.2), (0, .06, 1.42)], [.42, .45, .4, .34], sides=12, steps=4)
    tube(neck, [(0, .0, 1.3), (0, .1, 1.7), (0, .16, 2.05)], [.35, .28, .22], sides=12)
    tube(neck, [(0, .06, 2.05), (0, .32, 2.13), (0, .68, 1.9), (0, .88, 1.68)], [.21, .25, .18, .15], sides=12)
    for x in (-1, 1):
        rod(neck, (x * .13, .08, 2.18), (x * .19, .04, 2.54), .09, .01, 6)
        ball("rock" if mane == "rock" else "metal", (x * .21, .38, 2.12), .055, segments=8)
        tube(neck, [(x * .22, .1, 1.18), (x * .27, .54, 1.22), (x * .26, .74, .98), (x * .25, .58, .8)], [.18, .13, .1, .08], sides=8)
        tube(neck, [(x * .26, -.45, .85), (x * .36, -.2, .62), (x * .33, -.35, .42)], [.25, .17, .13], sides=8)
    for y, z, size in ((.06, 2.32, .3), (-.13, 2.08, .32), (-.2, 1.8, .34), (-.28, 1.5, .34)):
        plate(mane, [(y + .2, z + size * .5), (y + .2, z - size * .6), (y - .1, z - size * .5), (y - .06, z + size * .25)], .14, bevel=.02)
    tube(mane, [(0, -.76, 1.0), (0, -.95, .95), (0, -.95, .55)], [.08, .13, .03], sides=8)
    ring(armour, (0, .05, 1.42), .35, .08, (-24, 0, 0))
    ring(armour, (0, .62, 1.96), .2, .035, (-52, 0, 0))
    ball(armour, (0, -.43, .98), .52, (1, 1, .78), 14)
    if mask:
        plate(mask, [(.28, 2.42), (.5, 2.38), (1.0, 1.84), (.92, 1.76), (.5, 2.14), (.26, 2.26)], .28, bevel=.03)
    if plume:
        tube(plume, [(0, .2, 2.3), (0, .12, 2.62), (0, -.12, 2.72), (0, -.32, 2.5)], [.07, .14, .13, .02], sides=8)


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
    lathe("metal", [(.44, z + .04), (.44, z + .08), (.3, z + .12), (.23, z + .3), (.01, z + .36)])
    plate("accent", [(.0, 1.15), (.0, .75), (-.23, .52), (-.46, .75), (-.46, 1.15)], .1, bevel=.02)
    part = _last()[0]
    part.rotation_euler.z, part.location = math.pi / 2, (-.52, .46, 0)
    arm(.4, .3, .9, 1.0)
    spear(.42, .34, 1.25)


def medieval_rook():
    foot()
    lathe("side", [(.78, .42), (.68, .56), (.6, .9), (.6, 1.2), (.78, 1.36), (.78, 1.56), (.01, 1.56)])
    for i in range(8):
        a = math.tau * i / 8
        box("side", (.65 * math.cos(a), .65 * math.sin(a), 1.7), (.25, .3, .32), (0, 0, 45 * i), bevel=.02)
    for z in (.86, 1.14):
        lathe("accent", [(.6, z), (.65, z + .02), (.65, z + .1), (.6, z + .12)])
    for y in (-1, 1):
        box("wood", (0, y * .64, .66), (.4, .18, .5), bevel=.03)


def medieval_knight():
    foot()
    horse("side", "accent", "metal", "accent", "metal")


def medieval_bishop():
    z = person("bishop")
    beard(z, .4)
    lathe("side", [(.27, z + .1), (.35, z + .32), (.3, z + .56), (.02, z + .98)], segments=20, stretch=(1, .7, 1))
    lathe("accent", [(.29, z + .08), (.31, z + .1), (.35, z + .24), (.32, z + .26)], segments=20, stretch=(1, .85, 1))
    for y in (-1, 1):
        box("accent", (0, y * .2, z + .5), (.1, .08, .6), (y * 14, 0, 0), bevel=0)
    arm(.42, .3, 1.32, 1.5)
    rod("wood", (.46, .32, .42), (.46, .32, 2.2), .06, sides=8)
    tube("metal", [(.46, .32, 2.15), (.46, .34, 2.42), (.46, .54, 2.54), (.46, .68, 2.38), (.46, .54, 2.26)], [.07] * 5, sides=8)


def medieval_queen():
    """Her crown is wide and her veil is long."""
    z = person("queen")
    hair(z, tail=.7)
    tube("accent", [(0, -.24, z + .22), (0, -.46, z - .3), (0, -.62, z - .95)], [.24, .22, .16], sides=10)
    crown(z + .1, .33, 8, .4, gem="accent")
    for x in (-1, 1):
        arm(x * .3, .42, 1.42, 1.75)
    ball("metal", (0, .46, 1.44), .15, segments=12)


def medieval_king():
    z = person("king")
    cape()
    beard(z, .5)
    crown(z + .1, .37, 6, .3, gem="accent")
    ball("accent", (0, 0, z + .3), .32, (1, 1, .8), 12)
    box("metal", (0, 0, z + .78), (.15, .13, .6), bevel=.02)
    box("metal", (0, 0, z + .86), (.46, .13, .15), bevel=.02)
    arm(.44, .66, 1.36, 1.9)
    # The sword stands in front of him, point down.
    box("metal", (.46, .72, .92), (.16, .07, .9), bevel=.01)
    box("metal", (.46, .72, 1.4), (.42, .1, .09), bevel=.01)
    box("wood", (.46, .72, 1.56), (.1, .1, .26), bevel=.01)


# --- Imperial China ---

def china_pawn():
    z = person("pawn")
    lathe("accent", [(.54, z + .02), (.52, z + .06), (.22, z + .28), (.05, z + .42), (.01, z + .46)])
    arm(.4, .3, .9, 1.0)
    spear(.42, .34, 1.25)


def china_rook():
    """A wide gatehouse with a double roof."""
    foot()
    box("side", (0, 0, .74), (1.36, 1.36, .66), taper=.92)
    for y in (-1, 1):
        box("wood", (0, y * .66, .68), (.42, .1, .5), bevel=.02)
    lathe("accent", [(1.16, 1.04), (1.18, 1.1), (.74, 1.32), (.01, 1.32)], segments=4)
    for part in _last():
        part.rotation_euler.z = math.pi / 4
    box("side", (0, 0, 1.42), (.98, .98, .3))
    for x in (-.42, .42):
        for y in (-.42, .42):
            rod("wood", (x, y, 1.28), (x, y, 1.58), .06, sides=6)
    roof(1.54, .94, .48)
    ball("metal", (0, 0, 2.08), .13, segments=8)


def _last(count=1):
    return parts[-count:]


def china_knight():
    foot()
    horse("side", "accent", "wood", "accent")
    for x, y, z in ((-.24, .32, 1.3), (0, .42, 1.26), (.24, .32, 1.3)):
        ball("metal", (x, y, z), .11, segments=8)


def china_bishop():
    """The scholar, with the long wings of his hat and a scroll."""
    z = person("bishop")
    beard(z, .6)
    lathe("accent", [(.28, z + .08), (.3, z + .12), (.29, z + .36), (.01, z + .38)], segments=16)
    box("accent", (0, -.08, z + .52), (.42, .3, .4), bevel=.05)
    for x in (-1, 1):
        box("accent", (x * .56, -.12, z + .3), (.66, .08, .15), (0, x * 6, 0), bevel=.02)
        arm(x * .24, .44, 1.24, 1.5)
    rod("foam", (-.32, .5, 1.3), (.32, .5, 1.3), .11, sides=12)
    for x in (-.34, .34):
        rod("wood", (x - .06, .5, 1.3), (x + .06, .5, 1.3), .06, sides=8)


def china_queen():
    """The empress, with a phoenix crown and a fan."""
    z = person("queen")
    hair(z, "wood", 0)
    for x in (-1, 1):
        ball("wood", (x * .3, -.06, z + .26), .2, segments=10)
        rod("accent", (x * .56, 0, z + .3), (x * .56, 0, z - .1), .07, .02, 6)
        rod("metal", (x * .3, 0, z + .32), (x * .6, 0, z + .32), .045, sides=6)
    # The crown opens like the tail of a phoenix.
    for i in range(7):
        a = math.radians(90 + 25 * (i - 3))
        c, s = math.cos(a), math.sin(a)
        rod("metal" if i % 2 else "accent", (.16 * c, -.04, z + .24 + .12 * s), (.6 * c, -.1, z + .26 + .62 * s), .05, .1, 6)
        ball("accent" if i % 2 else "metal", (.62 * c, -.1, z + .27 + .64 * s), .09, segments=6)
    arm(-.3, .4, 1.4, 1.75)
    arm(.34, .42, 1.4, 1.75)
    disc("accent", (.1, .52, 1.62), .26)
    disc("metal", (.1, .52, 1.62), .1, .1)


def china_king():
    """The emperor. His flat hat has strings of beads in front and behind."""
    z = person("king")
    cape()
    beard(z, .62)
    lathe("metal", [(.32, z + .1), (.34, z + .12), (.33, z + .46), (.01, z + .46)], segments=16)
    box("accent", (0, 0, z + .56), (.92, 1.24, .16), bevel=.03)
    ball("metal", (0, 0, z + .74), .16, segments=10)
    for y in (-.54, .56):
        for x in (-.36, -.12, .12, .36):
            rod("metal", (x, y, z + .5), (x, y, z + .14), .05, .035, 5)
    for x in (-1, 1):
        arm(x * .3, .66, 1.5, 1.85)
    box("metal", (0, .72, 1.62), (.18, .07, .5), bevel=.01)


# --- Greece and Rome ---

def round_shield(x, z, r):
    shield((x, .12, z), r)


def greek_pawn():
    z = person("pawn")
    helmet(z)
    crest(z + .06)
    box("metal", (0, .27, z - .04), (.07, .06, .26), bevel=.01)
    round_shield(-.44, .88, .38)
    arm(.4, .3, .9, 1.0)
    spear(.42, .34, 1.25)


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
    """A temple."""
    temple(3, .56, .8)
    box("accent", (0, 0, 1.2), (1.74, 1.74, .16), bevel=.02)
    for y in (-.76, 0, .76):
        plate("side", [(-.9, 1.28), (.9, 1.28), (0, 1.66)], .12, bevel=.01)
        part = _last()[0]
        part.rotation_euler.z, part.location.y = math.pi / 2, y
    for way in (1, -1):
        box("accent", (way * .46, 0, 1.49), (1.02, 1.76, .09), (0, way * 22.9, 0), bevel=.01)
    for y in (-1, 1):
        ball("metal", (0, y * .84, 1.42), .11, (1, .5, 1), 8)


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
    z = person("bishop")
    hood(z)
    ring("metal", (0, -.08, z + .14), .33, .05)
    for x in (-1, 1):
        arm(x * .26, .46, 1.3, 1.5)
    lathe("metal", [(.08, 1.2), (.1, 1.3), (.3, 1.42), (.32, 1.52), (.01, 1.48)], (0, .56, 0), 16)
    tube("glow", [(0, .56, 1.48), (.04, .56, 1.68), (-.04, .56, 1.88), (.01, .56, 2.06)], [.19, .18, .1, .01], sides=8)


def greek_queen(shape="round"):
    z = person("queen")
    hair(z, tail=.7)
    helmet(z + .04, .31)
    crest(z + .22, across=shape != "round", size=1.55)
    if shape == "round":
        shield((-.42, .36, 1.36), .46)
    else:
        plate("side", [(-.3, .8), (.3, .8), (.3, 1.8), (-.3, 1.8)], .1, -.02)
        plate("accent", [(-.23, .9), (.23, .9), (.23, 1.7), (-.23, 1.7)], .14, -.02)
        for part in _last(2):
            part.rotation_euler.z, part.location = math.radians(-60), (-.42, .56, 0)
        ball("metal", (-.46, .62, 1.3), .12, segments=8)
    arm(.46, .3, 1.42, 1.76)
    spear(.5, .32, 2.3)


def wreath(z, r=.28, size=1.0):
    for i in range(12):
        a = math.tau * i / 12
        rod("metal", (r * math.cos(a), r * math.sin(a), z), (r * 1.2 * math.cos(a + .35), r * 1.2 * math.sin(a + .35), z + .16 * size), .07 * size, .01, 5)


def greek_king():
    """Inspired by Zeus, with a bolt of lightning."""
    z = person("king")
    cape()
    hair(z, "foam", .35)
    beard(z, .7, "foam")
    ball("foam", (0, -.02, z + .1), .33, segments=14)
    wreath(z + .2, .34, 1.7)
    arm(.62, .62, 1.7, 1.9)
    # A thick bolt that he holds in front of him.
    plate("glow", [(-.24, 1.32), (.2, 1.28), (.06, .84), (.3, .82), (-.12, -.02), (-.04, .52), (-.3, .54)], .16, bevel=.01)
    part = _last()[0]
    part.rotation_euler.z, part.location = math.radians(90), (.62, .74, 1.12)
    arm(-.56, .62, 1.42, 1.85)
    crown(z + .22, .3, 5, .44)


def roman_pawn():
    z = person("pawn")
    helmet(z)
    crest(z + .06, across=True)
    plate("accent", [(-.25, .5), (.25, .5), (.25, 1.2), (-.25, 1.2)], .1)
    part = _last()[0]
    part.rotation_euler.z, part.location = math.radians(-65), (-.36, .46, 0)
    ball("metal", (-.38, .52, .86), .1, segments=8)


def roman_rook():
    """A gate with arches."""
    foot()
    box("side", (0, 0, .82), (1.64, 1.2, .8), bevel=.03)
    for y in (-1, 1):
        for x in (-.36, .36):
            box("wood", (x, y * .59, .66), (.4, .08, .4), bevel=0)
            rod("wood", (x, y * .55, .84), (x, y * .63, .84), .2, sides=16)
        for x in (-.68, 0, .68):
            rod("side", (x, y * .62, .46), (x, y * .62, 1.2), .09, sides=8)
        ball("metal", (0, y * .64, 1.42), .11, (1, .5, 1), 8)
    box("accent", (0, 0, 1.26), (1.76, 1.34, .16), bevel=.02)
    box("side", (0, 0, 1.42), (1.58, 1.16, .22), bevel=.02)
    for x in (-.63, 0, .63):
        for y in (-.48, .48):
            box("side", (x, y, 1.62), (.32, .24, .26), bevel=.02)


def roman_knight():
    foot()
    horse("side", "accent", "accent")
    # The brush on its head stands across, like that of an officer.
    crest(2.3, "accent", across=True, size=.9)
    _last()[0].location.y = .2


def roman_bishop():
    """The augur, with a hood and a curved staff."""
    z = person("bishop")
    hood(z)
    arm(.42, .3, 1.32, 1.5)
    rod("wood", (.46, .32, .42), (.46, .32, 2.1), .06, sides=8)
    tube("metal", [(.46, .32, 2.05), (.46, .3, 2.35), (.46, .46, 2.56), (.46, .64, 2.46), (.46, .6, 2.28), (.46, .48, 2.32)], [.07, .07, .07, .06, .055, .04], sides=8)


def roman_queen():
    greek_queen("tall")


def roman_king():
    """Inspired by Jupiter, with an eagle on his staff."""
    z = person("king")
    cape()
    tube("accent", [(-.42, .44, 1.95), (0, .62, 1.5), (.5, .62, .95)], [.14, .16, .13], sides=8)
    hair(z, "wood", 0)
    beard(z, .4)
    ring("metal", (0, 0, z + .16), .32, .07)
    for x in (-1, 1):
        # The leaves of his wreath rise like two wings.
        for i in range(4):
            a = math.radians(20 + 36 * i)
            rod("metal", (x * .33 * math.cos(a - .5), .33 * math.sin(a - .5), z + .16), (x * .56 * math.cos(a), .5 * math.sin(a), z + .62), .13, .02, 6)
    rod("metal", (0, 0, z + .3), (0, 0, z + .9), .14, .02, 8)
    arm(.6, .6, 1.42, 1.9)
    rod("wood", (.64, .64, .42), (.64, .64, 2.0), .06, sides=8)
    ball("metal", (.64, .64, 2.14), .16, (.8, 1, 1.2), 8)
    for x in (-1, 1):
        plate("metal", [(-.14, 0), (.12, 0), (.02, .48), (-.2, .36)], .07, bevel=0)
        part = _last()[0]
        part.location, part.rotation_euler.y = (.64 + x * .1, .62, 2.12), x * .75


# --- Mythical courts, all freely invented ---

def cloud(r=.62, slot="foam"):
    for i in range(7):
        a = math.tau * i / 7
        ball(slot, (r * math.cos(a), r * math.sin(a), .52), .24, (1, 1, .75), 8)


def heaven_pawn():
    """A spirit with a flame on its head."""
    z = person("pawn", skin="foam")
    cloud(.55)
    tube("glow", [(0, 0, z + .14), (0, -.06, z + .32), (0, .03, z + .52)], [.2, .16, .01], sides=8)
    for x in (-1, 1):
        ball("accent", (x * .1, .24, z + .02), .05, segments=6)


def heaven_rook():
    """A wide pagoda with lanterns."""
    foot()
    for i, (z, w) in enumerate(((.42, .7), (.98, .5))):
        lathe("side", [(w, z), (w * .94, z + .4), (.01, z + .4)], segments=8)
        lathe("accent", [(w * 1.3, z + .36), (w * 1.34, z + .42), (w * .8, z + .62), (.01, z + .62)], segments=8)
        for k in range(8):
            a = math.tau * k / 8
            c, s = math.cos(a), math.sin(a)
            rod("accent", (w * 1.26 * c, w * 1.26 * s, z + .4), (w * 1.38 * c, w * 1.38 * s, z + .56), .07, .01, 5)
            if k % 2 == i % 2:
                ball("glow", (w * 1.26 * c, w * 1.26 * s, z + .28), .08, segments=6)
    lathe("metal", [(.2, 1.58), (.24, 1.68), (.1, 1.78), (.17, 1.88), (.01, 2.08)], segments=10)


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
    """The sage, with a high forehead, a long beard and a gourd on his staff."""
    z = person("bishop")
    ball("skin", (0, -.02, z + .24), .27, (1, 1, 1.25), 14)
    beard(z, .95, "foam")
    for x in (-1, 1):
        ball("foam", (x * .1, .25, z + .1), .06, (1.5, .6, .6), 6)
        arm(x * .42, .3, 1.32, 1.5)
    tube("wood", [(.44, .32, .42), (.48, .32, 1.3), (.42, .32, 1.95), (.5, .34, 2.4)], [.06, .06, .06, .07], sides=8)
    ball("accent", (.54, .38, 2.1), .19, segments=10)
    ball("accent", (.53, .37, 2.36), .12, segments=8)


def halo(z, r, thick=.045, slot="glow"):
    ring(slot, (0, -.22, z), r, thick, (90, 0, 0))


def heaven_queen():
    """Her hair is tied in two high loops, and a ribbon floats around her."""
    z = person("queen")
    hair(z, "wood", .5)
    for x in (-1, 1):
        ring("wood", (x * .3, -.04, z + .52), .24, .1, (90, 0, 0))
        tube("accent", [(x * .3, .1, 1.8), (x * .62, -.1, 1.62), (x * .66, -.4, 1.3), (x * .82, -.36, .9)], [.06, .1, .09, .02], sides=6)
        arm(x * .3, .42, 1.4, 1.75)
    lathe("metal", [(.27, z + .12), (.3, z + .14), (.3, z + .24), (.26, z + .26)], segments=16)
    tube("glow", [(0, .2, z + .22), (0, .16, z + .42), (0, .14, z + .62)], [.09, .1, .01], sides=8)
    for i in range(6):
        a = math.tau * i / 6
        ball("accent", (.15 * math.cos(a), .5 + .15 * math.sin(a), 1.5), .1, (1, 1, .8), 6)
    ball("glow", (0, .5, 1.56), .1, segments=8)


def heaven_king():
    z = person("king")
    cape()
    beard(z, .75, "foam")
    halo(z + .1, .62, .08)
    rays("metal", (0, -.24, z + .1), .64, .26, 12, .08)
    lathe("metal", [(.31, z + .12), (.34, z + .14), (.28, z + .42), (.4, z + .54), (.01, z + .56)], segments=16)
    ball("glow", (0, 0, z + .68), .19, segments=10)
    for x in (-1, 1):
        arm(x * .3, .64, 1.5, 1.85)
    ball("glow", (0, .72, 1.52), .19, segments=12)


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
    broad_robe()
    cape()
    star("metal", (0, -.62, 1.34), .4, 8, .08)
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
    z = person("pawn")
    hair(z, "wood", 0)
    lathe("cloth", [(.27, z + .04), (.3, z + .06), (.3, z + .18), (.27, z + .2)])
    feathers(z + .18, .1, 3, .26, 70)
    shield((-.42, .2, .86), .34)
    arm(.4, .3, .9, 1.0)
    rod("wood", (.42, .34, .5), (.42, .34, 1.3), .05, sides=8)
    ball("metal", (.42, .34, 1.36), .16, (1, 1, .8), 7)


def andes_rook():
    """A wide stepped temple with stairs."""
    foot()
    for i in range(3):
        box("side", (0, 0, .58 + i * .34), (1.66 - i * .4, 1.66 - i * .4, .34), bevel=.03, taper=.94)
        box("accent", (0, 0, .76 + i * .34), (1.64 - i * .4, 1.64 - i * .4, .07), bevel=.01)
    for y in (-1, 1):
        box("side", (0, y * .62, .8), (.42, .5, .86), (-y * 30, 0, 0), bevel=.01)
    box("side", (0, 0, 1.58), (.62, .58, .36), bevel=.03, taper=.9)
    for y in (-1, 1):
        box("wood", (0, y * .27, 1.56), (.26, .08, .28), bevel=0, taper=.8)
    box("accent", (0, 0, 1.8), (.8, .74, .14), bevel=.02)
    ball("metal", (0, 0, 1.9), .18, (1, 1, .8), 10)


def andes_knight():
    """A llama that steps forward."""
    foot()
    tube("side", [(0, -.72, 1.0), (0, -.35, 1.08), (0, .12, 1.08), (0, .34, 1.1)], [.3, .4, .4, .3], sides=12, steps=3)
    for x in (-1, 1):
        for y in (-.5, .2):
            tube("side", [(x * .22, y, .95), (x * .22, y + .05, .68), (x * .22, y, .42)], [.17, .13, .12], sides=8, steps=2)
        tube("side", [(x * .13, .36, 2.26), (x * .19, .34, 2.5), (x * .13, .38, 2.72)], [.09, .09, .01], sides=7)
        ball("rock", (x * .2, .62, 2.18), .055, segments=8)
        ball("cloth", (x * .42, -.1, .92), .12, (.7, 1, 1), 7)
    tube("side", [(0, .2, 1.1), (0, .4, 1.5), (0, .4, 2.0)], [.34, .25, .22], sides=12)
    tube("side", [(0, .34, 2.08), (0, .56, 2.14), (0, .8, 2.02), (0, .94, 1.96)], [.22, .24, .17, .13], sides=12)
    ball("side", (0, .32, 2.3), .2, segments=10)
    ball("rock", (0, 1.05, 1.98), .06, segments=6)
    ball("side", (0, -.95, 1.12), .17, segments=8)
    # A saddle cloth in stripes.
    for y, slot in ((-.4, "accent"), (-.18, "cloth"), (.04, "accent")):
        rod(slot, (0, y - .1, 1.1), (0, y + .1, 1.1), .44, sides=14)
    ring("accent", (0, .4, 1.62), .27, .07, (-10, 0, 0))
    ring("cloth", (0, .74, 2.05), .2, .035, (-66, 0, 0))


def andes_bishop():
    z = person("bishop")
    lathe("metal", [(.27, z + .04), (.3, z + .06), (.31, z + .22), (.27, z + .24)])
    # Three long feathers, close together, make a point.
    for x, long, slot in ((-.14, .55, "cloth"), (.14, .55, "cloth"), (0, .82, "accent")):
        rod(slot, (x * .8, -.04, z + .18), (x * 1.3, -.08, z + .16 + long), .09, .12, 6)
        rod(slot, (x * 1.3, -.08, z + .16 + long), (x * 1.3, -.08, z + .34 + long), .12, .01, 6)
    box("cloth", (0, .42, 1.12), (.36, .06, .66), (-4, 0, 0), bevel=.01)
    arm(.42, .3, 1.32, 1.5)
    rod("wood", (.46, .32, .42), (.46, .32, 1.95), .06, sides=8)
    disc("metal", (.46, .32, 2.12), .22, .1)


def andes_queen():
    z = person("queen")
    hair(z, tail=.9)
    lathe("metal", [(.28, z + .06), (.32, z + .08), (.32, z + .24), (.28, z + .26)])
    # A wide fan of feathers.
    for i in range(7):
        a = math.radians(90 + 27 * (i - 3))
        c, s = math.cos(a), math.sin(a)
        rod("accent" if i % 2 else "cloth", (.2 * c, -.06, z + .16 + .16 * s), (.76 * c, -.12, z + .18 + .72 * s), .07, .14, 6)
    disc("metal", (0, .16, z + .36), .17, .1)
    lathe("cloth", [(.75, .8), (.78, .82), (.64, 1.0), (.6, 1.01)])
    arm(.3, .44, 1.4, 1.75)
    arm(-.3, .44, 1.4, 1.75)
    lathe("metal", [(.1, 1.3), (.18, 1.4), (.14, 1.54), (.2, 1.64), (.01, 1.6)], (0, .54, 0), 12)


def andes_king():
    """Inspired by the sun of the Andes."""
    z = person("king")
    cape()
    crown(z + .08, .32, 4, .06)
    disc("metal", (0, -.1, z + .42), .5, .12, 24)
    rays("metal", (0, -.1, z + .42), .46, .36, 12, .1)
    disc("accent", (0, -.1, z + .42), .3, .2, 20)
    box("cloth", (0, .64, 1.4), (.4, .06, 1.0), (7, 0, 0), bevel=.01)
    disc("metal", (0, .62, 1.76), .18, .1)
    arm(.6, .6, 1.42, 1.9)
    rod("wood", (.64, .64, .42), (.64, .64, 1.9), .07, sides=8)
    ball("metal", (.64, .64, 1.98), .2, (1, 1, .8), 7)


# --- Mechs that drive or fly when they move ---

def wheel(x, y, z, r=.2, wide=.14):
    rod("rock", (x - wide / 2, y, z), (x + wide / 2, y, z), r, sides=14)
    rod("metal", (x - wide / 2 - .02, y, z), (x + wide / 2 + .02, y, z), r * .5, sides=8)


def lift(first, high):
    for part in parts[first:]:
        part.location.z += high


def mech_pawn():
    """A small car that looks up."""
    dock()
    first = len(parts)
    car(1.3, .8, .34, cab=False)
    box("side", (0, -.1, .92), (.62, .56, .44), bevel=.05, taper=.8)
    box("glow", (0, .17, .95), (.44, .06, .18), (14, 0, 0), bevel=0)
    rod("metal", (.2, -.26, 1.1), (.2, -.26, 1.4), .03, sides=6)
    lift(first, .24)


def mech_rook():
    """A tank with two eyes and two barrels."""
    dock()
    for x in (-1, 1):
        plate("rock", [(-.8, .72), (-.56, .44), (.56, .44), (.84, .74), (.62, 1.08), (-.66, 1.08)], .34, x * .6, bevel=.03)
        plate("accent", [(-.78, 1.0), (.7, 1.0), (.6, 1.16), (-.68, 1.16)], .42, x * .6, bevel=.02)
        for y in (-.46, 0, .46):
            rod("metal", (x * .76, y, .74), (x * .8, y, .74), .17, sides=10)
        rod("metal", (x * .24, .4, 1.5), (x * .24, .98, 1.54), .1, sides=8)
        rod("rock", (x * .24, .9, 1.535), (x * .24, 1.0, 1.54), .14, sides=8)
        for y in (-.34, .26):
            box("side", (x * .42, y, 1.86), (.3, .28, .26), bevel=.02)
    box("side", (0, 0, .98), (.95, 1.36, .44), bevel=.05)
    box("side", (0, -.04, 1.46), (1.24, .98, .58), bevel=.08, taper=.86)
    box("glow", (0, .44, 1.62), (.72, .08, .11), bevel=0)


def mech_knight():
    """A motorcycle on its back wheel, with the head of a horse."""
    dock()
    wheel(0, -.46, .8, .38, .26)
    wheel(0, .62, 1.16, .34, .22)
    plate("side", [(-.66, 1.06), (-.2, .84), (.34, 1.06), (.44, 1.42), (.04, 1.62), (-.42, 1.44)], .44, bevel=.06)
    box("metal", (0, -.04, .98), (.5, .42, .3), (20, 0, 0), bevel=.04)
    plate("metal", [(-.18, 1.5), (.24, 1.46), (.3, 2.0), (-.04, 2.0)], .28, bevel=.03)
    plate("side", [(-.2, 1.96), (.06, 2.32), (.4, 2.24), (.98, 1.9), (.94, 1.7), (.52, 1.72), (.16, 1.8)], .42, bevel=.05)
    for x in (-1, 1):
        rod("glow", (x * .18, .42, 2.08), (x * .24, .42, 2.08), .085)
        plate("accent", [(-.06, 2.18), (.18, 2.28), (-.1, 2.72)], .1, x * .15, bevel=.01)
        rod("metal", (x * .17, .62, 1.16), (x * .17, .26, 1.72), .06)
        tube("metal", [(x * .28, .1, .9), (x * .3, -.4, 1.1), (x * .3, -.86, 1.34)], [.07, .08, .1], sides=8)
    plate("accent", [(-.98, 1.52), (-.5, 1.4), (-.2, 1.6), (-.5, 1.62)], .3, bevel=.02)
    for y, z in ((-.18, 2.06), (-.24, 1.78)):
        box("accent", (0, y, z), (.12, .16, .3), (-22, 0, 0), bevel=.02)


def mech_bishop():
    """A rocket with a face."""
    dock()
    lathe("glow", [(.2, .44), (.26, .56), (.01, .58)], segments=8)
    lathe("metal", [(.3, .54), (.2, .74), (.01, .74)], segments=8)
    lathe("side", [(.28, .72), (.38, 1.0), (.39, 1.7), (.34, 1.98), (.01, 2.0)], segments=8)
    lathe("accent", [(.36, 1.94), (.27, 2.3), (.13, 2.6), (.01, 2.76)], segments=8)
    lathe("metal", [(.385, 1.18), (.42, 1.2), (.42, 1.3), (.385, 1.32)], segments=8)
    box("glow", (0, .36, 1.68), (.44, .08, .14), bevel=0)
    for i in range(4):
        plate("accent", [(.3, 1.22), (.62, .82), (.62, .46), (.26, .74)], .1, bevel=.01)
        _last()[0].rotation_euler.z = math.pi / 4 + i * math.pi / 2


def mech_queen():
    """A jet that stands on its tail. Its wings are her skirt."""
    dock()
    lathe("side", [(.26, .56), (.34, .9), (.3, 1.4), (.2, 1.66), (.24, 1.78), (.36, 1.9), (.01, 2.0)], segments=8)
    for i in range(4):
        # Two large wings and two smaller fins.
        wide = .96 if i % 2 else .7
        plate("accent" if i % 2 else "side", [(.18, 1.62), (wide, .86), (wide, .52), (.7 * wide, .6), (.18, .6)], .1, bevel=.01)
        _last()[0].rotation_euler.z = i * math.pi / 2
        plate("glow", [(.7 * wide, .98), (wide, .7), (wide, .62), (.7 * wide, .88)], .13, bevel=0)
        _last()[0].rotation_euler.z = i * math.pi / 2
    for x in (-1, 1):
        rod("metal", (x * .3, -.3, .5), (x * .3, -.3, 1.0), .15, .13, 8)
        box("side", (x * .42, .1, 1.66), (.18, .2, .42), (0, x * 24, 0), bevel=.03)
    box("side", (0, 0, 2.24), (.5, .48, .44), bevel=.07)
    box("glow", (0, .24, 2.27), (.38, .06, .12), bevel=0)
    crown(2.46, .27, 6, .42, "metal", "glow")
    rod("accent", (0, 0, 2.5), (0, 0, 3.02), .14, .01, 6)


def mech_king():
    """The front of a truck, with arms, a cape of steel and two exhausts."""
    dock()
    box("side", (0, .04, 1.28), (1.2, .92, 1.4), bevel=.08)
    box("metal", (0, .54, .64), (1.4, .24, .26), bevel=.04)
    box("rock", (0, .5, 1.2), (.66, .06, .74), bevel=0)
    for z in (.94, 1.12, 1.3, 1.48):
        box("metal", (0, .54, z), (.62, .06, .07), bevel=0)
    box("accent", (0, -.52, 1.32), (1.3, .2, 1.7), (-3, 0, 0), bevel=.04)
    for x in (-1, 1):
        ball("glow", (x * .46, .5, .96), .13, segments=8)
        for y in (-.32, .34):
            wheel(x * .7, y, .74, .3, .2)
        box("accent", (x * .72, .02, 1.88), (.46, .66, .36), (0, x * 10, 0), bevel=.06)
        box("metal", (x * .8, .1, 1.48), (.2, .24, .46), bevel=.03)
        rod("metal", (x * .54, -.42, 1.9), (x * .54, -.42, 2.8), .11, sides=8)
        rod("rock", (x * .54, -.42, 2.74), (x * .54, -.42, 2.84), .13, sides=8)
    box("side", (0, 0, 2.36), (.86, .7, .56), bevel=.06, taper=.86)
    box("glow", (0, .32, 2.38), (.64, .07, .17), (8, 0, 0), bevel=0)
    box("accent", (0, .1, 2.68), (.8, .56, .1), bevel=.02)
    box("glow", (0, 0, 3.08), (.16, .16, .72), bevel=.02)
    box("glow", (0, 0, 3.16), (.56, .16, .16), bevel=.02)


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
    """The rocket lies flat and flies."""
    rod("side", (0, -.7, .85), (0, .5, .85), .36, sides=8)
    rod("accent", (0, .5, .85), (0, 1.15, .85), .35, .02, 8)
    rod("glow", (0, -.95, .85), (0, -.7, .85), .12, .27, 8)
    for i in range(4):
        plate("accent", [(-.2, .34), (-.62, .72), (-.9, .72), (-.7, .3)], .1, bevel=.01)
        part = _last()[0]
        part.rotation_euler.y, part.location.z = math.pi / 4 + i * math.pi / 2, .85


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


def uniform(role):
    """Boots, trousers and a jacket. Returns the middle of the head."""
    foot()
    top = LEVELS[role]
    hip = .42 + (top - .42) * .4
    wide = {"pawn": 1.1, "bishop": .95, "king": 1.3}[role]
    for x in (-1, 1):
        rod("wood", (x * .19 * wide, 0, .42), (x * .19 * wide, 0, .42 + (hip - .42) * .7), .15 * wide, .14 * wide, 10)
        ball("wood", (x * .19 * wide, .14, .48), .14 * wide, (1, 1.5, .7), 8)
        rod("side", (x * .19 * wide, 0, .42 + (hip - .42) * .6), (x * .15 * wide, 0, hip + .1), .17 * wide, .2 * wide, 10)
    lathe("side", [(.33, hip - .06), (.31, hip + .16), (.36, top - .28), (.27, top - .06), (.01, top + .02)], stretch=(wide, .85 * wide, 1), segments=18)
    lathe("wood", [(.33, hip + .04), (.36, hip + .06), (.36, hip + .16), (.32, hip + .18)], stretch=(wide, .85 * wide, 1), segments=18)
    lathe("skin", [(.12, top - .06), (.12, top + .12), (.01, top + .12)], segments=12)
    ball("skin", (0, .02, top + .24), .3 if role == "king" else .25)
    return top + .24


def soldier(helm):
    z = uniform("pawn")
    helm(z)
    box("wood", (0, -.36, 1.0), (.46, .24, .42), bevel=.05)
    # The arms are folded over a pack, so that nothing sticks out.
    for x in (-1, 1):
        tube("side", [(x * .3, 0, 1.12), (x * .42, .16, .96), (x * .14, .34, .94)], [.11, .1, .08], sides=8)
        ball("skin", (x * .1, .36, .94), .09, segments=8)


def first_pawn():
    soldier(lambda z: brim_helmet(z, .46, .24))


def second_pawn():
    soldier(lambda z: lathe("accent", [(.34, z - .02), (.35, z + .04), (.31, z + .22), (.18, z + .36), (.01, z + .4)], segments=20))


def first_rook():
    """An early tank."""
    foot()
    for x in (-1, 1):
        plate("side", [(-.85, .66), (-.55, .44), (.5, .44), (.92, 1.0), (.7, 1.3), (-.5, 1.12)], .3, x * .5, bevel=.03)
        plate("rock", [(-.92, .66), (-.58, .4), (.52, .4), (1.0, 1.0), (.73, 1.37), (-.52, 1.18)], .18, x * .5, bevel=.02)
        box("accent", (x * .76, .05, .9), (.28, .5, .38), bevel=.03)
        rod("metal", (x * .8, .25, .92), (x * .8, .74, .94), .08)
    box("side", (0, 0, .98), (.72, 1.1, .7), bevel=.04)
    box("side", (0, .08, 1.46), (.96, .74, .4), bevel=.04)
    for x in (-.34, .34):
        for y in (-.18, .34):
            box("side", (x, y, 1.76), (.27, .22, .24), bevel=.02)
    rod("rock", (0, -.42, 1.2), (0, -.42, 1.75), .09)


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
        box("wood", (x * .46, -.42, .98), (.2, .4, .34), bevel=.04)


def second_knight():
    """A motorcycle that jumps."""
    foot()
    ball("accent", (0, -.3, .5), .5, (1, 1.2, .55), 12)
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
    box("wood", (0, -.4, 1.4), (.5, .3, .66), bevel=.04)
    rod("metal", (.0, -.44, 1.7), (.0, -.44, 2.66), .05, .035, 6)
    ball("glow", (.0, -.44, 2.7), .11, segments=8)
    for x in (-1, 1):
        ball("rock", (x * .27, 0, z), .12, segments=8)
    ring("rock", (0, 0, z + .02), .29, .04, (90, 0, 0))
    arm(.26, .38, 1.68, 1.58)
    box("rock", (.22, .4, 1.8), (.13, .13, .3), (20, 0, 0), bevel=.02)
    arm(-.3, .36, 1.3, 1.55)


def first_bishop():
    z = uniform("bishop")
    lathe("accent", [(.26, z + .1), (.3, z + .2), (.27, z + .4), (.01, z + .44)], segments=16)
    box("rock", (0, .3, z + .12), (.36, .2, .04), (-14, 0, 0), bevel=.01)
    radio(z)


def second_bishop():
    z = uniform("bishop")
    ball("accent", (.06, -.02, z + .22), .3, (1.1, 1.05, .5), 12)
    radio(z)


def plane(wings_at, span, body=.24, deep=.46):
    foot()
    rod("metal", (0, 0, .42), (0, -.1, 1.75), .09, .07)
    tube("side", [(0, .85, 2.1), (0, .4, 2.05), (0, -.2, 1.98), (0, -.95, 1.9)], [body * .9, body, body * .85, body * .3], sides=12)
    for z in wings_at:
        box("accent", (0, .3, z), (span, deep, .06), bevel=.02)
    box("accent", (0, -.88, 1.94), (.8, .28, .05), bevel=.01)
    plate("accent", [(-.72, 1.95), (-1.05, 1.95), (-1.1, 2.4), (-.92, 2.4)], .05, bevel=.01)
    rod("rock", (0, .84, 2.1), (0, .98, 2.11), .1, .03)
    box("wood", (0, .95, 2.11), (.1, .04, 1.0), (0, 35, 0), bevel=.01)
    ball("skin", (0, -.05, 2.32), .14, segments=10)
    ball("wood", (0, -.07, 2.36), .15, (1, 1, .85), 10)


def first_queen():
    """An early aeroplane with two pairs of wings."""
    plane((1.8, 2.5), 1.95, .22, .36)
    for x in (-.7, .7):
        rod("wood", (x, .3, 1.86), (x, .3, 2.48), .045, sides=5)
    crown(2.62, .22, 5, .3)


def second_queen():
    plane((1.96,), 1.9, .3)
    ball("metal", (0, .0, 2.3), .22, (1, 1.7, .85), 12)
    crown(2.46, .22, 5, .34)


def general():
    """An officer in a long coat. He belongs to no country."""
    z = uniform("king")
    box("side", (0, 0, 1.5), (1.2, .8, 1.0), bevel=.14, taper=1.06)
    for x in (-1, 1):
        # The two halves of the coat hang open over his boots.
        box("side", (x * .36, .02, .92), (.62, .92, .72), (0, x * 5, 0), bevel=.08, taper=.86)
        box("accent", (x * .17, .42, 1.72), (.2, .1, .56), (0, x * 16, 0), bevel=.02)
        box("accent", (x * .64, 0, 2.02), (.46, .52, .16), (0, x * 10, 0), bevel=.05)
        for i in range(4):
            ball("metal", (x * .62 + x * .02 * i, .3 - .19 * i, 1.94), .07, segments=6)
        for h in (1.28, 1.5):
            ball("metal", (x * .16, .44, h), .06, segments=6)
        tube("side", [(x * .64, 0, 1.92), (x * .8, .08, 1.5), (x * .5, .5, 1.24)], [.18, .15, .12], sides=8)
        ball("skin", (x * .44, .56, 1.22), .12, segments=8)
    box("wood", (0, .0, 1.12), (1.2, .86, .14), bevel=.03)
    box("metal", (0, .44, 1.12), (.24, .06, .2), bevel=.02)
    box("accent", (0, -.02, 2.1), (.62, .56, .2), bevel=.05)
    rod("wood", (.44, .58, .42), (.44, .58, 1.3), .06, sides=8)
    return z


def first_king():
    z = general()
    for x in (-1, 1):
        rod("wood", (0, .33, z - .08), (x * .26, .28, z - .02), .08, .02, 6)
    # A tall cap with a plume.
    lathe("accent", [(.32, z + .12), (.34, z + .16), (.3, z + .56), (.01, z + .58)], segments=18)
    box("rock", (0, .34, z + .14), (.44, .24, .05), (-14, 0, 0), bevel=.01)
    ball("metal", (0, .32, z + .36), .1, (1, .6, 1), 8)
    tube("cloth", [(0, .16, z + .46), (0, .12, z + .8), (0, -.1, z + 1.02), (0, -.4, z + .86)], [.1, .17, .17, .03], sides=8)


def second_king():
    z = general()
    peaked_cap(z, 1.12)
    crown(z + .4, .3, 5, .4)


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
    z = beast(.84, .42, .31)
    snout(z - .02, .36, .13)
    eyes(z + .06, .36, .15)
    for x in (-1, 1):
        tube("side", [(x * .13, .02, z + .2), (x * .22, -.1, z + .42), (x * .3, -.3, z + .56)], [.1, .13, .03], sides=8)
        tube("accent", [(x * .14, .1, z + .26), (x * .23, -.01, z + .45), (x * .29, -.2, z + .56)], [.04, .07, .01], sides=6)
    ball("foam", (0, -.72, .66), .17, segments=8)


def animal_rook():
    """An elephant with a tower on its back."""
    foot()
    ball("side", (0, -.1, 1.05), .62, (1, 1.15, .95), 18)
    for x in (-1, 1):
        for y in (-.5, .28):
            rod("side", (x * .34, y, .42), (x * .34, y, .95), .2, .22, 10)
        ball("side", (x * .6, .46, 1.34), .42, (.95, .22, 1), 12)
        ball("accent", (x * .62, .5, 1.32), .28, (.95, .2, 1), 10)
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
    """A tiger that leaps."""
    foot()
    tube("side", [(0, -.7, .72), (0, -.42, .92), (0, .1, 1.28), (0, .34, 1.52)], [.3, .42, .4, .3], sides=14, steps=5)
    for x in (-1, 1):
        tube("side", [(x * .26, .1, 1.18), (x * .32, .58, 1.3), (x * .3, .92, 1.08)], [.19, .15, .14], sides=9)
        tube("side", [(x * .3, -.5, .82), (x * .4, -.2, .64), (x * .36, -.36, .44)], [.27, .17, .14], sides=8)
    ball("side", (0, .42, 1.86), .4, (1, .95, .92), 16)
    snout(1.82, .76, .18)
    eyes(1.98, .75, .18, .065, "glow")
    for x in (-1, 1):
        ball("side", (x * .3, .28, 2.2), .16, (1, .5, 1.1), 10)
        ball("accent", (x * .3, .34, 2.2), .09, (1, .4, 1.1), 8)
        box("accent", (x * .33, .48, 1.94), (.12, .3, .07), (0, x * 40, 0), bevel=0)
    for y, z, r in ((-.5, .88, .42), (-.24, 1.06, .425), (.02, 1.24, .42)):
        ring("accent", (0, y, z), r, .06, (62, 0, 0))
    for x in (-.15, 0, .15):
        box("accent", (x, .34, 2.22), (.07, .34, .07), bevel=0)
    tail([(0, -.85, .7), (0, -.98, 1.05), (0, -.86, 1.4), (0, -.98, 1.65)])


def animal_bishop():
    """A slim owl with a pointed hat."""
    foot()
    lathe("side", [(.26, .42), (.38, .72), (.4, 1.2), (.36, 1.6), (.01, 1.7)])
    ball("foam", (0, .17, 1.0), .33, (.85, .85, 1.45), 14)
    ball("side", (0, .02, 1.78), .43, (1, .9, .86), 16)
    for x in (-1, 1):
        ball("side", (x * .36, -.08, 1.06), .26, (.45, .9, 1.7), 12)
        rod("foam", (x * .18, .3, 1.82), (x * .18, .41, 1.83), .19, .17, 14)
        rod("rock", (x * .18, .4, 1.83), (x * .18, .45, 1.835), .1, sides=10)
        ball("glow", (x * .17, .36, .48), .12, (1, 1.3, .6), 8)
    rod("glow", (0, .4, 1.72), (0, .58, 1.62), .09, .01, 6)
    lathe("accent", [(.46, 2.04), (.48, 2.08), (.28, 2.18), (.14, 2.52), (.01, 2.78)])
    lathe("metal", [(.29, 2.17), (.31, 2.19), (.27, 2.3), (.25, 2.31)])


def animal_queen():
    """A swan: a wide body, a slender neck and a crown."""
    foot()
    ball("side", (0, -.02, .82), .66, (1.05, 1.25, .72), 18)
    for x in (-1, 1):
        for i, (y, z, long) in enumerate(((.18, .98, .62), (-.12, 1.08, .74), (-.42, 1.14, .74))):
            # Raised wings, in three layers.
            tube("side", [(x * .5, y + .18, z - .2), (x * .74, y - .02, z + .08), (x * .66, y - long * .55, z + .4)], [.2, .19, .04], sides=8)
        ball("accent", (x * .66, .3, .98), .15, (.7, 1.2, 1), 8)
    tube("side", [(0, -.72, .9), (0, -.92, 1.05), (0, -1.0, 1.3)], [.3, .2, .03], sides=8)
    tube("side", [(0, .42, .95), (0, .62, 1.35), (0, .3, 1.75), (0, .1, 2.1), (0, .2, 2.4)], [.34, .23, .18, .17, .2], sides=12, steps=5)
    ball("side", (0, .28, 2.46), .27, (.95, 1.15, .95), 14)
    rod("accent", (0, .5, 2.44), (0, .9, 2.3), .14, .04, 8)
    ball("rock", (0, .54, 2.54), .09, segments=8)
    eyes(2.54, .44, .2, .055)
    ring("metal", (0, .2, 1.86), .19, .055, (30, 0, 0))
    crown(2.6, .25, 6, .34, gem="cloth")
    for part in _last(1 + 6 * 2):
        part.location.y += .22


def animal_king():
    """A lion with a great mane."""
    z = beast(1.9, .66, .4)
    snout(z - .04, .54, .21)
    eyes(z + .12, .5, .18, .065, "glow")
    for r, y, size in ((.52, -.02, .26), (.62, -.24, .3)):
        for i in range(12):
            a = math.tau * (i + (.5 if y < -.1 else 0)) / 12
            ball("accent", (r * math.cos(a), y, z - .06 + r * math.sin(a)), size, (1, .9, 1), 8)
    ball("accent", (0, -.24, z - .4), .74, (1.05, .72, 1.2), 14)
    ball("accent", (0, .22, z - .72), .4, (1.1, .8, 1), 10)
    crown(z + .5, .34, 6, .34, gem="cloth")
    box("metal", (0, 0, z + 1.0), (.14, .14, .46), bevel=.02)
    box("metal", (0, 0, z + 1.04), (.42, .13, .14), bevel=.02)
    tail([(0, -.85, .5), (0, -1.0, .8), (0, -.92, 1.2), (0, -.98, 1.5)])


ROLES = ("pawn", "knight", "bishop", "rook", "queen", "king")
PREFIXES = {"medieval": "medieval", "china": "china", "vikings": "viking", "greece": "greek", "rome": "roman",
            "heaven": "heaven", "stars": "stars", "andes": "andes", "robots": "robot", "mechs": "mech",
            "first": "first", "second": "second", "animals": "animal"}
# A mech also has a shape for driving or flying, such as pawnmove.
ARMIES = {name: {role: globals()[f"{prefix}_{role}"] for role in (*ROLES, *(f"{r}move" for r in ROLES))
                 if f"{prefix}_{role}" in globals()}
          for name, prefix in PREFIXES.items()}
