"""Soft shapes for sculpted people and animals: cloth, clay and embroidery."""

import math

import bpy
import numpy as np
from mathutils import Matrix, Vector

import figures
from figures import mesh_part, tube


def detail(part):
    """Only for the pictures of the surface; see sculpt.py."""
    part["detail"] = True
    return part


def curve(points, steps):
    """A smooth line through [points], of any number of columns."""
    p = np.array([points[0], *points, points[-1]], float)
    line = []
    for i in range(1, len(p) - 2):
        a, b, c, d = p[i - 1:i + 3]
        for t in np.linspace(0, 1, steps, endpoint=False):
            line.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t**2 + (3 * b - a - 3 * c + d) * t**3))
    return np.array([*line, p[-2]])


def clay(slot, make, voxel=.03, smooth=6, faces=700):
    """Melts the parts that [make] adds together into one soft shape."""
    before = len(figures.parts)
    make()
    mine = figures.parts[before:]
    del figures.parts[before:]
    bpy.ops.object.select_all(action="DESELECT")
    for part in mine:
        part.select_set(True)
    bpy.context.view_layer.objects.active = mine[0]
    bpy.ops.object.convert(target="MESH")
    bpy.ops.object.join()
    part = bpy.context.object
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    melt = part.modifiers.new("melt", "REMESH")
    melt.mode, melt.voxel_size, melt.use_smooth_shade = "VOXEL", voxel, True
    soft = part.modifiers.new("soft", "SMOOTH")
    soft.factor, soft.iterations = .5, smooth
    bpy.ops.object.convert(target="MESH")
    if not figures.fine:
        part.data.calc_loop_triangles()
        less = part.modifiers.new("less", "DECIMATE")
        less.ratio = min(1, faces / len(part.data.loop_triangles))
        bpy.ops.object.convert(target="MESH")
    return figures.add(slot, part)


class Robe:
    """Cloth around a body. Each row is (z, half width, half depth, y)."""

    def __init__(self, rows):
        self.rows = curve(rows, 12)

    def at(self, angle, z, lift=0.0):
        """A place on the cloth. The angle is 90 in front and 270 behind."""
        rx, ry, y = (np.interp(z, self.rows[:, 0], self.rows[:, i]) for i in (1, 2, 3))
        a = math.radians(angle)
        return ((rx + lift) * math.cos(a), y + (ry + lift) * math.sin(a), z)

    def cloth(self, slot, low, high, folds=9, deep=.05, start=0, end=360, lift=0.0, thick=0.0, around=26, rows=9, hem=None):
        """The cloth between two heights. Folds are deepest at the bottom."""
        full = end - start >= 360
        n, m = (around * 7, rows * 5) if figures.fine else (around, rows)
        verts, faces = [], []
        for i in range(m + 1):
            t = i / m
            for k in range(n if full else n + 1):
                angle = start + (end - start) * k / n
                a = math.radians(angle)
                bottom = low + (hem(angle) if hem else 0)
                wave = .62 * math.sin(folds * a + .8 * math.sin(2 * a)) + .38 * math.sin((folds * 2 - 3) * a + 1.3)
                fold = deep * wave * (1 - t) ** 1.3 if figures.fine else 0
                verts.append(self.at(angle, bottom + (high - bottom) * t, lift + fold))
        row = n if full else n + 1
        for i in range(m):
            for k in range(n):
                q = (k + 1) % row
                faces.append((i * row + k, i * row + q, (i + 1) * row + q, (i + 1) * row + k))
        part = mesh_part(slot, verts, faces)
        if thick:
            solid = part.modifiers.new("solid", "SOLIDIFY")
            solid.thickness, solid.offset = thick, 1
        return part

    def band(self, slot, z, height, lift=.02, around=26):
        """A strip of brocade around the body."""
        return self.cloth(slot, z - height / 2, z + height / 2, deep=0, lift=lift, thick=.02, around=around, rows=1)

    def sewn(self, slot, line, angle, z, size, r=.018, lift=.012):
        """Embroidery: a line drawn flat, laid on the cloth."""
        points = []
        for u, v in line:
            height = z + v * size
            x, y, _ = self.at(angle, height)
            turn = math.degrees(u * size / max(.12, math.hypot(x, y)))
            points.append(self.at(angle - turn, height, lift))
        return detail(tube(slot, points, [r] * len(points), sides=5, steps=2))

    def scroll(self, slot, angle, z, size, r=.018, mirror=1, lift=.012):
        """A cloud, the way they are embroidered on silk."""
        for line in cloud(mirror):
            self.sewn(slot, line, angle, z, size, r, lift)

    def waves(self, slot, z, size, count, r=.018):
        """The sea along a hem: rows of arcs."""
        for i in range(count):
            for by, up in ((1, 0), (.55, 0)):
                arc = [(by * math.cos(t), by * math.sin(t) + up) for t in np.linspace(math.pi, 0, 6)]
                self.sewn(slot, arc, 360 * i / count, z, size, r)


def spiral(turns=1.4, start=0.0, mirror=1, at=(0, 0), size=1.0, steps=12):
    line = []
    for i in range(steps + 1):
        t = i / steps
        a, r = start + turns * math.tau * t, size * (1 - .82 * t)
        line.append((at[0] + mirror * r * math.cos(a), at[1] + r * math.sin(a)))
    return line


def cloud(mirror=1):
    yield spiral(1.3, -math.pi / 2, mirror, (-.45 * mirror, 0), .5)
    yield spiral(1.3, -math.pi / 2, -mirror, (.5 * mirror, -.06), .4)
    yield spiral(1.2, -math.pi / 2, mirror, (.05 * mirror, .42), .42)
    yield [(-.45 * mirror, -.5), (.1 * mirror, -.56), (.5 * mirror, -.46), (1.2 * mirror, -.6)]


def loft(slot, points, sizes, sides=12, steps=3, folds=0, deep=.0, shape=None):
    """A tube with an oval section: half of its width and of its height."""
    if figures.fine:
        sides, steps = sides * 4, steps * 3
    line, sizes = curve(points, steps), curve(sizes, steps)
    verts, faces = [], []
    for i, (q, (w, h)) in enumerate(zip(line, sizes)):
        along = Vector((line[min(i + 1, len(line) - 1)] - line[max(i - 1, 0)]).tolist()).normalized()
        side = along.cross(Vector((0, 0, 1)))
        side = side.normalized() if side.length > .05 else Vector((1, 0, 0))
        up = side.cross(along).normalized()
        t = i / (len(line) - 1)
        for k in range(sides):
            a = math.tau * k / sides
            fold = 1 + (deep * math.sin(folds * a + 5 * t) if figures.fine else 0)
            verts.append(Vector(q.tolist()) + side * float(fold * w * math.cos(a)) + up * float(fold * h * math.sin(a)))
    for i in range(len(line) - 1):
        for k in range(sides):
            m = (k + 1) % sides
            faces.append((i * sides + k, i * sides + m, (i + 1) * sides + m, (i + 1) * sides + k))
    faces += [tuple(range(sides))[::-1], tuple(range((len(line) - 1) * sides, len(line) * sides))]
    part = mesh_part(slot, verts, faces)
    bpy.context.view_layer.objects.active = part
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.normals_make_consistent()
    bpy.ops.object.mode_set(mode="OBJECT")
    return part


def tilt(part, at, turn):
    """Turns a part around a point."""
    x, y, z = (math.radians(t) for t in turn)
    move = Matrix.Translation(Vector(at))
    turned = Matrix.Rotation(z, 4, "Z") @ Matrix.Rotation(y, 4, "Y") @ Matrix.Rotation(x, 4, "X")
    part.matrix_basis = move @ turned @ move.inverted() @ part.matrix_basis
    return part


def around(count, r, start=0.0):
    """Places around the middle: x, y and the angle."""
    for i in range(count):
        a = math.tau * i / count + start
        yield r * math.cos(a), r * math.sin(a), a
