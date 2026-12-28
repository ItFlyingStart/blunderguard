"""Checks whether the pieces of an army can be told apart by their shadow alone.

Usage: blender -b --factory-startup -P art/silhouettes.py -- FOLDER|--test [army ...]

Renders every piece in black, as large as in the game and from the same place,
and compares each pair by the part of their black area that they share:
1 is the same shape, 0 has nothing in common. Every piece stands on the same
round foot, which from above is most of its shadow and tells nothing. So the
score that counts leaves the foot out. Own pieces are seen from behind and
those of the opponent from the front; the worse of the two counts.
FOLDER gets silhouettes.md with the scores, the most confusing army first, and
for each army a picture: king, queen, bishop, knight, rook and pawn, from behind,
from the front, and both again as small as on a phone.
"""

import json
import math
import os
import sys
import tempfile

import bpy
import numpy as np
from mathutils import Vector

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FOLDER = os.path.join(ROOT, "assets", "board3d")
ROLES = ("king", "queen", "bishop", "knight", "rook", "pawn")
DEGREES = 54  # BoardView.angled
SIZE = 352  # Pixels for a picture that is SPAN squares wide.
SPAN = 2.0
SMALL = 4  # How many times smaller it is on a phone.


def overlap(a, b):
    """Shared area divided by the total area of two shapes, which are masks."""
    total = np.logical_or(a, b).sum()
    return float(np.logical_and(a, b).sum() / total) if total else 0.0


def test():
    shape = np.zeros((8, 8), bool)
    shape[1:4, 1:4] = True
    other = np.zeros((8, 8), bool)
    other[5:7, 5:7] = True
    half = shape.copy()
    half[1:4, 1] = False
    assert overlap(shape, shape) == 1
    assert overlap(shape, other) == 0
    assert abs(overlap(shape, half) - 6 / 9) < 1e-9
    assert overlap(other * False, other * False) == 0
    print("OK: overlap")


def setup():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    camera = scene.camera = bpy.data.objects.new("camera", bpy.data.cameras.new("camera"))
    scene.collection.objects.link(camera)
    pitch = math.radians(DEGREES)
    away = Vector((0, -math.cos(pitch), math.sin(pitch)))
    # Far away with a long lens is close to how one piece looks in the game.
    camera.location = away * 21 + Vector((0, 0, .5))
    camera.rotation_euler = (-away).to_track_quat("-Z", "Y").to_euler()
    camera.data.type, camera.data.ortho_scale = "ORTHO", SPAN
    scene.render.engine = "BLENDER_WORKBENCH"
    scene.render.film_transparent = True
    scene.render.resolution_x = scene.render.resolution_y = SIZE
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGBA"


def shape(role):
    """Which pixels the piece covers."""
    for thing in bpy.data.objects:
        if thing.type == "MESH":
            thing.hide_render = thing.name.split(".")[0].split("_")[0] != role
    path = os.path.join(tempfile.gettempdir(), f"silhouette-{os.getpid()}.png")
    bpy.context.scene.render.filepath = path
    bpy.ops.render.render(write_still=True)
    image = bpy.data.images.load(path)
    pixels = np.array(image.pixels[:]).reshape(SIZE, SIZE, 4)[::-1, :, 3] > .5
    bpy.data.images.remove(image)
    os.remove(path)
    return pixels


def sheet(path, shapes):
    large = np.hstack(shapes)[SIZE // 8:SIZE * 7 // 8]
    small = np.hstack([s.reshape(SIZE // SMALL, SMALL, SIZE // SMALL, SMALL).mean((1, 3)) for s in shapes])
    # Behind and front above each other, and beside them the same on a phone.
    half = large.shape[1] // 2
    page = np.zeros((large.shape[0] * 2, half + small.shape[1] // 2))
    for i in (0, 1):
        page[i * large.shape[0]:(i + 1) * large.shape[0], :half] = large[:, i * half:(i + 1) * half]
        top = i * large.shape[0] + large.shape[0] // 2 - small.shape[0] // 2
        page[top:top + small.shape[0], half:] = small[:, i * small.shape[1] // 2:(i + 1) * small.shape[1] // 2]
    height, width = page.shape
    image = bpy.data.images.new("sheet", width, height)
    pixels = np.ones((height, width, 4), np.float32)
    pixels[..., :3] = 1 - page[::-1, :, None]
    image.pixels = pixels.ravel()
    image.filepath_raw, image.file_format = path, "PNG"
    image.save()


def ranking(path, result):
    limit = max(result["classic"][0].values()) if "classic" in result else 1
    lines = ["# Silhouettes", "", "Made by `art/silhouettes.py`. The part of the black area that two pieces share, without",
             "their round foot: 1 is the same shape. The most confusing army comes first.", "",
             "| Army | Most alike | Second | Third | Average | Most alike with foot |", "|---|---|---|---|---|---|"]
    for name, (pairs, whole) in sorted(result.items(), key=lambda x: -max(x[1][0].values())):
        top = sorted(pairs.items(), key=lambda x: -x[1])[:3]
        lines.append(f"| {name} | " + " | ".join(f"{k} {v:.2f}" for k, v in top) + f" | {np.mean(list(pairs.values())):.2f} | {max(whole.values()):.2f} |")
    lines += ["", f"The target is at most {limit:.2f}, the most alike pair of the classic pieces.", ""]
    with open(path, "w", encoding="utf8", newline="\n") as file:
        file.write("\n".join(lines))


def main(out, names):
    os.makedirs(out, exist_ok=True)
    result = {}
    for name in names:
        setup()
        bpy.ops.import_scene.gltf(filepath=os.path.join(FOLDER, f"army_{name}.glb"))
        views = []
        # The app turns every piece a little; see BoardScene._facing.
        for turn in (-.45, math.pi):
            for thing in bpy.data.objects:
                if thing.type == "MESH":
                    thing.rotation_mode = "XYZ"
                    thing.rotation_euler.z += turn
            views.append({role: shape(role) for role in ROLES})
        bpy.ops.mesh.primitive_cylinder_add(vertices=48, radius=.38, depth=.16, location=(0, 0, .08))
        bpy.context.object.name = "foot"
        foot = shape("foot")
        whole, above = ({f"{a}-{b}": max(overlap(v[a] & keep, v[b] & keep) for v in views)
                         for i, a in enumerate(ROLES) for b in ROLES[i + 1:]} for keep in (np.ones_like(foot), ~foot))
        result[name] = above, whole
        top = sorted(above, key=lambda k: -above[k])[:4]
        print("ARMY", name, *(f"{k} {above[k]:.2f}" for k in top), f"with foot {max(whole.values()):.2f}")
        sheet(os.path.join(out, f"silhouette-{name}.png"), [s for v in views for s in v.values()])
    if len(names) > 1:
        ranking(os.path.join(out, "silhouettes.md"), result)


if __name__ == "__main__":
    out, *names = sys.argv[sys.argv.index("--") + 1:]
    if out == "--test":
        test()
    else:
        with open(os.path.join(FOLDER, "looks.json"), encoding="utf8") as file:
            main(out, names or [a["id"] for a in json.load(file)["armies"]])
