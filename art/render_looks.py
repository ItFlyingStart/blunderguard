"""Renders the pictures of the theme chooser from the same models and colours as the app.

Usage: blender -b --factory-startup -P art/render_looks.py -- place_winter army_robots ...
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


def army(look, role, side, at, turn):
    load(f"army_{look['id']}", {"side": SIDES[side], **look.get(side, {})}, role, at, turn)


def block(at, size, colour):
    bpy.ops.mesh.primitive_cube_add(size=1, location=at, scale=size)
    bpy.context.object.data.materials.append(paint(colour))


def render(name, target, direction, distance, lens, lamp, ambient):
    scene = bpy.context.scene
    camera = bpy.data.objects.new("camera", bpy.data.cameras.new("camera"))
    scene.collection.objects.link(camera)
    scene.camera = camera
    direction = Vector(direction).normalized()
    camera.location = Vector(target) + direction * distance
    camera.rotation_euler = (-direction).to_track_quat("-Z", "Y").to_euler()
    camera.data.lens = lens
    bpy.ops.object.light_add(type="SUN", rotation=(.65, .3, .3))
    sun = bpy.context.object.data
    sun.energy, sun.color, sun.angle = lamp["strength"], linear(lamp["colour"])[:3], .05
    world = scene.world = bpy.data.worlds.new("world")
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs[0].default_value = (.85, .92, 1, 1)
    world.node_tree.nodes["Background"].inputs[1].default_value = ambient
    scene.render.engine = "BLENDER_EEVEE"
    scene.eevee.taa_render_samples = 32
    scene.view_settings.view_transform = "Standard"
    scene.render.film_transparent = True
    scene.render.resolution_x, scene.render.resolution_y = 420, 280
    scene.render.image_settings.file_format = "WEBP"
    scene.render.image_settings.color_mode = "RGBA"
    scene.render.image_settings.quality = 78
    scene.render.filepath = os.path.join(ROOT, "assets", "images", "board3d", f"{name}.webp")
    bpy.ops.render.render(write_still=True)


def picture(name):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    kind, which = name.split("_", 1)
    if kind == "army":
        look = next(a for a in LOOKS["armies"] if a["id"] == which)
        army(look, "king", "white", (0, .15), -.35 + math.pi)
        army(look, "knight", "black", (-.98, -.1), .75 + math.pi)
        army(look, "queen", "black", (.98, -.1), -.35 + math.pi)
        render(name, (0, 0, .56), (0, -1, .3), 7, 74, {"colour": "ffffff", "strength": 3}, .7)
        return
    look = next(p for p in LOOKS["places"] if p["id"] == which)
    for x in range(8):
        for y in range(8):
            block((x - 3.5, y - 3.5, -.05), (1, 1, .1), look["dark" if (x + y) % 2 == 0 else "light"])
    block((0, 0, -.17), (8.7, 8.7, .3), look["frame"])
    if look.get("colours"):
        load(name, look["colours"])
    classic = LOOKS["armies"][0]
    for role, side, at in (("king", "white", (.5, -2.5)), ("pawn", "white", (-1.5, -1.5)), ("knight", "white", (2.5, -.5)),
                           ("queen", "black", (-.5, 2.5)), ("pawn", "black", (1.5, 1.5)), ("rook", "black", (-3.5, 3.5))):
        army(classic, role, side, at, 0)
    render(name, (0, .9, 0), (-.35, -1, .62), 17, 42, look["lamp"], look["lamp"]["ambient"])


names = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
for name in names or [*(f"place_{p['id']}" for p in LOOKS["places"]), *(f"army_{a['id']}" for a in LOOKS["armies"])]:
    picture(name)
