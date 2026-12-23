"""Pictures of the road and the forest (set 8).

bash blender.sh -b --factory-startup -P pictures_08_road.py -- <folder> [view,view] [folder with the files]
"""

import sys

sys.dont_write_bytecode = True

import json
import math
import os
import random

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy
from mathutils import Matrix, Vector

import road_map
import strips_road  # noqa: F401

from check_models import fitted
from hall import facing
from pictures import Stage, copy, dress, place, plain, put
from pictures_01_kettu import FOX, UPLOAD, Parts
from pictures_06_farm import PHONE, WIDE, Files
from shared import AXES, empty_scene, linear, make_mesh

VAN = "#7FA3AD"
# View: picture size, eye, target, angle, sun
VIEWS = {
    "first": (PHONE, (2, 6.5, 60), (2, 11.5, 0), 60, -1),
    "trees_near": (WIDE, (0, 7, 92), (0, 17, 0), 64, -1),
    "trees_far": (WIDE, (0, 7, 116), (0, 17, 0), 64, -1),
    "roadside": (PHONE, (-6, 17, 52), (4, 0, -8), 74, -1),
    "signs": (PHONE, (6, 6.5, 60), (6, 7.0, 0), 76, -1),
    "closed": (WIDE, (12, 7.5, 78), (0, 7, 0), 62, -1),
    "moose": (PHONE, (-3, 5.8, -26), (3.5, 5.4, 0), 58, 1),
    "road_day": (PHONE, None, None, 88, -1),
    "road_dusk": (PHONE, None, None, 80, -1),
}
SNOWY, PACKED = "#DCE4EA", "#C3CED8"


def scaled(x, z, turn, wide, high):
    return place(x, -0.4, z, turn) @ Matrix.Diagonal((wide, high, wide, 1))


def tree(files, kind, x, z, turn, wide=1.0, high=1.0, snow=True):
    where = scaled(x, z, turn, wide, high)
    files.add(kind, where)
    if snow and kind.startswith("spruce") and "far" not in kind:
        files.add(kind + "_snow", where)


def car(model, slots, where, paint):
    parts = Parts()
    for name in model:
        for thing in parts.add(name, where, paint):
            thing.hide_render = False
    for slot in parts.wanted[slots]["slots"].values() if slots == "van" else parts.wanted["slots"].values():
        parts.add(slot["model"], where @ fitted(slot), paint)


def first(files, stage):
    """One of each beside the van, for a first look."""
    tree(files, "spruce_a", 27, -10, 40)
    tree(files, "spruce_b", -34, -26, 10, 0.95, 0.85)
    tree(files, "birch_a", 6, -16, 10)
    for number, x in enumerate((-46, -26, -6, 14, 34, 54)):
        files.add("snow_bank_b" if number % 2 else "snow_bank_a", place(x, 0, -2, 180))
    files.add("marker_pole", place(12, 0, 3))
    car(["van_body", "van_inside"], "van", place(-14, 0, 17, 62), VAN)
    stage.player(3, 16, 200)


class Many(Files):
    """Puts the same thing many times without a copy of its mesh. All of them have the look of the first."""

    def __init__(self, folder):
        super().__init__(folder)
        self.first = {}

    def add(self, model, matrix=None, colour="#FFFFFF"):
        if (model, colour) not in self.first:
            made = super().add(model, matrix, colour)
            self.first[model, colour] = made
            return made
        return [put(copy(thing), matrix) for thing in self.first[model, colour]]


def shown(things):
    for thing in things:
        thing.hide_render = False
    return things


def flat(points, code, name):
    shape = [facing([Vector(p) for p in points], [(0, 0)] * len(points), (0, 1, 0), "wood")]
    return dress(make_mesh(name, shape, None, name), plain(code, 0.95))


def words(text, x, y, z, high, turn=0.0, middle=True, base=None):
    """What the game writes on an empty signpost. It is no part of the model."""
    curve = bpy.data.curves.new(text, "FONT")
    curve.body, curve.size = text, high * 1.4
    curve.align_x, curve.align_y = "CENTER" if middle else "LEFT", "CENTER"
    thing = bpy.data.objects.new(text, curve)
    bpy.context.scene.collection.objects.link(thing)
    curve.materials.append(plain("#F1F0EA", 0.6))
    # Blender writes in the plane x, y. Its reader stands at +z there, and at -z here.
    face = Matrix(((-1, 0, 0, 0), (0, 1, 0, 0), (0, 0, -1, 0), (0, 0, 0, 1)))
    thing.matrix_world = AXES.to_4x4() @ (base or Matrix.Identity(4)) @ Matrix.Translation((x, y, z)) @ face
    return thing


def signpost(files, base, lines):
    files.add(f"signpost_{len(lines)}", base)
    top = 4 + 2.6 * len(lines) + 0.6
    for k, (arrow, name, far) in enumerate(lines):
        y = top - 0.3 - 2.6 * (k + 0.5)
        words({"Left": "\u2190", "Right": "\u2192", "Ahead": "\u2191"}[arrow], 9.0, y, -0.2, 1.7, base=base)
        words(name, 7.4, y, -0.2, 1.2, middle=False, base=base)
        words(far, -7.6, y, -0.2, 1.2, base=base)


def trees_near(files, stage):
    for k, name in enumerate(("spruce_a", "spruce_b", "spruce_c", "birch_a", "birch_b", "birch_a", "birch_b")):
        where = scaled(-49 + 16.3 * k, 0, 200 + 25 * k, 1, 1)
        files.add(name, where)
        if k < 3 or k > 4:
            files.add(name + ("_snow" if k < 3 else "_leaves"), where)
    stage.player(8, 14)


def trees_far(files, stage):
    names = [f"{tree}_far" for tree in ("spruce_a", "spruce_b", "spruce_c", "birch_a", "birch_b")]
    for k, name in enumerate(names):
        files.add(name + "_winter", scaled(-64 + 14 * k, 0, 20, 1, 1))
        files.add(name + "_summer", scaled(10 + 14 * k, 0, 20, 1, 1))
    stage.player(1, 14)


def roadside(files, stage):
    """The mouth of a lane. The loop road runs along x, and the lane goes to -z."""
    flat([(-90, 0.03, 0), (90, 0.03, 0), (90, 0.03, 30), (-90, 0.03, 30)], PACKED, "Loop")
    flat([(-9, 0.02, -90), (9, 0.02, -90), (9, 0.02, 1), (-9, 0.02, 1)], PACKED, "Lane")
    x, z = 9 + 2.1, -2.1
    files.add("snow_bank_corner", place(x, 0, z, 90))
    files.add("snow_bank_corner", place(-x, 0, z, 180))
    for k, name in enumerate(("a", "bend_out", "b")):
        files.add(f"snow_bank_{name}", place(x + 20 + 20 * k, 0, z - (k == 2) * 3.4, 180 + 20 * (k == 2)))
        files.add("snow_bank_" + "ba"[k % 2], place(x, 0, z - 20 - 20 * k, 90))
        files.add("snow_bank_" + "ab"[k % 2], place(-x, 0, z - 20 - 20 * k, -90))
    files.add("snow_bank_b", place(-x - 20, 0, z, 180))
    files.add("snow_bank_end_right", place(-x - 36, 0, z, 180))
    files.add("marker_pole", place(-15, 0, -5))
    files.add("marker_pole", place(15, 0, -5))
    for name, there in (("spruce_a", (34, -26, 20)), ("birch_b", (-30, -24, 0)), ("spruce_c", (-52, -36, 70))):
        tree(files, name, *there)
    car(["van_body", "van_inside"], "van", place(27, 0, 16, 84), VAN)


def signs(files, stage):
    signpost(files, place(-27, 0, 0, 180), (("Right", "KOIVURANTA", "150 m"), ("Ahead", "GRANLUND", "500 m")))
    signpost(files, place(-5, 0, -4, 180), (("Ahead", "VILLAGE", "1.3 km"),))
    files.add("sign_frostvik", place(17, 0, -1, 180))
    files.add("sign_moose", place(31, 0, 5, 180))
    files.add("signpost_1", place(47, 0, 0, 14))
    stage.player(6.5, 6, 180)


def closed(files, stage):
    flat([(-15, 0.03, -10), (15, 0.03, -10), (15, 0.03, 90), (-15, 0.03, 90)], PACKED, "Loop")
    files.add("snow_wall", place())
    files.add("sign_closed", place(0, 0, 6, 180))
    car(["van_body", "van_inside"], "van", place(-7, 0, 32), VAN)
    stage.player(6, 24)


def moose(files, stage):
    files.add("moose", place(-2, 0, 0, 38))
    walking(files, place(11, 0, 9, -62), 24.0, 14.0, "AntlerLeft", "AntlerRight")
    stage.player(-11, 2, 0)
    tree(files, "spruce_b", 24, 30, 20)
    tree(files, "spruce_a", -16, 36, 20)


def walking(files, where, step, nod, *without):
    """The moose in the middle of a step, turned around its named points, as the game will do it."""
    with open(os.path.join(files.folder, "road_points.json"), encoding="utf-8") as file:
        points = {name: Vector(p["at"]) for name, p in json.load(file)["models"]["moose"]["points"].items()}
    around = lambda name, turn: Matrix.Translation(points[name]) @ Matrix.Rotation(math.radians(turn), 4, "X") @ Matrix.Translation(-points[name])
    neck = around("Neck", nod)
    turns = {"Body": Matrix.Identity(4), "Neck": neck, **{name: neck @ around("Head", -nod * 0.6) for name in ("Head", "AntlerLeft", "AntlerRight")}}
    for name, way in (("FrontRight", 1), ("BackLeft", 0.8), ("FrontLeft", -0.8), ("BackRight", -0.7)):
        hip = around("Hip" + name, step * way)
        turns["Leg" + name] = hip
        turns["Shin" + name] = hip @ around("Knee" + name, (24 if name.startswith("Back") else -26) * (way > 0))
    for thing in files.add("moose", where):
        name = thing.name.split(".")[0].split(" ")[0]
        if name in without:
            bpy.data.objects.remove(thing)
        else:
            put(thing, where @ turns[name])


def road(files, stage, along, van_ahead, dusk=False):
    """The real curve of the loop road, with the forest, the banks and the poles as thick as in the game."""
    places, ways = road_map.walk(road_map.LOOP)
    here = int(along / 8)
    eye, way = places[here], ways[here]
    # Everything counts from the camera, and the road goes on to -z.
    turn = math.atan2(-way[0], -way[1])
    c, s = math.cos(turn), math.sin(turn)
    local = lambda p: (c * (p[0] - eye[0]) - s * (p[1] - eye[1]), s * (p[0] - eye[0]) + c * (p[1] - eye[1]))
    chance, line = random.Random(5), [local(p) for p in places[max(here - 6, 0) : here + 130]]
    right = [((b[1] - a[1]), -(b[0] - a[0])) for a, b in zip(line, line[1:])]
    right = [(x / math.hypot(x, z), z / math.hypot(x, z)) for x, z in right]
    for k in range(len(line) - 2):
        a, b, p, q = line[k], line[k + 1], right[k], right[k + 1]
        for low, high, code, up in ((-15, 15, PACKED, 0.03), (-9.4, -7.2, "#B2BEC9", 0.05), (-4.0, -1.8, "#B2BEC9", 0.05), (1.8, 4.0, "#B2BEC9", 0.05), (7.2, 9.4, "#B2BEC9", 0.05)):
            flat([(a[0] + p[0] * low, up, a[1] + p[1] * low), (a[0] + p[0] * high, up, a[1] + p[1] * high), (b[0] + q[0] * high, up, b[1] + q[1] * high), (b[0] + q[0] * low, up, b[1] + q[1] * low)], code, f"Road{k} {low}")
    for k in range(0, len(line) - 3, 5):
        for number, x in enumerate((k * 8 + 4, k * 8 + 24)):
            spot = min(int(x / 8), len(line) - 3)
            for side in (-1, 1):
                p, (ax, az) = line[spot], right[spot]
                off, facing_road = side * 17.1, math.degrees(math.atan2(side * ax, side * az))
                files.add("snow_bank_" + chance.choice("ab"), place(p[0] + ax * off, 0, p[1] + az * off, facing_road))
                if number == 0 and k % 12 == 0:
                    files.add("marker_pole", place(p[0] + ax * side * 18, 0, p[1] + az * side * 18))
    for x, z, angle, high, wide, birch, near in road_map.forest():
        at = local((x, z))
        far = math.hypot(*at)
        if at[1] > 30 or far > road_map.RADIUS or abs(math.atan2(at[0], -at[1])) > 1.0:
            continue
        kind = ("birch_" + "ab"[int(angle * 50) % 2]) if birch else "spruce_" + "aabbc"[int(angle * 50) % 5]
        name = kind if near else kind + "_far_winter"
        where = place(at[0], -0.6, at[1], math.degrees(angle)) @ Matrix.Diagonal((wide / 15, high * 0.8 / 28 if birch else (high + 4) / 39, wide / 15, 1))
        files.add(name, where)
        if near and not birch:
            files.add(kind + "_snow", where)
    spot = van_ahead // 8 + 6
    p, (ax, az) = line[spot], right[spot]
    heading = math.degrees(math.atan2(az, -ax))
    van = place(p[0] + ax * 6.5, 0, p[1] + az * 6.5, heading)
    car(["van_body", "van_inside"], "van", van, VAN)
    return van, line, right


def mist(code, far):
    """The air of the game: things turn into the colour of the sky with the distance."""
    for made in bpy.data.materials:
        if not made.node_tree:
            continue
        nodes, links = made.node_tree.nodes, made.node_tree.links
        out = next((n for n in nodes if n.type == "OUTPUT_MATERIAL"), None)
        if not out or not out.inputs["Surface"].links:
            continue
        before = out.inputs["Surface"].links[0].from_socket
        camera, part, fade, blend, air = (nodes.new(kind) for kind in ("ShaderNodeCameraData", "ShaderNodeMath", "ShaderNodeMath", "ShaderNodeMixShader", "ShaderNodeEmission"))
        part.operation, fade.operation = "DIVIDE", "POWER"
        links.new(camera.outputs["View Distance"], part.inputs[0])
        part.inputs[1].default_value = -far
        fade.inputs[0].default_value = math.e
        links.new(part.outputs[0], fade.inputs[1])
        air.inputs["Color"].default_value = linear(code)
        links.new(fade.outputs[0], blend.inputs["Fac"])
        links.new(air.outputs[0], blend.inputs[1])
        links.new(before, blend.inputs[2])
        links.new(blend.outputs[0], out.inputs["Surface"])


def road_day(files, stage):
    van, line, right = road(files, stage, 3300, 56)
    mist("#C9D8E4", 900)
    return (3.0, 7.5, 6.0), (2.5, 9.0, -60)


def road_dusk(files, stage):
    van, line, right = road(files, stage, 4060, 24, True)
    p, (ax, az) = line[6 + 14], right[6 + 14]
    walking(files, place(p[0] - ax * 4, 0, p[1] - az * 4, math.degrees(math.atan2(-ax, -az))), 20.0, 6.0)
    for x in (-2.2, 2.2):
        light = bpy.data.lights.new("Headlight", "SPOT")
        light.energy, light.color, light.spot_size, light.spot_blend, light.shadow_soft_size = 170000, (1.0, 0.80, 0.52), math.radians(120), 1.0, 0.3
        thing = bpy.data.objects.new("Headlight", light)
        bpy.context.scene.collection.objects.link(thing)
        # A spot shines along its own -z, which is up in our axes turned back by a quarter.
        thing.matrix_world = AXES.to_4x4() @ van @ place(x, 2.6, -9.3, 0, -3)
    stage.sun.data.energy = 0.10
    stage.sun.data.color = (0.6, 0.7, 1.0)
    lights = [n for n in stage.scene.world.node_tree.nodes if n.type == "BACKGROUND"]
    for node in lights:
        if node.inputs["Color"].links:
            node.inputs["Strength"].default_value = 0.10
        else:
            node.inputs["Color"].default_value = linear("#39475C")
    mist("#39475C", 700)
    return (6.0, 7.8, 10.0), (3.0, 6.5, -60)


SCENES = {"first": first, "trees_near": trees_near, "trees_far": trees_far, "roadside": roadside, "signs": signs, "closed": closed, "moose": moose, "road_day": road_day, "road_dusk": road_dusk}


def main():
    folder, *rest = sys.argv[sys.argv.index("--") + 1 :]
    upload = rest[1] if len(rest) > 1 else UPLOAD
    for name in rest[0].split(",") if rest and rest[0] != "all" else VIEWS:
        size, eye, at, angle, sun = VIEWS[name]
        empty_scene()
        stage, files = Stage(folder), Many(upload)
        there = SCENES[name](files, stage)
        eye, at = there or (eye, at)
        stage.camera.data.angle = math.radians(angle)
        stage.shoot(name, size, eye, at, sun=sun)
        print("SHOT", name)
    print("DONE")


if __name__ == "__main__":
    main()
