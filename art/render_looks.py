"""Renders the pictures of the theme chooser from the same models and colours as the app.

Usage: blender -b --factory-startup -P art/render_looks.py -- place_winter army_robots_white ...
Without names it renders all of them.
"""

import json
import math
import os
import sys

import bpy
from mathutils import Vector

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FOLDER = os.path.join(ROOT, "assets", "board3d")
with open(os.path.join(FOLDER, "looks.json"), encoding="utf8") as file:
    LOOKS = json.load(file)
SIDES = {"white": "ead9b0", "black": "2b3f55"}


def linear(colour):
    return [(int(colour[i:i + 2], 16) / 255) ** 2.2 for i in (0, 2, 4)] + [1]


def paint(colour, slot=""):
    material = bpy.data.materials.new(colour)
    material.use_nodes = True
    shader = material.node_tree.nodes["Principled BSDF"]
    shader.inputs["Base Color"].default_value = linear(colour)
    shader.inputs["Roughness"].default_value = .2 if slot in ("ice", "water") else .45
    shader.inputs["Metallic"].default_value = .5 if slot == "metal" else 0
    if slot == "glow":
        shader.inputs["Emission Color"].default_value = linear(colour)
        shader.inputs["Emission Strength"].default_value = 1.3
    return material


def load(name, colours, only=None, at=(0, 0), turn=0):
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=os.path.join(FOLDER, f"{name}.glb"))
    for thing in set(bpy.data.objects) - before:
        model, *slot = thing.name.split(".")[0].split("_")
        if only and model != only:
            bpy.data.objects.remove(thing)
            continue
        slot = slot[0] if slot else "side"
        thing.data.materials.clear()
        thing.data.materials.append(paint(colours[slot], slot))
        thing.rotation_mode = "XYZ"
        thing.rotation_euler.z, thing.location = turn, (*at, 0)


def coloured(material, socket="Base Color", mix=None):
    """Takes the colours that the model holds, or what [mix] makes of them."""
    tree = material.node_tree
    source = tree.nodes.new("ShaderNodeVertexColor")
    out = source.outputs["Color"]
    if mix:
        between = tree.nodes.new("ShaderNodeMix")
        between.data_type = "RGBA"
        between.inputs["A"].default_value, between.inputs["B"].default_value = (linear(c) for c in mix)
        tree.links.new(out, between.inputs["Factor"])
        out = between.outputs["Result"]
    tree.links.new(out, tree.nodes["Principled BSDF"].inputs[socket])
    return source


def surface(kind, look):
    """Something like what the app makes of each kind of surface."""
    glow = look["glow"]
    if kind in ("frame", "trim"):
        material = paint(look["frame"]["trim" if kind == "trim" else "colour"], "metal" if kind == "trim" else "")
    elif kind == "water":
        material = paint("ffffff", "water")
        coloured(material, mix=(look["water"]["shallow"], look["water"]["deep"]))
    elif kind == "molten":
        material = paint(look["molten"]["colour"], "glow")
    elif kind == "veil":
        material = paint(look["veil"]["colour"])
        source = coloured(material, "Alpha")
        for link in list(material.node_tree.links):
            if link.to_socket.name == "Alpha":
                material.node_tree.links.remove(link)
        faint = material.node_tree.nodes.new("ShaderNodeMath")
        faint.operation = "MULTIPLY"
        faint.inputs[1].default_value = look["veil"].get("opacity", 1) * .6
        material.node_tree.links.new(source.outputs["Alpha"], faint.inputs[0])
        material.node_tree.links.new(faint.outputs[0], material.node_tree.nodes["Principled BSDF"].inputs["Alpha"])
    else:
        material = paint("ffffff")
        shader = material.node_tree.nodes["Principled BSDF"]
        coloured(material)
        shader.inputs["Roughness"].default_value = .3 if kind == "shine" else .85
        shader.inputs["Metallic"].default_value = .4 if kind == "shine" else 0
        if kind == "glow":
            if "colour" in glow:
                shader.inputs["Emission Color"].default_value = linear(glow["colour"])
            else:
                coloured(material, "Emission Color")
            shader.inputs["Emission Strength"].default_value = glow["strength"]
    return material


def world(look):
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=os.path.join(FOLDER, f"place_{look['id']}.glb"))
    moving = {m["model"]: m for m in look.get("movers", [])}
    surfaces = {}
    for thing in sorted(set(bpy.data.objects) - before, key=lambda t: t.name):
        model, kind = thing.name.split(".")[0].split("_")
        if kind not in surfaces:
            surfaces[kind] = surface(kind, look)
        thing.data.materials.clear()
        thing.data.materials.append(surfaces[kind])
        if mover := moving.get(model):
            x, y = mover.get("at", (0, 0))
            thing.rotation_mode = "XYZ"
            for i in range(mover["count"]):
                a = i * math.tau / mover["count"] + .9
                copy = thing if i == 0 else thing.copy()
                if i:
                    bpy.context.collection.objects.link(copy)
                copy.location = (x + mover["radius"] * math.cos(a), -y + mover["radius"] * math.sin(a), mover["height"])
                copy.rotation_euler = (0, 0, a + math.pi / 2)
                copy.scale = (mover["size"],) * 3


def picture_of(tree, look, kind, plain=True):
    node = tree.nodes.new("ShaderNodeTexImage")
    node.image = bpy.data.images.load(os.path.join(FOLDER, "skins", f"{look['id']}_{kind}.webp"), check_existing=True)
    node.image.colorspace_settings.name = "Non-Color" if plain else "sRGB"
    return node.outputs["Color"]


def skin(look, side):
    """The pictures of a sculpted army; see sculpt.py."""
    material = paint("ffffff")
    tree = material.node_tree
    shader = tree.nodes["Principled BSDF"].inputs
    tree.links.new(picture_of(tree, look, side, False), shader["Base Color"])
    apart = tree.nodes.new("ShaderNodeSeparateColor")
    tree.links.new(picture_of(tree, look, "surface"), apart.inputs[0])
    tree.links.new(apart.outputs[1], shader["Roughness"])
    tree.links.new(apart.outputs[2], shader["Metallic"])
    bumps = tree.nodes.new("ShaderNodeNormalMap")
    tree.links.new(picture_of(tree, look, "normal"), bumps.inputs["Color"])
    tree.links.new(bumps.outputs[0], shader["Normal"])
    shader["Emission Color"].default_value = linear(look[side]["glow"])
    tree.links.new(picture_of(tree, look, "glow"), shader["Emission Strength"])
    return material


def army(look, role, side, at, turn):
    if look.get("sculpted"):
        before = set(bpy.data.objects)
        load(f"army_{look['id']}", {"side": "ffffff"}, role, at, turn)
        for thing in set(bpy.data.objects) - before:
            thing.data.materials[0] = skin(look, side)
        return
    load(f"army_{look['id']}", {"side": SIDES[side], **look.get(side, {})}, role, at, turn)


def block(at, size, colour):
    bpy.ops.mesh.primitive_cube_add(size=1, location=at, scale=size)
    bpy.context.object.data.materials.append(paint(colour))


def render(name, target, direction, distance, lens, lamp, ambient, sunny=(.65, .3, .3)):
    scene = bpy.context.scene
    camera = bpy.data.objects.new("camera", bpy.data.cameras.new("camera"))
    scene.collection.objects.link(camera)
    scene.camera = camera
    direction = Vector(direction).normalized()
    camera.location = Vector(target) + direction * distance
    camera.rotation_euler = (-direction).to_track_quat("-Z", "Y").to_euler()
    camera.data.lens = lens
    bpy.ops.object.light_add(type="SUN", rotation=sunny)
    sun = bpy.context.object.data
    sun.energy, sun.color, sun.angle = lamp["strength"], linear(lamp["colour"])[:3], .05
    world = scene.world = bpy.data.worlds.new("world")
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs[0].default_value = (.85, .92, 1, 1)
    world.node_tree.nodes["Background"].inputs[1].default_value = ambient
    scene.render.engine = "BLENDER_EEVEE"
    scene.eevee.taa_render_samples = 32
    # The app maps its light to colours in the same way.
    scene.view_settings.view_transform = "Khronos PBR Neutral" if name.startswith("army") else "Standard"
    scene.render.film_transparent = True
    scene.render.resolution_x, scene.render.resolution_y = 420, 280
    if large := os.environ.get("LARGE"):  # To look at a world while making it.
        scene.render.resolution_percentage = 230
        scene.render.film_transparent = False
    scene.render.image_settings.file_format = "WEBP"
    scene.render.image_settings.color_mode = "RGBA"
    scene.render.image_settings.quality = 78
    scene.render.filepath = os.path.join(large or os.path.join(ROOT, "assets", "images", "board3d"), f"{name}.webp")
    bpy.ops.render.render(write_still=True)


def picture(name):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    kind, which, *side = name.split("_")
    side = side[0] if side else ""
    if kind == "army":
        look = next(a for a in LOOKS["armies"] if a["id"] == which)
        army(look, "king", side, (0, .12), -.35 + math.pi)
        army(look, "queen", side, (.96, -.1), -.35 + math.pi)
        army(look, "knight", side, (-.96, -.1), .75 + math.pi)
        # The same kind of light, shadows and colours as in the app. Without
        # them the pieces look as if they stand in fog.
        block((0, 0, -.05), (30, 30, .1), "7d93a6")
        render(name, (0, 0, .5), (0, -1, .55), 7.4, 88, {"colour": "fff4e4", "strength": 3.1}, .32, (.62, -.45, 0))
        return
    look = next(p for p in LOOKS["places"] if p["id"] == which)
    for x in range(8):
        for y in range(8):
            block((x - 3.5, y - 3.5, -.05), (1, 1, .1), look["dark" if (x + y) % 2 == 0 else "light"])
    world(look)
    classic = LOOKS["armies"][0]
    for role, side, at in (("king", "white", (.5, -2.5)), ("pawn", "white", (-1.5, -1.5)), ("knight", "white", (2.5, -.5)),
                           ("queen", "black", (-.5, 2.5)), ("pawn", "black", (1.5, 1.5)), ("rook", "black", (-3.5, 3.5))):
        army(classic, role, side, at, 0)
    render(name, (0, .9, 0), (-.35, -1, float(os.environ.get("TILT", .62))), float(os.environ.get("FAR", 19)), 42, look["lamp"], look["lamp"]["ambient"])


names = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
for name in names or [*(f"place_{p['id']}" for p in LOOKS["places"]), *(f"army_{a['id']}_{side}" for a in LOOKS["armies"] for side in SIDES)]:
    picture(name)
