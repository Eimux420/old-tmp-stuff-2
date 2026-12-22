"""What the Cold Start model scripts share: shapes with a texture plan, meshes, saving, pictures.

Places are in studs, in the car's own axes, which are also Roblox's: x right, y up, z back. The
car's front looks to minus z. `AXES` turns them into Blender's axes. The .glb then holds the same
numbers as Roblox, so nothing is mirrored and nothing has to be turned.

A shape is a list of `Face`s that closes a room. A model is a list of shapes.
"""

import sys

sys.dont_write_bytecode = True

import math
import os

import bmesh
import bpy
from mathutils import Matrix, Vector

AXES = Matrix(((1, 0, 0), (0, 0, -1), (0, 1, 0)))

HERE = os.path.dirname(os.path.abspath(__file__))
MODELS = os.path.dirname(HERE)

# Two faces that meet at a sharper angle than this get a crisp edge. On big flat panels, such as the
# body's, a soft edge leaves dark wedges, so there it is crisp much sooner.
CRISP, CRISP_PANEL = 35, 10


# ---------- faces ----------


class Face:
    """A flat face. `spots` says where each corner lies on its chart, in studs.

    A chart is a piece of the texture sheet. Faces with the same chart name share its pixels.
    """

    def __init__(self, points, spots, chart, surface):
        self.points = [Vector(p) for p in points]
        self.spots = [Vector(s) for s in spots]
        self.chart, self.surface = chart, surface

    def normal(self):
        total = Vector()
        for a, b in zip(self.points, self.points[1:] + self.points[:1]):
            total += a.cross(b)
        return total.normalized()


def flat(points, normal=None):
    """A flat picture of a face. Up stays up. On a level face, the front of the car is up."""
    normal = Vector(normal) if normal else Face(points, [], "", "").normal()
    up = Vector((0, 1, 0)) if abs(normal.y) < 0.75 else Vector((0, 0, -1))
    right = up.cross(normal).normalized()
    up = normal.cross(right)
    return [(right.dot(Vector(p)), -up.dot(Vector(p))) for p in points]


def outward(shape):
    """Turns a closed shape so that all its faces look out."""
    volume = 0.0
    for face in shape:
        p = face.points
        volume += sum(p[0].dot(p[i].cross(p[i + 1])) for i in range(1, len(p) - 1))
    if volume < 0:
        for face in shape:
            face.points.reverse()
            face.spots.reverse()
    return shape


def moved(shape, matrix):
    """A copy of a shape somewhere else. Its texture stays the same."""
    copy = [Face([matrix @ p for p in f.points], f.spots, f.chart, f.surface) for f in shape]
    return outward(copy)


def mirrored(shape):
    """The same shape for the other side of the car."""
    return moved(shape, Matrix.Diagonal((-1, 1, 1, 1)))


# ---------- closed shapes. `name` starts the names of its charts ----------


def loft(name, rings, surface, ends=None, split=False):
    """A skin over rings of corners, closed at both ends.

    `split` gives each side its own chart. Without it the sides are unrolled into one strip.
    """
    rings = [[Vector(p) for p in ring] for ring in rings]
    n = len(rings[0])
    around = [0.0]
    for k in range(n):
        around.append(around[-1] + sum((r[(k + 1) % n] - r[k]).length for r in rings) / len(rings))
    middles = [sum(ring, Vector()) / n for ring in rings]
    along = [0.0]
    for a, b in zip(middles, middles[1:]):
        along.append(along[-1] + (b - a).length)
    shape = []
    for i, (one, two) in enumerate(zip(rings, rings[1:])):
        for k in range(n):
            j = (k + 1) % n
            points = (one[k], one[j], two[j], two[k])
            left = 0.0 if split else around[k]
            wide = around[k + 1] - around[k]
            spots = (
                (left, along[i]), (left + wide, along[i]),
                (left + wide, along[i + 1]), (left, along[i + 1]),
            )
            chart = f"{name}.side{k}" if split else f"{name}.side"
            shape.append(Face(points, spots, chart, surface))
    ends = ends or (surface, surface)
    for label, ring, kind in (("start", rings[0][::-1], ends[0]), ("end", rings[-1], ends[1])):
        shape.append(Face(ring, flat(ring), f"{name}.{label}", kind))
    return outward(shape)


def prism(name, outline, thick, surface):
    """A flat plate. `outline` lies in one plane and `thick` is the way through it."""
    outline, thick = [Vector(p) for p in outline], Vector(thick)
    far = [p + thick for p in outline]
    n = len(outline)
    shape = [
        Face(outline, flat(outline), f"{name}.front", surface),
        Face(far[::-1], flat(far[::-1]), f"{name}.back", surface),
    ]
    at = 0.0
    for k in range(n):
        j = (k + 1) % n
        wide = (outline[j] - outline[k]).length
        shape.append(
            Face(
                (outline[j], outline[k], far[k], far[j]),
                ((at + wide, 0), (at, 0), (at, thick.length), (at + wide, thick.length)),
                f"{name}.side", surface,
            )
        )
        at += wide
    return outward(shape)


SIDES = ("left", "right", "bottom", "top", "front", "back")


def box(name, low, high, surface, top=None, bottom=None, **surfaces):
    """A block with straight sides. `top` and `bottom` make that end smaller by (x, z).

    A side's name gives it its own surface: box(..., front="label"). For the top it is `top_side`.
    """
    (x0, y0, z0), (x1, y1, z1) = low, high
    a, b = bottom or (0, 0), top or (0, 0)
    p = [
        (x0 + a[0], y0, z0 + a[1]), (x1 - a[0], y0, z0 + a[1]),
        (x1 - a[0], y0, z1 - a[1]), (x0 + a[0], y0, z1 - a[1]),
        (x0 + b[0], y1, z0 + b[1]), (x1 - b[0], y1, z0 + b[1]),
        (x1 - b[0], y1, z1 - b[1]), (x0 + b[0], y1, z1 - b[1]),
    ]
    kinds = {side.removesuffix("_side"): kind for side, kind in surfaces.items()}
    assert not set(kinds) - set(SIDES), f"{name}: no such side in {sorted(kinds)}"
    shape = []
    for side, corners in zip(
        SIDES, ((3, 0, 4, 7), (1, 2, 6, 5), (3, 2, 1, 0), (4, 5, 6, 7), (0, 1, 5, 4), (2, 3, 7, 6))
    ):
        points = [Vector(p[k]) for k in corners]
        # `flat` needs to know the way out, and the corners may run the other way round.
        middle = sum((Vector(q) for q in p), Vector()) / 8
        out = Face(points, [], "", "").normal()
        if out.dot(points[0] - middle) < 0:
            points.reverse()
        shape.append(Face(points, flat(points), f"{name}.{side}", kinds.get(side, surface)))
    return outward(shape)


def frame_of(axis):
    """Two directions that stand square on `axis` and on each other."""
    axis = Vector(axis).normalized()
    help_ = Vector((0, 1, 0)) if abs(axis.y) < 0.9 else Vector((0, 0, -1))
    one = (help_ - axis * axis.dot(help_)).normalized()
    return axis, one, axis.cross(one)


def lathe(name, profile, sides, bands, at=(0, 0, 0), axis=(1, 0, 0), closed=False, caps=None, repeat=1):
    """A round thing. `profile` lists (place along the axis, radius) from one end to the other.

    `bands` has one (chart, kind, surface) for each step of the profile. A "strip" is unrolled,
    a "disc" is seen along the axis. `repeat` uses a strip that many times around.
    """
    axis, one, two = frame_of(axis)
    at = Vector(at)
    turn = [math.tau * k / sides for k in range(sides)]
    rings = [
        [at + axis * x + (one * math.cos(a) + two * math.sin(a)) * r for a in turn]
        for x, r in profile
    ]
    big = max(r for _, r in profile)
    steps = list(zip(range(len(profile)), range(1, len(profile))))
    if closed:
        steps.append((len(profile) - 1, 0))
    per = sides // repeat
    shape, down = [], {}
    for (i, j), (chart, kind, surface) in zip(steps, bands):
        (x0, r0), (x1, r1) = profile[i], profile[j]
        top = down.get(chart, 0.0)
        low = top + math.hypot(x1 - x0, r1 - r0)
        down[chart] = low
        for k in range(sides):
            n = (k + 1) % sides
            points = (rings[i][k], rings[i][n], rings[j][n], rings[j][k])
            if kind == "disc":
                a, b = turn[k], turn[k] + math.tau / sides
                spots = [
                    (math.sin(t) * r, -math.cos(t) * r) for t, r in ((a, r0), (b, r0), (b, r1), (a, r1))
                ]
            else:
                wide = math.tau * big / sides
                u = (k % per) * wide
                spots = ((u, top), (u + wide, top), (u + wide, low), (u, low))
            shape.append(Face(points, spots, f"{name}.{chart}", surface))
    if not closed:
        caps = caps or (("start", bands[0][2]), ("end", bands[-1][2]))
        for (chart, surface), ring, order, r in (
            (caps[0], rings[0][::-1], turn[::-1], profile[0][1]),
            (caps[1], rings[-1], turn, profile[-1][1]),
        ):
            spots = [(math.sin(a) * r, -math.cos(a) * r) for a in order]
            shape.append(Face(ring, spots, f"{name}.{chart}", surface))
    return outward(shape)


def post(name, at, axis, radius, length, sides, surface, end=None, top=None):
    """A round post that starts in `at`. `end` is the radius of its far end."""
    return lathe(
        name, ((0, radius), (length, radius if end is None else end)), sides,
        (("side", "strip", surface),), at=at, axis=axis,
        caps=(("foot", surface), ("top", top or surface)),
    )


# ---------- the texture plan ----------


def pack(sizes, wide, high):
    """Puts rectangles into a room, the biggest first. None when they don't fit."""
    free, spots = [(0, 0, wide, high)], {}
    for name, (w, h) in sorted(sizes.items(), key=lambda s: (-max(s[1]), -min(s[1]), s[0])):
        best = None
        for x, y, fw, fh in free:
            for turned, a, b in ((False, w, h), (True, h, w)):
                if a <= fw and b <= fh:
                    score = (min(fw - a, fh - b), max(fw - a, fh - b), y, x, turned)
                    if best is None or score < best[0]:
                        best = (score, x, y, a, b, turned)
        if best is None:
            return None
        _, x, y, a, b, turned = best
        spots[name] = (x, y, turned)
        rest = set()
        for fx, fy, fw, fh in free:
            if x >= fx + fw or x + a <= fx or y >= fy + fh or y + b <= fy:
                rest.add((fx, fy, fw, fh))
                continue
            if x > fx:
                rest.add((fx, fy, x - fx, fh))
            if x + a < fx + fw:
                rest.add((x + a, fy, fx + fw - x - a, fh))
            if y > fy:
                rest.add((fx, fy, fw, y - fy))
            if y + b < fy + fh:
                rest.add((fx, y + b, fw, fy + fh - y - b))
        free = sorted(
            r for r in rest
            if not any(
                o != r and o[0] <= r[0] and o[1] <= r[1]
                and o[0] + o[2] >= r[0] + r[2] and o[1] + o[3] >= r[1] + r[3]
                for o in rest
            )
        )
    return spots


class Plan:
    """Where every chart of one model lies on its texture sheet.

    `room` is the model's own rectangle on the sheet: x, y, width and height in pixels. `sizes`
    makes the charts whose names start with a key bigger or smaller than the others. The first key
    that fits counts, so "nut.foot" has to come before "nut".
    """

    # Free pixels around each chart, so that its neighbours don't shine through from far away.
    PAD = 3

    def __init__(self, shapes, room, size, sizes):
        self.room, self.size = room, size
        low, high = {}, {}
        for shape in shapes:
            for face in shape:
                for spot in face.spots:
                    a = low.setdefault(face.chart, spot.copy())
                    b = high.setdefault(face.chart, spot.copy())
                    a.x, a.y = min(a.x, spot.x), min(a.y, spot.y)
                    b.x, b.y = max(b.x, spot.x), max(b.y, spot.y)
        self.low = low
        self.scale = {
            chart: next((k for start, k in sizes.items() if chart.startswith(start)), 1.0)
            for chart in low
        }
        density = 400.0
        while True:
            wanted = {
                chart: tuple(
                    math.ceil((high[chart][i] - low[chart][i]) * density * self.scale[chart]) + 2 * self.PAD
                    for i in (0, 1)
                )
                for chart in low
            }
            spots = pack(wanted, room[2], room[3])
            if spots is not None:
                break
            density *= 0.985
            assert density > 1, f"a room of {room[2]} x {room[3]} pixels is too small for {len(low)} charts"
        self.density, self.spots = density, spots

    def pixel(self, chart, spot):
        """The place of a corner on the sheet, in pixels from its top left."""
        x, y, turned = self.spots[chart]
        k = self.density * self.scale[chart]
        a = (spot[0] - self.low[chart].x) * k + self.PAD
        b = (spot[1] - self.low[chart].y) * k + self.PAD
        if turned:
            a, b = b, a
        return self.room[0] + x + a, self.room[1] + y + b

    def uv(self, chart, spot):
        x, y = self.pixel(chart, spot)
        return x / self.size, 1 - y / self.size


# ---------- meshes ----------


def linear(code):
    """A hex colour as Blender wants it. Blender counts light, not screen colours."""
    values = [int(code[i : i + 2], 16) / 255 for i in (1, 3, 5)]
    return [v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4 for v in values] + [1.0]


def material(name):
    """An empty material. In a .glb it names the texture sheet that the mesh needs."""
    made = bpy.data.materials.get(name)
    if not made:
        made = bpy.data.materials.new(name)
        made.use_nodes = True
        # Without this the file asks Roblox to draw every face from both sides.
        made.use_backface_culling = True
    return made


def surface_of(made):
    return next(n for n in made.node_tree.nodes if n.type == "BSDF_PRINCIPLED")


def make_mesh(name, shapes, plan, sheet, soft=None):
    """One mesh out of closed shapes, with its zero point in the model's mount point.

    `soft` names the surfaces that are round, for a model whose other surfaces are flat panels.
    """
    kinds = [face.surface for shape in shapes for face in shape]
    bm = bmesh.new()
    layer = bm.loops.layers.uv.new("UVMap")
    for shape in shapes:
        seen = {}
        for face in shape:
            corners = []
            for p in face.points:
                key = tuple(round(c, 5) for c in p)
                if key not in seen:
                    seen[key] = bm.verts.new(AXES @ p)
                corners.append(seen[key])
            made = bm.faces.new(corners)
            for loop, spot in zip(made.loops, face.spots):
                loop[layer].uv = plan.uv(face.chart, spot) if plan else (0.5, 0.5)
    bm.normal_update()
    bm.faces.index_update()
    for edge in bm.edges:
        is_soft = soft is None or all(kinds[face.index] in soft for face in edge.link_faces)
        limit = math.radians(CRISP if is_soft else CRISP_PANEL)
        edge.smooth = edge.is_manifold and edge.calc_face_angle() < limit
    data = bpy.data.meshes.new(name)
    bm.to_mesh(data)
    bm.free()
    data.shade_smooth()
    data.materials.append(material(sheet))
    thing = bpy.data.objects.new(name, data)
    assert thing.name == name and data.name == name, f"Blender renamed {name}"
    bpy.context.scene.collection.objects.link(thing)
    # Flat sides stay flat and round edges catch the light.
    shade = thing.modifiers.new("Weighted Normal", "WEIGHTED_NORMAL")
    shade.mode, shade.weight, shade.keep_sharp = "FACE_AREA", 100, True
    return thing


def triangles(shapes):
    return sum(len(face.points) - 2 for shape in shapes for face in shape)


def empty_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def save_glb(things, path):
    """Writes meshes into one .glb: no pictures, no animation, no lights."""
    bpy.ops.object.select_all(action="DESELECT")
    for thing in things:
        thing.select_set(True)
    bpy.context.view_layer.objects.active = things[0]
    os.makedirs(os.path.dirname(path), exist_ok=True)
    bpy.ops.export_scene.gltf(
        filepath=path,
        export_format="GLB",
        use_selection=True,
        export_apply=True,
        export_yup=True,
        export_normals=True,
        export_texcoords=True,
        export_tangents=False,
        export_materials="EXPORT",
        export_image_format="NONE",
        export_animations=False,
        export_skins=False,
        export_morph=False,
        export_cameras=False,
        export_lights=False,
        export_extras=False,
    )
    return os.path.getsize(path)
