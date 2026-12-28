"""The imperial court of China: silk with folds, jade, lacquer and gold.

All figures look along +y and have an original design. Your own pieces are seen
from behind, so the backs have the best embroidery.
"""

import math

import numpy as np

from figures import ball, box, lathe, mesh_part, plate, ring, rod, tube
from organic import Robe, around, clay, cloud, curve, detail, loft, spiral, tilt

SLOTS = {
    "silk": {"white": "f7eedb", "black": "474456", "rough": .5, "metal": 0},
    "jade": {"white": "3f9b7c", "black": "b3342f", "rough": .3, "metal": 0},
    "coat": {"white": "c3dfca", "black": "8a2830", "rough": .42, "metal": 0},
    "gold": {"white": "e2ab47", "black": "c4cad4", "rough": .3, "metal": .35},
    "skin": {"white": "efc4a0", "black": "d9a27c", "rough": .55, "metal": 0},
    "ink": {"white": "3d302c", "black": "221f29", "rough": .4, "metal": 0},
    "beard": {"white": "e9e4da", "black": "8d8a94", "rough": .6, "metal": 0},
    "glow": {"white": "7dffd0", "black": "ff7a3c", "rough": .3, "metal": 0, "glow": 1},
}
WORN = {"white": "fffaf0", "black": "a7a6ba"}
SIZES = {"pawn": .9}


def plinth():
    """A drum of lacquer between two rims, with petals of a lotus."""
    lathe("silk", [(.93, 0), (.98, .05), (.98, .1), (.9, .16), (.88, .16)], segments=32)
    lathe("jade", [(.89, .14), (.93, .2), (.9, .29), (.84, .29)], segments=32)
    lathe("gold", [(.86, .27), (.88, .32), (.84, .37), (.78, .37)], segments=32)
    lathe("silk", [(.79, .35), (.79, .4), (.74, .42), (.01, .42)], segments=32)
    for x, y, a in around(20, 1):
        c, s = math.cos(a), math.sin(a)
        petal = [(.935, .165, -.1), (.955, .22, -.075), (.925, .275, 0), (.955, .22, .075), (.935, .165, .1)]
        detail(tube("gold", [(r * c - w * s, r * s + w * c, z) for r, z, w in petal], [.014] * 5, sides=5, steps=2))
    for x, y, a in around(24, .98, .13):
        detail(ball("gold", (x, y, .075), .024, segments=6))
    detail(ring("gold", (0, 0, .42), .69, .014))
    for x, y, a in around(8, .58):
        for line in cloud(1):
            detail(tube("gold", [(x + .085 * (u * math.cos(a) - v * math.sin(a)), y + .085 * (u * math.sin(a) + v * math.cos(a)), .42) for u, v in line],
                        [.01] * len(line), sides=5, steps=2))


def face(z, r=.25, faces=420, stern=False):
    """A calm face: closed lips, narrow eyes and a small nose."""
    def head():
        ball("skin", (0, 0, z), r, (.93, .96, 1.06))
        ball("skin", (0, r * .28, z - r * .5), r * .62, (1, 1, .9))
        ball("skin", (0, r * .95, z - r * .12), r * .13, (.9, 1, 1.3), 10)
        for x in (-1, 1):
            ball("skin", (x * r * .9, 0, z - r * .05), r * .2, (.5, .8, 1.3), 10)
            ball("skin", (x * r * .45, r * .62, z - r * .25), r * .3, segments=10)
    clay("skin", head, .022, 4, faces)
    for x in (-1, 1):
        eye = [(x * r * .16, r * .95, z + r * .06), (x * r * .38, r * .93, z + r * .13), (x * r * .62, r * .76, z + r * .12)]
        detail(tube("ink", eye, [r * .045, r * .075, r * .03], sides=6))
        lift = -.05 if stern else .06
        brow = [(x * r * .14, r * .95, z + r * (.3 + lift)), (x * r * .42, r * .9, z + r * .42), (x * r * .68, r * .72, z + r * .36)]
        detail(tube("ink", brow, [r * .05, r * .06, r * .025], sides=6))
    lip = [(-r * .2, r * .89, z - r * .48), (0, r * .95, z - r * .5), (r * .2, r * .89, z - r * .48)]
    detail(tube("jade", lip, [r * .03, r * .065, r * .03], sides=6))


def hand(at, r=.09, lean=0):
    x, y, z = at
    def fingers():
        ball("skin", at, r, (1, 1.15, .9), 10)
        for i in (-1, 0, 1):
            tube("skin", [(x + i * r * .55, y, z + r * .2), (x + i * r * .5 + lean * r, y + r * 1.1, z), (x + i * r * .45 + lean * r, y + r * .9, z - r * .8)],
                 [r * .36, r * .34, r * .28], sides=6, steps=2)
    clay("skin", fingers, .02, 2, 90)


def sleeve(way, shoulder, elbow, wrist, wide=.24, high=.32, slot="silk"):
    """A wide sleeve whose mouth hangs down below the hand."""
    s, e, w = ((way * x, y, z) for x, y, z in (shoulder, elbow, wrist))
    mouth = (w[0], w[1], w[2] - high * .45)
    middle = tuple((a + b) / 2 for a, b in zip(e, mouth))
    loft(slot, [s, e, middle, mouth], [(.12, .13), (.16, .19), (wide * .72, high * .72), (wide * .8, high)], 10, 3, 5, .07)
    # The cuff, and the dark inside.
    ahead = np.array(mouth) - np.array(middle)
    ahead /= np.linalg.norm(ahead)
    end = [tuple(np.array(mouth) + ahead * d) for d in (-.07, 0, .035)]
    loft("jade", end, [(wide * .84, high * 1.03), (wide * .88, high * 1.07), (wide * .86, high * 1.05)], 10, 1)
    loft("ink", [tuple(np.array(mouth) + ahead * d) for d in (.0, .045)], [(wide * .72, high * .9), (wide * .7, high * .88)], 10, 1)
    for t in np.linspace(0, math.tau, 12, endpoint=False):
        side = np.cross(ahead, (0, 0, 1))
        side /= np.linalg.norm(side)
        up = np.cross(side, ahead)
        spot = np.array(mouth) - ahead * .02 + side * wide * .9 * math.cos(t) + up * high * 1.09 * math.sin(t)
        detail(ball("gold", tuple(spot), .022, segments=6))


def collar(robe, top, low, slot="jade"):
    """Two edges of the coat that cross in front."""
    for way, lift in ((1, .03), (-1, .045)):
        line = [robe.at(270, top, .0), robe.at(270 + way * 70, top - .02, .0), robe.at(90 - way * 40, top - .06, lift),
                robe.at(90 + way * 12, (top + low) / 2, lift), robe.at(90 + way * 42, low, lift)]
        tube(slot, line, [.05, .055, .055, .05, .05], sides=6, steps=3)
        detail(tube("gold", [tuple(np.array(p) + (0, .035, .025)) for p in line[2:]], [.013] * 3, sides=5))


def sash(robe, z, height=.16, ends=True):
    robe.band("jade", z, height, .025, 20)
    for d in (-1, 1):
        detail(tube("gold", [robe.at(a, z + d * height * .5, .045) for a in range(0, 361, 15)], [.015] * 25, sides=5, steps=1))
    for a in range(0, 360, 30):
        detail(box("gold", robe.at(a, z, .05), (.05, .05, .05), (45, 0, a), .01))
    if ends:
        for way, long in ((-1, .72), (1, .6)):
            line = [robe.at(90 + way * 5, z, .04), robe.at(90 + way * 8, z - long * .5, .035), robe.at(90 + way * 12, z - long, .05)]
            loft("jade", line, [(.05, .025), (.075, .025), (.09, .025)], 6, 2)
            detail(tube("gold", [robe.at(90 + way * 6 + d, z - long * .93, .075) for d in (2, 6, 10)], [.014] * 3, sides=5))


def dragon(robe, angle, z, size, r=.034, lift=.09):
    """A dragon that turns around a pearl."""
    body = [(math.cos(a) * q, math.sin(a) * q) for a, q in zip(np.linspace(-.6, 2.05 * math.pi, 22), np.linspace(1.0, .42, 22))]
    # It sways while it turns.
    body = [(u * (1 + .1 * math.sin(i * 1.7)), v * (1 + .1 * math.sin(i * 1.7))) for i, (u, v) in enumerate(body)]
    robe.sewn("gold", body, angle, z, size, r, lift)
    u, v = body[-1]
    for line in ([(u, v), (u + .2, v + .14), (u + .32, v - .02)], [(u, v), (u + .04, v + .3)], [(u + .1, v + .1), (u - .12, v + .32)]):
        robe.sewn("gold", line, angle, z, size, r * .8, lift)
    for i in (3, 7, 12, 16):
        (u, v), (p, q) = body[i], body[i + 1]
        du, dv = q - v, u - p
        for turn in (-.6, 0, .6):
            robe.sewn("gold", [(u, v), (u + (du + turn * dv) * 1.1, v + (dv - turn * du) * 1.1)], angle, z, size, r * .55, lift)
    x, y, zz = robe.at(angle, z, lift)
    detail(ball("glow", (x, y, zz), size * .17, segments=10))


def pawn():
    """A guard in scale armour, with a tassel on his helmet and a spear."""
    robe = Robe([(.42, .56, .52, 0), (.62, .52, .48, 0), (.92, .36, .32, 0), (1.08, .31, .28, 0), (1.3, .4, .32, 0), (1.46, .36, .27, 0), (1.58, .15, .15, 0)])
    robe.cloth("silk", .42, 1.58, 8, .05, around=20, rows=7)
    skirt = robe.cloth("coat", .6, 1.06, deep=0, lift=.055, thick=.03, around=20, rows=3, hem=lambda a: .05 * math.cos(math.radians(a * 4)))
    vest = robe.cloth("coat", 1.12, 1.47, deep=0, lift=.035, thick=.03, around=18, rows=3)
    # Scales, each row half a step further.
    for i, z in enumerate((.7, .8, .9, 1.0, 1.18, 1.27, 1.36)):
        count = 14
        for k in range(count):
            a = 360 * (k + i % 2 / 2) / count
            lift = .09 if z < 1.1 else .07
            detail(tube("gold", [robe.at(a - 11, z + .05, lift), robe.at(a - 7, z - .02, lift + .008), robe.at(a, z - .045, lift + .012), robe.at(a + 7, z - .02, lift + .008), robe.at(a + 11, z + .05, lift)],
                        [.013] * 5, sides=5, steps=2))
    robe.band("gold", 1.09, .1, .05, 18)
    for y in (.33, -.33):
        rod("gold", (0, y, 1.32), (0, y + math.copysign(.055, y), 1.32), .11, .09, 14)
    for x in (-1, 1):
        shoulder = lathe("jade", [(.2, -.05), (.21, 0), (.16, .12), (.01, .17)], segments=14)
        shoulder.location = (x * .36, 0, 1.42)
        tilt(shoulder, (x * .36, 0, 1.42), (0, x * 32, 0))
        detail(tilt(ring("gold", (x * .36, 0, 1.42), .205, .018), (x * .36, 0, 1.42), (0, x * 32, 0)))
    tube("silk", [(-.38, 0, 1.4), (-.48, .1, 1.18), (-.26, .34, 1.1)], [.1, .1, .08], 8, 3)
    tube("silk", [(.38, 0, 1.4), (.5, .1, 1.2), (.44, .36, 1.16)], [.1, .1, .08], 8, 3)
    hand((-.2, .37, 1.1), .08)
    hand((.44, .41, 1.16), .085)
    face(1.8, .245, 340)
    lathe("jade", [(.275, 1.78), (.3, 1.84), (.285, 2.0), (.18, 2.16), (.05, 2.22), (.01, 2.22)], segments=18)
    lathe("gold", [(.29, 1.84), (.35, 1.83), (.35, 1.88), (.29, 1.93)], segments=18)
    # The flaps over the ears and the neck leave the face free.
    neck = Robe([(1.56, .33, .33, 0), (1.72, .29, .29, 0), (1.88, .28, .28, 0)])
    neck.cloth("coat", 1.58, 1.86, deep=0, start=142, end=398, thick=.03, around=12, rows=2)
    for z in (1.63, 1.71, 1.79):
        detail(tube("gold", [neck.at(a, z, .04) for a in range(146, 396, 16)], [.012] * 16, sides=5, steps=1))
    for x, y, a in around(6, 1, math.pi / 6):
        detail(tube("gold", [(.29 * x, .29 * y, 1.95), (.19 * x, .19 * y, 2.165), (.05 * x, .05 * y, 2.23)], [.016] * 3, sides=5))
    rod("gold", (0, 0, 2.2), (0, 0, 2.34), .045, .03, 8)
    # The tassel falls backwards.
    clay("jade", lambda: [tube("jade", [(0, 0, 2.34), (.5 * d, -.1, 2.4), (d, -.26, 2.2)], [.05, .075, .02], 6, 3) for d in (-.13, -.04, .05, .14)], .022, 2, 130)
    rod("ink", (.47, .47, .42), (.47, .47, 2.12), .032, sides=7)
    plate("gold", [(.4, 2.12), (.54, 2.12), (.56, 2.24), (.47, 2.5), (.38, 2.24)], .05, .47, .015)
    ball("jade", (.47, .47, 2.08), .07, (1, 1, .9), 8)


def roof(z, half, rise, up, top=.02, count=9):
    """Four curved sides of tiles, whose corners point to the sky."""
    import figures
    n, m = (24, 16) if figures.fine else (8, 5)

    def spot(side, u, t, lift=0.0):
        # u goes along the eaves from -1 to 1, t from the eaves to the top.
        r = half * (1 - t) + top * t
        curl = up * abs(u) ** 3 * (1 - t) ** 2
        out = r * (1 + .09 * abs(u) ** 3 * (1 - t))
        height = z + rise * t ** 1.7 + curl + lift
        c, s = ((0, 1), (-1, 0), (0, -1), (1, 0))[side]
        x, y = u * out, out
        return (x * s + y * c, -x * c + y * s, height)

    for side in range(4):
        verts = [spot(side, 2 * k / n - 1, i / m) for i in range(m + 1) for k in range(n + 1)]
        faces = [(i * (n + 1) + k, (i + 1) * (n + 1) + k, (i + 1) * (n + 1) + k + 1, i * (n + 1) + k + 1) for i in range(m) for k in range(n)]
        part = mesh_part("jade", verts, faces)
        solid = part.modifiers.new("solid", "SOLIDIFY")
        solid.thickness, solid.offset = .06, -1 if side >= 0 else 1
        for k in range(count):
            u = -1 + (2 * k + 1) / count
            detail(tube("jade", [spot(side, u, t, .012) for t in np.linspace(0, .97, 7)], [.026] * 7, sides=6, steps=2))
            detail(ball("gold", spot(side, u, 0, -.02), .034, segments=8))
        edge = [spot(side, 1, t, .015) for t in np.linspace(0, 1, 6)]
        x, y, h = edge[0]
        tube("gold", [(x * 1.07, y * 1.07, h + up * .55), *edge], [.02, .045, .045, .042, .04, .04, .04], sides=6, steps=2)
        detail(tube("gold", [spot(side, u, 0, -.045) for u in np.linspace(-1, 1, 9)], [.018] * 9, sides=5, steps=2))


def rook():
    """A gate of the long wall: battlements around a pavilion."""
    def square(slot, rows, bevel=.03):
        verts = [(x * h, y * h, z) for h, z in rows for x, y in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        faces = [(3, 2, 1, 0), tuple(range(len(verts) - 4, len(verts)))]
        faces += [(i * 4 + k, i * 4 + (k + 1) % 4, i * 4 + 4 + (k + 1) % 4, i * 4 + 4 + k) for i in range(len(rows) - 1) for k in range(4)]
        part = mesh_part(slot, verts, faces)
        soft = part.modifiers.new("bevel", "BEVEL")
        soft.width, soft.segments = bevel, 1
        return part

    square("silk", [(.64, .4), (.62, .56), (.55, 1.2)])
    square("jade", [(.665, .4), (.665, .52), (.64, .54)], .015)
    square("gold", [(.6, 1.18), (.66, 1.23), (.66, 1.29), (.6, 1.29)], .015)
    square("silk", [(.63, 1.27), (.64, 1.4), (.5, 1.4)], .02)
    for turn in range(4):
        c, s = ((1, 0), (0, 1), (-1, 0), (0, -1))[turn]
        place = lambda x, y, z: (x * c - y * s, x * s + y * c, z)
        angle = 90 * turn
        for x in (-.52, -.175, .175, .52):
            box("silk", place(x, .585, 1.47), (.21, .13, .22), (0, 0, angle), .025)
            detail(box("gold", place(x, .652, 1.49), (.08, .015, .1), (0, 0, angle), .01))
        # Rows of large bricks, and a gate with studs.
        for i, z in enumerate(np.arange(.66, 1.16, .12)):
            wide = .62 - (z - .56) * .11
            detail(box("ink", place(0, wide + .002, z), (wide * 2, .014, .014), (0, 0, angle), 0))
            for x in np.arange(-.48 + (i % 2) * .12, .55, .24):
                if abs(x) < wide - .04:
                    detail(box("ink", place(x, wide - .004, z + .06), (.014, .014, .11), (0, 0, angle), 0))
        if turn % 2 == 0:
            tilt(plate("gold", [(-.25, .42), (.25, .42), (.25, .82), (.17, .96), (0, 1.02), (-.17, .96), (-.25, .82)], .1, 0, .015), (0, 0, 0), (0, 0, 90)).matrix_basis.translation = place(0, .6, 0)
            tilt(plate("jade", [(-.18, .42), (.18, .42), (.18, .8), (.12, .9), (0, .95), (-.12, .9), (-.18, .8)], .12, 0, .01), (0, 0, 0), (0, 0, 90)).matrix_basis.translation = place(0, .612, 0)
            detail(box("ink", place(0, .675, .67), (.014, .014, .5), (0, 0, angle), 0))
            for x in (-.12, -.06, .06, .12):
                for z in (.52, .62, .72, .82):
                    detail(ball("gold", place(x, .675, z), .02, segments=6))
        else:
            for x in (-.26, .26):
                box("ink", place(x, .585, .9), (.17, .05, .24), (0, 0, angle), .01)
                for d in (-.045, 0, .045):
                    detail(box("gold", place(x + d, .612, .9), (.016, .016, .24), (0, 0, angle), 0))
    # The pavilion.
    square("jade", [(.36, 1.38), (.36, 1.74)], .01)
    for turn in range(4):
        c, s = ((1, 0), (0, 1), (-1, 0), (0, -1))[turn]
        place = lambda x, y, z: (x * c - y * s, x * s + y * c, z)
        rod("gold", place(.38, .38, 1.38), place(.38, .38, 1.74), .055, sides=8)
        box("glow", place(0, .355, 1.56), (.3, .03, .2), (0, 0, 90 * turn), .01)
        for x in (-.09, 0, .09):
            detail(box("ink", place(x, .375, 1.56), (.02, .02, .22), (0, 0, 90 * turn), 0))
        detail(box("ink", place(0, .375, 1.56), (.32, .02, .02), (0, 0, 90 * turn), 0))
    roof(1.72, .62, .42, .14)
    lathe("gold", [(.09, 2.08), (.12, 2.14), (.06, 2.2), (.1, 2.27), (.07, 2.35), (.01, 2.42)], segments=12)


def knight():
    """A dragon horse that trots over clouds, with a pearl under its hoof."""
    def body():
        tube("silk", [(0, -.52, 1.2), (0, -.4, 1.27), (0, -.05, 1.2), (0, .3, 1.27), (0, .44, 1.3)], [.2, .33, .29, .35, .22], 16, 4)
        tube("silk", [(0, .3, 1.36), (0, .46, 1.68), (0, .42, 2.0), (0, .4, 2.2)], [.31, .23, .18, .16], 14, 4)
        # The head looks down, with round cheeks and a soft nose.
        tube("silk", [(0, .36, 2.24), (0, .56, 2.2), (0, .8, 2.0), (0, .95, 1.88)], [.18, .195, .135, .13], 14, 4)
        ball("silk", (0, .52, 2.12), .175, (1, 1, 1.05))
        for x in (-1, 1):
            ball("silk", (x * .13, -.34, 1.2), .29, (.8, 1, 1.1))
            ball("silk", (x * .15, .3, 1.2), .25, (.8, 1, 1.15))
            tube("silk", [(x * .2, -.4, 1.1), (x * .24, -.28, .86), (x * .24, -.46, .66), (x * .24, -.44, .5)], [.2, .115, .075, .09], 10, 4)
            tube("silk", [(x * .1, .42, 2.36), (x * .13, .4, 2.5), (x * .14, .43, 2.62)], [.06, .055, .012], 8, 2)
        tube("silk", [(-.2, .36, 1.12), (-.22, .42, .84), (-.22, .4, .66), (-.22, .42, .5)], [.17, .1, .072, .09], 10, 4)
        tube("silk", [(.2, .4, 1.16), (.23, .74, 1.14), (.23, .74, .94), (.23, .68, .82)], [.17, .1, .07, .08], 10, 4)
    clay("silk", body, .03, 5, 1900)
    for x, y, z, lean in ((-.24, -.43, .48, 0), (.24, -.43, .48, 0), (-.22, .43, .48, 0), (.23, .66, .77, 25)):
        tilt(lathe("gold", [(.115, -.07), (.12, -.03), (.09, .07), (.01, .07)], (x, y, z), 12), (x, y, z), (lean, 0, 0))
    # Scales like those of a dragon on the shoulders, the haunches and the neck.
    for x in (-1, 1):
        for y, z, size in ((-.36, 1.24, .28), (.32, 1.24, .27)):
            for i in range(4):
                for k in range(4):
                    dy, dz = (i - 1.5) * .11 + (k % 2) * .055, (k - 1.5) * .1
                    if math.hypot(dy, dz) < .25:
                        out = .15 + .23 * math.sqrt(max(.05, 1 - (math.hypot(dy, dz) / .33) ** 2))
                        detail(tube("jade", [(x * (out + .0), y + dy - .05, z + dz + .03), (x * (out + .02), y + dy, z + dz - .04), (x * out, y + dy + .05, z + dz + .03)], [.013] * 3, sides=5))
        # The eye with a gold brow, the nose and the mouth.
        detail(ball("ink", (x * .175, .62, 2.17), .045, (.6, 1.2, .8), 10))
        tube("gold", [(x * .13, .72, 2.16), (x * .185, .62, 2.25), (x * .15, .46, 2.3)], [.02, .035, .015], 6, 2)
        detail(ball("ink", (x * .085, 1.03, 1.93), .03, segments=8))
        detail(tube("ink", [(x * .06, 1.07, 1.83), (x * .125, .92, 1.85), (x * .15, .78, 1.93)], [.012, .014, .01], sides=5))
        tube("gold", [(x * .1, 1.0, 1.9), (x * .24, 1.06, 1.8), (x * .27, .96, 1.62)], [.025, .022, .008], 5, 3)
        # Small antlers, like those of a dragon.
        tube("gold", [(x * .07, .48, 2.36), (x * .12, .4, 2.56), (x * .22, .26, 2.76)], [.045, .036, .012], 7, 3)
        tube("gold", [(x * .11, .42, 2.52), (x * .2, .46, 2.62), (x * .22, .5, 2.72)], [.03, .026, .01], 6, 2)
    # A mane and a tail like flames.
    def flames():
        for y, z, long, turn in ((.3, 2.36, .3, .5), (.26, 2.18, .36, .25), (.24, 1.98, .38, .1), (.22, 1.78, .38, -.05), (.14, 1.58, .34, -.2)):
            for x in (-.05, .05):
                tube("jade", [(x, y + .06, z), (x * 1.6, y - long * .45, z + .06 + turn * .1), (x * 1.2, y - long, z + .16 + turn * .3)], [.11, .085, .012], 8, 3)
        tube("jade", [(0, .32, 2.42), (0, .3, 2.0), (0, .2, 1.56)], [.07, .09, .07], 8, 3)
    clay("jade", flames, .026, 2, 620)
    def tail():
        for x, long in ((-.08, .8), (0, 1), (.08, .86)):
            tube("jade", [(0, -.58, 1.3), (x, -.78, 1.42), (x * 2, -.9, 1.16), (x * 2.4, -.84 - .1 * long, 1.2 - .5 * long)], [.07, .11, .1, .012], 8, 4)
    clay("jade", tail, .026, 2, 300)
    # The saddle on a cloth.
    seat = Robe([(.9, .37, .3, -.04), (1.1, .37, .28, -.04), (1.35, .31, .25, -.04), (1.5, .1, .2, -.04)])
    for way in (0, 180):
        seat.cloth("jade", .98, 1.5, deep=0, start=way - 52, end=way + 52, thick=.03, around=6, rows=5)
        detail(tube("gold", [seat.at(way - 48, 1.44, .035), seat.at(way - 48, 1.03, .035), seat.at(way, 1.02, .035), seat.at(way + 48, 1.03, .035), seat.at(way + 48, 1.44, .035)], [.02] * 5, sides=5))
        seat.scroll("gold", way, 1.2, .11, .015)
    loft("gold", [(0, -.32, 1.6), (0, -.2, 1.53), (0, .02, 1.51), (0, .14, 1.6)], [(.17, .05), (.2, .06), (.19, .06), (.13, .05)], 10, 2)
    # The breast strap, with a bell.
    tube("gold", [(-.33, .1, 1.34), (-.3, .46, 1.3), (0, .66, 1.24), (.3, .46, 1.3), (.33, .1, 1.34)], [.03] * 5, 6, 3)
    ball("gold", (0, .69, 1.17), .085, segments=10)
    ring("gold", (0, .44, 1.78), .235, .03, (18, 0, 0))
    # Clouds around the feet.
    for x, y, way in ((-.42, .1, 0), (.42, -.12, 180), (0, -.62, 90)):
        def puff():
            for dx, dy, r in ((0, 0, .15), (.15, .06, .11), (-.15, -.05, .11), (.02, .1, .1)):
                c, s = math.cos(math.radians(way + 70)), math.sin(math.radians(way + 70))
                ball("silk", (x + dx * c - dy * s, y + dx * s + dy * c, .46), r, (1, 1, .85), 10)
        clay("silk", puff, .025, 2, 150)
    ball("glow", (.23, .67, .54), .125, segments=14)
    for x, y, a in around(4, .13, .4):
        tube("gold", [(.23 + x, .67 + y * .8, .44), (.23 + x * 1.15, .67 + y, .56), (.23 + x * .9, .67 + y * .7, .68)], [.03, .024, .006], 5, 2)


def bishop():
    """The minister: a tall split hat with wings, and a staff with a cloud."""
    robe = Robe([(.42, .6, .56, 0), (.6, .54, .5, 0), (1.0, .41, .37, 0), (1.4, .31, .27, 0), (1.62, .34, .27, 0), (1.86, .35, .25, 0), (1.98, .29, .21, 0), (2.08, .13, .13, 0)])
    robe.cloth("silk", .42, 2.08, 9, .05, around=22, rows=10)
    robe.band("jade", .5, .13, .012, 22)
    robe.waves("gold", .455, .085, 24, .015)
    robe.sewn("gold", [(u, 0) for u in np.linspace(0, 20.3, 40)], 90, .58, .17, .016, .03)
    sash(robe, 1.4)
    collar(robe, 2.02, 1.52)
    # A badge with a crane on his back.
    for u in (270,):
        tube("jade", [robe.at(u - 38, 1.76, .02), robe.at(u, 1.76, .02), robe.at(u + 38, 1.76, .02)], [.02] * 3, 5, 2)
        frame = [(-1, -1), (-1, 1), (1, 1), (1, -1), (-1, -1)]
        robe.sewn("jade", [(x * .9, y * .9) for x, y in frame], u, 1.72, .19, .022)
        robe.sewn("gold", [(x * 1.06, y * 1.06) for x, y in frame], u, 1.72, .19, .018)
        robe.sewn("gold", [(-.6, -.6), (-.1, -.1), (.05, .35), (.3, .6), (.6, .45)], u, 1.72, .19, .024)
        robe.sewn("gold", [(-.1, -.1), (-.6, .2), (-.65, .65)], u, 1.72, .19, .024)
        robe.sewn("gold", [(-.1, -.1), (.45, -.2), (.7, .1)], u, 1.72, .19, .024)
    for a in (225, 270, 315):
        robe.scroll("jade", a, .98 if a == 270 else .84, .13, .02, 1 if a < 270 else -1)
    for a in (40, 140):
        robe.scroll("jade", a, .86, .12, .02)
    sleeve(-1, (.3, 0, 1.88), (.44, .06, 1.6), (.3, .44, 1.52), .22, .33)
    sleeve(1, (.3, 0, 1.88), (.46, .06, 1.64), (.44, .42, 1.58), .2, .3)
    hand((-.24, .53, 1.56), .085)
    hand((.46, .52, 1.6), .09)
    # A scroll in the left hand.
    rod("beard", (-.44, .58, 1.62), (-.06, .6, 1.62), .075, sides=12)
    for x in (-.46, -.04):
        rod("gold", (x - .035, .59, 1.62), (x + .035, .59, 1.62), .05, sides=8)
    face(2.28, .235, 380)
    clay("beard", lambda: [tube("beard", [(x * .6, .19, 2.12), (x, .27, 1.94), (x * .6, .3, 1.7 + abs(x) * .9)], [.05, .055, .008], 7, 3) for x in (-.1, -.035, .035, .1)]
         + [tube("beard", [(w * .03, .235, 2.2), (w * .12, .22, 2.15), (w * .15, .2, 2.02)], [.028, .026, .006], 6, 2) for w in (-1, 1)], .018, 1, 260)
    # The hat has a low front and a high back in two halves.
    lathe("ink", [(.245, 2.34), (.262, 2.38), (.262, 2.56), (.2, 2.6), (.01, 2.6)], segments=18)
    lathe("gold", [(.262, 2.36), (.275, 2.38), (.275, 2.44), (.262, 2.46)], segments=18)
    ball("glow", (0, .265, 2.45), .045, segments=8)
    for way in (-1, 1):
        half = loft("ink", [(way * .1, -.05, 2.52), (way * .125, -.06, 2.76), (way * .105, -.02, 2.96), (way * .05, .04, 3.06)], [(.11, .17), (.115, .18), (.095, .14), (.02, .04)], 10, 3)
        detail(tube("gold", [(way * .1, -.24, 2.6), (way * .13, -.25, 2.78), (way * .1, -.17, 2.98), (way * .05, .03, 3.07)], [.018] * 4, sides=5))
        detail(tube("gold", [(way * .1, .13, 2.6), (way * .13, .13, 2.78), (way * .1, .12, 2.95)], [.018] * 3, sides=5))
        wing = loft("ink", [(way * .2, -.12, 2.5), (way * .42, -.15, 2.56), (way * .64, -.14, 2.52), (way * .76, -.12, 2.45)], [(.02, .05), (.025, .085), (.025, .105), (.02, .05)], 8, 3)
        detail(tube("gold", [(way * .24, -.12, 2.52), (way * .44, -.15, 2.56), (way * .7, -.13, 2.49)], [.035, .035, .03], sides=5))
    rod("ink", (.5, .58, .42), (.5, .58, 2.4), .036, sides=8)
    for z in (.8, 1.2, 2.0, 2.3):
        detail(ring("gold", (.5, .58, z), .04, .015))
    ring("gold", (.5, .58, 2.56), .15, .045, (90, 0, 0))
    for x, z, r in ((-.13, 2.68, .06), (.13, 2.68, .06), (0, 2.74, .07)):
        ball("gold", (.5 + x, .58, z), r, segments=8)
    ball("glow", (.5, .58, 2.56), .095, segments=12)


def queen():
    """The empress: a wide skirt with phoenix feathers and a crown like a tail."""
    robe = Robe([(.42, .8, .78, 0), (.56, .77, .74, 0), (.86, .62, .58, 0), (1.18, .4, .37, 0), (1.44, .225, .2, 0), (1.6, .27, .23, 0), (1.8, .32, .24, 0), (1.92, .28, .2, 0), (2.02, .1, .1, 0)])
    robe.cloth("silk", .42, 2.02, 11, .055, around=26, rows=11)
    robe.band("jade", .5, .14, .01, 26)
    robe.waves("gold", .45, .09, 30, .015)
    # An overskirt that opens in front.
    robe.cloth("coat", .78, 1.42, 7, .035, start=125, end=415, lift=.035, thick=.025, around=18, rows=5, hem=lambda a: .1 * math.cos(math.radians((a - 270) * 4)) - .12)
    edge = [robe.at(a, .78 + .1 * math.cos(math.radians((a - 270) * 4)) - .1, .075) for a in range(125, 416, 10)]
    detail(tube("gold", edge, [.022] * len(edge), sides=5, steps=1))
    # Feathers with an eye, as on the tail of a phoenix.
    for a in (150, 180, 210, 240, 270, 300, 330, 360, 390):
        for z, size in ((.94, .11), (1.2, .07)):
            robe.sewn("gold", [(0, -1), (-.55, 0), (0, 1), (.55, 0), (0, -1)], a, z, size, .017, .065)
            detail(ball("glow" if a == 270 else "silk", robe.at(a, z - size * .15, .065), size * .3, segments=8))
        robe.sewn("gold", [(0, 1.05), (0, 5)], a, .94, .1, .012, .062)
    sash(robe, 1.45, .14)
    collar(robe, 1.96, 1.56, "gold")
    sleeve(-1, (.27, 0, 1.84), (.44, .08, 1.62), (.27, .42, 1.6), .2, .3)
    sleeve(1, (.27, 0, 1.84), (.44, .08, 1.62), (.27, .42, 1.6), .2, .3)
    hand((-.15, .52, 1.64), .078, .3)
    hand((.15, .52, 1.64), .078, -.3)
    # A lotus with a pearl in her hands.
    for x, y, a in around(6, 1):
        tube("gold", [(.04 * x, .6 + .04 * y, 1.68), (.13 * x, .6 + .13 * y, 1.76), (.12 * x, .6 + .12 * y, 1.88)], [.045, .055, .01], 6, 2)
    ball("glow", (0, .6, 1.84), .09, segments=12)
    # A ribbon floats behind her back.
    for way in (-1, 1):
        loft("gold", [(0, -.36, 1.62), (way * .3, -.36, 1.72), (way * .52, -.12, 1.62), (way * .6, .06, 1.24), (way * .72, .16, .9), (way * .84, .1, .74)],
             [(.03, .08), (.03, .085), (.03, .08), (.03, .08), (.03, .085), (.02, .03)], 6, 3)
    face(2.24, .23, 380)
    # Her hair is up, in loops, and long behind.
    def hair():
        ball("ink", (0, -.045, 2.3), .25, (1, .95, 1))
        for x in (-1, 1):
            ball("ink", (x * .2, -.1, 2.42), .14, (1, 1, 1.1))
            tube("ink", [(x * .08, .17, 2.44), (x * .2, .1, 2.36), (x * .225, -.02, 2.2)], [.05, .06, .05], 8, 3)
        ball("ink", (0, -.1, 2.52), .17)
        tube("ink", [(0, -.2, 2.3), (0, -.27, 2.0), (0, -.29, 1.74)], [.15, .11, .03], 10, 3)
    clay("ink", hair, .024, 3, 420)
    for z in (1.95, 2.08, 2.2):
        for x in (-.05, .05):
            detail(tube("ink", [(x, -.39, z + .1), (x * .8, -.395, z - .1)], [.012] * 2, sides=5))
    ring("gold", (0, -.285, 1.95), .1, .03)
    # The crown.
    lathe("gold", [(.2, 2.5), (.25, 2.52), (.27, 2.6), (.2, 2.62), (.01, 2.62)], (0, -.04, 0), 18)
    for i in range(9):
        a = math.radians(90 + 21 * (i - 4))
        c, s = math.cos(a), math.sin(a)
        long = .66 + .06 * math.cos((i - 4) * .8)
        lean = .06
        spot = lambda d, w=0: (d * c - w * s, -.06 + lean * d * (s * .8 + .2) , 2.56 + d * s * .92 + w * c)
        slot = "gold" if i % 2 == 0 else "jade"
        loft(slot, [spot(.1), spot(long * .5), spot(long * .82), spot(long)], [(.035, .03), (.045, .03), (.085, .03), (.02, .02)], 6, 2)
        ball("glow" if i % 2 == 0 else "gold", spot(long * 1.02), .058, segments=8)
        detail(ball("jade" if i % 2 == 0 else "gold", tuple(np.array(spot(long * .8)) + (0, -.035, 0)), .045, segments=8))
        detail(ball("jade" if i % 2 == 0 else "gold", tuple(np.array(spot(long * .8)) + (0, .035, 0)), .045, segments=8))
    ball("glow", (0, .16, 2.62), .085, segments=10)
    for x in (-1, 1):
        # Strings of pearls beside her face.
        rod("gold", (x * .22, .02, 2.5), (x * .38, .04, 2.48), .025, sides=6)
        tube("gold", [(x * .37, .04, 2.48), (x * .38, .05, 2.3), (x * .37, .05, 2.12)], [.022, .03, .04], 6, 3)
        ball("jade", (x * .37, .05, 2.08), .05, segments=8)


def king():
    """The emperor: a wide dragon robe, a long beard, and the flat crown with
    strings of beads that only he may wear."""
    robe = Robe([(.42, .74, .66, 0), (.6, .7, .62, 0), (1.0, .58, .5, 0), (1.45, .47, .39, 0), (1.75, .5, .37, 0), (2.05, .56, .35, 0), (2.22, .46, .29, 0), (2.34, .17, .16, 0)])
    robe.cloth("silk", .42, 2.34, 10, .05, around=26, rows=11)
    robe.band("jade", .51, .16, .012, 26)
    robe.waves("gold", .46, .1, 26, .017)
    # A long coat over it, open in front.
    robe.cloth("coat", .74, 2.26, 8, .045, start=128, end=412, lift=.05, thick=.03, around=20, rows=9)
    for a in (128, 412):
        tube("gold", [robe.at(a, z, .07) for z in np.linspace(.76, 2.2, 6)], [.04] * 6, 6, 2)
    tube("gold", [robe.at(a, .77, .07) for a in np.linspace(128, 412, 15)], [.038] * 15, 6, 1)
    # The large dragon on his back, and clouds.
    dragon(robe, 270, 1.62, .33, .04)
    for way in (-1, 1):
        robe.scroll("gold", 270 + way * 52, 1.12, .13, .022, way, lift=.09)
        robe.scroll("gold", 270 + way * 100, 1.5, .11, .02, way, lift=.09)
        robe.scroll("gold", 270 + way * 95, .98, .13, .022, -way, lift=.09)
    robe.scroll("gold", 270, 1.0, .15, .024, lift=.09)
    sash(robe, 1.45, .2)
    rod("gold", (0, .42, 1.45), (0, .5, 1.45), .13, .11, 14)
    ball("glow", (0, .5, 1.45), .06, (1, .5, 1), 10)
    # A wide collar over the shoulders.
    lathe("gold", [(.6, 2.05), (.62, 2.08), (.6, 2.12), (.36, 2.3), (.18, 2.38), (.01, 2.38)], segments=24, stretch=(1, .68, 1))
    lathe("jade", [(.52, 2.17), (.38, 2.315), (.2, 2.405), (.01, 2.405)], segments=24, stretch=(1, .68, 1))
    for x, y, a in around(16, .57):
        detail(ball("jade", (x, y * .68, 2.14), .035, segments=8))
    for x, y, a in around(10, .36):
        for line in (spiral(1.2, 0, 1, (0, 0), .055),):
            detail(tube("gold", [(x + u * -math.sin(a) + v * math.cos(a), (y + u * math.cos(a) + v * math.sin(a)) * .68, 2.33 - v * .7) for u, v in line], [.012] * len(line), sides=5))
    for way in (-1, 1):
        sleeve(way, (.48, 0, 2.1), (.68, .08, 1.82), (.34, .52, 1.74), .25, .4, "coat")
        hand((way * .11, .66, 1.78), .1, -way * .3)
    # The tablet of jade in his hands.
    plate("gold", [(.68, 1.6), (.76, 1.6), (.8, 2.12), (.74, 2.16), (.68, 2.12)], .17, 0, .02)
    face(2.62, .27, 460, True)
    clay("ink", lambda: [tube("ink", [(x * .5, .22, 2.44), (x, .33, 2.24), (x * .5, .4, 1.96 + abs(x) * 1.1)], [.055, .062, .008], 7, 3) for x in (-.13, -.045, .045, .13)]
         + [tube("ink", [(w * .03, .27, 2.52), (w * .15, .25, 2.47), (w * .19, .22, 2.3)], [.032, .03, .006], 6, 2) for w in (-1, 1)]
         + [ball("ink", (0, -.05, 2.66), .27, (1, .93, 1))], .02, 1, 420)
    # The crown: a drum, a gold pin and the board, which is higher behind.
    lathe("gold", [(.285, 2.7), (.31, 2.73), (.31, 2.8), (.28, 2.82)], segments=20)
    lathe("jade", [(.28, 2.78), (.3, 3.0), (.26, 3.1), (.01, 3.1)], segments=20)
    for x, y, a in around(8, .29):
        detail(tube("gold", [(x, y, 2.82), (x * 1.04, y * 1.04, 3.0), (x * .92, y * .92, 3.1)], [.018] * 3, sides=5))
    rod("gold", (-.44, 0, 2.92), (.44, 0, 2.92), .035, sides=8)
    for x in (-.45, .45):
        ball("glow", (x, 0, 2.92), .065, segments=10)
    tip = lambda part: tilt(part, (0, 0, 3.15), (-5, 0, 0))
    tip(box("gold", (0, .02, 3.15), (.72, 1.12, .1), bevel=.025))
    tip(box("jade", (0, .02, 3.2), (.6, 1.0, .06), bevel=.015))
    for line in cloud(1):
        for y in (-.27, .31):
            detail(tip(tube("gold", [(u * .17, y + v * .17, 3.235) for u, v in line], [.02] * len(line), sides=5, steps=2)))
    lathe("gold", [(.17, 3.2), (.18, 3.26), (.1, 3.31), (.01, 3.31)], segments=14)
    ball("glow", (0, 0, 3.42), .14, segments=14)
    for x, y, a in around(4, .13, math.pi / 4):
        tube("gold", [(x, y, 3.28), (x * 1.25, y * 1.25, 3.42), (x * .5, y * .5, 3.62)], [.035, .032, .01], 6, 2)
    # Strings of beads in front and behind.
    for y, low in ((.55, 2.86), (-.51, 2.72)):
        for x in (-.29, -.145, 0, .145, .29):
            top = 3.13 + y * -.09
            rod("gold", (x, y, top), (x, y, low), .028, .034, 6)
            for z in np.arange(low + .02, top, .075):
                detail(ball("jade" if round(z * 100) % 2 else "gold", (x, y, z), .04, segments=8))
            ball("jade", (x, y, low - .02), .05, segments=6)
