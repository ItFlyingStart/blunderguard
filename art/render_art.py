"""Models and renders the pictures in the app.

Usage: blender -b --factory-startup -P art/render_art.py -- SCENE out.png [samples] [percent]
where SCENE is one of the names in assets/images.
"""

import math
import sys

import bpy
import numpy as np
from mathutils import Vector

args = sys.argv[sys.argv.index("--") + 1 :]
scene_name, out = args[:2]
samples = int(args[2]) if len(args) > 2 else 256
percent = int(args[3]) if len(args) > 3 else 100


def linear(hex_colour):
    parts = [int(hex_colour[i : i + 2], 16) / 255 for i in (0, 2, 4)]
    return [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in parts] + [1]


NAVY = linear("091522")
EMERALD = linear("43c6ad")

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


def turned(name, profile, material, place=(0, 0, 0), size=1.0):
    """A piece as made on a lathe; the profile is (radius, height)."""
    line = profile
    segments = 96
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
    bevel.width, bevel.segments, bevel.angle_limit = .025, 4, math.radians(25)
    mesh.shade_smooth()
    mesh.materials.append(material)
    return piece


def arc(radius, z, start=-90, end=90, n=12):
    return [(radius * math.cos(math.radians(a)), z + radius * math.sin(math.radians(a)))
            for a in np.linspace(start, end, n)]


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

FOOT = [(.98, 0), (1.0, .06), (1.0, .2), (.93, .27), (.84, .30), (.84, .38), (.78, .46), (.74, .5)]
PAWN = [*FOOT, (.5, .62), (.36, .95), (.30, 1.25), (.30, 1.32), (.48, 1.36), (.48, 1.43), (.28, 1.48), *arc(.40, 1.78, -50, 88)]
ROOK = [*FOOT, (.60, .62), (.52, 1.0), (.49, 1.45), (.64, 1.55), (.66, 1.62), (.66, 2.05), (.48, 2.05), (.48, 1.9), (.01, 1.9)]
QUEEN = [*FOOT, (.58, .7), (.40, 1.2), (.33, 1.75), (.33, 1.9), (.54, 1.95), (.54, 2.03), (.36, 2.1), (.40, 2.3), (.62, 2.75), (.50, 2.72), (.30, 2.86), (.12, 2.92), *arc(.15, 3.04, -40, 88)]
KING = [*FOOT, (.58, .7), (.42, 1.2), (.35, 1.8), (.35, 1.95), (.56, 2.0), (.56, 2.08), (.38, 2.14), (.42, 2.3), (.56, 2.72), (.44, 2.82), (.12, 2.95), (.12, 3.05), (.05, 3.2), (.05, 3.4), (.01, 3.41)]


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
