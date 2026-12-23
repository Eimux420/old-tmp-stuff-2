"""Checks the finished files of the road and the forest (set 8).

bash blender.sh -b --factory-startup -P check_road.py -- [another folder than ../upload]

`wanted_road.json` has the numbers. They are typed in from `Trees.luau`, `_Forest.luau`, `_Roadside.luau`, `_Signs.luau` and
`Shapes.luau`, never from the scripts that build the models.
"""

import sys

sys.dont_write_bytecode = True

import json
import math
import os

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import numpy as np
from mathutils import Vector

import check_farm
import road_map
from check_farm import Model, say, tree, ways
from check_models import flicker, read_png
from pictures import place
from shared import HERE, MODELS


def close(a, b, by):
    return all(abs(x - y) <= by for x, y in zip(a, b))


def highest(skin, x, z):
    hit = skin.ray_cast(Vector((x, 60, z)), Vector((0, -1, 0)))[0]
    return hit.y if hit else -9.0


def main():
    after = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    folder = after[0] if after else os.path.join(MODELS, "upload")
    with open(os.path.join(HERE, "wanted_road.json"), encoding="utf-8") as file:
        wanted = json.load(file)
    with open(os.path.join(folder, "road_points.json"), encoding="utf-8") as file:
        points = json.load(file)["models"]
    for sheet, size in wanted["sheets"].items():
        picture = read_png(os.path.join(folder, sheet + ".png"))
        say(picture[0] == size and picture[1] == size, f"{sheet}.png is {size} x {size}")
    say(set(points) == set(wanted["models"]), f"road_points.json has every model {set(points) ^ set(wanted['models']) or ''}")
    models = {}
    for name, want in wanted["models"].items():
        print(name)
        model = models[name] = Model(folder, name)
        say(sorted(model.meshes) == want["meshes"], f"meshes: {sorted(model.meshes)}")
        say(len(model.all) <= want["triangles_at_most"], f"triangles: {len(model.all)} of {want['triangles_at_most']}")
        a, b = model.box()
        say(all(a[k] >= want["low"][k] and b[k] <= want["high"][k] for k in range(3)), f"box: {[round(v, 2) for v in a]} to {[round(v, 2) for v in b]}")
        sheets = {m["name"] for m in model.words.get("materials", [])}
        say(sheets <= {want["sheet"], "glass"} and not model.words.get("images"), f"sheets: {sorted(sheets)}")
        flat = ways(model.all)
        spots = [s for k, one in enumerate(flat) for s in flicker([one], flat[k + 1 :])]
        say(not spots, f"no flickering faces {spots[:3] if spots else ''}")
        about = points[name]["meshes"]
        wrong = [m for m, some in model.meshes.items() if m not in about or not close(about[m]["size"], [max(p[k] for t in some for p in t) - min(p[k] for t in some for p in t) for k in range(3)], 0.01)]
        say(not wrong, f"road_points.json has the right sizes {wrong or ''}")

    print("the trees")
    for kind, wide, high in (("spruce_a", 15, 39), ("spruce_b", 15, 39), ("spruce_c", 15, 39), ("birch_a", 14.25, 28), ("birch_b", 14.25, 28)):
        for name in (kind, kind + "_far_winter", kind + "_far_summer"):
            a, b = models[name].box()
            across = max(b[0] - a[0], b[2] - a[2])
            say(abs(b[1] - high) < 1.2 and abs(a[1]) < 0.1 and 0.72 * wide < across < 1.2 * wide, f"{name} is {across:.1f} wide and {b[1]:.1f} high, like a grey one of {wide} and {high}")
    for kind in "abc":
        # The snow may touch the needles, but nothing of it may hang in the air beside them.
        needles = tree(models[f"spruce_{kind}"].all)
        far = max(needles.find_nearest(p)[3] for t in models[f"spruce_{kind}_snow"].all for p in t)
        say(far < 1.1, f"all snow of spruce_{kind} lies on its branches, {far:.2f} studs away at most")

    print("the banks")
    for one in "ab":
        for two in "ab":
            row = tree([[p + Vector((20 * k, 0, 0)) for p in t] for k, n in enumerate((one, two)) for t in models[f"snow_bank_{n}"].all])
            low = min(max(highest(row, x, z / 4) for z in range(-8, 9)) for x in np.arange(-8, 28, 0.5))
            say(low > 0.9, f"a row of {one} and {two}, 20 studs apart as in the game, has no gap: {low:.2f} studs high at its lowest place")
    # A lane of 18 studs leaves the loop road of 30. The middle of a bank is 2.1 studs outside of the edge.
    right, left = (tree(models["snow_bank_corner"].all, place(x, 0, 2.1, turn)) for x, turn in ((11.1, 0), (-11.1, -90)))
    hits = [(x, z) for x in np.arange(-8, 8.1, 0.5) for z in np.arange(-6, 30, 0.5) if max(highest(right, x, z), highest(left, x, z)) > 0]
    say(not hits, f"the lane between two corners is free, 16 studs wide {hits[:3] if hits else ''}")
    joined = tree([t for t in models["snow_bank_corner"].all] + [[p + Vector((20, 0, 0)) for p in t] for t in models["snow_bank_a"].all])
    low = min(max(highest(joined, x, z / 4) for z in range(-10, 11)) for x in np.arange(6, 28, 0.5))
    say(low > 0.7, f"the next bank stands 20 studs from the corner and joins it: {low:.2f} studs high at its lowest place")
    front = tree(models["snow_wall"].all)
    low = min(front.ray_cast(Vector((x, 3, 30)), Vector((0, 0, -1)))[0].z for x in range(-15, 16))
    say(-4 < low, f"the snow wall closes all 30 studs of the road, {low:.1f} studs from its zero point at the most")

    print("the moose")
    moose, about = models["moose"], points["moose"]["points"]
    joints = {"Neck": ("Body", "Neck"), "Head": ("Neck", "Head"), **{f"Hip{s}": ("Body", f"Leg{s}") for s in ("FrontLeft", "FrontRight", "BackLeft", "BackRight")},
              **{f"Knee{s}": (f"Leg{s}", f"Shin{s}") for s in ("FrontLeft", "FrontRight", "BackLeft", "BackRight")}}
    say(set(joints) <= set(about), f"it has all its joints {set(joints) - set(about) or ''}")
    for joint, both in joints.items():
        at = Vector(about[joint]["at"])
        inside = [all(min(p[k] for t in moose.meshes[m] for p in t) - 0.05 <= at[k] <= max(p[k] for t in moose.meshes[m] for p in t) + 0.05 for k in range(3)) for m in both]
        say(all(inside), f"{joint} lies where {both[0]} and {both[1]} meet")
    hooves = [min(p.y for t in moose.meshes[m] for p in t) for m in moose.meshes if m.startswith("Shin")]
    say(all(abs(h) < 0.02 for h in hooves), "all four hooves stand on the ground")

    print("the weight")
    size = {name: len(model.all) for name, model in models.items()}
    spruce = sum(size[f"spruce_{k}"] + size[f"spruce_{k}_snow"] for k in "abc") / 3
    birch, far = (size["birch_a"] + size["birch_b"]) / 2, max(size[n] for n in size if n.endswith("_far_winter"))
    _, lines = road_map.count()
    heavy = (lines[:, 2] - lines[:, 3]) * spruce + lines[:, 3] * birch + lines[:, 4] * far
    k = heavy.argmax()
    most = wanted["in_view"]["triangles_at_most"]
    say(heavy[k] <= most, f"the thickest place shows {lines[k, 2]} near trees and {lines[k, 4]} far ones: {heavy[k]:.0f} triangles of {most}. In the middle it is {np.median(heavy):.0f}")
    print("Every line says yes" if not check_farm.bad else f"{check_farm.bad} lines say no")
    sys.exit(1 if check_farm.bad else 0)


if __name__ == "__main__":
    main()
