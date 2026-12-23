"""Checks the finished files of the farm (set 6) against the grey farm.

bash blender.sh -b --factory-startup -P check_farm.py -- [another folder than ../upload]

The numbers here are typed in from `FarmLayout.luau`, `buildBarn.luau`, `buildHouse.luau`, `buildHall.luau` and
`_Yards.luau`, never from the scripts that build the models. So a wrong number there shows up here.
"""

import sys

sys.dont_write_bytecode = True

import json
import math
import os

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree

from check_models import flicker, read_json, read_png
from pictures import place
from shared import AXES, MODELS, empty_scene

SHEETS = {"farm_barn": 1024, "farm_house": 1024, "farm_things": 1024, "farm_signs": 512}
# Model: its meshes, the most triangles, and the box it has to stay in: low x, y, z and high x, y, z
MODELS_WANTED = {
    "barn": (("Barn", "Glass", "Inside"), 900, (-31.5, -2, -21.53), (31.5, 27, 21.53)),
    "barn_door_l": (("Leaf",), 250, (-0.01, -0.01, -0.25), (11.01, 12.31, 0.25)),
    "barn_door_r": (("Leaf",), 250, (-11.01, -0.01, -0.25), (0.01, 12.31, 0.25)),
    "barn_snow": (("Snow",), 100, (-31.5, 13, -22.5), (31.5, 29, 22.5)),
    "box_motor": (("Crate", "FrontMotor", "Lid", "TopMotor"), 300, (-2.51, -0.01, -1.61), (2.51, 2.61, 1.61)),
    "box_body": (("Crate", "FrontBody", "Lid", "TopBody"), 300, (-2.51, -0.01, -1.61), (2.51, 2.61, 1.61)),
    "box_seats": (("Crate", "FrontSeats", "Lid", "TopSeats"), 300, (-2.51, -0.01, -1.61), (2.51, 2.61, 1.61)),
    "workbench": (("Bench", "Things", "Tools"), 650, (-6.01, -0.01, -2.0), (6.01, 7.31, 1.61)),
    "work_lamp": (("GlowHead", "Head", "Stand"), 600, (-1.6, -0.01, -1.6), (1.6, 7.1, 1.61)),
    "barn_lamp": (("GlowBulb", "Shade"), 300, (-0.9, -1.4, -0.9), (0.9, 0.01, 0.9)),
    "house_lamp": (("GlowHouse", "ShadeHouse"), 300, (-0.9, -2.7, -0.9), (0.9, 0.01, 0.9)),
    "house": (("Glass", "House", "Inside"), 1000, (-21.5, -2, -18.6), (21.5, 23.1, 16.52)),
    "house_door": (("Glass", "Leaf"), 250, (-0.05, -0.01, -0.31), (4.41, 7.41, 0.31)),
    "house_snow": (("Snow",), 120, (-21.5, 8, -19), (21.5, 22, 17.5)),
    "stove": (("Door", "GlowDoor", "GlowFire", "Pipe", "Stove"), 800, (-1.51, -0.01, -1.7), (1.51, 9.81, 1.51)),
    "woodbox": (("Woodbox",), 150, (-2.51, -0.01, -1.37), (2.51, 2.1, 1.37)),
    "log": (("Log",), 40, (-1.01, -0.4, -0.4), (1.01, 0.4, 0.4)),
    "bed": (("Bed", "Blanket"), 350, (-1.96, -0.01, -3.7), (1.96, 2.7, 3.7)),
    "home": (("Home",), 700, (-19.3, 0.1, -14.3), (19.3, 7.5, 14.3)),
    "gate": (("Gate",), 300, (-14.5, -1.3, -1.0), (14.5, 16.2, 1.0)),
    "gate_snow": (("Snow",), 40, (-14.5, 14.8, -1.1), (14.5, 16.7, 1.1)),
    "name_koivuranta": (("Koivuranta",), 60, (-9.01, -1.51, -0.21), (9.01, 1.8, 0.21)),
    "name_granlund": (("Granlund",), 60, (-9.01, -1.51, -0.21), (9.01, 1.8, 0.21)),
    "boards_house": (("House",), 60, (-2.95, -2.1, -0.3), (2.95, 2.1, 0.0)),
    "boards_barn": (("Barn",), 60, (-3.95, -2.6, -0.3), (3.95, 2.6, 0.0)),
    "sign_free_farm": (("Sign",), 60, (-3.51, -0.7, -0.2), (3.51, 6.3, 0.5)),
}
# What the whole farm may weigh in triangles, with all beds and logs, on a phone beside the two cars
FARM_MOST = 9000
# An opening that has to be free: its model, low and high x and y, and from which z to which z
FREE = (("barn", (-10.98, 0.25, 10.98, 12.47), -24.0, -17.0), ("house", (-2.18, 0.25, 2.18, 7.57), -24.0, -11.0), ("gate", (-11.38, 0.0, 11.38, 11.5), -4.0, 4.0))
BARN = (("box_motor", place(-24, 0.2, -8, -90)), ("box_body", place(-24, 0.2, 0, -90)), ("box_seats", place(-24, 0.2, 8, -90)),
        ("workbench", place(10, 0.2, 17.6)), ("work_lamp", place(9, 0.2, -9)), ("barn_lamp", place(-15, 15, 0)), ("barn_lamp", place(15, 15, 0)))
HOUSE = (("stove", place(-15, 0.2, 11)), ("woodbox", place(-8, 0.2, 12)), ("house_lamp", place(0, 10, 0)),
         *(("bed", place(x, 0.2, 10)) for x in (2, 7, 12, 17)))
LOGS = tuple(place(-8, 0.2, 12) @ place(-1.8 + k % 5 * 0.9, 0.7 + k // 5 * 0.5, 0, 90) for k in range(10))
# The wheels that lean on the right wall, as blocks: 0.6 studs wide and 2.1 high
WHEELS = tuple((27.4, z) for z in (-6, -2, 2, 6))

bad = 0


def say(good, words):
    global bad
    bad += not good
    print(f"  {'yes' if good else 'NO '}  {words}")


class Model:
    def __init__(self, folder, name):
        path = os.path.join(folder, name + ".glb")
        self.words = read_json(path)
        empty_scene()
        bpy.ops.import_scene.gltf(filepath=path)
        back = AXES.inverted()
        self.meshes = {}
        for thing in bpy.context.scene.objects:
            if thing.type == "MESH":
                thing.data.calc_loop_triangles()
                corners = [back @ (thing.matrix_world @ v.co) for v in thing.data.vertices]
                self.meshes[thing.name.split(".")[0]] = [[corners[i] for i in t.vertices] for t in thing.data.loop_triangles]
        self.all = [t for some in self.meshes.values() for t in some]

    def box(self):
        points = [p for t in self.all for p in t]
        return [min(p[k] for p in points) for k in range(3)], [max(p[k] for p in points) for k in range(3)]


def tree(triangles, matrix=None):
    points = [matrix @ p if matrix else p for t in triangles for p in t]
    return BVHTree.FromPolygons(points, [(k, k + 1, k + 2) for k in range(0, len(points), 3)], epsilon=0.0)


def ways(triangles):
    return [(t, (t[1] - t[0]).cross(t[2] - t[0]).normalized()) for t in triangles if (t[1] - t[0]).cross(t[2] - t[0]).length > 1e-9]


def main():
    after = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    folder = after[0] if after else os.path.join(MODELS, "upload")
    for sheet, size in SHEETS.items():
        picture = read_png(os.path.join(folder, sheet + ".png"))
        say(picture[0] == size and picture[1] == size, f"{sheet}.png is {size} x {size}")
    models = {}
    with open(os.path.join(folder, "farm_points.json"), encoding="utf-8") as file:
        points = json.load(file)["models"]
    say(set(points) == set(MODELS_WANTED), "farm_points.json has every model")
    for name, (meshes, most, low, high) in MODELS_WANTED.items():
        print(name)
        model = models[name] = Model(folder, name)
        say(tuple(sorted(model.meshes)) == meshes, f"meshes: {sorted(model.meshes)}")
        say(len(model.all) <= most, f"triangles: {len(model.all)} of {most}")
        a, b = model.box()
        say(all(a[k] >= low[k] and b[k] <= high[k] for k in range(3)), f"box: {[round(v, 2) for v in a]} to {[round(v, 2) for v in b]}")
        sheets = [m["name"] for m in model.words.get("materials", [])]
        say(set(sheets) <= {*SHEETS, "glass"} and not model.words.get("images"), f"sheets: {sheets}")
        flat = ways([t for mesh, some in model.meshes.items() if not mesh.startswith("Glass") for t in some])
        spots = [s for k, one in enumerate(flat) for s in flicker([one], flat[k + 1 :])]
        say(not spots, f"no flickering faces {spots[:3] if spots else ''}")
        wrong = [mesh for mesh, about in points[name]["meshes"].items() if any(abs(about["size"][k] - (max(p[k] for t in model.meshes[mesh] for p in t) - min(p[k] for t in model.meshes[mesh] for p in t))) > 0.01 for k in range(3))]
        say(not wrong, f"farm_points.json has the right sizes {wrong or ''}")
    print("the farm")
    for name, (x0, y0, x1, y1), start, end in FREE:
        skin, hits = tree([t for t in models[name].all]), []
        for i in range(41):
            for j in range(31):
                at = Vector((x0 + (x1 - x0) * i / 40, y0 + (y1 - y0) * j / 30, start))
                hit = skin.ray_cast(at, Vector((0, 0, 1)), end - start)[0]
                if hit:
                    hits.append(tuple(round(v, 1) for v in hit))
        say(not hits, f"the opening of the {name} is free, {x1 - x0:.1f} x {y1 - y0:.1f} studs {hits[:3] if hits else ''}")
    for building, things, floor in (("barn", BARN, 0.2), ("house", HOUSE, 0.2)):
        # Standing on the floor and hanging from the ceiling is no fault, so both stay out of this.
        up = 15.0 if building == "barn" else 10.0
        walls = [t for t in models[building].all if not all(abs(p.y - floor) < 0.01 or abs(p.y - up) < 0.01 for p in t)]
        room = tree(walls)
        put = [(name, tree(models[name].all, matrix)) for name, matrix in things]
        for number, (name, one) in enumerate(put):
            hits = one.overlap(room)
            others = [other for other, two in put[number + 1 :] if one.overlap(two)]
            say(not hits and not others, f"{name} stands free in the {building} {others} {[tuple(round(v, 1) for v in walls[h[1]][0]) for h in hits[:2]] if hits else ''}")
    crate = tree(models["woodbox"].all, place(-8, 0.2, 12))
    say(not any(tree(models["log"].all, at).overlap(crate) for at in LOGS), "ten logs lie in the woodbox and touch no side")
    barn = tree([t for t in models["barn"].all if not all(p.y < 0.65 for p in t)])
    lean = [z for x, z in WHEELS for k in range(-10, 11) if barn.ray_cast(Vector((x, 1.3, z + k * 0.104)), Vector((1, 0, 0)), 1.6)[0]]
    say(not lean, f"nothing of the wall is where the four wheels lean {lean}")
    for side, x, way in (("l", -11.0, -1), ("r", 11.0, 1)):
        touch, struck = [], []
        inside = tree([t for t in models["barn"].all if all(p.z > -19.1 for p in t) and not all(p.y < 0.21 for p in t) and not all(p.y > 14.9 for p in t)])
        lamp = tree(models["work_lamp"].all, place(9, 0.2, -9))
        for turn in range(0, 96, 5):
            leaf = tree(models[f"barn_door_{side}"].all, place(x, 0.2, -19.6, turn=way * turn))
            touch += [f"at {turn}"] if leaf.overlap(inside) else []
            struck += [turn] if leaf.overlap(lamp) else []
        say(not touch, f"the {'left' if side == 'l' else 'right'} leaf of the barn swings in without touching the barn {touch[:4]}")
        if struck:
            # So it is in the grey farm too. The lamp's place is a number of the game, not of these models.
            print(f"  note that this leaf goes through the work lamp from {struck[0]} degrees on")
    total = sum(len(models[name].all) for name in MODELS_WANTED if not name.startswith(("name_granlund", "boards", "sign", "bed", "log")))
    total += 4 * len(models["bed"].all) + 10 * len(models["log"].all) + len(models["barn_lamp"].all)
    say(total <= FARM_MOST, f"triangles of one farm with all that stands in it: {total} of {FARM_MOST}")
    print("Every line says yes" if not bad else f"{bad} lines say no")


if __name__ == "__main__":
    main()
