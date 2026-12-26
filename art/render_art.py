"""Models and renders the pictures in the app.

Usage: blender -b --factory-startup -P art/render_art.py -- SCENE out.png [samples] [percent]
where SCENE is one of the names in assets/images.
"""

import math
import os
import sys

import bpy
import numpy as np
from mathutils import Vector

sys.path.append(os.path.dirname(os.path.abspath(__file__)))
from shapes import FOOT, KING, PAWN, QUEEN, ROOK, knight_head, turned  # noqa: E402

args = sys.argv[sys.argv.index("--") + 1 :]
scene_name, out = args[:2]
samples = int(args[2]) if len(args) > 2 else 256
percent = int(args[3]) if len(args) > 3 else 100


def linear(hex_colour):
    parts = [int(hex_colour[i : i + 2], 16) / 255 for i in (0, 2, 4)]
    return [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in parts] + [1]


NAVY = linear("091522")
EMERALD = linear("43c6ad")

def material(name, colour, metallic, roughness, coat=0.0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    shader = m.node_tree.nodes["Principled BSDF"]
    shader.inputs["Base Color"].default_value = colour
    shader.inputs["Metallic"].default_value = metallic
    shader.inputs["Roughness"].default_value = roughness
    shader.inputs["Coat Weight"].default_value = coat
    return m


bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
gold = material("gold", linear("e6b85a"), 1, .27)
dark = material("dark", linear("16293d"), .3, .3, .5)
steel = material("steel", linear("6f93b8"), .9, .25)

def light(place, target, size, power, colour):
    data = bpy.data.lights.new("light", "AREA")
    data.shape, data.size, data.energy, data.color = "DISK", size, power, colour[:3]
    lamp = bpy.data.objects.new("light", data)
    scene.collection.objects.link(lamp)
    lamp.location = place
    lamp.rotation_euler = (Vector(target) - Vector(place)).to_track_quat("-Z", "Y").to_euler()


def camera(place, target, focus, fstop, size, lens=62):
    data = bpy.data.cameras.new("camera")
    scene.camera = bpy.data.objects.new("camera", data)
    scene.collection.objects.link(scene.camera)
    scene.camera.location = place
    scene.camera.rotation_euler = (Vector(target) - Vector(place)).to_track_quat("-Z", "Y").to_euler()
    data.lens = lens
    data.dof.use_dof, data.dof.focus_distance, data.dof.aperture_fstop = True, focus, fstop
    scene.render.resolution_x, scene.render.resolution_y = size


def board():
    """A chessboard as far as the eye can see, softly reflecting."""
    bpy.ops.mesh.primitive_plane_add(size=80)
    floor = bpy.context.object
    look = material("board", NAVY, 0, .16, .3)
    nodes, links = look.node_tree.nodes, look.node_tree.links
    checker, where, turn = (nodes.new(f"ShaderNode{n}") for n in ("TexChecker", "TexCoord", "Mapping"))
    checker.inputs["Color1"].default_value = linear("4a5866")
    checker.inputs["Color2"].default_value = linear("0a1420")
    checker.inputs["Scale"].default_value = 1 / 2.3
    turn.inputs["Rotation"].default_value[2] = math.radians(24)
    turn.inputs["Location"].default_value = (1.15, 1.15, .5)
    links.new(where.outputs["Object"], turn.inputs["Vector"])
    links.new(turn.outputs["Vector"], checker.inputs["Vector"])
    links.new(checker.outputs["Color"], nodes["Principled BSDF"].inputs["Base Color"])
    floor.data.materials.append(look)


def studio():
    light((-4.5, -5, 5.5), (0, 0, 1.6), 3.0, 620, linear("ffe2b0"))
    light((4, 3.2, 4.2), (0, 0, 1.8), 1.6, 620, linear("ffc266"))
    light((-3.2, 3.5, 3.0), (0, 0, 1.9), 1.6, 90, EMERALD)
    light((1.5, -8, 3.5), (0, 0, 1.4), 6.0, 330, linear("ffd9a0"))
    light((-3, 12, 5), (-2, 6, 1.5), 5.0, 520, linear("4d86c0"))


def banner():
    """The subject stands on the right; the left is for words."""
    camera((-1.55, -9.6, 2.05), (-1.55, 0, 1.56), 9.45, .24, (1440, 810))


def square():
    camera((0, -10.5, 3.6), (0, 0, 1.55), 10.4, .5, (720, 720))


def home():
    knight = [knight_head(), turned("base", [*FOOT, (.74, .56), (.80, .60), (.80, .68), (.72, .72)], gold)]
    knight[0].data.materials.append(gold)
    knight[0].location = (-.02, 0, .74)
    pivot = bpy.data.objects.new("pivot", None)
    scene.collection.objects.link(pivot)
    for part in knight:
        part.parent = pivot
    pivot.rotation_euler.z = math.radians(24)
    turned("king", KING, dark, (-1.1, 5.6, 0))
    turned("rook", ROOK, dark, (-4.4, 6.6, 0))
    turned("pawn", PAWN, dark, (3.0, 4.4, 0))
    turned("pawn", PAWN, dark, (-6.9, 5.2, 0))
    board(), studio(), banner()


def solid(name, outline, depth, look, holes=()):
    """A flat shape with thickness and rounded edges, standing upright."""
    curve = bpy.data.curves.new(name, "CURVE")
    curve.dimensions, curve.fill_mode = "2D", "BOTH"
    curve.extrude, curve.bevel_depth, curve.bevel_resolution = depth / 2, .05, 4
    for line in (outline, *holes):
        path = curve.splines.new("POLY")
        path.points.add(len(line) - 1)
        for point, (x, y) in zip(path.points, line):
            point.co = (x, y, 0, 1)
        path.use_cyclic_u = True
    curve.materials.append(look)
    shape = bpy.data.objects.new(name, curve)
    scene.collection.objects.link(shape)
    shape.rotation_euler = (math.radians(90), 0, 0)
    return shape


def notation():
    """The address of a square, in letters as tall as a pawn."""
    bpy.ops.object.text_add(location=(-.12, 0, .06), rotation=(math.radians(90), 0, math.radians(10)))
    text = bpy.context.object
    text.data.body, text.data.align_x, text.data.size = "e4", "CENTER", 2.5
    text.data.extrude, text.data.bevel_depth, text.data.bevel_resolution = .2, .045, 4
    text.data.materials.append(gold)
    turned("pawn", PAWN, steel, (-1.9, 3.4, 0))
    turned("rook", ROOK, dark, (-5.0, 6.6, 0))
    turned("king", KING, dark, (2.6, 5.4, 0))
    board(), studio(), banner()


def lessons():
    """A pawn that has studied."""
    turned("pawn", PAWN, gold, (0, 0, 0), 1.08)
    cap = bpy.data.objects.new("cap", None)
    scene.collection.objects.link(cap)
    cloth = material("cloth", linear("1f5a96"), 0, .5)
    bpy.ops.mesh.primitive_cylinder_add(radius=.42, depth=.3, vertices=64, location=(0, 0, 0))
    skull = bpy.context.object
    bpy.ops.mesh.primitive_cube_add(size=1, location=(0, 0, .17), rotation=(0, 0, math.radians(38)), scale=(1.35, 1.35, .06))
    top = bpy.context.object
    bpy.ops.mesh.primitive_uv_sphere_add(radius=.07, location=(0, 0, .22))
    button = bpy.context.object
    corner = Vector((.955 * math.cos(math.radians(-7)), .955 * math.sin(math.radians(-7)), 0)) * .93
    cord = turned("cord", [(.022, 0), (.022, corner.length)], gold, (0, 0, .225))
    cord.rotation_euler = (0, math.radians(90), math.radians(-7))
    tassel = turned("tassel", [(.09, 0), (.075, .3), (.05, .36), (.022, .4), (.022, .78)], gold, (corner.x, corner.y, -.55))
    for part, look in ((skull, cloth), (top, cloth), (button, gold)):
        part.data.materials.append(look)
        bevel = part.modifiers.new("bevel", "BEVEL")
        bevel.width, bevel.segments = .015, 3
    for part in (skull, top, button, cord, tassel):
        part.parent = cap
    cap.location, cap.rotation_euler = (0, 0, 2.3), (math.radians(10), math.radians(-6), 0)
    turned("queen", QUEEN, dark, (-1.9, 5.4, 0))
    turned("rook", ROOK, dark, (-5.0, 6.6, 0))
    turned("rook", ROOK, dark, (3.4, 5.0, 0))
    board(), studio(), banner()


def jigsaw(size=1.5):
    """One piece of a jigsaw puzzle: two tabs, two gaps."""
    h, r = size / 2, size * .17
    side = [(-h, h)]
    # A tab on the top edge, seen from left to right.
    for a in np.linspace(230, -50, 28):
        side.append((r * math.cos(math.radians(a)), h + r * .95 + r * math.sin(math.radians(a))))
    line = []
    for turn, inward in ((0, False), (1, False), (2, True), (3, True)):
        for x, y in side:
            y = 2 * h - y if inward else y
            for _ in range(turn):
                x, y = y, -x
            line.append((x, y))
    return line


def topics():
    """The piece that completes the puzzle."""
    piece = solid("piece", jigsaw(1.55), .26, gold)
    piece.location, piece.rotation_euler = (-.12, 0, 1.12), (math.radians(90), math.radians(-12), math.radians(16))
    other = solid("piece", jigsaw(1.5), .26, steel)
    other.location, other.rotation_euler = (-1.9, 2.6, .2), (math.radians(4), 0, math.radians(30))
    turned("king", KING, dark, (-2.8, 6.0, 0))
    turned("rook", ROOK, dark, (3.0, 5.0, 0))
    board(), studio(), banner()


def woodpecker():
    """Round and round the same piece."""
    turned("rook", ROOK, gold, (0, 0, 0), 1.1)
    ring = bpy.data.objects.new("ring", None)
    scene.collection.objects.link(ring)
    look = material("arrow", EMERALD, .7, .25)
    radius = 1.0
    for start in (20, 200):
        curve = bpy.data.curves.new("arrow", "CURVE")
        curve.dimensions, curve.bevel_depth, curve.bevel_resolution, curve.use_fill_caps = "3D", .075, 8, True
        angles = np.radians(np.linspace(start, start + 125, 48))
        path = curve.splines.new("POLY")
        path.points.add(len(angles) - 1)
        for point, a in zip(path.points, angles):
            point.co = (radius * math.cos(a), radius * math.sin(a), 0, 1)
        curve.materials.append(look)
        arrow = bpy.data.objects.new("arrow", curve)
        scene.collection.objects.link(arrow)
        end = angles[-1]
        tip = turned("tip", [(.21, 0), (.01, .42)], look, (radius * math.cos(end), radius * math.sin(end), 0))
        tip.rotation_euler = (math.radians(-90), 0, end)
        for part in (arrow, tip):
            part.parent = ring
    ring.location, ring.rotation_euler = (0, 0, 1.32), (math.radians(20), math.radians(-8), 0)
    turned("pawn", PAWN, dark, (-2.2, 4.4, 0))
    turned("rook", ROOK, dark, (-5.0, 6.6, 0))
    turned("king", KING, dark, (3.0, 5.4, 0))
    board(), studio(), banner()


def ahead():
    """A queen, and where she will be in two moves."""
    turned("queen", QUEEN, gold, (.2, 0, 0), .86)
    for i, place in enumerate(((-1.15, 1.7, 0), (-2.7, 3.6, 0))):
        ghost = material("ghost", linear("6db3ff"), 0, .2)
        shader = ghost.node_tree.nodes["Principled BSDF"]
        shader.inputs["Alpha"].default_value = .34 - .12 * i
        shader.inputs["Emission Color"].default_value = linear("6db3ff")
        shader.inputs["Emission Strength"].default_value = .55
        turned("ghost", QUEEN, ghost, place, .86)
    turned("rook", ROOK, dark, (3.2, 5.0, 0))
    board(), studio(), banner()


def champions():
    """The cup."""
    turned("cup", [(.62, 0), (.64, .05), (.64, .28), (.56, .34), (.30, .42), (.16, .62), (.13, .82), (.20, .92),
                   (.20, .98), (.13, 1.04), (.30, 1.16), (.58, 1.36), (.74, 1.68), (.80, 2.1), (.84, 2.5),
                   (.88, 2.54), (.80, 2.54), (.74, 2.1), (.66, 1.72), (.01, 1.4)], gold, (0, 0, 0), 1.06)
    for side in (-1, 1):
        bpy.ops.mesh.primitive_torus_add(major_radius=.34, minor_radius=.055, major_segments=64, minor_segments=16,
                                         location=(side * .88, 0, 2.1), rotation=(math.radians(90), 0, 0))
        handle = bpy.context.object
        handle.scale = (.8, 1.25, 1)
        handle.data.materials.append(gold)
        handle.data.shade_smooth()
    turned("king", KING, steel, (-2.0, 3.6, 0))
    turned("king", KING, dark, (3.0, 5.4, 0))
    turned("pawn", PAWN, dark, (-5.0, 6.0, 0))
    board(), studio(), banner()


def play():
    """Two kings face to face."""
    turned("king", KING, gold, (.45, 0, 0), .88)
    turned("king", KING, steel, (-1.5, 1.7, 0), .88)
    turned("pawn", PAWN, dark, (-4.6, 5.4, 0))
    turned("pawn", PAWN, dark, (3.4, 4.6, 0))
    board(), studio(), banner()


def review():
    """A fallen king under a magnifying glass."""
    king = turned("king", KING, steel, (-1.9, .5, .99))
    king.rotation_euler = (0, math.radians(99.7), math.radians(-12))
    frame = bpy.data.objects.new("glass", None)
    scene.collection.objects.link(frame)
    bpy.ops.mesh.primitive_torus_add(major_radius=.98, minor_radius=.1, major_segments=96, minor_segments=24)
    ring = bpy.context.object
    bpy.ops.mesh.primitive_cylinder_add(radius=.94, depth=.05, vertices=96)
    lens = bpy.context.object
    clear = material("lens", (1, 1, 1, 1), 0, 0)
    clear.node_tree.nodes["Principled BSDF"].inputs["Transmission Weight"].default_value = 1
    clear.node_tree.nodes["Principled BSDF"].inputs["IOR"].default_value = 1.12
    clear.node_tree.nodes["Principled BSDF"].inputs["Specular IOR Level"].default_value = 0
    lens.data.materials.append(clear)
    handle = turned("handle", [(.08, 0), (.08, .22), (.13, .26), (.15, .5), (.17, 1.3), (.14, 1.42), (.01, 1.45)], gold)
    handle.rotation_euler = (math.radians(90), 0, math.radians(62))
    handle.location = (1.02 * math.sin(math.radians(62)), -1.02 * math.cos(math.radians(62)), 0)
    for part in (ring, lens, handle):
        part.parent = frame
    ring.data.materials.append(gold)
    ring.data.shade_smooth()
    frame.location, frame.rotation_euler = (.62, -1.1, 1.22), (math.radians(80), 0, math.radians(-8))
    board(), studio(), square()


def progress():
    """Ever stronger pieces on ever higher steps."""
    for x, height, profile in ((-1.65, .5, PAWN), (0, 1.1, ROOK), (1.65, 1.7, KING)):
        bpy.ops.mesh.primitive_cube_add(size=1, location=(x, 0, height / 2), scale=(1.5, 1.5, height))
        step = bpy.context.object
        step.data.materials.append(dark)
        bevel = step.modifiers.new("bevel", "BEVEL")
        bevel.width, bevel.segments = .05, 4
        turned("piece", profile, gold, (x, 0, height), .62)
    board(), studio(), square()


def badge():
    """An empty shield; the app puts a symbol on it."""
    def curve(a, b, c, n=24):
        return [tuple((1 - t) ** 2 * p + 2 * t * (1 - t) * q + t * t * r for p, q, r in zip(a, b, c))
                for t in np.linspace(0, 1, n, endpoint=False)]

    line = [(256, 92), (386, 138), *curve((374, 282), (360, 368), (256, 420)),
            *curve((256, 420), (152, 368), (138, 282)), (138, 282), (126, 138)]
    outer = [((x - 256) / 160, (256 - y) / 160) for x, y in line]
    inner = [(x * .82, y * .82) for x, y in outer]
    n = len(outer)
    verts = [(x, d, z) for ring, d in ((outer, -.16), (inner, -.16), (outer, .16), (inner, .16)) for x, z in ring]
    faces = []
    for i in range(n):
        j = (i + 1) % n
        for a, b in ((0, n), (n, 3 * n), (3 * n, 2 * n), (2 * n, 0)):
            faces.append((a + i, b + i, b + j, a + j))
    for name, points, sides, look in (
        ("rim", verts, faces, gold),
        ("enamel", [(x, -.06, z) for x, z in inner], [tuple(range(n))], material("enamel", linear("1f5a96"), 0, .75)),
    ):
        mesh = bpy.data.meshes.new(name)
        mesh.from_pydata(points, [], sides)
        mesh.materials.append(look)
        part = bpy.data.objects.new(name, mesh)
        scene.collection.objects.link(part)
        if name == "rim":
            bevel = part.modifiers.new("bevel", "BEVEL")
            bevel.width, bevel.segments = .06, 5
            bevel.angle_limit = math.radians(40)
            mesh.shade_smooth()
    light((-3, -5, 4), (0, 0, 0), 2.5, 300, linear("fff0d0"))
    light((3, -4, -2), (0, 0, 0), 2.5, 160, linear("ffc266"))
    light((0, -9, 1), (0, 0, 0), 6.0, 60, linear("ffd9a0"))
    camera((0, -9, 0), (0, 0, 0), 9, 16, (256, 256), 145)
    scene.render.film_transparent = True


world = bpy.data.worlds.new("night")
scene.world = world
world.use_nodes = True
world.node_tree.nodes["Background"].inputs[0].default_value = NAVY
{"home": home, "notation": notation, "lessons": lessons, "topics": topics, "woodpecker": woodpecker, "ahead": ahead,
 "champions": champions, "play": play, "review": review, "progress": progress, "badge": badge}[scene_name]()

scene.render.engine = "CYCLES"
preferences = bpy.context.preferences.addons["cycles"].preferences
for kind in ("OPTIX", "CUDA"):
    try:
        preferences.compute_device_type = kind
        preferences.get_devices()
        if any(d.type == kind for d in preferences.devices):
            for d in preferences.devices:
                d.use = d.type == kind
            scene.cycles.device = "GPU"
            break
    except TypeError:
        pass
scene.cycles.samples = samples
scene.cycles.use_denoising = True
scene.view_settings.view_transform = "AgX"
scene.view_settings.look = "AgX - Medium High Contrast"
scene.view_settings.exposure = .35
scene.render.resolution_percentage = percent
scene.render.filepath = out
scene.render.image_settings.file_format = "PNG"
bpy.ops.render.render(write_still=True)
