"""Models everything on the 3D board, with few enough faces for a phone.

Usage: blender -b --factory-startup -P art/export_board3d.py -- NAME out.glb
NAME is classic, an army in armies.py or place_ and a place in places.py.

One square is one unit wide. Every piece stands on the origin; the app adds the
materials, places the pieces and draws the board itself.
"""

import math
import os
import sys

import bpy

sys.path.append(os.path.dirname(os.path.abspath(__file__)))
import figures  # noqa: E402
import places  # noqa: E402
from armies import ARMIES  # noqa: E402
from shapes import BISHOP, FOOT, KING, PAWN, QUEEN, ROOK, knight_head, turned  # noqa: E402

name, out = sys.argv[sys.argv.index("--") + 1:]
SCALE = .38
# Small pawns leave the pieces behind them in sight. The court of the stars has
# pawns that were made small.
PAWNS = 1 if name == "stars" else .86

bpy.ops.wm.read_factory_settings(use_empty=True)
plain = bpy.data.materials.new("piece")


def body(profile):
    return turned("body", profile, plain, segments=36, rounding=2)


def cube(place, size, turn=0):
    bpy.ops.mesh.primitive_cube_add(size=1, location=place, rotation=(0, turn, 0), scale=size)
    return bpy.context.object


def cut(piece, tool):
    difference = piece.modifiers.new("cut", "BOOLEAN")
    difference.object, difference.solver = tool, "EXACT"
    bpy.context.view_layer.objects.active = piece
    for modifier in list(piece.modifiers):
        bpy.ops.object.modifier_apply(modifier=modifier.name)
    bpy.data.objects.remove(tool)


def bevelled(part, width):
    bevel = part.modifiers.new("bevel", "BEVEL")
    bevel.width, bevel.segments = width, 2
    return part


def pawn():
    return [body(PAWN)]


def rook():
    tower = body(ROOK)
    cut(tower, cube((0, 0, 2.05), (2, .24, .34)))
    cut(tower, cube((0, 0, 2.05), (.24, 2, .34)))
    return [tower]


def bishop():
    mitre = body(BISHOP)
    cut(mitre, cube((.34, 0, 2.5), (.09, 1, .62), math.radians(32)))
    return [mitre]


def queen():
    parts = [body(QUEEN)]
    for i in range(8):
        a = math.radians(45 * i)
        bpy.ops.mesh.primitive_uv_sphere_add(
            segments=12, ring_count=8, radius=.1, location=(.60 * math.cos(a), .60 * math.sin(a), 2.8))
        parts.append(bpy.context.object)
    return parts


def king():
    # The spike of the pictures makes way for a cross that a phone can show.
    top = next(i for i, (_, h) in enumerate(KING) if h >= 3.0)
    return [body([*KING[:top], (.01, 2.98)]),
            bevelled(cube((0, 0, 3.24), (.17, .15, .66)), .03),
            bevelled(cube((0, 0, 3.3), (.5, .15, .17)), .03)]


def knight():
    head = knight_head()
    head.location.z = .74
    head.modifiers["remesh"].voxel_size = .02
    fewer = head.modifiers.new("fewer", "DECIMATE")
    fewer.ratio = .09
    head.data.materials.append(plain)
    return [head, body([*FOOT, (.74, .56), (.80, .60), (.80, .68), (.72, .72)])]


def classic():
    for shape in (pawn, knight, bishop, rook, queen, king):
        parts = shape()
        bpy.ops.object.select_all(action="DESELECT")
        for part in parts:
            part.select_set(True)
            if not part.data.materials:
                part.data.materials.append(plain)
        bpy.context.view_layer.objects.active = parts[0]
        bpy.ops.object.convert(target="MESH")
        bpy.ops.object.join()
        piece = bpy.context.object
        piece.name = piece.data.name = shape.__name__
        piece.scale = (SCALE * (PAWNS if shape is pawn else 1),) * 3
        bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
        # Every piece stands on the board, also one whose first part was moved.
        low = min(v.co.z for v in piece.data.vertices)
        for vertex in piece.data.vertices:
            vertex.co.z -= low
        bpy.ops.object.shade_smooth_by_angle(angle=math.radians(38))
        piece.data.uv_layers.new() if not piece.data.uv_layers else None
        piece.data.calc_loop_triangles()
        print("PIECE", shape.__name__, len(piece.data.loop_triangles), "triangles", [round(d, 2) for d in piece.dimensions])


if name == "classic":
    classic()
elif name.startswith("place_"):
    places.build(name.removeprefix("place_"))
else:
    for role, build in ARMIES[name].items():
        build()
        figures.join(role, SCALE * (PAWNS if role.startswith("pawn") else 1))

bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", export_apply=True, export_animations=False,
                          export_texcoords=False, export_yup=True,
                          **({"export_vertex_color": "ACTIVE"} if name.startswith("place_") else {}))
count = sum(len(p.vertices) - 2 for t in bpy.data.objects for p in t.data.polygons)
print("MODEL", name, count, "triangles in", len(bpy.data.objects), "things, stored", sum(len(m.vertices) for m in bpy.data.meshes if m.users), "points")
