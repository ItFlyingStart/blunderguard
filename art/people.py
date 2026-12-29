"""Parts that the sculpted sets share: feet, faces, hands, horses and shields."""

import math

import numpy as np
from mathutils import Matrix, Vector

from figures import ball, lathe, plate, ring, rod, tube
from organic import around, clay, detail, spiral


def aim(part, at, way):
    """Points the top of a part, which was made at the origin, to [way]."""
    part.matrix_basis = Matrix.Translation(Vector(at)) @ Vector(way).to_track_quat("Z", "Y").to_matrix().to_4x4() @ part.matrix_basis
    return part


def out(angle, far=1.0, z=0.0):
    a = math.radians(angle)
    return (far * math.cos(a), far * math.sin(a), z)


def flat(slot, outline, thick, at, angle=90, bevel=.02, lean=0):
    """A shape drawn as (right, up) that faces [angle]; 90 is forwards."""
    part = plate(slot, [(-u, v) for u, v in outline], thick, 0, bevel)
    part.matrix_basis = (Matrix.Translation(Vector(at)) @ Matrix.Rotation(math.radians(angle), 4, "Z")
                         @ Matrix.Rotation(math.radians(lean), 4, "Y") @ part.matrix_basis)
    return part


def drawn(slot, line, at, angle=90, size=1.0, r=.014, lean=0):
    """A line on something flat that faces [angle]."""
    a, b = math.radians(angle), math.radians(lean)
    points = []
    for u, v in line:
        u, v = u * size, v * size
        far, up = v * math.sin(b), v * math.cos(b)
        points.append((at[0] + u * math.sin(a) + far * math.cos(a), at[1] - u * math.cos(a) + far * math.sin(a), at[2] + up))
    return detail(tube(slot, points, [r] * len(points), sides=5, steps=2))


# Signs of (right, up), about as large as a circle with radius 1.

def knot():
    yield [(-1, 0), (-.5, .7), (0, 0), (.5, -.7), (1, 0)]
    yield [(-1, 0), (-.5, -.7), (0, 0), (.5, .7), (1, 0)]


def key():
    yield [(-1, -.8), (-1, .8), (.7, .8), (.7, -.3), (-.2, -.3), (-.2, .25)]


def lily():
    yield [(0, -1), (0, 1)]
    for x in (-1, 1):
        yield [(0, -.2), (x * .3, .5), (x * .8, .6), (x * .85, .1)]
    yield [(-.4, -.45), (.4, -.45)]


def leaf():
    yield [(-1, -.3), (0, 0), (1, .3)]
    for u in (-.5, 0, .5):
        yield [(u, u * .3), (u + .2, u * .3 + .7)]
        yield [(u, u * .3), (u + .4, u * .3 - .6)]


def steps():
    yield [(-1, -.8), (-1, -.2), (-.5, -.2), (-.5, .3), (0, .3), (0, .8), (0, .3), (.5, .3), (.5, -.2), (1, -.2), (1, -.8)]


def star(points=5):
    spots = [(q * math.sin(math.pi * i / points), q * math.cos(math.pi * i / points)) for i in range(points * 2 + 1) for q in ((1 if i % 2 == 0 else .42),)]
    for a, b in zip(spots, spots[1:]):
        yield [a, b]


def swirl():
    yield spiral(1.4, 0, 1, (-.35, 0), .65)
    yield spiral(1.4, math.pi, 1, (.45, 0), .5)


def plinth(body, band, rim, top=None, sign=knot, count=18, drawing=None):
    """The foot that all pieces of a set stand on."""
    drawing = drawing or rim
    lathe(body, [(.93, 0), (.98, .05), (.98, .1), (.9, .16), (.88, .16)], segments=32)
    lathe(band, [(.89, .14), (.93, .2), (.9, .29), (.84, .29)], segments=32)
    lathe(rim, [(.86, .27), (.88, .32), (.84, .37), (.78, .37)], segments=32)
    lathe(top or body, [(.79, .35), (.79, .4), (.74, .42), (.01, .42)], segments=32)
    for i in range(count):
        a = math.tau * i / count
        for line in sign():
            spots = []
            for u, v in line:
                z, turn = .22 + .052 * v, a - u * .1
                r = .953 - .022 * abs(v)
                spots.append((r * math.cos(turn), r * math.sin(turn), z))
            detail(tube(drawing, spots, [.012] * len(spots), sides=5, steps=2))
    for x, y, a in around(count, .98, .1):
        detail(ball(rim, (x, y, .075), .022, segments=6))
    detail(ring(rim, (0, 0, .42), .69, .014))


def face(z, r=.25, faces=420, stern=False, at=(0, 0), skin="skin", ink="ink", lip="lip"):
    """A calm face: closed lips, narrow eyes and a small nose."""
    x0, y0 = at

    def head():
        ball(skin, (x0, y0, z), r, (.93, .96, 1.06))
        ball(skin, (x0, y0 + r * .28, z - r * .5), r * .62, (1, 1, .9))
        ball(skin, (x0, y0 + r * .95, z - r * .12), r * .13, (.9, 1, 1.3), 10)
        for x in (-1, 1):
            ball(skin, (x0 + x * r * .9, y0, z - r * .05), r * .2, (.5, .8, 1.3), 10)
            ball(skin, (x0 + x * r * .45, y0 + r * .62, z - r * .25), r * .3, segments=10)
    clay(skin, head, .022, 4, faces)
    for x in (-1, 1):
        eye = [(x * r * .16, r * .95, z + r * .06), (x * r * .38, r * .93, z + r * .13), (x * r * .62, r * .76, z + r * .12)]
        detail(tube(ink, [(x0 + a, y0 + b, c) for a, b, c in eye], [r * .045, r * .085, r * .03], sides=6))
        lift = -.05 if stern else .06
        brow = [(x * r * .14, r * .95, z + r * (.3 + lift)), (x * r * .42, r * .9, z + r * .42), (x * r * .68, r * .72, z + r * .36)]
        detail(tube(ink, [(x0 + a, y0 + b, c) for a, b, c in brow], [r * .05, r * .06, r * .025], sides=6))
    mouth = [(x0 - r * .2, y0 + r * .89, z - r * .48), (x0, y0 + r * .95, z - r * .5), (x0 + r * .2, y0 + r * .89, z - r * .48)]
    detail(tube(lip, mouth, [r * .03, r * .065, r * .03], sides=6))


def hand(at, r=.09, lean=0, skin="skin", faces=90):
    x, y, z = at

    def fingers():
        ball(skin, at, r, (1, 1.15, .9), 10)
        for i in (-1, 0, 1):
            tube(skin, [(x + i * r * .55, y, z + r * .2), (x + i * r * .5 + lean * r, y + r * 1.1, z), (x + i * r * .45 + lean * r, y + r * .9, z - r * .8)],
                 [r * .36, r * .34, r * .28], sides=6, steps=2)
    clay(skin, fingers, .02, 2, faces)


def arm(slot, shoulder, elbow, wrist, r=.12, cuff=None, skin="skin", rings=None):
    """A sleeve with a hand. [rings] makes it mail or armour."""
    tube(slot, [shoulder, elbow, wrist], [r * 1.25, r * 1.05, r * .82], 9, 4)
    a, b = np.array(elbow, float), np.array(wrist, float)
    way = (b - a) / np.linalg.norm(b - a)
    if cuff:
        rod(cuff, tuple(b - way * r * .9), tuple(b + way * .02), r * .95, r * 1.12, 10)
    if rings:
        for p, q in ((shoulder, elbow), (elbow, wrist)):
            p, q = np.array(p, float), np.array(q, float)
            for t in (.2, .4, .6, .8):
                detail(aim(ring(rings, (0, 0, 0), r * 1.1, .012), tuple(p + (q - p) * t), tuple(q - p)))
    hand(tuple(b + way * r * .55), r * .78, skin=skin)


def beard(slot, z, long, r=.25, count=4, y=0.0, wide=.5, faces=260):
    """Locks from the chin down, with a moustache."""
    def locks():
        for i in range(count):
            x = (i / (count - 1) - .5) * 2 * r * wide
            tube(slot, [(x * .7, y + r * .78, z - r * .55), (x, y + r * 1.12, z - r * .6 - long * .45), (x * .6, y + r * 1.25, z - r * .6 - long + abs(x) * 1.2)],
                 [r * .24, r * .25, .008], 7, 3)
        for w in (-1, 1):
            tube(slot, [(w * .02, y + r * 1.0, z - r * .3), (w * r * .5, y + r * .92, z - r * .48), (w * r * .72, y + r * .8, z - r * .95)], [r * .13, r * .12, .006], 6, 2)
            tube(slot, [(w * r * .88, y + r * .1, z), (w * r * .74, y + r * .5, z - r * .55), (w * r * .3, y + r * .8, z - r * .8)], [r * .12, r * .2, r * .2], 6, 2)
    clay(slot, locks, .02, 1, faces)


def hair(slot, z, r=.25, tail=.5, wide=1.0, faces=320, y=0.0):
    """Hair over the head, parted in front, with [tail] down the back."""
    def locks():
        ball(slot, (0, y - r * .2, z + r * .24), r * 1.02, (1, .95, .95))
        for x in (-1, 1):
            tube(slot, [(x * r * .1, y + r * .7, z + r * .78), (x * r * .8, y + r * .42, z + r * .35), (x * r * .96, y - r * .1, z - r * .35)], [r * .2, r * .24, r * .18], 8, 3)
        if tail:
            for x in (-.5, 0, .5):
                tube(slot, [(x * r, y - r * .8, z), (x * r * 1.2 * wide, y - r * 1.15, z - tail * .5), (x * r * wide, y - r * 1.1, z - tail)], [r * .5, r * .42, r * .1], 8, 3)
    clay(slot, locks, .024, 2, faces)
    if tail:
        for x in (-.6, -.3, 0, .3, .6):
            detail(tube("ink", [(x * r, y - r * 1.2, z), (x * r * 1.3 * wide, y - r * 1.58, z - tail * .5), (x * r * wide, y - r * 1.25, z - tail * .9)], [.01] * 3, sides=5))


def crown(slot, z, r=.28, points=6, high=.32, gem=None, flare=1.35, y=0.0, turn=0.0, cap=None):
    lathe(slot, [(r, z), (r * 1.08, z + .02), (r * 1.08, z + .06), (r * 1.03, z + .08), (r * 1.1, z + .17), (r * .95, z + .17), (.01, z + .1)], (0, y, 0), 20)
    if cap:
        ball(cap, (0, y, z + .14), r * .95, (1, 1, .85), 14)
    for x, yy, a in around(points, 1, math.pi / 2 + turn):
        angle = math.degrees(a)
        lean = math.degrees(math.atan2(r * (flare - 1), high))
        spike = [(-r * .3, 0), (r * .3, 0), (r * .17, high * .45), (r * .24, high * .6), (0, high), (-r * .24, high * .6), (-r * .17, high * .45)]
        flat(slot, spike, .06, (x * r * 1.02, y + yy * r * 1.02, z + .13), angle, .012, lean)
        top = r * flare * 1.03
        if gem:
            ball(gem, (x * top, y + yy * top, z + .16 + high), .055, segments=8)
        detail(ball(gem or slot, (x * r * 1.1, y + yy * r * 1.1, z + .1), .035, segments=8))


def shield(at, angle, r, front, rim, boss, lines=(), drawing=None, lean=0):
    """A round, hollow shield."""
    way = Vector(out(angle, math.cos(math.radians(lean)), math.sin(math.radians(lean))))
    aim(lathe(front, [(r * .98, -.03), (r * .98, .02), (r * .6, .07), (.01, .09)], segments=22), at, way)
    aim(ring(rim, (0, 0, 0), r, .04), at, way)
    aim(ball(boss, (0, 0, .08), r * .24, (1, 1, .8), 10), at, way)
    spot = Vector(at) + way * .065
    for line in lines:
        drawn(drawing or rim, line, spot, angle, r * .72, .018, -lean)
    for x, y, a in around(8, r):
        detail(aim(ball(boss, (x, y, .035), .025, segments=6), at, way))


def stones(slot, radius, low, high, rows, count, r=.011):
    """The joints between the stones of a round wall."""
    step = (high - low) / rows
    for i in range(rows + 1):
        z = low + i * step
        detail(ring(slot, (0, 0, z), radius(z) + .002, r))
        if i < rows:
            for x, y, a in around(count, 1, (i % 2) * math.pi / count):
                detail(tube(slot, [(x * (radius(h) + .002), y * (radius(h) + .002), h) for h in (z, z + step)], [r] * 2, sides=5, steps=1))


def horse(coat, mane, hoof, rear=0, eye="ink", faces=1900, tail=True):
    """A horse that trots, or stands on its back legs. Returns how to turn a
    place on a horse that trots, to put a saddle on it."""
    c, s = math.cos(math.radians(rear)), math.sin(math.radians(rear))

    def turn(p):
        x, y, z = p[0], p[1] + .4, p[2] - 1.15
        return (x, y * c - z * s - .4 + rear * .006, y * s + z * c + 1.15 - rear * .004)

    t = lambda *points: [turn(p) for p in points]

    def body():
        tube(coat, t((0, -.52, 1.2), (0, -.4, 1.27), (0, -.05, 1.2), (0, .3, 1.27), (0, .44, 1.3)), [.2, .33, .29, .35, .22], 16, 4)
        tube(coat, t((0, .3, 1.36), (0, .46, 1.68), (0, .42, 2.0), (0, .4, 2.2)), [.31, .24, .185, .16], 14, 4)
        tube(coat, t((0, .36, 2.24), (0, .56, 2.2), (0, .8, 2.0), (0, .95, 1.86)), [.18, .195, .135, .125], 14, 4)
        ball(coat, turn((0, .52, 2.12)), .175)
        for x in (-1, 1):
            ball(coat, turn((x * .13, -.34, 1.2)), .29, (.8, 1, 1.1))
            ball(coat, turn((x * .15, .3, 1.2)), .25, (.8, 1, 1.15))
            hip = turn((x * .2, -.4, 1.1))
            tube(coat, [hip, (x * .24, -.28, .86), (x * .24, -.46, .66), (x * .24, -.44, .5)], [.2, .115, .075, .09], 10, 4)
            tube(coat, t((x * .1, .42, 2.34), (x * .13, .4, 2.48), (x * .13, .43, 2.6)), [.065, .06, .012], 8, 2)
            if rear or x > 0:
                tube(coat, t((x * .2, .4, 1.16), (x * .23, .74, 1.14), (x * .23, .74, .94), (x * .23, .68, .82)), [.17, .1, .07, .08], 10, 4)
            else:
                tube(coat, [(-.2, .36, 1.12), (-.22, .42, .84), (-.22, .4, .66), (-.22, .42, .5)], [.17, .1, .072, .09], 10, 4)
    clay(coat, body, .03, 5, faces)
    feet = [((x * .24, -.43, .5), (0, .1, 1)) for x in (-1, 1)]
    for x in (-1, 1):
        if rear or x > 0:
            feet.append((turn((x * .23, .665, .79)), np.subtract(turn((0, .72, .9)), turn((0, .66, .77)))))
        else:
            feet.append(((-.22, .43, .5), (0, 0, 1)))
    for at, way in feet:
        aim(lathe(hoof, [(.12, -.08), (.125, -.03), (.095, .07), (.01, .07)], segments=12), at, way)
    for x in (-1, 1):
        detail(ball(eye, turn((x * .172, .62, 2.17)), .05, (.7, 1.2, .9), 10))
        detail(ball("ink", turn((x * .082, 1.01, 1.91)), .03, segments=8))
        detail(tube("ink", t((x * .06, 1.05, 1.81), (x * .12, .92, 1.83), (x * .145, .78, 1.91)), [.012, .014, .01], sides=5))

    def locks():
        for y, z, long in ((.36, 2.36, .22), (.27, 2.22, .3), (.24, 2.02, .32), (.23, 1.82, .33), (.17, 1.62, .32)):
            for x in (-.07, .07):
                tube(mane, t((x * .5, y + .08, z), (x * 1.6, y - long * .6, z - .02), (x * 2.1, y - long * .8, z - .22)), [.1, .09, .012], 8, 3)
        tube(mane, t((0, .4, 2.42), (0, .5, 2.4), (0, .62, 2.28)), [.06, .07, .012], 8, 3)
        tube(mane, t((0, .34, 2.4), (0, .3, 2.0), (0, .2, 1.56)), [.07, .1, .07], 8, 3)
    clay(mane, locks, .026, 2, 520)
    if tail:
        def hairs():
            for x, long in ((-.07, .85), (0, 1), (.08, .9)):
                tube(mane, [turn((0, -.6, 1.3)), (x, -.8, 1.34), (x * 1.7, -.88, 1.05), (x * 1.5, -.86, 1.22 - .72 * long)], [.07, .11, .11, .012], 8, 4)
        clay(mane, hairs, .026, 2, 260)
    return turn


def bridle(turn, slot, gem=None):
    """Straps around the head and a ring at the mouth."""
    for a, b, r in (((0, .72, 2.06), (0, .86, 1.94), .158), ((0, .42, 2.1), (0, .5, 2.02), .222)):
        aim(ring(slot, (0, 0, 0), r, .022), turn(a), np.subtract(turn(b), turn(a)))
    for x in (-1, 1):
        detail(tube(slot, [turn(p) for p in ((x * .155, .78, 2.04), (x * .19, .62, 2.08), (x * .2, .46, 2.16))], [.018] * 3, sides=6))
        ball(slot, turn((x * .155, .8, 1.98)), .04, segments=8)
        tube(slot, [turn(p) for p in ((x * .16, .8, 1.96), (x * .26, .5, 1.72), (x * .24, .1, 1.62))], [.016] * 3, 5, 3)
    if gem:
        ball(gem, turn((0, .58, 2.38)), .05, segments=8)


def feather(slot, points, wide, rib="ink", thick=.05):
    """One large feather along [points]."""
    from organic import loft
    n = len(points)
    sizes = [(wide * (.45 + .55 * math.sin(math.pi * (.25 + .6 * i / (n - 1)))), thick) for i in range(n)]
    sizes[-1] = (wide * .15, thick * .4)
    return loft(slot, points, sizes, 6, 2)
