"""Makes an army of collectable figures: light models with the detail in pictures.

Usage: blender -b --factory-startup -P art/sculpt.py -- robots FOLDER [size]

Every figure is built twice. The fine one has all the grooves, bolts and round
edges; the other has few enough faces for a phone. What the fine one looks like
is baked into pictures that all six figures share. A figure such as pawnmove is
the shape that a pawn has while it moves.
  army_NAME.glb         the six light models
  NAME_normal.webp      which way the surface faces
  NAME_surface.webp     red: how open it lies, green: roughness, blue: metal
  NAME_glow.webp        what shines by itself
  NAME_white.webp and NAME_black.webp   the colours of each side
"""

import importlib
import json
import math
import os
import struct
import sys
import zlib

import bmesh
import bpy
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree

sys.path.append(os.path.dirname(os.path.abspath(__file__)))
import figures  # noqa: E402

ROLES = ("pawn", "knight", "bishop", "rook", "queen", "king")
SCALE = .38
APART = 8.0  # Between the figures while baking, so that none shades another.


def linear(colour):
    return [(int(colour[i:i + 2], 16) / 255) ** 2.2 for i in (0, 2, 4)]


def panels(part, edge=.05, groove=.018, deep=.024):
    """Cuts a thin groove along the edge of every large flat face."""
    shape = bmesh.new()
    shape.from_mesh(part.data)
    large = [f for f in shape.faces if len(f.verts) == 4 and min(e.calc_length() for e in f.edges) > edge * 4.5]
    for step, down in ((edge, 0), (groove, -deep), (groove, 0), (groove, deep)):
        if large:
            bmesh.ops.inset_individual(shape, faces=large, thickness=step, depth=down)
    shape.to_mesh(part.data)
    shape.free()


def build(make, fine):
    figures.fine = fine
    figures.parts.clear()
    make()
    mine = [p for p in figures.parts if fine or not p.get("detail")]
    for part in figures.parts:
        if part not in mine:
            bpy.data.objects.remove(part)
    figures.parts.clear()
    for part in mine:
        if fine and part.get("panels"):
            panels(part)
        part.data.materials.clear()
        part.data.materials.append(material(part["slot"]) if fine else None)
        bpy.ops.object.select_all(action="DESELECT")
        part.select_set(True)
        bpy.context.view_layer.objects.active = part
        bpy.ops.object.convert(target="MESH")
        bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
        bpy.ops.object.shade_smooth_by_angle(angle=math.radians(38 if fine else 62))
        bpy.ops.object.convert(target="MESH")
    bpy.ops.object.select_all(action="DESELECT")
    for part in mine:
        part.select_set(True)
    bpy.context.view_layer.objects.active = mine[0]
    bpy.ops.object.join()
    return bpy.context.object


SLOTS = {}
_materials = {}


def material(slot):
    """Shows whatever the bake asks for; see [show]."""
    if slot not in _materials:
        made = _materials[slot] = bpy.data.materials.new(slot)
        made.use_nodes = True
        tree = made.node_tree
        tree.nodes.clear()
        out = tree.nodes.new("ShaderNodeOutputMaterial")
        light = tree.nodes.new("ShaderNodeEmission")
        light.name = "light"
        diffuse = tree.nodes.new("ShaderNodeBsdfDiffuse")
        diffuse.name = "diffuse"
        out.name = "out"
        # How much an edge would be worn, and two sizes of noise.
        bevel = tree.nodes.new("ShaderNodeBevel")
        bevel.inputs["Radius"].default_value, bevel.samples = .035, 6
        geometry = tree.nodes.new("ShaderNodeNewGeometry")
        dot = tree.nodes.new("ShaderNodeVectorMath")
        dot.operation = "DOT_PRODUCT"
        tree.links.new(bevel.outputs[0], dot.inputs[0])
        tree.links.new(geometry.outputs["Normal"], dot.inputs[1])
        noises = []
        for size in (2.6, 17):
            noise = tree.nodes.new("ShaderNodeTexNoise")
            noise.inputs["Scale"].default_value = size
            noise.inputs["Detail"].default_value = 5
            tree.links.new(geometry.outputs["Position"], noise.inputs["Vector"])
            noises.append(noise)
        both = tree.nodes.new("ShaderNodeCombineXYZ")
        both.name = "wear"
        tree.links.new(dot.outputs["Value"], both.inputs[0])
        tree.links.new(noises[0].outputs[0], both.inputs[1])
        tree.links.new(noises[1].outputs[0], both.inputs[2])
    return _materials[slot]


def show(what):
    for slot, made in _materials.items():
        tree = made.node_tree
        light, out = tree.nodes["light"], tree.nodes["out"]
        for link in list(light.inputs[0].links) + list(out.inputs[0].links):
            tree.links.remove(link)
        if what == "shape":
            tree.links.new(tree.nodes["diffuse"].outputs[0], out.inputs[0])
            continue
        tree.links.new(light.outputs[0], out.inputs[0])
        look = SLOTS[slot]
        if what == "wear":
            tree.links.new(tree.nodes["wear"].outputs[0], light.inputs[0])
        elif what == "kind":
            light.inputs[0].default_value = (look.get("glow", 0), look["rough"], look["metal"], 1)
        else:
            light.inputs[0].default_value = (*linear(look[what]), 1)


def without_hidden(thing, fine, floor):
    """Removes the faces that lie inside other parts, where nobody can look."""
    tree = BVHTree.FromObject(fine, bpy.context.evaluated_depsgraph_get())
    ways = []
    for i in range(40):
        z = 1 - 2 * (i + .5) / 40
        a, r = i * 2.399963, math.sqrt(1 - z * z)
        ways.append(Vector((r * math.cos(a), r * math.sin(a), z)))
    shape = bmesh.new()
    shape.from_mesh(thing.data)
    hidden = []
    for face in shape.faces:
        middle = face.calc_center_median()
        spots = [middle, *(v.co.lerp(middle, .15) for v in face.verts), *(((e.verts[0].co + e.verts[1].co) / 2).lerp(middle, .15) for e in face.edges)]
        if face.calc_area() > .05 and len(face.verts) == 4:
            # Something may stand before the middle of a large face.
            a, b, c, d = (v.co for v in face.verts)
            grid = [(i + .5) / 7 for i in range(7)]
            spots += [a.lerp(b, u).lerp(d.lerp(c, u), v) for u in grid for v in grid]

        def seen(spot):
            start = spot + face.normal * .035
            # Downwards is the foot, which has its own pictures.
            return any(w.dot(face.normal) > .08 and (w.z > -.2 or floor) and tree.ray_cast(start, w)[0] is None for w in ways)

        if face.normal.z < -.98 and middle.z < .02 or not any(seen(s) for s in spots):
            hidden.append(face)
    bmesh.ops.delete(shape, geom=hidden, context="FACES")
    shape.to_mesh(thing.data)
    shape.free()
    return len(hidden)


def bake(low, high, size, kind, what, samples, colour=False):
    show(what)
    picture = bpy.data.images.new(f"{kind}{what}", size, size, alpha=False, float_buffer=True)
    picture.colorspace_settings.name = "Non-Color"
    tree = low.data.materials[0].node_tree
    node = tree.nodes.get("target") or tree.nodes.new("ShaderNodeTexImage")
    node.name, node.image = "target", picture
    tree.nodes.active = node
    bpy.context.scene.cycles.samples = samples
    bpy.ops.object.select_all(action="DESELECT")
    high.select_set(True)
    low.select_set(True)
    bpy.context.view_layer.objects.active = low
    bpy.ops.object.bake(type=kind, use_selected_to_active=True, cage_extrusion=.05, max_ray_distance=.12, margin=size // 40,
                        use_clear=True)
    pixels = np.empty(size * size * 4, np.float32)
    picture.pixels.foreach_get(pixels)
    return pixels.reshape(size, size, 4)[..., :3].copy()


def save(pixels, path, quality=88, half=False):
    """Writes numbers from 0 to 1 exactly as they are."""
    if half:
        pixels = (pixels[::2, ::2] + pixels[1::2, ::2] + pixels[::2, 1::2] + pixels[1::2, 1::2]) / 4
    size = pixels.shape[0]
    whole = np.ones((size, size, 4), np.float32)
    whole[..., :3] = np.clip(pixels, 0, 1)
    picture = bpy.data.images.new("out", size, size, alpha=False)
    picture.colorspace_settings.name = "Non-Color"
    picture.pixels.foreach_set(whole.ravel())
    picture.filepath_raw, picture.file_format = path, "WEBP"
    picture.save(quality=quality)
    print("PICTURE", os.path.basename(path), size, os.path.getsize(path) // 1024, "KB")


def rounded(path):
    """Drops the digits that nobody can see, so that the app compresses better."""
    with open(path, "rb") as file:
        data = bytearray(file.read())
    size = struct.unpack("<I", data[12:16])[0]
    model, start = json.loads(data[20:20 + size]), 28 + size
    fine = {"POSITION": 4096, "NORMAL": 128, "TEXCOORD_0": 8192}
    for mesh in model["meshes"]:
        for kind, index in mesh["primitives"][0]["attributes"].items():
            spots = model["accessors"][index]
            count = spots["count"] * {"VEC2": 2, "VEC3": 3}[spots["type"]]
            at = start + model["bufferViews"][spots["bufferView"]]["byteOffset"] + spots.get("byteOffset", 0)
            numbers = np.frombuffer(data, np.float32, count, at)
            numbers[:] = np.round(numbers * fine[kind]) / fine[kind]
    with open(path, "wb") as file:
        file.write(data)
    print("SIZE", len(data) // 1024, "KB, compressed", len(zlib.compress(bytes(data))) // 1024, "KB")


def main(name, folder, size=1024):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    army = importlib.import_module(f"figures_{name}")
    SLOTS.update(army.SLOTS)
    lows, highs = [], []
    moves = [f"{role}move" for role in ROLES if hasattr(army, f"{role}move")]
    names = [*ROLES, *moves]
    # The foot is the same for all, so it is baked only once.
    for i, role in enumerate((*names, "plinth")):
        make = getattr(army, role)
        fine, light = build(make, True), build(make, False)
        gone = without_hidden(light, fine, role == "plinth")
        light.name = light.data.name = role
        light.data.calc_loop_triangles()
        print("FIGURE", role, len(light.data.loop_triangles), "triangles, height", round(max(v.co.z for v in light.data.vertices), 2),
              "wide", round(max(math.hypot(v.co.x, v.co.y) for v in light.data.vertices), 2), "hidden", gone, "fine", len(fine.data.polygons))
        for thing in (fine, light):
            thing.location.x = i * APART
        lows.append(light)
        highs.append(fine)

    plain = bpy.data.materials.new("piece")
    plain.use_nodes = True
    for light in lows:
        light.data.materials.clear()
        light.data.materials.append(plain)
        while light.data.uv_layers:
            light.data.uv_layers.remove(light.data.uv_layers[0])
        light.data.uv_layers.new(name="UVMap")
    bpy.ops.object.select_all(action="DESELECT")
    for light in lows:
        light.select_set(True)
    bpy.context.view_layer.objects.active = lows[0]
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(66), island_margin=0, scale_to_bounds=False)
    bpy.ops.uv.select_all(action="SELECT")
    bpy.ops.uv.average_islands_scale()
    bpy.ops.uv.pack_islands(rotate=True, margin_method="FRACTION", margin=2.5 / size)
    bpy.ops.object.mode_set(mode="OBJECT")

    def joined(things):
        copies = []
        for thing in things:
            copy = thing.copy()
            copy.data = thing.data.copy()
            bpy.context.collection.objects.link(copy)
            copies.append(copy)
        bpy.ops.object.select_all(action="DESELECT")
        for copy in copies:
            copy.select_set(True)
        bpy.context.view_layer.objects.active = copies[0]
        bpy.ops.object.join()
        return bpy.context.object

    # Around the feet of a figure, the foot below it throws its shade.
    below = []
    for i in range(len(ROLES)):
        copy = highs[-1].copy()
        copy.location.x = i * APART
        bpy.context.collection.objects.link(copy)
        below.append(copy)
    low, high = joined(lows), joined([*highs, *below])
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    scene.world = bpy.data.worlds.new("world")
    scene.world.light_settings.distance = 1.1
    for thing in (*lows, *highs, *below):
        thing.hide_render = True

    normal = bake(low, high, size, "NORMAL", "shape", 6)
    openness = bake(low, high, size, "AO", "shape", 40)[..., :1]
    # Embroidery that lies high on the cloth is seen from the inside, where it is
    # dark and faces the wrong way.
    inside = (normal[..., 2:] < .46) & (normal.max(-1, keepdims=True) > .1)
    normal = np.where(inside, 1 - normal, normal)
    openness = np.where(inside, np.maximum(openness, .8), openness)
    wear = bake(low, high, size, "EMIT", "wear", 6)
    kind = bake(low, high, size, "EMIT", "kind", 4)
    edge = np.clip((1 - wear[..., :1]) * 5, 0, 1)
    broad, small = (np.clip((wear[..., i:i + 1] - .5) * 2.4, -1, 1) for i in (1, 2))
    glow, rough, metal = kind[..., :1], kind[..., 1:2], kind[..., 2:3]
    worn = np.clip(edge * (.75 + .6 * small) * np.clip(openness * 2 - .7, 0, 1), 0, 1) * (1 - glow)
    save(normal, os.path.join(folder, f"{name}_normal.webp"), 82)
    save(np.concatenate([openness ** .9, np.clip(rough + .08 * broad - .1 * worn, .08, 1), metal], -1),
         os.path.join(folder, f"{name}_surface.webp"), 78)
    save(np.repeat(glow, 3, -1), os.path.join(folder, f"{name}_glow.webp"), 80, half=True)
    for side in ("white", "black"):
        colour = bake(low, high, size, "EMIT", side, 4)
        # Dirt settles in the grooves, and edges lose their paint.
        shade = 1 - (1 - np.clip(openness * 1.25, 0, 1)) * .6
        colour = colour * (shade * (1 + .05 * broad) * (1 - glow) + .45 * glow)
        colour = colour + (np.array(linear(army.WORN[side])) - colour) * worn * .55
        save(np.clip(colour, 0, 1) ** (1 / 2.2), os.path.join(folder, f"{name}_{side}.webp"), 84)

    bpy.ops.object.select_all(action="DESELECT")
    tree = plain.node_tree
    tree.nodes.remove(tree.nodes["target"])
    *lows, foot = lows
    for light in lows:
        light.location.x = foot.location.x = 0
        if light.name in moves:
            continue
        copy = foot.copy()
        copy.data = foot.data.copy()
        bpy.context.collection.objects.link(copy)
        bpy.ops.object.select_all(action="DESELECT")
        light.select_set(True)
        copy.select_set(True)
        bpy.context.view_layer.objects.active = light
        bpy.ops.object.join()
    bpy.ops.object.select_all(action="DESELECT")
    for light in lows:
        light.scale = (SCALE * getattr(army, "SIZES", {}).get(light.name.removesuffix("move"), 1),) * 3
        light.hide_render = False
        light.select_set(True)
    bpy.context.view_layer.objects.active = lows[0]
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    bpy.ops.export_scene.gltf(filepath=os.path.join(folder, f"army_{name}.glb"), export_format="GLB", use_selection=True,
                              export_apply=True, export_animations=False, export_yup=True, export_materials="NONE")
    rounded(os.path.join(folder, f"army_{name}.glb"))
    for t in lows:
        t.data.calc_loop_triangles()
    print("MODEL", name, sum(len(t.data.loop_triangles) for t in lows), "triangles")


if __name__ == "__main__":
    given = sys.argv[sys.argv.index("--") + 1:]
    main(given[0], given[1], int(given[2]) if len(given) > 2 else 1024)
