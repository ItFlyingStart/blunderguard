"""What the worlds of the 3D board are built from.

Every part is painted: its colours, with the shade in its corners, are stored in
the vertices. The app then needs only one material for each kind of surface:
solid, shine, leaf, water, glow, molten, veil, frame and trim. Anything that
stands somewhere more than once is stored once, with all its places.
"""

import math
import random

import bpy
import numpy as np
from mathutils import Matrix, Vector, noise
from mathutils.bvhtree import BVHTree

import figures
from figures import ball, box, lathe, mesh_part, parts, plate, rod, tube

FLOOR = -.33  # Where the board's frame ends.
EDGE = 4.35
RADIUS = 15.5  # Where the world ends.
# Anything outside the board may rise this much for each unit of distance. Then
# it can never come between the camera and the board.
SIGHT = .5

chance = random.Random(7)
taken = []
palette = {}
KINDS = {}
AROUND, OUTWARD = 144, 30


def colours(solid=None, **kinds):
    """The colours of this world, for each kind of surface."""
    for kind, mine in {"solid": solid or {}, **kinds}.items():
        for name, colour in mine.items():
            palette[name] = np.array([(int(colour[i:i + 2], 16) / 255) ** 2.2 for i in (0, 2, 4)])
            KINDS[name] = kind


def beyond(x, y):
    """How far a place is from the board."""
    return math.hypot(max(abs(x) - EDGE, 0), max(abs(y) - EDGE, 0))


def bumps(x, y, size=.35, seed=3):
    return noise.noise((x * size, y * size, seed))


def smooth(a, b, x):
    t = min(max((x - a) / (b - a), 0), 1)
    return t * t * (3 - 2 * t)


def blend(a, b, t):
    a, b = (palette[c] if isinstance(c, str) else c for c in (a, b))
    return a + (b - a) * min(max(t, 0), 1)


# --- Joining parts, with their colours. ---

def finish(model, angle=34, sway=.4):
    """Joins the parts made so far into one object for each kind of surface."""
    kinds = {}
    bpy.context.view_layer.update()
    for part in parts:
        kinds.setdefault(KINDS.get(part["slot"], "solid"), []).append(part)
    parts.clear()
    made = []
    for kind, mine in sorted(kinds.items()):
        bpy.ops.object.select_all(action="DESELECT")
        for part in mine:
            part.select_set(True)
        bpy.context.view_layer.objects.active = mine[0]
        bpy.ops.object.convert(target="MESH")
        for part in mine:
            paint(part)
        if len(mine) > 1:
            bpy.ops.object.join()
        whole = bpy.context.object
        whole.data.transform(whole.matrix_world)
        whole.matrix_world = Matrix()
        whole.name = whole.data.name = f"{model}_{kind}"
        whole.data.materials.clear()
        if kind == "leaf":
            bpy.ops.object.shade_smooth()
            for v, c in zip(whole.data.vertices, whole.data.color_attributes["Color"].data):
                c.color[3] = min(1, max(0, v.co.z) * sway) if c.color[3] == 1 else c.color[3]
        elif "flat" not in whole:
            bpy.ops.object.shade_smooth_by_angle(angle=math.radians(angle))
            bpy.ops.object.convert(target="MESH")
        made.append(whole)
    return made


def paint(part):
    mesh = part.data
    if "Color" in mesh.color_attributes:
        return
    layer = mesh.color_attributes.new("Color", "FLOAT_COLOR", "POINT")
    colour = palette[part["slot"]] * chance.uniform(.86, 1.1)
    n = len(mesh.vertices)
    out = np.ones((n, 4))
    if KINDS[part["slot"]] in ("frame", "trim"):
        layer.data.foreach_set("color", out.ravel())
        return
    out[:, :3] = colour
    spots = [part.matrix_world @ v.co for v in mesh.vertices]
    out[:, :3] *= np.array([1 + noise.noise(p * 2.3) * .2 for p in spots])[:, None]
    if cap := part.get("cap"):
        turn = part.matrix_world.to_3x3()
        for i, v in enumerate(mesh.vertices):
            up = (turn @ v.normal).normalized().z + noise.noise(spots[i] * 4) * .35
            out[i, :3] = blend(out[i, :3], cap, smooth(.35, .75, up))
    layer.data.foreach_set("color", np.clip(out, 0, 1).ravel())


def capped(name, first=0):
    """Snow, moss or sand lies on top of the parts made since [first]."""
    for part in parts[first:]:
        part["cap"] = name


def shade(objects, others=(), reach=2.2, rays=20):
    """Darkens what little light reaches; the board counts as well."""
    points, faces = [], []

    def include(thing):
        start = len(points)
        points.extend(thing.matrix_world @ v.co for v in thing.data.vertices)
        faces.extend([start + k for k in p.vertices] for p in thing.data.polygons)

    for thing in (*objects, *others):
        if not thing.name.split("_")[-1].startswith(("water", "veil", "glow")):
            include(thing)
    e, start = EDGE + .3, len(points)
    points.extend(Vector((x * e, y * e, z)) for z in (-1, -.05) for x, y in ((-1, -1), (1, -1), (1, 1), (-1, 1)))
    faces.extend([start + k for k in f] for f in ((4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)))
    tree = BVHTree.FromPolygons(points, faces)
    golden = math.pi * (3 - math.sqrt(5))
    way = []
    for i in range(rays):
        z = math.sqrt((i + .5) / rays)
        r = math.sqrt(1 - z * z)
        way.append(Vector((r * math.cos(i * golden), r * math.sin(i * golden), z)))
    for thing in objects:
        kind = thing.name.split("_")[-1].split(".")[0]
        if kind in ("water", "veil", "glow", "molten"):
            continue
        layer = thing.data.color_attributes["Color"]
        for v, c in zip(thing.data.vertices, layer.data):
            normal = v.normal.copy()
            if kind == "leaf":
                normal = (normal * (1 if normal.z >= 0 else -1) + Vector((0, 0, 1))).normalized()
            turn = Vector((0, 0, 1)).rotation_difference(normal)
            at = v.co + normal * .015
            light = 0
            for w in way:
                hit = tree.ray_cast(at, turn @ w, reach)[3]
                light += 1 if hit is None else min(1, hit / reach) * .8
            light /= rays
            r, g, b, a = c.color
            dark = .38 + .62 * light
            # Shade is a little cooler than light.
            c.color = (r * dark ** 1.15, g * dark ** 1.05, b * dark, a if kind == "leaf" else light)


# --- The land. ---

land = [None]


def flattened(height, spots):
    """The same land, but level at (x, y, radius), and on the other side."""
    spots = [(way * x, way * y, r) for x, y, r in spots for way in (1, -1)]

    def level(x, y, d):
        z = height(x, y, d)
        for a, b, r in spots:
            z *= smooth(r * .95, r * 1.7, math.hypot(x - a, y - b))
        return z
    return level


def rim(i, s):
    """Runs from under the board to the round edge of the world."""
    a = i * math.tau / AROUND
    c, d = math.cos(a), math.sin(a)
    square = 4.5 / max(abs(c), abs(d))
    far = square + (RADIUS - square) * s ** 1.12
    return c * far, d * far


def ground(height, colour, soil=("soil", "stonework"), water=None, deep=.9, liquid="water", under=2.4):
    """A round piece of land: colour(x, y, d, z, steep) paints each point.

    Below the level [water] it is flooded with [liquid]."""
    def level(x, y):
        d = beyond(x, y)
        return FLOOR + min(height(x, y, d) * smooth(.25, 1.6, d), SIGHT * .8 * d)

    land[0] = level
    spots = [rim(i, j / OUTWARD) for j in range(OUTWARD + 1) for i in range(AROUND)]
    points = [(x, y, level(x, y)) for x, y in spots]
    paints = []
    for x, y, z in points:
        steep = math.hypot(level(x + .1, y) - z, level(x, y + .1) - z) * 10
        c = colour(x, y, beyond(x, y), z - FLOOR, steep)
        c = palette[c] if isinstance(c, str) else c
        paints.append(c * (1 + bumps(x, y, .9, 11) * .14 + bumps(x, y, 3.1, 12) * .1))
    # The side of the piece, in layers.
    edge = OUTWARD * AROUND
    for k, (down, inward, name) in enumerate(((.35, .0, soil[0]), (.36, .05, soil[1]), (under * .6, .3, soil[1]), (under, 1.6, soil[0]))):
        for i in range(AROUND):
            x, y, z = points[edge + i]
            n = 1 - (inward + (.35 * bumps(x * 2, y * 2, .8, 20 + k) if k > 1 else 0)) / RADIUS
            points.append((x * n, y * n, min(z, FLOOR) - down * (1 + .25 * bumps(x, y, .5, 30))))
            paints.append(palette[name] * (.9 + .25 * bumps(x, y, 1.4, k)))
    faces = [(j * AROUND + i, j * AROUND + (i + 1) % AROUND, (j + 1) * AROUND + (i + 1) % AROUND, (j + 1) * AROUND + i)
             for j in range(OUTWARD + 4) for i in range(AROUND)]
    painted("land", points, [f[::-1] for f in faces], paints)
    if water is None:
        return
    top = FLOOR + water
    # The land next to the board is low, but dry.
    flood = [min(max((top - z) / deep, 0), 1) if beyond(x, y) > 1.5 else 0 for x, y, z in points[:len(spots)]]
    wet = [f for f in faces[:OUTWARD * AROUND] if max(flood[k] for k in f) > 0]
    points = [(x, y, top) for x, y in spots]
    paints = [np.array((f, f, f)) for f in flood]
    painted(liquid, points, [f[::-1] for f in wet], paints)
    # The water shows its depth at the edge of the world.
    if liquid == "water":
        points, paints, faces = [], [], []
        for i in range(AROUND):
            x, y = spots[edge + i]
            points += [(x * 1.003, y * 1.003, top), (x * 1.003, y * 1.003, min(top, level(x, y)) - .02)]
            paints += [palette["sea"], palette["sea"] * .5]
            if flood[edge + i] > 0 or flood[edge + (i + 1) % AROUND] > 0:
                k = (i + 1) % AROUND
                faces.append((2 * i, 2 * i + 1, 2 * k + 1, 2 * k))
        if faces:
            painted("sea", points, faces, paints)


def painted(slot, points, faces, paints, alpha=None):
    """A part with a colour for every point."""
    used = sorted({k for f in faces for k in f})
    new = {k: i for i, k in enumerate(used)}
    part = mesh_part(slot, [points[k] for k in used], [[new[k] for k in f] for f in faces])
    layer = part.data.color_attributes.new("Color", "FLOAT_COLOR", "POINT")
    out = np.ones((len(used), 4))
    out[:, :3] = np.clip([paints[k] for k in used], 0, 1)
    if alpha is not None:
        out[:, 3] = [alpha[k] for k in used]
    layer.data.foreach_set("color", out.ravel())
    return part


# --- Putting things in their place. ---

things = []  # Everything that stands somewhere more than once.
one = []  # Everything else.


def fits(objects, place):
    """How much smaller something must be to stay out of the player's sight."""
    size = 1.0
    for thing in objects:
        for v in thing.data.vertices:
            while size > .1:
                x, y, z = place @ (v.co * size)
                if z <= SIGHT * beyond(x, y) + .01:
                    break
                size *= .93
    return size


def spot(x, y, size=1.0, turn=0.0, z=None, sink=.03):
    z = land[0](x, y) - sink if z is None else z
    return Matrix.Translation((x, y, z)) @ Matrix.Rotation(turn, 4, "Z") @ Matrix.Scale(size, 4)


count = [0]


def models(make, variants=1, sway=.4, angle=34):
    """Builds [variants] of something around the origin, to be put in places."""
    out = []
    waiting = parts[:]
    parts.clear()
    for _ in range(variants):
        count[0] += 1
        make()
        made = finish(f"{make.__name__.replace('_', '')}{count[0]}", angle, sway)
        shade(made, reach=1.2)
        out.append(made)
        for thing in made:
            thing.hide_render = True
    parts.extend(waiting)
    return out


def put(model, x, y, size=1.0, turn=0.0, radius=None, z=None, sink=.03):
    """Puts one of [model] somewhere; [model] can also be a function."""
    if callable(model):
        model = models(model)
    made = chance.choice(model)
    place = spot(x, y, size, turn, z, sink)
    place = place @ Matrix.Scale(fits(made, place), 4)
    for thing in made:
        copy = bpy.data.objects.new(f"{thing.name}.{len(things):03}", thing.data)
        bpy.context.collection.objects.link(copy)
        copy.matrix_world = place
        things.append(copy)
    taken.append((x, y, size * .45 if radius is None else radius))


def both(model, x, y, size=1.0, turn=0.0, radius=None, **more):
    """The same on both sides, because either player can sit there."""
    if callable(model):
        model = models(model)
    put(model, x, y, size, turn, radius, **more)
    put(model, -x, -y, size, turn + math.pi, radius, **more)


def scatter(amount, model, sizes, tall, reach=9.5, near=.55, wide=.4, where=None, sink=.03):
    """Puts things all around, more of them close to the board.

    [tall] and [wide] are the height and radius of something of size 1."""
    if callable(model):
        model = models(model, 3)
    left, tries = amount, 0
    while left and tries < amount * 90:
        tries += 1
        d = near + reach * chance.random() ** 1.5
        along = chance.uniform(-EDGE - d, EDGE + d)
        x, y = chance.choice(((along, EDGE + d), (along, -EDGE - d), (EDGE + d, along), (-EDGE - d, along)))
        space = beyond(x, y)
        size = min(chance.uniform(*sizes), ((space - .1) * SIGHT * .92 - max(land[0](x, y), 0)) / tall)
        if size < sizes[0] or space < size * wide + .45 or math.hypot(x, y) > RADIUS - .5 - size * wide * .7:
            continue
        if where and not where(x, y, space, land[0](x, y) - FLOOR):
            continue
        if any(math.hypot(x - a, y - b) < r + size * wide for a, b, r in taken):
            continue
        put(model, x, y, size, chance.uniform(0, math.tau), size * wide, sink=sink)
        left -= 1
    return amount - left


def complete(name):
    """Joins the land, and works out the shade that everything throws on it."""
    made = finish(name, angle=50)
    shade(made, [t for t in things if t.data.vertices])
    for thing in [t for t in bpy.data.objects if t.hide_render]:
        bpy.data.objects.remove(thing)


def mover(name, make, sway=.4):
    """Something that the app moves around, such as a boat or a bird."""
    waiting = parts[:]
    parts.clear()
    make()
    for thing in finish(name, sway=sway):
        shade([thing], reach=.8)
        one.append(thing)
    parts.extend(waiting)


def check():
    """The scenery must never come between the camera and the board."""
    movers = {id(t) for t in one}
    for thing in bpy.data.objects:
        if id(thing) in movers or thing.name in {t.name for t in one}:
            continue
        for v in thing.data.vertices:
            x, y, z = thing.matrix_world @ v.co
            assert z <= SIGHT * beyond(x, y) + .03, (thing.name, round(x, 2), round(y, 2), round(z, 2))


# --- The frame around the squares. ---

PROFILE = [(3.99, -.07, "trim"), (3.99, .0, "trim"), (4.045, .0, "frame"), (4.075, -.012, "frame"), (4.31, -.012, "trim"),
           (4.33, .0, "trim"), (4.365, -.012, "frame"), (4.385, -.1, "frame"), (4.43, -.15, "frame"), (4.63, -.15, "frame"),
           (4.67, -.18, "trim"), (4.70, -.215, "trim"), (4.70, -.24, "frame"), (4.78, -.30, "frame"), (4.78, -.6, "frame")]


def frame(motif, every=.92, corner=1.7):
    """A layered frame with [motif] all along it, and larger on the corners."""
    def strip(first, name):
        a, b = PROFILE[first], PROFILE[first + 1]
        points = [(x * r, y * r, z) for r, z, _ in (a, b) for x, y in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        mesh_part(name, points, [(k, k + 4, (k + 1) % 4 + 4, (k + 1) % 4) for k in range(4)])

    for i in range(len(PROFILE) - 1):
        strip(i, PROFILE[i][2])
    model = models(motif, angle=50)
    r, z = 4.53, -.152
    n = int(8.2 / every)
    for side in range(4):
        turn = Matrix.Rotation(side * math.pi / 2, 4, "Z")
        for i in range(n):
            x, y, _ = turn @ Vector(((i - (n - 1) / 2) * every, -r, 0))
            decorate(model, x, y, z, side * math.pi / 2)
        x, y, _ = turn @ Vector((-r, -r, 0))
        decorate(model, x, y, z, side * math.pi / 2 - math.pi / 4, corner)


def decorate(model, x, y, z, turn, size=1.0):
    for thing in model[0]:
        copy = bpy.data.objects.new(f"{thing.name}.{len(things):03}", thing.data)
        bpy.context.collection.objects.link(copy)
        copy.matrix_world = spot(x, y, size, turn, z)
        things.append(copy)


# --- Plants. ---

def cards(slot, spots, size, droop=.0, loose=None):
    """Single leaves: (place, direction) for each of them."""
    points, faces, paints, alpha = [], [], [], []
    for at, way in spots:
        way = way.normalized()
        side = way.cross(Vector((chance.uniform(-1, 1), chance.uniform(-1, 1), chance.uniform(-1, 1)))).normalized()
        s = size * chance.uniform(.7, 1.25)
        tip = at + way * s * 1.5 - Vector((0, 0, droop * s))
        k = len(points)
        points += [at, at + way * s * .7 + side * s * .5, tip, at + way * s * .7 - side * s * .5]
        faces += [(k, k + 1, k + 2), (k, k + 2, k + 3)]
        c = palette[slot] * chance.uniform(.75, 1.3)
        paints += [c * .8, c, c * 1.12, c]
        alpha += [loose if loose is not None else 1] * 4
    return painted(slot, points, faces, paints, alpha)


def clump(slot, at, radius, leaves=22, flat=.8, size=.26):
    """A mass of leaves, light on top and dark below."""
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2, radius=1)
    ico = bpy.context.object
    at = Vector(at)
    points, paints = [], []
    for v in ico.data.vertices:
        p = Vector((v.co.x, v.co.y, v.co.z * flat)) * radius * .86 * (1 + noise.noise(v.co * 1.9 + at * 3) * .38)
        points.append(at + p)
        paints.append(palette[slot] * (.62 + .3 * smooth(-.8, .9, v.co.z)))
    faces = [tuple(p.vertices) for p in ico.data.polygons]
    bpy.data.objects.remove(ico)
    painted(slot, points, faces, paints)
    spots = []
    for _ in range(leaves):
        z, a = chance.uniform(-.45, 1), chance.uniform(0, math.tau)
        r = math.sqrt(max(0, 1 - z * z))
        way = Vector((r * math.cos(a), r * math.sin(a), z * flat))
        spots.append((at + way * radius * .82, way + Vector((0, 0, chance.uniform(-.5, .5)))))
    cards(slot, spots, radius * size)


def tree(crowns, trunk="wood"):
    """A tree with bent branches and a crown of leaves; about 1.6 high."""
    def leafytree():
        slot = chance.choice(crowns)
        lean = chance.uniform(-.1, .1)
        tube(trunk, [(0, 0, -.05), (.03, .02, .3), (lean, 0, .62), (lean * 1.4, .03, .95)], [.13, .075, .06, .035], sides=7, steps=2)
        for i in range(4):
            a = i * math.tau / 4 + chance.uniform(-.4, .4)
            c, s = math.cos(a), math.sin(a)
            rod(trunk, (.1 * c, .1 * s, -.02), (0, 0, .16), .035, .05, 4)
            r, z = chance.uniform(.28, .4), chance.uniform(.78, 1.0)
            tube(trunk, [(lean, 0, .55), (r * .5 * c, r * .5 * s, .7), (r * c, r * s, z)], [.04, .03, .015], sides=5, steps=1)
            clump(slot, (r * c, r * s, z + .06), chance.uniform(.27, .35), 20)
        clump(slot, (lean, 0, 1.22), .37, 26)
    return leafytree


def palm():
    """A bent trunk with rings, and two layers of feathered leaves; 1.75 high."""
    bend = chance.uniform(.3, .6)
    line = [(0, 0, -.06), (.08 * bend, 0, .45), (.42 * bend, .02, .95), (bend, .04, 1.4)]
    tube("wood", line, [.115, .075, .062, .05], sides=8, steps=4)
    for k in range(9):
        t = (k + .5) / 9
        i = min(int(t * 3), 2)
        f = t * 3 - i
        x, y, z = (line[i][q] * (1 - f) + line[i + 1][q] * f for q in range(3))
        rod("bark", (x, y, z), (x, y, z + .035), .098 - .045 * t, .088 - .045 * t, 7)
    top = Vector((bend, .04, 1.42))
    points, faces, paints, alpha = [], [], [], []
    for layer, (amount, rise, long) in enumerate(((8, .16, .86), (6, .42, .66))):
        for i in range(amount):
            a = (i + layer * .5) * math.tau / amount + chance.uniform(-.15, .15)
            out, side = Vector((math.cos(a), math.sin(a), 0)), Vector((-math.sin(a), math.cos(a), 0))
            size = long * chance.uniform(.88, 1.1)
            before = None
            for k in range(8):
                t = k / 7
                at = top + out * size * t + Vector((0, 0, rise * math.sin(t * 2.0) - .62 * t * t * size))
                width = .17 * math.sin(math.pi * (.12 + .86 * t)) * size
                fall = Vector((0, 0, -.55 * width))
                row = len(points)
                c = blend("leaf", "young", t * .8 + chance.uniform(-.1, .1)) * (1 - .22 * layer * 0)
                points.extend((at, at + side * width + fall + out * .07, at - side * width + fall + out * .07))
                paints.extend((c * .72, c * 1.05, c * 1.05))
                alpha.extend([.25 + .7 * t] * 3)
                if before is not None:
                    # Gaps between the leaflets, except next to the stalk.
                    faces += [(before, before + 1, row), (before, row, before + 2)]
                    if k % 2 or t > .8:
                        faces += [(before + 1, row + 1, row), (before + 2, row, row + 2)]
                before = row
    painted("leaf", points, faces, paints, alpha)
    for i in range(4):
        a = i * 1.7
        ball("bark", (bend + .09 * math.cos(a), .04 + .09 * math.sin(a), 1.35), .065, segments=7)


def pine():
    """A tall fir in layers of drooping branches; 1.75 high."""
    rod("wood", (0, 0, -.05), (0, 0, .4), .08, .06, 7)
    points, faces, paints, alpha = [], [], [], []
    for layer in range(6):
        t = layer / 5
        z, r = .3 + 1.12 * t, .52 * (1 - t) ** .85 + .09
        n = 11 - layer
        for i in range(n):
            a = (i + layer * .5) * math.tau / n + chance.uniform(-.1, .1)
            c, s = math.cos(a), math.sin(a)
            wide = math.pi / n * 1.15
            q = r * chance.uniform(.85, 1.1)
            k = len(points)
            points += [(0, 0, z + .34), (q * .72 * math.cos(a - wide), q * .72 * math.sin(a - wide), z + .05), (q * c, q * s, z - .07),
                       (q * .72 * math.cos(a + wide), q * .72 * math.sin(a + wide), z + .05), (q * .5 * c, q * .5 * s, z + .16)]
            faces += [(k, k + 1, k + 4), (k + 1, k + 2, k + 4), (k + 2, k + 3, k + 4), (k + 3, k, k + 4)]
            green = palette["pine"] * chance.uniform(.8, 1.15)
            top = blend(green, "cap", .85) if "cap" in palette else green * 1.15
            paints += [top, green, green * 1.1, green, top]
            alpha += [z * .25] * 5
    painted("pine", points, faces, paints, alpha)


def tuft(slot="blade"):
    def grasstuft():
        points, faces, paints, alpha = [], [], [], []
        for i in range(11):
            a, r = chance.uniform(0, math.tau), chance.uniform(0, .12)
            c, s = math.cos(a), math.sin(a)
            tall, lean = chance.uniform(.25, .5), chance.uniform(.08, .26)
            k, w = len(points), .024
            points += [(r * c - w * s, r * s + w * c, -.02), (r * c + w * s, r * s - w * c, -.02),
                       ((r + lean * .4) * c, (r + lean * .4) * s, tall * .65), ((r + lean) * c, (r + lean) * s, tall)]
            faces += [(k, k + 1, k + 2), (k + 1, k + 3, k + 2), (k, k + 2, k + 3)]
            q = palette[slot] * chance.uniform(.8, 1.2)
            paints += [q * .6, q * .6, q, q * 1.25]
            alpha += [0, 0, .25, .6]
        painted(slot, points, faces, paints, alpha)
    return grasstuft


def fern(slot="leaf"):
    def fernplant():
        points, faces, paints, alpha = [], [], [], []
        for i in range(8):
            a = i * math.tau / 8 + chance.uniform(-.2, .2)
            out, side = Vector((math.cos(a), math.sin(a), 0)), Vector((-math.sin(a), math.cos(a), 0))
            size, before = chance.uniform(.45, .7), None
            for k in range(6):
                t = k / 5
                at = out * size * t + Vector((0, 0, .75 * size * math.sin(t * 2.4)))
                w = .15 * size * math.sin(math.pi * (.1 + .88 * t)) * (1.25 if k % 2 else .8)
                row, c = len(points), palette[slot] * (.65 + .55 * t)
                points.extend((at, at + side * w, at - side * w))
                paints.extend((c * .75, c, c))
                alpha.extend([.55 * t] * 3)
                if before is not None:
                    faces += [(before, before + 1, row + 1, row), (before + 2, before, row, row + 2)]
                before = row
        painted(slot, points, faces, paints, alpha)
    return fernplant


def bush(slot, dots=None):
    def leafbush():
        for x, y, r in ((0, 0, .3), (.27, .08, .22), (-.2, .16, .22)):
            clump(slot, (x, y, r * .55), r, 16, .8, .3)
        if dots:
            for _ in range(9):
                a, z = chance.uniform(0, math.tau), chance.uniform(.15, .3)
                ball(dots, (.26 * math.cos(a), .26 * math.sin(a), z), .04, segments=6)
    return leafbush


def bloom(slot, heart="heart", petals=6):
    """A few flowers on stems, with leaves."""
    def flowers():
        for _ in range(3):
            x, y, z = chance.uniform(-.2, .2), chance.uniform(-.2, .2), chance.uniform(.14, .3)
            spots = [(Vector((x, y, z)), Vector((math.cos(i * math.tau / petals), math.sin(i * math.tau / petals), .45))) for i in range(petals)]
            points, faces, paints = [], [], []
            for at, way in spots:
                way, k = way.normalized(), len(points)
                side = Vector((-way.y, way.x, 0)).normalized()
                points += [at, at + way * .07 + side * .04, at + way * .13 + Vector((0, 0, .01)), at + way * .07 - side * .04]
                faces += [(k, k + 1, k + 2, k + 3)]
                paints += [palette[slot] * .75, palette[slot], palette[slot] * 1.1, palette[slot]]
            painted(slot, points, faces, paints, [.3] * len(points))
            ball(heart, (x, y, z + .012), .028, (1, 1, .7), 6)
            rod("blade", (x * .6, y * .6, 0), (x, y, z), .01, sides=3)
        cards("blade", [(Vector((0, 0, .01)), Vector((math.cos(a), math.sin(a), .5))) for a in (0, 1.2, 2.5, 3.7, 5)], .12, loose=.1)
    return flowers


def litter(slots):
    """Fallen leaves that lie on the ground."""
    def fallen():
        slot = chance.choice(slots)
        for _ in range(4):
            x, y = chance.uniform(-.35, .35), chance.uniform(-.35, .35)
            a = chance.uniform(0, math.tau)
            cards(slot, [(Vector((x, y, .035)), Vector((math.cos(a), math.sin(a), .12)))], .1, loose=0)
    return fallen


# --- Rocks and buildings. ---

def rock(slot="rock", cap=None):
    """A few boulders, broken rather than round; .45 high."""
    def boulders():
        first = len(parts)
        for x, y, r in ((0, 0, .34), (.36, .12, .17), (-.22, .3, .12)):
            bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=3 if r > .3 else 2, radius=1, location=(x, y, r * .35))
            part = bpy.context.object
            seed = Vector((chance.uniform(0, 50), 0, 0))
            for v in part.data.vertices:
                n = v.co.normalized()
                # Flat sides, as if pieces had broken off.
                v.co = n * (1 + noise.noise(n * 1.4 + seed) * .45 + round(noise.noise(n * 2.4 + seed) * 4) / 4 * .22)
                v.co *= r
                v.co.z *= .8
            figures.add(slot, part)
        if cap:
            capped(cap, first)
    return boulders


def pillar(slot="stonework", tall=1.5, broken=True, cap=None):
    def column():
        first = len(parts)
        high = chance.uniform(.45, .95) * tall if broken else tall
        box(slot, (0, 0, .05), (.64, .64, .14), bevel=.02)
        lathe(slot, [(.29, .11), (.31, .15), (.27, .2), (.235, .24), (.2, high * .6), (.19, high)], segments=14)
        for i in range(7):
            a = i * math.tau / 7
            rod(slot, (.215 * math.cos(a), .215 * math.sin(a), .22), (.18 * math.cos(a), .18 * math.sin(a), high - .02), .032, sides=4)
        if not broken or high > .85 * tall:
            lathe(slot, [(.19, high), (.26, high + .06), (.27, high + .09)], segments=14)
            box(slot, (0, 0, high + .13), (.6, .6, .1), bevel=.02)
        else:
            for _ in range(2):
                a = chance.uniform(0, math.tau)
                box(slot, (.42 * math.cos(a), .42 * math.sin(a), .08), (.2, .16, .16), (20, chance.uniform(0, 30), chance.uniform(0, 90)), bevel=.03)
        if cap:
            capped(cap, first)
    return column


def pagoda(floors=3, wall="plaster", roof="tiles", beam="lacquer"):
    """Upturned roofs above each other; about 1 high for each floor."""
    def temple():
        box("stonework", (0, 0, .08), (2.5, 2.5, .2), bevel=.03)
        box("stonework", (0, -1.32, .04), (.8, .3, .12), bevel=.02)
        z = .18
        for level in range(floors):
            w = 1.6 - level * .36
            box(wall, (0, 0, z + .3), (w * .84, w * .84, .62), bevel=0)
            for x in (-1, 1):
                for y in (-1, 1):
                    rod(beam, (x * w * .44, y * w * .44, z), (x * w * .44, y * w * .44, z + .62), .045, sides=8)
            for way in range(4):
                turn = Matrix.Rotation(way * math.pi / 2, 4, "Z")
                first = len(parts)
                box("window", (0, -w * .425, z + .3), (w * .3, .03, .38), bevel=0)
                box(beam, (0, -w * .435, z + .56), (w * .92, .05, .06), bevel=0)
                for part in parts[first:]:
                    part.matrix_world = turn @ part.matrix_basis
                    part.matrix_basis = part.matrix_world.copy()
            roofing(roof, z + .58, w * .86, w * .3, .42)
            for i in range(4):
                a = math.pi / 4 + i * math.pi / 2
                r = w * .86 * math.sqrt(2)
                ball("gold", (r * math.cos(a), r * math.sin(a), z + .72), .035, segments=6)
            z += .86
        rod("gold", (0, 0, z - .1), (0, 0, z + .42), .035, .008, 8)
        for k in range(3):
            lathe("gold", [(.03, 0), (.075, .02), (.03, .04)], (0, 0, z + .04 + k * .09), 10)
    return temple


def roofing(slot, z, half, top, tall, curl=.16, steps=5):
    """A square roof that bends up towards its corners."""
    points, faces = [], []
    n = 8
    for j in range(steps + 1):
        t = j / steps
        r = half + (top - half) * t
        for side in range(4):
            for i in range(n):
                u = i / n * 2 - 1
                x, y = ((u, -1), (1, u), (-u, 1), (-1, -u))[side]
                up = tall * t ** 1.5 + curl * abs(u) ** 3 * (1 - t) ** 2
                points.append((x * r, y * r, z + up))
    ringed = 4 * n
    for j in range(steps):
        for i in range(ringed):
            faces.append((j * ringed + i, j * ringed + (i + 1) % ringed, (j + 1) * ringed + (i + 1) % ringed, (j + 1) * ringed + i))
    faces.append(tuple(range(steps * ringed, (steps + 1) * ringed)))
    k = len(points)
    points += [(x, y, q - .05) for x, y, q in points[:ringed]]
    faces += [(i, k + i, k + (i + 1) % ringed, (i + 1) % ringed) for i in range(ringed)]
    faces.append(tuple(range(k + ringed - 1, k - 1, -1)))
    return mesh_part(slot, points, faces)


def lantern():
    """A stone lantern with a light inside; 1.3 high."""
    lathe("stonework", [(.3, 0), (.32, .06), (.2, .12), (.1, .17), (.09, .55), (.14, .6), (.26, .64), (.27, .7), (.01, .71)], segments=8)
    for i in range(4):
        a = math.pi / 4 + i * math.pi / 2
        rod("stonework", (.19 * math.cos(a), .19 * math.sin(a), .7), (.19 * math.cos(a), .19 * math.sin(a), .95), .035, sides=5)
    lathe("lamp", [(.1, .71), (.125, .75), (.125, .9), (.1, .94)], segments=8)
    roofing("stonework", .94, .33, .05, .2, .07, 3)
    ball("stonework", (0, 0, 1.2), .06, (1, 1, 1.3), 8)


def bridge(rail="lacquer", floor="wood"):
    """An arched bridge of planks, 2.6 long and .95 high."""
    def arched():
        height = lambda x: .52 - x * x * .33
        for i in range(15):
            x = (i - 7) * .172
            box(floor, (x, 0, height(x)), (.155, .74, .05), (0, math.degrees(math.atan(.66 * x)), 0), bevel=.008)
        for y in (-.36, .36):
            tube(rail, [(x, y, height(x) - .06) for x in (-1.25, -.6, 0, .6, 1.25)], [.045] * 5, sides=6, steps=3)
            tube(rail, [(x, y, height(x) + .34) for x in (-1.25, -.6, 0, .6, 1.25)], [.032] * 5, sides=6, steps=3)
            for x in (-1.2, -.6, 0, .6, 1.2):
                rod(rail, (x, y, height(x) - .1), (x, y, height(x) + .4), .036, sides=8)
                ball("gold", (x, y, height(x) + .43), .045, segments=7)
    return arched


def pond(wide=1.7, long=1.2, banks="rock", lilies=True):
    """Water between stones; the stones hide where it meets the ground."""
    def stillwater():
        rings, n = 5, 28
        points, paints, faces = [(0, 0, .05)], [np.ones(3) * .75], []
        for j in range(1, rings + 1):
            t = j / rings
            for i in range(n):
                a = i * math.tau / n
                w = 1 + .1 * math.sin(3 * a + 1)
                points.append((wide * t * w * math.cos(a), long * t * w * math.sin(a), .05))
                paints.append(np.ones(3) * (.75 * (1 - t ** 3) + .16))
        faces += [(0, 1 + i, 1 + (i + 1) % n) for i in range(n)]
        faces += [(1 + j * n + i, 1 + (j + 1) * n + i, 1 + (j + 1) * n + (i + 1) % n, 1 + j * n + (i + 1) % n) for j in range(rings - 1) for i in range(n)]
        painted("water", points, faces, paints)
        lathe("pool", [(.01, .012), (1.02, .012), (1.02, .02)], segments=24, stretch=(wide, long, 1))
        for i in range(24):
            a = i * math.tau / 24
            w = 1.04 + .1 * math.sin(3 * a + 1)
            r = chance.uniform(.12, .24)
            ball(banks, (wide * w * math.cos(a), long * w * math.sin(a), .03), r, (1, chance.uniform(.7, 1), chance.uniform(.5, .8)), 8)
        if lilies:
            for x, y in ((.5, .3), (-.45, -.35), (-.62, .2), (.15, -.45)):
                x, y = x * wide * .8, y * long
                rod("lily", (x, y, .062), (x, y, .07), .13, sides=9)
                if x > 0:
                    cards("lotus", [(Vector((x, y, .07)), Vector((math.cos(a), math.sin(a), 1))) for a in np.linspace(0, 6.28, 7)[:-1]], .07, loose=0)
    return stillwater


def steps(count_=7, slot="stonework"):
    """Flat stones that lead somewhere, along +x."""
    def path():
        for i in range(count_):
            lathe(slot, [(.01, .05), (.19, .05), (.22, .02), (.2, -.05)], (i * .52, chance.uniform(-.09, .09), 0), 9, (1, chance.uniform(.75, 1), 1))
    return path


# --- Things in the air and in the water. ---

def bird(body="plume", wing="wing"):
    """Flies towards +x with its wings spread."""
    def flying():
        ball(body, (0, 0, 0), .1, (2.1, .8, .75), 10)
        ball(body, (.21, 0, .035), .065, segments=8)
        rod("beak", (.26, 0, .035), (.35, 0, .02), .022, .003, 5)
        for way in (-1, 1):
            points = [(.1, way * .05, .03), (-.1, way * .05, .02), (.09, way * .32, .06), (-.08, way * .3, .05), (-.04, way * .62, .04)]
            c = palette[wing]
            painted(wing, points, [(0, 1, 3, 2), (2, 3, 4)], [c, c * .9, c, c * .9, c * .6], [0, 0, .5, .5, 1])
        c = palette[wing]
        painted(wing, [(-.18, 0, .02), (-.36, .09, .02), (-.36, -.09, .02)], [(0, 1, 2)], [c, c * .8, c * .8], [0, 0, 0])
    return flying


def butterfly(wing="wing"):
    def fluttering():
        rod("beak", (-.07, 0, 0), (.08, 0, 0), .014, .01, 5)
        c = palette[wing]
        for way in (-1, 1):
            points = [(0, 0, 0), (.13, way * .13, .02), (.03, way * .2, .02), (-.05, way * .12, .01), (-.13, way * .1, .01)]
            painted(wing, points, [(0, 1, 2), (0, 2, 3), (0, 3, 4)], [c * .5, c, c * 1.2, c, c * .8], [0, 1, 1, .7, .7])
    return fluttering


def fish(body="scale", fin="fin"):
    """Swims towards +x."""
    def swimming():
        ball(body, (0, 0, 0), .12, (2, .6, 1), 12)
        c = palette[fin]
        painted(fin, [(-.2, 0, 0), (-.4, 0, .13), (-.34, 0, 0), (-.4, 0, -.13), (.06, 0, .1), (-.12, 0, .2), (-.14, 0, .08)],
                [(0, 1, 2), (0, 2, 3), (4, 5, 6)], [c * .8, c, c, c, c, c * 1.1, c], [0] * 7)
        for y in (-.062, .062):
            ball("beak", (.14, y, .03), .018, segments=6)
    return swimming


def sailing(hull="hull", sail="sail"):
    """A small ship that sails towards +x; 1.5 high."""
    def ship():
        rows = []
        for x, w, z in ((-.62, .2, .3), (-.35, .27, .25), (.1, .27, .25), (.45, .16, .29), (.72, .02, .38)):
            rows.append([(x, -w, z), (x * .92, -w * .62, .06), (x * .9, 0, -.02), (x * .92, w * .62, .06), (x, w, z)])
        points = [p for r in rows for p in r]
        faces = [(j * 5 + i, j * 5 + i + 1, j * 5 + i + 6, j * 5 + i + 5) for j in range(4) for i in range(4)]
        faces += [(4, 3, 2, 1, 0)]
        mesh_part(hull, points, [f[::-1] for f in faces])
        mesh_part("wood", [(x, y, z - .05) for r in rows for x, y, z in (r[0], r[4])], [(2 * j, 2 * j + 2, 2 * j + 3, 2 * j + 1) for j in range(4)])
        rod("wood", (0, 0, .1), (0, 0, 1.5), .028, .016, 7)
        c = palette[sail]
        for tip, low, back in (((.02, 1.42), (.02, .42), (-.62, .45)), ((.05, 1.25), (.68, .42), (.08, .5))):
            pts, q = [], []
            for i in range(5):
                for j in range(5 - i):
                    u, v = i / 4, j / 4
                    w = 1 - u - v
                    pts.append((tip[0] * w + low[0] * u + back[0] * v, .16 * u * w * 4 + .16 * v * w * 4 + .1 * u * v * 4, tip[1] * w + low[1] * u + back[1] * v))
                    q.append(c * (.85 + .2 * w))
            row = [sum(5 - k for k in range(i)) for i in range(6)]
            f = [(row[i] + j, row[i + 1] + j, row[i] + j + 1) for i in range(4) for j in range(4 - i)]
            f += [(row[i + 1] + j, row[i + 1] + j + 1, row[i] + j + 1) for i in range(3) for j in range(3 - i)]
            painted(sail, pts, f, q, [0] * len(pts))
    return ship


def cloudlet():
    for x, y, z, r in ((0, 0, 0, .55), (.6, .1, -.06, .42), (-.58, .05, -.07, .4), (.2, .36, -.1, .36), (-.2, -.32, -.1, .36), (.95, -.05, -.14, .26)):
        bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2, radius=r, location=(x, y, z))
        part = bpy.context.object
        for v in part.data.vertices:
            v.co *= 1 + noise.noise(v.co * 3 + Vector((x * 5, y, 0))) * .3
            v.co.z *= .62
        figures.add("cloud", part)


def sheet(slot, line, low, high, power=1.0):
    """A curtain above [line]; it fades out at the top and the sides."""
    points, paints, alpha, faces = [], [], [], []
    n, m = len(line), 5
    for i, (x, y) in enumerate(line):
        side = math.sin(math.pi * i / (n - 1)) ** .6
        for j in range(m):
            t = j / (m - 1)
            points.append((x, y, low + (min(high, SIGHT * beyond(x, y)) - low) * t))
            paints.append(palette[slot])
            alpha.append(side * math.sin(math.pi * min(1, .12 + .88 * t)) ** power)
    faces = [(i * m + j, (i + 1) * m + j, (i + 1) * m + j + 1, i * m + j + 1) for i in range(n - 1) for j in range(m - 1)]
    return painted(slot, points, faces, paints, alpha)
