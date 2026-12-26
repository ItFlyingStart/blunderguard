"""The shapes of the chess pieces, shared by the pictures and the 3D board."""

import math

import bpy
import numpy as np

# --- The knight's head: an outline, blown up like a balloon, then carved. ---

FRONT = [(-.62, -.05), (-.61, .1), (-.52, .3), (-.38, .52), (-.25, .76), (-.18, .97),
         (-.23, 1.09), (-.37, 1.09), (-.52, 1.01), (-.66, .92), (-.79, .90), (-.875, .98),
         (-.905, 1.12), (-.87, 1.25), (-.75, 1.43), (-.61, 1.63), (-.49, 1.83), (-.36, 1.97),
         (-.29, 2.08), (-.235, 2.28), (-.12, 2.13)]
BACK = [(.05, 2.05), (.27, 1.92), (.46, 1.70), (.60, 1.40), (.67, 1.05), (.69, .70),
        (.67, .35), (.65, .1), (.65, -.05)]


def spline(points, steps=14):
    p = [points[0], *points, points[-1]]
    result = []
    for a, b, c, d in zip(p, p[1:], p[2:], p[3:]):
        a, b, c, d = map(np.array, (a, b, c, d))
        for t in np.linspace(0, 1, steps, endpoint=False):
            result.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t**2
                                + (3 * b - a - 3 * c + d) * t**3))
    return np.array([*result, points[-1]])


outline = spline(FRONT + BACK)
mane = spline([(-.14, 2.12), *BACK])


def inside(x, y):
    result = np.zeros(x.shape, bool)
    for (x1, y1), (x2, y2) in zip(outline, np.roll(outline, -1, 0)):
        if y1 != y2:
            result ^= ((y1 > y) != (y2 > y)) & (x < (x2 - x1) * (y - y1) / (y2 - y1) + x1)
    return result


def balloon(step):
    """Height of a soap film over the outline: round, without creases."""
    height = None
    for s in (step * 8, step * 4, step * 2, step):
        xs, ys = np.arange(-1, .8, s), np.arange(-.1, 2.36, s)
        x, y = np.meshgrid(xs, ys)
        mask = inside(x, y)
        if height is None:
            height = np.zeros(x.shape)
        else:
            i = np.minimum(np.arange(len(ys)) // 2, height.shape[0] - 1)
            j = np.minimum(np.arange(len(xs)) // 2, height.shape[1] - 1)
            height = height[np.ix_(i, j)]
        for _ in range(900):
            mean = (np.roll(height, 1, 0) + np.roll(height, -1, 0)
                    + np.roll(height, 1, 1) + np.roll(height, -1, 1)) / 4
            height = np.where(mask, mean + s * s / 4, 0)
    return x, y, mask, np.sqrt(2 * height)


def near(x, y, line):
    """Distance to a line, and how far along it the nearest point is."""
    best, along, walked = np.full(x.shape, 9.0), np.zeros(x.shape), 0
    for a, b in zip(line, line[1:]):
        d = b - a
        length = math.hypot(*d) or 1e-9
        t = np.clip(((x - a[0]) * d[0] + (y - a[1]) * d[1]) / length**2, 0, 1)
        distance = np.hypot(x - a[0] - t * d[0], y - a[1] - t * d[1])
        closer = distance < best
        best = np.where(closer, distance, best)
        along = np.where(closer, walked + t * length, along)
        walked += length
    return best, along


def bump(distance, width):
    return np.exp(-((distance / width) ** 2))


def knight_head():
    step = .006
    x, y, mask, z = balloon(step)
    # Taper the rim, so that both halves meet in a curve and not a flat strip.
    z = z * .76 * np.clip(z / .22, 0, 1) ** .8
    detail = np.zeros(x.shape)
    # Mane: locks along the back, set off by a groove.
    d, along = near(x, y, mane)
    width = .23 * np.clip(along / .3, .35, 1)
    lock = np.abs(np.sin((along * 1.0 + d * .75) * math.pi / .15)) ** .6
    detail += np.where(d < width, .055 * lock - .012, 0) * np.clip((width - d) / .03, 0, 1)
    detail -= .035 * bump(d - width, .016)
    # Cheek, eye, nostril, mouth and the line under the ear.
    cheek = np.hypot(x + .31, (y - 1.36) * .92)
    detail += .035 * np.clip(1 - (cheek / .25) ** 4, 0, 1)
    detail -= .02 * bump(cheek - .26, .02) * (x > -.42)
    eye = np.hypot(x + .475, (y - 1.665) * 1.35)
    detail += -.04 * bump(eye - .075, .024) + .035 * bump(eye, .045)
    brow, _ = near(x, y, spline([(-.60, 1.70), (-.50, 1.79), (-.36, 1.76)]))
    detail += .03 * bump(brow, .025)
    detail -= .055 * bump(np.hypot(x + .815, (y - 1.13) * 1.3), .03)
    mouth, _ = near(x, y, spline([(-.92, 1.02), (-.80, 1.03), (-.68, 1.07)]))
    detail -= .05 * bump(mouth, .014)
    ear, _ = near(x, y, spline([(-.235, 2.2), (-.24, 2.1), (-.22, 2.02)]))
    detail -= .035 * bump(ear, .022)
    z = np.where(mask, np.maximum(z + detail * np.clip(z / .12, 0, 1), .004), 0)

    index = np.full(x.shape, -1)
    index[mask] = np.arange(mask.sum())
    n = mask.sum()
    front = np.stack([x[mask], -z[mask], y[mask]], 1)
    verts = np.concatenate([front, front * [1, -1, 1]])
    a, b, c, e = index[:-1, :-1], index[:-1, 1:], index[1:, 1:], index[1:, :-1]
    ok = (a >= 0) & (b >= 0) & (c >= 0) & (e >= 0)
    quads = np.stack([a[ok], b[ok], c[ok], e[ok]], 1)
    # Close the rim between both halves.
    edges = np.concatenate([quads[:, [i, (i + 1) % 4]] for i in range(4)])
    key = np.sort(edges, 1)
    _, first, count = np.unique(key, axis=0, return_index=True, return_counts=True)
    rim = edges[first[count == 1]]
    faces = [*quads.tolist(), *(quads[:, ::-1] + n).tolist(),
             *np.stack([rim[:, 1], rim[:, 0], rim[:, 0] + n, rim[:, 1] + n], 1).tolist()]
    mesh = bpy.data.meshes.new("head")
    mesh.from_pydata(verts.tolist(), [], faces)
    head = bpy.data.objects.new("head", mesh)
    bpy.context.collection.objects.link(head)
    remesh = head.modifiers.new("remesh", "REMESH")
    remesh.mode, remesh.voxel_size, remesh.use_smooth_shade = "VOXEL", .009, True
    smooth = head.modifiers.new("smooth", "SMOOTH")
    smooth.factor, smooth.iterations = .5, 9
    return head


def turned(name, profile, material, place=(0, 0, 0), size=1.0, segments=96, rounding=4):
    """A piece as made on a lathe; the profile is (radius, height)."""
    line = profile
    verts, faces = [], []
    for r, h in line:
        for k in range(segments):
            angle = 2 * math.pi * k / segments
            verts.append((r * math.cos(angle), r * math.sin(angle), h))
    for i in range(len(line) - 1):
        for k in range(segments):
            m = (k + 1) % segments
            faces.append((i * segments + k, i * segments + m, (i + 1) * segments + m, (i + 1) * segments + k))
    faces.append(tuple(range(segments))[::-1])
    faces.append(tuple(range((len(line) - 1) * segments, len(line) * segments)))
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(verts, [], faces)
    piece = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(piece)
    piece.location, piece.scale = place, (size,) * 3
    bevel = piece.modifiers.new("bevel", "BEVEL")
    bevel.width, bevel.segments, bevel.angle_limit = .025, rounding, math.radians(25)
    mesh.shade_smooth()
    if material:
        mesh.materials.append(material)
    return piece


def arc(radius, z, start=-90, end=90, n=12):
    return [(radius * math.cos(math.radians(a)), z + radius * math.sin(math.radians(a)))
            for a in np.linspace(start, end, n)]


FOOT = [(.98, 0), (1.0, .06), (1.0, .2), (.93, .27), (.84, .30), (.84, .38), (.78, .46), (.74, .5)]
PAWN = [*FOOT, (.5, .62), (.36, .95), (.30, 1.25), (.30, 1.32), (.48, 1.36), (.48, 1.43), (.28, 1.48), *arc(.40, 1.78, -50, 88)]
ROOK = [*FOOT, (.60, .62), (.52, 1.0), (.49, 1.45), (.64, 1.55), (.66, 1.62), (.66, 2.05), (.48, 2.05), (.48, 1.9), (.01, 1.9)]
BISHOP = [*FOOT, (.54, .66), (.36, 1.1), (.29, 1.6), (.29, 1.72), (.52, 1.77), (.52, 1.85), (.30, 1.92), (.36, 2.02), (.43, 2.16), (.43, 2.3), (.34, 2.52), (.20, 2.7), (.09, 2.78), *arc(.11, 2.88, -40, 88)]
QUEEN = [*FOOT, (.58, .7), (.40, 1.2), (.33, 1.75), (.33, 1.9), (.54, 1.95), (.54, 2.03), (.36, 2.1), (.40, 2.3), (.62, 2.75), (.50, 2.72), (.30, 2.86), (.12, 2.92), *arc(.15, 3.04, -40, 88)]
KING = [*FOOT, (.58, .7), (.42, 1.2), (.35, 1.8), (.35, 1.95), (.56, 2.0), (.56, 2.08), (.38, 2.14), (.42, 2.3), (.56, 2.72), (.44, 2.82), (.12, 2.95), (.12, 3.05), (.05, 3.2), (.05, 3.4), (.01, 3.41)]
