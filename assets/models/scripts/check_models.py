"""Opens each finished .glb in an empty scene, measures it, and fits it onto the grey test Kettu or the van.

bash blender.sh -b --factory-startup -P check_models.py -- [another folder than ../upload]

wanted.json is typed in from the list that the developer checked, never from the scripts that build
the models. So a wrong number in those scripts shows up here.
"""

import sys

sys.dont_write_bytecode = True

import json
import math
import os
import struct

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)

import bmesh
import bpy
import numpy as np
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree
from mathutils.geometry import intersect_tri_tri_2d

import test_car
from shared import AXES, MODELS, empty_scene

BAD_ENDINGS = ("_Att", "_OuterCage", "_InnerCage")
SAME_PLACE = 0.011
# How far a size may be off: a part of the size, and something on top.
SIZE_OFF, SIZE_OFF_STUDS = 0.03, 0.02
# Faces that look the same way have to be this far apart, or they flicker.
APART = 0.015
# The gap between a door or the bonnet and the body around it, and how far its edge may stick out or
# lie too deep. A few corners may be wider.
GAP, LEVEL = (0.015, 0.075), 0.06
# What lies this much deeper than the panel is the bottom of the gap, and no longer the body beside it.
# Behind a gap the body comes again at this depth at the latest, or light shines through.
BOTTOM, DEEPEST = 0.10, 0.70
# How the game moves the wheels (Chassis.luau and VehicleCatalog.luau): at full lock the front wheel on
# the inside of the bend turns further than the outer one, in degrees. From rest a wheel goes up by 8 cm
# and hangs down until its spring carries nothing, in front further than at the back.
INNER, OUTER = 40.9, 30.4
BUMP, HANG_FRONT, HANG_REAR = 0.286, 0.453, 0.347
# How far a part may be from the car and from every other part.
IN_THE_AIR = 0.05
# A player sees a bolt if at least this part of all views from above and from the side is free.
FREE_VIEWS = 0.08
# Two bolts of a part are at least this far apart, or a player can't tell which one the spanner is on.
BOLTS_APART = 0.10
# A side with fewer pixels for a stud than this has no picture. Hidden sides have about 6.
BARE = 2
# The glass meshes start with this name.
GLASS = "Glass"
# A player who sits, counted from the top of the seat: half as wide, how high, how far to the front and the back.
SITTER = (0.80, 3.5, 0.50, 0.55)
# How high a thing in the cargo bay may be, at least. The highest one is a wheel that stands.
CARGO_HIGH = 2.2
# The driver sees this far down on a level look: half of the 75 degrees of DrivingCamera.luau. The road ahead
# stays free from so far down to so far up, and from the post on the left to so far right, in degrees.
SEES_DOWN, ROAD = 37.0, (-13, 12, -18, 30)
# A player who holds a part, counted from the HumanoidRootPart: how far it is above the ground, how far
# the eyes are above it, and half the width (with both arms) and half the depth of the body.
FEET, EYES, BODY_WIDE, BODY_DEEP = 3.0, 1.5, 1.9, 0.5
# A part in the hands stays this far above the ground, and this many degrees around straight ahead
# stay free, so that the player sees where to go.
OVER_GROUND, VIEW_FREE = 0.3, 25
# Its nearest place is at most this far from the HumanoidRootPart.
IN_REACH = 2.5


# ---------- one file ----------


def read_json(path):
    """The text part of a .glb, as it lies in the file. Blender may rename things on the way in."""
    with open(path, "rb") as file:
        magic, _, _ = struct.unpack("<4sII", file.read(12))
        assert magic == b"glTF"
        length, _ = struct.unpack("<I4s", file.read(8))
        return json.loads(file.read(length))


def read_png(path):
    """Width, height, whether the picture can be see-through, and its pixels, None if it is broken."""
    with open(path, "rb") as file:
        head = file.read(26)
    assert head[:8] == b"\x89PNG\r\n\x1a\n"
    wide, high, _, kind = struct.unpack(">IIBB", head[16:26])
    empty_scene()
    image = bpy.data.images.load(path)
    pixels = np.empty(image.size[0] * image.size[1] * 4, np.float32)
    if len(pixels) != wide * high * 4:
        return wide, high, kind == 6, None
    image.pixels.foreach_get(pixels)
    return wide, high, kind == 6, pixels.reshape(high, wide, 4)[::-1]


def is_paint(sheet):
    """The sheets of the car's body are see-through, so that the paint can change."""
    return sheet.startswith("body")


class Part:
    """The meshes of one .glb as plain numbers, in the car's axes."""

    def __init__(self, path):
        empty_scene()
        bpy.ops.import_scene.gltf(filepath=path)
        bpy.context.view_layer.update()
        self.meshes = {}
        back = AXES.inverted().to_4x4()
        for thing in bpy.context.scene.objects:
            if thing.type != "MESH":
                continue
            data = thing.data
            data.calc_loop_triangles()
            matrix = back @ thing.matrix_world
            spots = data.uv_layers.active.data if data.uv_layers.active else None
            self.meshes[thing.name] = {
                "points": [matrix @ v.co for v in data.vertices],
                "triangles": [tuple(t.vertices) for t in data.loop_triangles],
                "spots": [tuple(tuple(spots[i].uv) for i in t.loops) for t in data.loop_triangles] if spots else [],
                "faults": skin_faults(thing),
                "blocks": blocks_of(thing),
                "materials": [m.name for m in data.materials],
            }

    def points(self):
        return [p for mesh in self.meshes.values() for p in mesh["points"]]

    def box(self):
        points = self.points()
        return [min(p[k] for p in points) for k in range(3)], [max(p[k] for p in points) for k in range(3)]

    def count(self):
        return sum(len(mesh["triangles"]) for mesh in self.meshes.values())

    def skin(self, matrix=None, only=None, without=()):
        """All triangles in one, to look for the nearest place or for things in the way. `only` names meshes,
        and `without` has boxes, as their two corners, whose triangles are left out."""
        points, triangles = [], []
        for name, mesh in self.meshes.items():
            if only is not None and name not in only:
                continue
            first = len(points)
            points += [matrix @ p if matrix else p for p in mesh["points"]]
            in_box = [[all(low[k] <= p[k] <= high[k] for k in range(3)) for low, high in without] for p in mesh["points"]]
            triangles += [tuple(first + i for i in t) for t in mesh["triangles"]
                          if not any(all(some) for some in zip(*(in_box[i] for i in t)))]
        return BVHTree.FromPolygons(points, triangles)


def welded(thing):
    bm = bmesh.new()
    bm.from_mesh(thing.data)
    bm.faces.ensure_lookup_table()
    # The file holds a corner once for each way its light falls.
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4)
    return bm


def parts_of(bm):
    """The closed blocks of which a mesh is joined."""
    left = set(bm.faces)
    while left:
        part, next_ones = set(), [left.pop()]
        while next_ones:
            face = next_ones.pop()
            part.add(face)
            for edge in face.edges:
                for other in edge.link_faces:
                    if other in left:
                        left.discard(other)
                        next_ones.append(other)
        yield part


def skin_faults(thing):
    """Open edges, faces that look the wrong way, and blocks that are turned inside out."""
    bm = welded(thing)
    faults = []
    twice = len(thing.data.polygons) - len(bm.faces)
    if twice:
        faults.append(f"{twice} faces twice in the same place")
    open_edges = sum(1 for edge in bm.edges if len(edge.link_faces) != 2)
    if open_edges:
        faults.append(f"{open_edges} open edges")
    twisted = sum(1 for e in bm.edges if len(e.link_faces) == 2 and not e.is_contiguous)
    if twisted:
        faults.append(f"{twisted} edges between faces that look different ways")
    inside_out = 0
    for part in parts_of(bm):
        volume = 0
        for face in part:
            first = face.verts[0].co
            for one, two in zip(face.verts[1:], face.verts[2:]):
                volume += first.dot(one.co.cross(two.co)) / 6
        inside_out += volume <= 0
    if inside_out:
        faults.append(f"{inside_out} blocks inside out")
    bm.free()
    return faults


def blocks_of(thing):
    """The triangles of each closed block, with the direction in which they look."""
    bm = welded(thing)
    blocks = []
    for part in parts_of(bm):
        block = []
        for face in part:
            points = [AXES.inverted() @ v.co for v in face.verts]
            if face.calc_area() > 0.0005:
                block.append((points, (points[1] - points[0]).cross(points[2] - points[0]).normalized()))
        blocks.append(block)
    bm.free()
    return blocks


def flicker(one, two):
    """Where two blocks have faces on the same plane that look the same way."""
    spots = []
    for a, way in one:
        side = way.orthogonal().normalized()
        up = way.cross(side)
        flat_a = [Vector((side.dot(p), up.dot(p))) for p in a]
        for b, other in two:
            # From middle to middle, because the corners of a triangle come in another order each time.
            if way.dot(other) < 0.999 or abs(way.dot(sum(b, Vector()) - sum(a, Vector()))) / 3 >= APART - 1e-4:
                continue
            flat_b = [Vector((side.dot(p), up.dot(p))) for p in b]
            # A bit smaller, so that two faces which only touch do not count.
            middle_a, middle_b = sum(flat_a, Vector((0, 0))) / 3, sum(flat_b, Vector((0, 0))) / 3
            small_a = [middle_a + (p - middle_a) * 0.96 for p in flat_a]
            small_b = [middle_b + (p - middle_b) * 0.96 for p in flat_b]
            if intersect_tri_tri_2d(*small_a, *small_b):
                spots.append(tuple(round(v, 2) for v in sum(b, Vector()) / 3))
    return spots


def between_wheels(part, wanted, slots):
    """How far the body's zero point is from the ground in the middle between the wheels. Each wheel arch has
    to go as far to the front of its wheel's slot as to the back, on both sides and up to the same height."""
    low, high = part.box()
    skin, ups, off = part.skin(), [], [abs(low[1] - wanted["above_ground"]), abs(low[0] + high[0]) / 2]
    for name, slot in slots.items():
        if name in ("wheel_fl", "wheel_fr", "wheel_rl", "wheel_rr"):
            middle = Vector(slot["at"]) + Vector((math.copysign(0.2, slot["at"][0]), 0, 0))
            up, front, back = (skin.ray_cast(middle, Vector(way))[3] or 99 for way in ((0, 1, 0), (0, 0, -1), (0, 0, 1)))
            off.append(abs(front - back) / 2)
            ups.append(up)
    return max(*off, max(ups) - min(ups))


def zero_point(kind, low, high, corners):
    """How far the zero point is off, as said in the list."""
    middle = [abs(low[k] + high[k]) / 2 for k in range(3)]
    if kind in ("the van's own", "the engine's own", "in its place"):
        # `check_van`, `check_engine` and `check_fit` find out whether everything is in its place.
        return 0
    # The flat side with which a part is bolted on. The rest of the part may hang anywhere.
    flat = [p for p in corners if p.x < low[0] + 0.005]
    up, along = (abs(min(p[k] for p in flat) + max(p[k] for p in flat)) / 2 for k in (1, 2))
    # The round face against which the wheel lies. It is on the side that is nearer to the zero point.
    face = min(low[0], high[0], key=abs)
    hub = [p for p in corners if abs(p.x - face) < 0.005]
    round_ = [abs(min(p[k] for p in hub) + max(p[k] for p in hub)) / 2 for k in (1, 2)]
    # The middle of the lower edge of a pane that leans back.
    foot = [p for p in corners if p.y < low[1] + 0.005]
    return {
        "middle": max(middle),
        "middle of the bottom": max(middle[0], middle[2], abs(low[1])),
        "left side": max(abs(low[0]), up, along),
        # The front edge of the door bends, so only its foremost place is near the hinge line.
        "front edge": max(0, abs(low[2]) - 0.06),
        "rear edge": max(middle[0], abs(high[2])),
        "front side": max(middle[0], abs(low[2])),
        # The wheel stands 0.012 studs away, so that its back doesn't lie on the hub's face.
        "middle of the wheel": max(abs(abs(face) - 0.012), *round_),
        "line of the wheels": max(middle),
        "ends on the line of the wheels": middle[0],
        "middle of the rack": middle[0],
        "on the floor": max(0, middle[0] - 0.02, abs(low[1]) - 0.005),
        "lower edge": max(middle[0], abs(low[1] - 0.012), abs(min(p.z for p in foot) + 0.018)),
    }[kind]


def check(name, wanted, folder, sheet_size, points, slots):
    path = os.path.join(folder, name + ".glb")
    lines = []

    def say(question, good, seen=""):
        lines.append((question, bool(good), str(seen)))

    raw = read_json(path)
    names = [n.get("name", "") for n in raw["nodes"]] + [m["name"] for m in raw["meshes"]]
    bad = [n for n in names if "." in n or n.endswith(BAD_ENDINGS)]
    say("names without .001 and without Roblox's own endings", not bad, bad or "")
    extra = [k for k in ("animations", "cameras", "skins", "images", "extensionsUsed") if raw.get(k)]
    say("no camera, no light, no animation, no picture inside", not extra, extra or "")
    moved = [n["name"] for n in raw["nodes"] if {"rotation", "scale", "matrix", "translation"} & set(n)]
    say("place, turn and scale are applied", not moved, moved or "")
    many = [m["name"] for m in raw["meshes"] if len(m["primitives"]) != 1]
    say("one material for each mesh", not many, many or "")
    both = [m["name"] for m in raw["materials"] if m.get("doubleSided")]
    say("faces are drawn from one side only", not both, both or "")

    part = Part(path)
    say("its meshes", sorted(part.meshes) == sorted(wanted["meshes"]), ", ".join(sorted(part.meshes)))
    wrong = {n: m["materials"] for n, m in part.meshes.items()
             if m["materials"] != ["glass" if n.startswith(GLASS) else wanted["sheet"]]}
    say("on the right texture sheet", not wrong, wrong or wanted.get("sheet", "only glass"))

    low, high = part.box()
    size = [high[k] - low[k] for k in range(3)]
    fits = all(abs(size[k] - wanted["size"][k]) <= wanted["size"][k] * SIZE_OFF + SIZE_OFF_STUDS for k in range(3))
    say("size like in the list", fits, " x ".join(f"{v:.2f}" for v in size))
    if "above_ground" in wanted:
        off = between_wheels(part, wanted, slots)
    else:
        off = zero_point(wanted["zero_point"], low, high, part.points())
    say(f"zero point: {wanted['zero_point']}", off <= SAME_PLACE, f"{off:.3f} off")
    if "above_at_most" in wanted:
        say("fits under the bonnet", high[1] <= wanted["above_at_most"], f"{high[1]:.2f} above its zero point")

    say("triangles", part.count() <= wanted["triangles_at_most"], f"{part.count()} of {wanted['triangles_at_most']}")
    faults = {n: m["faults"] for n, m in part.meshes.items() if m["faults"]}
    say("every mesh is closed and none is inside out", not faults, faults or "")
    blocks = [block for mesh in part.meshes.values() for block in mesh["blocks"]]
    seen = [s for i, one in enumerate(blocks) for two in blocks[i + 1 :] for s in flicker(one, two)]
    say("no two faces that flicker", not seen, seen[:4] or "")

    x, y, wide, tall = wanted.get("room", (0, 0, 0, 0))
    outside, bare, painted, studs = 0, 0, 0.0, 0.0
    for n, mesh in part.meshes.items():
        if n.startswith(GLASS):
            continue
        bare += len(mesh["triangles"]) - len(mesh["spots"])
        for spots, corners in zip(mesh["spots"], mesh["triangles"]):
            pixels = [Vector((u * sheet_size, (1 - v) * sheet_size)) for u, v in spots]
            outside += any(
                not (x + 1 <= p.x <= x + wide - 1 and y + 1 <= p.y <= y + tall - 1) for p in pixels
            )
            a, b, c = (mesh["points"][i] for i in corners)
            size = (b - a).cross(c - a).length / 2
            covers = abs((pixels[1] - pixels[0]).cross(pixels[2] - pixels[0])) / 2
            studs, painted = studs + size, painted + covers
            bare += size > 0.001 and covers < size * BARE**2
    say("inside its own room on the sheet", not outside, f"{outside} triangles outside" if outside else "")
    say("has pixels on every side", not bare,
        f"{bare} triangles without" if bare else f"about {math.sqrt(painted / max(studs, 1e-9)):.0f} for a stud")

    say("points.json has the right sheet", points["sheet"] == wanted.get("sheet"), points["sheet"])
    wrong = [n for n, m in points["meshes"].items() if not same_box(part.meshes.get(n), m)]
    say("points.json has the right middles", not wrong and len(points["meshes"]) == len(part.meshes), wrong or "")
    bolts = {n: p for n, p in points["points"].items() if n.startswith("Bolt")}
    say("bolts", len(bolts) == wanted["bolts"], f"{len(bolts)} of {wanted['bolts']}")
    skin = part.skin()
    nearest = {n: skin.find_nearest(Vector(p["at"])) for n, p in bolts.items()}
    away = max((spot[3] for spot in nearest.values()), default=0)
    say("every bolt point lies on the part", away <= SAME_PLACE, f"{away:.3f}")
    turned = [n for n, spot in nearest.items() if (spot[1] - Vector(bolts[n]["out"])).length > 0.14]
    say("every bolt points straight out of the part", not turned, turned or "")
    spots = [Vector(p["at"]) for p in bolts.values()]
    close = min(((a - b).length for i, a in enumerate(spots) for b in spots[i + 1 :]), default=BOLTS_APART)
    say("no two bolts in the same place", close >= BOLTS_APART, f"at least {close:.2f} apart" if len(spots) > 1 else "")
    say("the mount point is the zero point", points["points"]["Mount"]["at"] == [0, 0, 0])
    # Nobody carries the body.
    if "held" in wanted:
        lines += check_hands(wanted["held"], part)

    twin = wanted.get("mirror_of")
    if twin:
        other = Part(os.path.join(folder, twin + ".glb"))
        same = all(corners_of(mesh, 1) == corners_of(other.meshes[n], -1) for n, mesh in part.meshes.items())
        say(f"is {twin} in a mirror", same and part.count() == other.count())
    return lines, part


def in_view(skin, aside):
    """Whether a player who looks straight ahead sees something this many degrees aside of the middle."""
    aside = math.radians(aside)
    for k in range(36):
        around = math.tau * k / 36
        way = Vector((math.cos(around) * math.sin(aside), math.sin(around) * math.sin(aside), -math.cos(aside)))
        if skin.ray_cast(Vector((0, EYES, 0)), way)[0]:
            return True
    return False


def check_hands(held, part):
    """The part the way a player carries it. `held` says where its middle is, and where its own right
    and up look, all counted from the player's HumanoidRootPart."""
    right, up = Vector(held["right"]), Vector(held["up"])
    straight = max(abs(right.length - 1), abs(up.length - 1), abs(right.dot(up))) < 0.001
    turn = Matrix((right, up, right.cross(up))).transposed().to_4x4()
    middle = [(a + b) / 2 for a, b in zip(*part.box())]
    place = Matrix.Translation(held["middle"]) @ turn @ Matrix.Translation(-Vector(middle))

    points = [place @ p for p in part.points()]
    low, high = ([side(p[k] for p in points) for k in range(3)] for side in (min, max))
    in_front, beside = high[2] < -BODY_DEEP, low[0] > BODY_WIDE or high[0] < -BODY_WIDE
    skin, ground = part.skin(place), FEET + low[1]
    away = skin.find_nearest(Vector((0, 0, 0)))[3]
    free = next((aside for aside in range(90) if in_view(skin, aside)), 90)
    return [
        ("in the hands: straight", straight, ""),
        ("in the hands: in front of the player or beside them", in_front or beside, ""),
        ("in the hands: near enough to hold", away <= IN_REACH, f"{away:.2f}"),
        ("in the hands: above the ground", ground >= OVER_GROUND, f"{ground:.2f}"),
        ("in the hands: the view ahead is free", free >= VIEW_FREE, f"{free} degrees around straight ahead"),
    ]


def corners_of(mesh, side):
    """Where each corner of each triangle lies, and where it lies on the sheet. -1 turns left into right."""
    return {
        (round(side * p.x, 3) + 0.0, round(p.y, 3), round(p.z, 3), round(u, 3), round(v, 3))
        for corners, spots in zip(mesh["triangles"], mesh["spots"])
        for p, (u, v) in zip((mesh["points"][i] for i in corners), spots)
    }


def same_box(mesh, about):
    if mesh is None:
        return False
    for k in range(3):
        low, high = min(p[k] for p in mesh["points"]), max(p[k] for p in mesh["points"])
        if abs((low + high) / 2 - about["middle"][k]) > 0.001 or abs(high - low - about["size"][k]) > 0.001:
            return False
    return True


# ---------- all parts on the test car ----------


def fitted(slot, opened=0.0):
    """Where a part goes. `opened` turns a door or the bonnet around its hinge, from 0 to 1.

    A slot whose part doesn't open stays as it is.
    """
    matrix = Matrix.Translation(slot["at"]) @ Matrix.Rotation(math.radians(slot["turn"]), 4, "Y")
    if opened and "opens" in slot:
        way = slot["opens"]
        matrix = matrix @ Matrix.Rotation(math.radians(way["to"] * opened), 4, Vector(way["around"]))
    return matrix


def seams(skin, body, look, low, high):
    """The seam around a closed door or bonnet, seen from outside along `look`.

    Rays walk over the part's edges on many lines. Each place where they go from the body to the
    part gives how wide the gap is, how far the part sticks out (or lies too deep, below zero) and how
    deep the gap goes in.
    """
    lines, step, widest = 24, 0.005, 160
    found = []
    one, two = (k for k in range(3) if not look[k])
    for walk, line in ((one, two), (two, one)):
        for number in range(lines):
            at = -5.0 * look
            at[line] = low[line] + (high[line] - low[line]) * (number + 0.5) / lines
            row = []
            for s in range(int((high[walk] - low[walk] + 0.4) / step)):
                at[walk] = low[walk] - 0.2 + s * step
                mine, other = (thing.ray_cast(at, look)[3] or 99.0 for thing in (skin, body))
                row.append((mine < other, min(mine, other)))
            for i, (is_part, deep) in enumerate(row):
                for j in range(i + 1, min(i + widest, len(row))):
                    next_part, next_deep = row[j]
                    if next_deep > deep + BOTTOM:
                        continue
                    if next_part != is_part and next_deep > deep - BOTTOM:
                        inside = max((d for _, d in row[i + 1 : j]), default=deep)
                        found.append(((j - i - 1) * step, deep - next_deep if next_part else next_deep - deep,
                                      inside - deep))
                    break
    return found


def free_views(place, out, things, side=1):
    """From which part of all sides a player can see a bolt, level or from above. With `side` -1 the player
    lies under the car."""
    free = count = 0
    for above in range(0, 90, 15):
        for k in range(24):
            a, b = math.tau * k / 24, math.radians(above)
            way = Vector((math.cos(a) * math.cos(b), side * math.sin(b), math.sin(a) * math.cos(b)))
            count += 1
            free += all(thing.ray_cast(place + out * 0.02, way, 4.0)[0] is None for thing in things)
    return free / count


def grey_kettu():
    """The test car as something that parts can touch: each of its things, and the outside in one."""
    empty_scene()
    bpy.context.view_layer.update()
    back = AXES.inverted().to_4x4()
    car, outside, outside_faces = {}, [], []
    for thing in test_car.build():
        shape = thing.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh()
        shape.calc_loop_triangles()
        corners = [back @ thing.matrix_world @ v.co for v in shape.vertices]
        faces = [tuple(t.vertices) for t in shape.loop_triangles]
        car[thing.name] = BVHTree.FromPolygons(corners, faces)
        if thing.name == test_car.BODY:
            outside_faces += [tuple(len(outside) + i for i in face) for face in faces]
            outside += corners
    return car, BVHTree.FromPolygons(outside, outside_faces)


def ways_of(slot):
    """Every way a wheel can stand: how far it steers, how far it is up, and its place."""
    (x, y, z), front = slot["at"], slot["at"][2] < 0
    # A turn to the right counts below zero, and the right wheel is on the inside then.
    for steer in [math.copysign(1, x) * turn for turn in (-INNER, -INNER / 2, 0, OUTER / 2, OUTER)] if front else [0]:
        for up in (-(HANG_FRONT if front else HANG_REAR), 0, BUMP):
            yield steer, up, fitted({"at": (x, y + up, z), "turn": slot["turn"] + steer})


def check_fit(slots, most, parts, points, stands, models, car, body, shell):
    """All parts in their slots, on the grey test Kettu."""
    lines = []

    def say(question, good, seen=""):
        lines.append((question, bool(good), str(seen)))

    total = shell.count() + sum(parts[s["model"]].count() for s in slots.values())
    say("triangles of the body and all parts on it", total <= most, f"{total} of {most}")
    closed = {n: parts[s["model"]].skin(fitted(s)) for n, s in slots.items()}
    # The list names the places where a rod goes through the metal, or a pipe through another part.
    free = {n: parts[s["model"]].skin(fitted(s), None, models[s["model"]].get("goes_through", ())) for n, s in slots.items()}
    hits = [f"{n} in {c}" for n, one in free.items() for c, two in car.items() if one.overlap(two)]
    say("no part sticks in the car", not hits, hits or "")
    listed = list(closed)
    hits = [f"{a} in {b}" for i, a in enumerate(listed) for b in listed[i + 1 :] if free[a].overlap(free[b])]
    say("no part sticks in another one", not hits, hits or "")
    corners = {n: [fitted(s) @ p for p in parts[s["model"]].points()] for n, s in slots.items()}
    # From the corners of the part to all others, and from their corners to it.
    far = {n: min(*(two.find_nearest(p)[3] for p in corners[n] for two in car.values()),
                  *(skin.find_nearest(p)[3] for a, b in ((a, n) if way else (n, a) for a in slots if a != n for way in (0, 1))
                    for skin in (closed[a],) for p in corners[b]))
           for n in slots}
    loose = [n for n, gap in far.items() if gap > IN_THE_AIR]
    say("no part hangs in the air", not loose, loose or f"{max(far.values()):.3f}")

    # What goes up and down and steers with a wheel, and what stays on the body.
    going = {n: models[s["model"]].get("moves", []) for n, s in slots.items()}
    staying = {n: parts[s["model"]].skin(fitted(s), set(parts[s["model"]].meshes) - set(going[n]))
               for n, s in slots.items() if set(parts[s["model"]].meshes) - set(going[n])}
    hits = []
    for name, slot in slots.items():
        if not going[name]:
            continue
        # A part that has a mesh on each side of this may hold itself, like the hub and its strut.
        rest = {**car, **{n: one for n, one in staying.items() if n != name}}
        for steer, up, moved in ways_of(slot):
            skin = parts[slot["model"]].skin(moved, going[name], models[slot["model"]].get("goes_through", ()))
            hits += [f"{name} in {c}, {steer} degrees, {up} up" for c, two in rest.items() if skin.overlap(two)]
    moving = [n for n in slots if going[n]]
    say("everything that moves with the wheels steers and goes up and down without touching", not hits,
        hits[:4] or ", ".join(moving))

    skins = {n: parts[s["model"]].skin(fitted(s)) for n, s in stands.items()}
    hits = [f"{a} in {b}" for a, one in skins.items() for b, two in (*car.items(), *closed.items()) if one.overlap(two)]
    say("the car stands on its blocks without sinking in", not hits, hits or "")
    gaps = [min(body.find_nearest(fitted(s) @ p)[3] for p in parts[s["model"]].points()) for s in stands.values()]
    say("every block carries the body", max(gaps) <= SAME_PLACE, f"{max(gaps):.3f}")

    for name, slot in slots.items():
        if "opens" not in slot:
            continue
        hits = []
        for step in range(1, 14):
            skin = parts[slot["model"]].skin(fitted(slot, step / 13))
            others = {**car, **{n: s for n, s in closed.items() if n != name}}
            angle = abs(slot["opens"]["to"]) * step / 13
            hits += [f"{c} at {angle:.0f} degrees" for c, two in others.items() if skin.overlap(two)]
        say(f"{name} opens {abs(slot['opens']['to'])} degrees without touching", not hits, hits[:3] or "")
        matrix = fitted(slot)
        low, high = (matrix @ Vector(corner) for corner in parts[slot["model"]].box())
        look = Vector((0, -1, 0)) if slot["opens"]["around"][0] else Vector((-math.copysign(1, slot["at"][0]), 0, 0))
        edge = seams(closed[name], body, look, low, high)
        wide, out, inside = (sorted(one) for one in zip(*edge)) if edge else ([], [], [])
        few = len(edge) // 20
        say(f"an even gap around {name}",
            len(edge) == 96 and GAP[0] <= wide[few] and wide[-1 - few] <= GAP[1],
            f"{wide[few]:.3f} to {wide[-1 - few]:.3f}, at {len(edge)} places" if edge else "no edge found")
        say(f"{name} is level with the body", edge and -LEVEL <= out[0] and out[-1] <= LEVEL,
            f"{out[0]:.3f} to {out[-1]:.3f}" if edge else "no edge found")
        say(f"no light through the gap around {name}", edge and inside[-1] <= DEEPEST,
            f"{inside[-1]:.3f} deep at most" if edge else "no edge found")

    open_parts = {n: parts[s["model"]].skin(fitted(s, 1.0)) for n, s in slots.items()}
    for name, slot in slots.items():
        about = models[slot["model"]]
        if about.get("on_stand"):
            # These bolts are turned while the engine is on its stand. `check_engine` looks at them.
            continue
        # Some bolts can only be reached when another part is off, such as those of the brakes behind the wheels.
        things = [*car.values(), *(one for n, one in open_parts.items() if n not in about.get("off_first", []))]
        matrix = fitted(slot, 1.0)
        ways = {}
        for bolt, p in points["models"][slot["model"]]["points"].items():
            if bolt.startswith("Bolt"):
                out = (matrix.to_3x3() @ Vector(p["out"])).normalized()
                ways[bolt] = free_views(matrix @ Vector(p["at"]), out, things, -1 if about.get("from_below") else 1)
        worst = min(ways.values(), default=1.0)
        say(f"a player sees the bolts of {name}", worst >= FREE_VIEWS, ", ".join(f"{v:.0%}" for v in ways.values()))
    return lines


def check_engine(engine, slots, parts, points, models):
    """The engine grows on its stand, part by part. Each one has to fit with only the parts before it."""
    lines = []

    def say(question, good, seen=""):
        lines.append((question, bool(good), str(seen)))

    say("points.json knows where the engine is in the car", points["engine"]["in_car"] == engine["in_car"])
    stand = parts[engine["stand"]]
    here = Vector(points["models"][engine["stand"]]["points"]["Engine"]["at"]) - Vector(engine["in_car"])
    built = {"the floor": block((-9, -1, -9), (9, 0, 9)), "the stand": stand.skin(Matrix.Identity(4))}
    corners, solid = {"the stand": stand.points()}, dict(built)
    for name in engine["order"]:
        slot = slots[name]
        matrix, part, about = Matrix.Translation(here) @ fitted(slot), parts[slot["model"]], models[slot["model"]]
        whole, mine = part.skin(matrix), [matrix @ p for p in part.points()]
        # Without the pins of the crankshaft, which go through the rods of the pistons.
        free = part.skin(matrix, None, about.get("goes_through", ()))
        hits = [other for other, skin in solid.items() if free.overlap(skin)]
        gap = min(min(min(built[n].find_nearest(p)[3] for p in mine), min(whole.find_nearest(p)[3] for p in corners[n])) for n in corners)
        say(f"{name} goes on and sticks in nothing", not hits and gap <= IN_THE_AIR, hits or f"{gap:.3f} from the next part")
        built[name], corners[name], solid[name] = whole, mine, free
        ways = {}
        for bolt, p in points["models"][slot["model"]]["points"].items():
            if bolt.startswith("Bolt"):
                out = (matrix.to_3x3() @ Vector(p["out"])).normalized()
                ways[bolt] = free_views(matrix @ Vector(p["at"]), out, built.values(), -1 if about.get("from_below") else 1)
        if ways:
            say(f"a player sees the bolts of {name}", min(ways.values()) >= FREE_VIEWS, ", ".join(f"{v:.0%}" for v in ways.values()))
    return lines


def block(low, high):
    """A box as something that others can touch."""
    corners = [(x, y, z) for x in (low[0], high[0]) for y in (low[1], high[1]) for z in (low[2], high[2])]
    return BVHTree.FromPolygons(corners, [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)])


def in_block(points, low, high):
    return any(all(low[k] < p[k] < high[k] for k in range(3)) for p in points)


def check_van(van, points, parts):
    """The Valko with its inside and its wheels: whether everything is where the game's code has it."""
    lines = []

    def say(question, good, seen=""):
        lines.append((question, bool(good), str(seen)))

    body, inside = parts[van["body"]], parts[van["inside"]]
    wheels = {n: parts[s["model"]] for n, s in van["slots"].items()}
    total = body.count() + inside.count() + sum(one.count() for one in wheels.values())
    say("triangles of the whole van", total <= van["triangles_at_most"], f"{total} of {van['triangles_at_most']}")
    wide, high, long = van["box"]
    low, top = body.box()
    broad = max(abs(p.x) for p in body.points() if not (-4.6 < p.z < -4.1 and p.y > 3.4)) * 2
    say("as long, as wide and as high as in file 01", top[2] <= long / 2 + 0.01 and low[2] >= -long / 2 - 0.01
        and broad <= wide + 0.005 and top[1] <= high + 0.005 and top[0] <= van["mirrors"] / 2,
        f"{broad:.2f} wide, {top[1]:.2f} high, {top[2] - low[2]:.2f} long")

    solid = {name: one.skin(None, {name}) for one in (body, inside) for name in one.meshes if not name.startswith(GLASS)}
    everything = [p for one in (body, inside) for p in one.points()]
    hits = []
    for name, slot in van["slots"].items():
        for steer, up, moved in ways_of(slot):
            skin = wheels[name].skin(moved)
            hits += [f"{name} in {c}, {steer} degrees, {up} up" for c, two in solid.items() if skin.overlap(two)]
    say("the wheels steer and go up and down without touching", not hits, hits[:4] or "")

    half, hits = van["cargo_wide"] / 2 - 0.005, []
    for number, (x, y, z) in enumerate(van["cargo"], 1):
        a, b = (x - half, y + 0.03, z - half), (x + half, y + CARGO_HIGH, z + half)
        hits += [f"{c} in place {number}" for c, two in solid.items() if block(a, b).overlap(two)]
        hits += [f"something in place {number}"] * in_block(everything, a, b)
    say("the four cargo places are free", not hits, hits or "")
    floor = [abs(solid["Body"].ray_cast(Vector((x, y + 1, z)), Vector((0, -1, 0)))[0].y - y) for x, y, z in van["cargo"]]
    say("and they lie on the floor", max(floor) <= 0.02, f"{max(floor):.3f} off")

    hits, off = [], []
    for name, seat in van["seats"].items():
        x, y, z = seat["at"]
        y += seat["high"] / 2
        side, tall, front, back = SITTER
        a, b = (x - side, y + 0.08, z - front), (x + side, y + tall, z + back)
        hits += [f"{c} at {name}" for c, two in solid.items() if block(a, b).overlap(two)]
        hits += [f"something at {name}"] * in_block(everything, a, b)
        spot = min(((y + 1 - hit.y), hit.y) for hit in (two.ray_cast(Vector((x, y + 1, z)), Vector((0, -1, 0)))[0] for two in solid.values()) if hit)
        off.append(abs(spot[1] - y))
    say("a player fits on every seat", not hits, hits or "")
    say("the cushions and the box are as high as the seats", max(off) <= 0.06, f"{max(off):.3f} off")

    lamps = []
    for name, at in van["lamps"].items():
        points_ = body.meshes[name]["points"]
        middle = [(min(p[k] for p in points_) + max(p[k] for p in points_)) / 2 for k in range(2)]
        front = min(p.z for p in points_)
        lamps.append(max(abs(middle[0] - at[0]), abs(middle[1] - at[1]), 0 if 0.02 <= front - at[2] <= 0.15 else 9))
    say("the lamps are behind their lights", max(lamps) <= SAME_PLACE, f"{max(lamps):.3f} off")

    eye, seen = Vector(van["eye"]), {}
    for name in ("Gauges", "ChokeKnob", "Key"):
        spots = [p for p in inside.meshes[name]["points"]] if name == "Gauges" else []
        spots.append(sum(inside.meshes[name]["points"], Vector()) / len(inside.meshes[name]["points"]))
        for spot in spots:
            way = (spot - eye).normalized()
            nearest = min((hit[3], c) for c, hit in ((c, two.ray_cast(eye, way)) for c, two in solid.items()) if hit[0])
            down = math.degrees(math.atan2(-way.y, -way.z))
            if name == "Gauges" and nearest[1] != name and (spot - eye).length - nearest[0] < 0.08:
                continue
            seen[name] = max(seen.get(name, 0), down if nearest[1] == name else 90)
    say("the driver sees all gauges, the choke and the key on a level look", len(seen) == 3 and max(seen.values()) <= SEES_DOWN,
        ", ".join(f"{n} {d:.0f} degrees down" for n, d in seen.items()))
    hits, (low_, up_, left, right) = set(), ROAD
    for down in range(low_, up_ + 1):
        for turn in range(left, right + 1, 2):
            a, b = math.radians(down), math.radians(turn)
            way = Vector((math.sin(b) * math.cos(a), math.sin(a), -math.cos(b) * math.cos(a)))
            hits |= {f"{c} at {down} up, {turn} aside" for c, two in solid.items() if two.ray_cast(eye, way)[0]}
    say("the road ahead is free", not hits, sorted(hits)[:4] or "")

    hits = []
    for name, (point, to) in van["doors"].items():
        about = points["models"][van["body"]]["points"][point]["at"]
        rest = {c: two for c, two in solid.items() if c != name}
        for step in range(1, 9):
            turn = Matrix.Translation(about) @ Matrix.Rotation(math.radians(to * step / 8), 4, "Y") @ Matrix.Translation(-Vector(about))
            hits += [f"{name} in {c} at {abs(to) * step / 8:.0f} degrees" for c, two in rest.items() if body.skin(turn, {name}).overlap(two)]
    say("the four doors open without touching", not hits, hits[:4] or "")
    about = points["models"][van["inside"]]["points"]["steering_wheel"]
    hits, at = set(), Matrix.Translation(about["at"])
    for step in range(12):
        turn = at @ Matrix.Rotation(math.tau * step / 12, 4, Vector(about["out"])) @ at.inverted()
        hits |= {c for c, two in solid.items() if c != "SteeringWheel" and inside.skin(turn, {"SteeringWheel"}).overlap(two)}
    say("the steering wheel turns without touching", not hits, hits or "")
    return lines


def check_list(wanted, points, folder):
    """The texture sheets, and whether the files, the list and points.json name the same things."""
    lines = []

    def say(question, good, seen=""):
        lines.append((question, bool(good), str(seen)))

    models, slots = wanted["models"], wanted["slots"]
    files = {name[:-4] for name in os.listdir(folder) if name.endswith(".glb")}
    # Each other set has a list of its own, such as `farm_points.json`, and its own check.
    for name in os.listdir(folder):
        if name.endswith("_points.json"):
            with open(os.path.join(folder, name), encoding="utf-8") as file:
                files -= set(json.load(file)["models"])
    other = sorted((files ^ set(models)) | (set(points["models"]) ^ set(models)))
    say("the list has the same models as the folder", not other, other or "")
    for kind in ("slots", "stands"):
        wrong = [n for n, s in wanted[kind].items() if points[kind].get(n) != {"at": s["at"], "turn": s["turn"]}]
        say(f"points.json has the {kind} of the list", not wrong and len(points[kind]) == len(wanted[kind]), wrong or "")
    van = wanted["van"]
    wrong = [n for n, s in van["slots"].items() if points["van_slots"].get(n) != {"at": s["at"], "turn": s["turn"]}]
    say("points.json has the van's wheels", not wrong and len(points["van_slots"]) == len(van["slots"]), wrong or "")
    # A worn or a better version of a part shares a slot. Its line in the list says which: "try_in".
    placed = {s["model"] for s in (*slots.values(), *wanted["stands"].values())} | {n for n, one in models.items() if "try_in" in one}
    placed |= {s["model"] for s in van["slots"].values()} | {wanted["car"]["body"], van["body"], van["inside"], wanted["engine"]["stand"]}
    homeless = sorted(set(models) - placed)
    say("every model has a slot", not homeless, homeless or "")

    pictures, taken = {}, {}
    for sheet, size in wanted["car"]["sheets"].items():
        wide, high, clear, pictures[sheet] = read_png(os.path.join(folder, sheet + ".png"))
        say(f"{sheet}.png is {size} x {size}", (wide, high) == (size, size), f"{wide} x {high}")
        say(f"{sheet}.png is see-through only if it is for car paint", clear == is_paint(sheet))
        taken[sheet] = np.zeros((size, size), bool)
    for name, one in models.items():
        # A mirrored or a larger model shares the room of the other one, and a model of bare glass has none.
        if "mirror_of" in one or "same_room_as" in one or "room" not in one:
            continue
        x, y, wide, high = one["room"]
        room = taken[one["sheet"]][y : y + high, x : x + wide]
        say(f"{name} shares its room with nobody", room.shape == (high, wide) and not room.any())
        room[:] = True
        say(f"the room of {name} is painted", is_painted(pictures[one["sheet"]], one["room"], is_paint(one["sheet"])))
    return lines


def is_painted(picture, room, see_through):
    """Whether the colours in a room differ, and whether car paint has see-through places."""
    x, y, wide, high = room
    pixels = np.empty((0, 0, 4)) if picture is None else picture[y : y + high, x : x + wide]
    if pixels.shape[:2] != (high, wide) or pixels[..., :3].std(axis=(0, 1)).max() < 0.02:
        return False
    return not see_through or pixels[..., 3].min() < 0.5 < pixels[..., 3].max()


def check_all(folder):
    """Every question about every file: a list of titles, each with its lines."""
    folder = os.path.abspath(folder)
    with open(os.path.join(HERE, "wanted.json"), encoding="utf-8") as file:
        wanted = json.load(file)
    with open(os.path.join(folder, "points.json"), encoding="utf-8") as file:
        points = json.load(file)
    models, slots, car = wanted["models"], wanted["slots"], wanted["car"]
    answers, parts = [("The list and the texture sheets", check_list(wanted, points, folder))], {}
    for name, one in models.items():
        lines, parts[name] = check(name, one, folder, car["sheets"].get(one.get("sheet")),
                                   points["models"][name], wanted["van"]["slots"] if one.get("car") == "van" else slots)
        answers.append((name, lines))
    kettu = wanted["stands"], models, *grey_kettu(), parts[car["body"]]
    title, most = "All parts on the grey test Kettu", car["triangles_at_most"]
    answers.append((title, check_fit(slots, most, parts, points, *kettu)))
    for name, one in models.items():
        if "try_in" in one:
            tried = {**slots, one["try_in"]: {**slots[one["try_in"]], "model": name}}
            answers.append((f"{title}, with {name}", check_fit(tried, most, parts, points, *kettu)))
    answers.append(("The engine on its stand", check_engine(wanted["engine"], slots, parts, points, models)))
    answers.append(("The whole van", check_van(wanted["van"], points, parts)))
    return answers


def main():
    after = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    failed = 0
    for title, lines in check_all(after[0] if after else os.path.join(MODELS, "upload")):
        print(f"\n{title}")
        for question, good, seen in lines:
            failed += not good
            print(f"  {'yes' if good else 'NO '}  {question}{': ' + seen if seen else ''}")
    print(f"\n{failed} lines say no" if failed else "\nEvery line says yes")
    sys.stdout.flush()
    os._exit(1 if failed else 0)


if __name__ == "__main__":
    main()
