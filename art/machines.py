"""Wheels, tracks and wings that the mechs and the toy soldiers share."""

import math

import numpy as np

from figures import ball, box, lathe, plate, ring, rod, tube
from organic import detail, loft
from people import aim


def wheel(at, r, wide, tyre="tyre", rim="alloy", hub="trim", spokes=5, treads=18):
    """A wheel that turns around the x axis."""
    x, y, z = at
    profile = [(r * .62, -wide / 2), (r * .93, -wide / 2), (r, -wide * .3), (r, wide * .3), (r * .93, wide / 2), (r * .62, wide / 2)]
    aim(lathe(tyre, profile, segments=22), at, (1, 0, 0))
    rod(rim, (x - wide * .38, y, z), (x + wide * .38, y, z), r * .66, sides=16)
    rod(hub, (x - wide * .52, y, z), (x + wide * .52, y, z), r * .26, sides=10)
    for i in range(treads):
        a = math.tau * i / treads
        detail(box("ink", (x, y + r * math.cos(a), z + r * math.sin(a)), (wide * .9, r * .06, r * .06), (math.degrees(a), 0, 0), 0))
    for way in (-1, 1):
        for i in range(spokes):
            a = math.tau * i / spokes + .3
            c, s = math.cos(a), math.sin(a)
            detail(tube(hub, [(x + way * wide * .4, y + r * q * c, z + r * q * s) for q in (.2, .6)], [r * .06] * 2, sides=5))
            detail(ball("ink", (x + way * wide * .4, y + r * .45 * math.cos(a + .6), z + r * .45 * math.sin(a + .6)), r * .09, segments=6))
        detail(aim(ring(hub, (0, 0, 0), r * .64, r * .035), (x + way * wide * .42, y, z), (1, 0, 0)))


def wire_wheel(at, r, tyre="tyre", rim="alloy", wide=.09, spokes=10):
    """A thin wheel with spokes that you can see through."""
    x, y, z = at
    aim(ring(tyre, (0, 0, 0), r - wide / 2, wide / 2), at, (1, 0, 0))
    rod(rim, (x - wide, y, z), (x + wide, y, z), r * .2, sides=10)
    for i in range(spokes // 2):
        a = math.pi * i / (spokes // 2)
        c, s = (r - wide / 2) * math.cos(a), (r - wide / 2) * math.sin(a)
        rod(rim, (x, y - c, z - s), (x, y + c, z + s), .02, sides=5)


def track(outline, x, wide, slot="tyre", shoe="ink", gap=.13):
    """A caterpillar track around an outline of (y, z)."""
    plate(slot, outline, wide, x, .03)
    line = [*outline, outline[0]]
    for (y0, z0), (y1, z1) in zip(line, line[1:]):
        long = math.hypot(y1 - y0, z1 - z0)
        turn = math.degrees(math.atan2(z1 - z0, y1 - y0))
        for i in range(max(1, round(long / gap))):
            t = (i + .5) / max(1, round(long / gap))
            detail(box(shoe, (x, y0 + (y1 - y0) * t, z0 + (z1 - z0) * t), (wide * 1.02, .035, .03), (turn, 0, 0), 0))


def wing(slot, at, span, chord, thick=.035, rise=0.0, sweep=0.0, tip=.75, trim=None, ribs=0, sides=(-1, 1)):
    """A wing to both sides, or to one of them."""
    x0, y0, z0 = at
    for way in sides:
        steps = (0, .3, .6, .85, .97, 1)
        points = [(x0 + way * span * t, y0 - sweep * t, z0 + rise * t) for t in steps]
        width = [chord * (1 - (1 - tip) * t) * q for t, q in zip(steps, (1, 1, 1, .95, .66, .18))]
        loft(slot, points, [(w, thick * (1 - .4 * t)) for w, t in zip(width, steps)], 10, 1)
        for i in range(ribs):
            t = (i + .7) / (ribs + .4)
            w = chord * (1 - (1 - tip) * t) * .93
            p = np.array((x0 + way * span * t, y0 - sweep * t, z0 + rise * t))
            for side in (-1, 1):
                h = side * thick * (1 - .4 * t)
                detail(tube("ink", [tuple(p + (0, -w, 0)), tuple(p + (0, 0, h)), tuple(p + (0, w, 0))], [.007] * 3, sides=5))
        if trim:
            for t in (.72, .84):
                w = chord * (1 - (1 - tip) * t) * .99
                p = np.array((x0 + way * span * t, y0 - sweep * t, z0 + rise * t))
                h = thick * (1 - .4 * t) + .003
                for side in (-1, 1):
                    detail(tube(trim, [tuple(p + (0, -w * .96, 0)), tuple(p + (0, -w * .5, side * h * .86)), tuple(p + (0, 0, side * h)), tuple(p + (0, w * .5, side * h * .86)), tuple(p + (0, w * .96, 0))], [.03] * 5, sides=6))
