"""Checks the finished files of Mirja's shop (set 11) against the grey shop.

bash blender.sh -b --factory-startup -P check_shop.py -- [another folder than ../upload]

The numbers are in `wanted_shop.json`, typed in from `_Village.luau`, `Houses.luau`, `Rooms.luau`, `_MirjasCounterSetup.luau` and
`FoodSamples.luau`, never from the scripts that build the models.
"""

import sys

sys.dont_write_bytecode = True

import json
import os

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from mathutils import Matrix, Vector

import check_farm
from check_farm import Model, say, tree, ways
from check_models import flicker, read_png
from pictures import place
from shared import MODELS


def spread(triangles):
    points = [p for t in triangles for p in t]
    return [max(p[k] for p in points) - min(p[k] for p in points) for k in range(3)]


def main():
    after = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    folder = after[0] if after else os.path.join(MODELS, "upload")
    with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "wanted_shop.json"), encoding="utf-8") as file:
        wanted = json.load(file)
    with open(os.path.join(folder, "shop_points.json"), encoding="utf-8") as file:
        about = json.load(file)
    points, places = about["models"], about["places"]
    for sheet, size in wanted["sheets"].items():
        picture = read_png(os.path.join(folder, sheet + ".png"))
        say(picture[0] == size and picture[1] == size, f"{sheet}.png is {size} x {size}")
    say(set(points) == set(wanted["models"]), f"shop_points.json has every model {set(points) ^ set(wanted['models']) or ''}")
    models = {}
    for name, (meshes, most, low, high) in wanted["models"].items():
        model = models[name] = Model(folder, name)
        a, b = model.box()
        say(sorted(model.meshes) == sorted(meshes), f"{name}: meshes {len(model.meshes)}")
        say(len(model.all) <= most, f"{name}: {len(model.all)} triangles of {most}")
        say(all(a[k] >= low[k] - 0.01 and b[k] <= high[k] + 0.01 for k in range(3)), f"{name}: from {[round(v, 2) for v in a]} to {[round(v, 2) for v in b]}")
        sheets = {m["name"] for m in model.words.get("materials", [])}
        say(sheets <= {*wanted["sheets"], "glass"} and not model.words.get("images"), f"{name}: sheets {sorted(sheets)}")
        flat = ways([t for mesh, some in model.meshes.items() if not mesh.startswith("Glass") for t in some])
        spots = [s for k, one in enumerate(flat) for s in flicker([one], flat[k + 1 :])]
        say(not spots, f"{name}: no flickering faces {len(spots) or ''} {sorted({tuple(round(v, 1) for v in s) for s in spots})[:9] if spots else ''}")
        wrong = [m for m, size in points[name]["meshes"].items() if any(abs(p - q) > 0.01 for p, q in zip(size["size"], spread(model.meshes[m])))]
        say(not wrong, f"{name}: the sizes in shop_points.json are right {wrong or ''}")
        missing = [p for p in wanted["points"].get(name, []) if p not in points[name]["points"]]
        say(not missing, f"{name}: its named points are there {missing or ''}")

    x0, y0, x1, y1, start, end = wanted["doorway"]
    skin = tree(models["shop"].all)
    hits = [(i, j) for i in range(41) for j in range(31)
            if skin.ray_cast(Vector((x0 + (x1 - x0) * i / 40, y0 + (y1 - y0) * j / 30, start)), Vector((0, 0, 1)), end - start)[0]]
    say(not hits, f"the doorway is free, {x1 - x0:.1f} x {y1 - y0:.1f} studs {hits[:3] or ''}")
    drop = lambda x, y, z, way: skin.ray_cast(Vector((x, y, z)), Vector(way), 40)[0]
    for (at, way, axis, value) in wanted["walls"]:
        hit = drop(*at, way)
        say(hit and abs(hit[axis] - value) < 0.02, f"from {at} the shop is at {round(hit[axis], 2) if hit else None}, wanted {value}")

    # Standing on the floor is no fault, so the lowest and the highest places stay out of this.
    room = [t for t in models["shop"].all if not all(abs(p.y - 0.6) < 0.02 or abs(p.y - 14.6) < 0.02 for p in t)]
    walls, put = tree(room), []
    for name, spots in places.items():
        if name in ("shop_sign", "shop_door", "price_board", "shop_mat"):
            continue
        for x, y, z, turn in spots:
            put.append((name, tree(models[name].all, Matrix.Translation((0, 0.06 if name in ("counter_shelf", "weather_board") else 0.03, 0)) @ place(x, y, z, turn))))
    for number, (name, one) in enumerate(put):
        others = [other for other, two in put[number + 1 :] if one.overlap(two)]
        say(not others and not one.overlap(walls), f"{name} stands free {others or ''}{' of the walls: no' if one.overlap(walls) else ''}")
    x, y, z, _ = places["shop_door"][0]
    for way in (1, -1):
        struck = [turn for turn in range(5, 96, 10) if any(tree(models["shop_door"].all, place(x, y, z, way * turn)).overlap(two) for _, two in put)]
        say(not struck, f"the door opens {'one' if way == 1 else 'the other'} way and strikes nothing {struck or ''}")
    for name, joint in wanted["joints"].items():
        at = points["mirja"]["points"][joint]["at"]
        inside = all(min(p[k] for t in models["mirja"].meshes[name] for p in t) - 0.03 <= at[k] <= max(p[k] for t in models["mirja"].meshes[name] for p in t) + 0.03 for k in range(3))
        say(inside, f"mirja: {name} turns in {joint}, which lies in it")
    total = sum(len(models[name].all) * len(spots) for name, spots in places.items()) + len(models["shop"].all) + len(models["shop_snow"].all)
    say(total <= wanted["together"], f"triangles of the shop with all in it and Mirja: {total} of {wanted['together']}")
    calls = sum(len(models[name].meshes) * len(spots) for name, spots in places.items()) + len(models["shop"].meshes) + 1
    print(f"  meshes in it: {calls}")
    print("Every line says yes" if not check_farm.bad else f"{check_farm.bad} lines say no")


if __name__ == "__main__":
    main()
