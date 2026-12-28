"""Simple parts for the armies and scenery of the 3D board.

Every part belongs to a slot, such as "side" or "metal". The app gives each slot
its colour, so that White and Black share the same models.

sculpt.py builds the same figure twice: as the app draws it, and with [fine] on
and every detail, to make pictures of that detail.
"""

import math

import bpy
import numpy as np
from mathutils import Matrix, Vector

from shapes import turned

parts = []
fine = False


def add(slot, part):
    part["slot"] = slot
    parts.append(part)
    return part


def mesh_part(slot, verts, faces):
    mesh = bpy.data.meshes.new(slot)
    mesh.from_pydata([tuple(v) for v in verts], [], faces)
    part = bpy.data.objects.new(slot, mesh)
    bpy.context.collection.objects.link(part)
    return add(slot, part)


def lathe(slot, profile, at=(0, 0, 0), segments=28, stretch=(1, 1, 1)):
    part = turned(slot, profile, None, at, segments=segments * (3 if fine else 1), rounding=3 if fine else 1)
    part.scale = stretch
    return add(slot, part)


def ball(slot, at, radius, stretch=(1, 1, 1), segments=16):
    segments *= 3 if fine else 1
    bpy.ops.mesh.primitive_uv_sphere_add(segments=segments, ring_count=segments // 2, radius=radius, location=at)
    bpy.context.object.scale = stretch
    return add(slot, bpy.context.object)


def rod(slot, a, b, radius, end=None, sides=12):
    a, b = Vector(a), Vector(b)
    sides *= 3 if fine else 1
    bpy.ops.mesh.primitive_cone_add(vertices=sides, radius1=radius, radius2=radius if end is None else end,
                                    depth=(b - a).length, location=(a + b) / 2,
                                    rotation=(b - a).to_track_quat("Z", "Y").to_euler())
    if fine:
        soften(bpy.context.object, min(.025, .3 * max(radius, end or 0)))
    return add(slot, bpy.context.object)


def soften(part, width):
    modifier = part.modifiers.new("bevel", "BEVEL")
    modifier.width, modifier.segments = width, 3 if fine else 1


def box(slot, at, size, turn=(0, 0, 0), bevel=.03, taper=1.0):
    bpy.ops.mesh.primitive_cube_add(size=1, location=at, rotation=[math.radians(t) for t in turn])
    part = bpy.context.object
    for v in part.data.vertices:
        shrink = taper if v.co.z > 0 else 1
        v.co = (v.co.x * size[0] * shrink, v.co.y * size[1] * shrink, v.co.z * size[2])
    if bevel:
        soften(part, bevel)
    return add(slot, part)


def plate(slot, outline, thickness, x=0, bevel=.03):
    """A flat shape, drawn from the side as (y, z), with a thickness."""
    n = len(outline)
    verts = [(x + s * thickness / 2, y, z) for s in (-1, 1) for y, z in outline]
    faces = [tuple(range(n)), tuple(range(2 * n - 1, n - 1, -1)),
             *((i, i + n, (i + 1) % n + n, (i + 1) % n) for i in range(n))]
    part = mesh_part(slot, verts, faces)
    bpy.context.view_layer.objects.active = part
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.normals_make_consistent()
    bpy.ops.object.mode_set(mode="OBJECT")
    if bevel:
        soften(part, bevel)
    return part


def tube(slot, points, radii, sides=12, steps=4):
    """A bent tube through [points], with a radius at each of them."""
    if fine:
        sides, steps = sides * 2, steps * 2
    p = [np.array(q, float) for q in (points[0], *points, points[-1])]
    line, sizes = [], []
    for i in range(1, len(p) - 2):
        for t in np.linspace(0, 1, steps, endpoint=False):
            a, b, c, d = p[i - 1:i + 3]
            line.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t**2 + (3 * b - a - 3 * c + d) * t**3))
            sizes.append(float(radii[i - 1] * (1 - t) + radii[i] * t))
    line.append(p[-1])
    sizes.append(radii[-1])
    verts, faces = [], []
    for i, (q, r) in enumerate(zip(line, sizes)):
        along = Vector((line[min(i + 1, len(line) - 1)] - line[max(i - 1, 0)]).tolist())
        side = Vector((1, 0, 0)) if abs(along.normalized().x) < .9 else Vector((0, 1, 0))
        up = along.cross(side).normalized()
        side = up.cross(along).normalized()
        verts += [Vector(q.tolist()) + r * (math.cos(k * math.tau / sides) * side + math.sin(k * math.tau / sides) * up)
                  for k in range(sides)]
    for i in range(len(line) - 1):
        for k in range(sides):
            m = (k + 1) % sides
            faces.append((i * sides + k, i * sides + m, (i + 1) * sides + m, (i + 1) * sides + k))
    faces += [tuple(range(sides))[::-1], tuple(range((len(line) - 1) * sides, len(line) * sides))]
    return mesh_part(slot, verts, faces)


def ring(slot, at, radius, thickness, turn=(0, 0, 0)):
    bpy.ops.mesh.primitive_torus_add(major_radius=radius, minor_radius=thickness, major_segments=24, minor_segments=8,
                                     location=at, rotation=[math.radians(t) for t in turn])
    return add(slot, bpy.context.object)


def join(name, scale=1.0, angle=38):
    """Joins all parts into one object for each slot: name_slot."""
    count, top = 0, 0
    slots = {}
    for part in parts:
        slots.setdefault(part["slot"], []).append(part)
    for slot, mine in sorted(slots.items()):
        bpy.ops.object.select_all(action="DESELECT")
        for part in mine:
            part.select_set(True)
        bpy.context.view_layer.objects.active = mine[0]
        bpy.ops.object.convert(target="MESH")
        if len(mine) > 1:
            bpy.ops.object.join()
        whole = bpy.context.object
        whole.data.transform(Matrix.Scale(scale, 4) @ whole.matrix_world)
        whole.matrix_world = Matrix()
        whole.name = whole.data.name = f"{name}_{slot}"
        whole.data.materials.clear()
        if angle:
            bpy.ops.object.shade_smooth_by_angle(angle=math.radians(angle))
        else:
            bpy.ops.object.shade_flat()
        bpy.ops.object.convert(target="MESH")
        whole.data.calc_loop_triangles()
        count += len(whole.data.loop_triangles)
        top = max(top, max(v.co.z for v in whole.data.vertices))
    parts.clear()
    print("MODEL", name, count, "triangles, height", round(top, 2))
