"""Checks the finished files of the house's furniture (set 13) against the house-builder's list.

bash blender.sh -b --factory-startup -P check_home.py -- [another folder than ../upload]

The numbers are in `wanted_home.json`, typed in from the list in docs/specs/house-rooms.md and from `FarmLayout.luau`, never from the
scripts that build the models. What stands in the house already, from the beds to the coats, comes from ../upload.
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
from check_shop import spread
from pictures import place
from shared import MODELS

UPLOAD = os.path.join(MODELS, "upload")
# How much of the size on the list a model has to fill at least. The game puts a solid block of that size there, and nobody should run
# into something they don't see.
FILLED = 0.93
# A model stands this much higher here than in the game, so that it doesn't touch what it stands on
LIFT = 0.03


def block(low, high):
    """The twelve triangles of a box"""
    p = [Vector((low[0] if k & 1 else high[0], low[1] if k & 2 else high[1], low[2] if k & 4 else high[2])) for k in range(8)]
    return [[p[i] for i in some] for a, b, c, d in ((0, 1, 3, 2), (4, 5, 7, 6), (0, 1, 5, 4), (2, 3, 7, 6), (0, 2, 6, 4),
                                                    (1, 3, 7, 5)) for some in ((a, b, c), (a, c, d))]


def reaches(one, corners, room):
    """Whether a thing is in a room or cuts one of its sides"""
    low, high = room
    return any(all(low[k] < p[k] < high[k] for k in range(3)) for p in corners) or bool(one.overlap(tree(block(low, high))))


def main():
    after = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    folder = after[0] if after else UPLOAD
    with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "wanted_home.json"), encoding="utf-8") as file:
        wanted = json.load(file)
    with open(os.path.join(folder, "home_points.json"), encoding="utf-8") as file:
        about = json.load(file)
    points = about["models"]
    for sheet, size in wanted["sheets"].items():
        picture = read_png(os.path.join(folder, sheet + ".png"))
        say(picture[0] == size and picture[1] == size, f"{sheet}.png is {size} x {size}")
    say(set(points) == set(wanted["models"]), f"home_points.json has every model {set(points) ^ set(wanted['models']) or ''}")
    same = {name: [list(map(float, one)) for one in spots] for name, spots in about["places"].items()} == {name: [list(map(float, one)) for one in spots] for name, spots in wanted["places"].items()}
    say(same, "home_points.json has the places of the list")
    models = {}
    for name, (meshes, most, low, high) in wanted["models"].items():
        model = models[name] = Model(folder, name)
        a, b = model.box()
        say(sorted(model.meshes) == sorted(meshes), f"{name}: meshes {sorted(model.meshes)}")
        say(len(model.all) <= most, f"{name}: {len(model.all)} triangles of {most}")
        say(all(a[k] >= low[k] - 0.001 and b[k] <= high[k] + 0.001 for k in range(3)),
            f"{name}: from {[round(v, 2) for v in a]} to {[round(v, 2) for v in b]}, wanted {low} to {high}")
        say(all(b[k] - a[k] >= FILLED * (high[k] - low[k]) for k in range(3)),
            f"{name}: fills its size {[round((b[k] - a[k]) / (high[k] - low[k]), 2) for k in range(3)]}")
        sheets = {m["name"] for m in model.words.get("materials", [])}
        plain = {"glass"} if any(mesh.startswith("Glow") for mesh in meshes) else set()
        say(sheets == {*wanted["sheets"], *plain} and not model.words.get("images"), f"{name}: sheets {sorted(sheets)}")
        flat = ways(model.all)
        spots = [s for k, one in enumerate(flat) for s in flicker([one], flat[k + 1 :])]
        say(not spots, f"{name}: no flickering faces {len(spots) or ''} {sorted({tuple(round(v, 1) for v in s) for s in spots})[:9] if spots else ''}")
        wrong = [m for m, size in points[name]["meshes"].items() if any(abs(p - q) > 0.01 for p, q in zip(size["size"], spread(model.meshes[m])))]
        say(not wrong, f"{name}: the sizes in home_points.json are right {wrong or ''}")
        say(points[name]["points"] == {"Mount": {"at": [0.0, 0.0, 0.0]}}, f"{name}: Mount is its only point, and lies in its zero point")

    # Everything in its place in the house
    put, low, high = [], *wanted["inside"]
    for name, spots in {**wanted["places"], **wanted["standing"]}.items():
        ours = name in models
        triangles = (models[name] if ours else Model(UPLOAD, name)).all
        if name == "home":
            # The big rug lies under things. Only the curtains count.
            triangles = [t for t in triangles if max(p.y for p in t) > 1]
        for x, y, z, turn in spots:
            matrix = Matrix.Translation((0, LIFT * (2 if name in wanted["on"] else 1), 0)) @ place(x, y, z, turn)
            put.append((name, ours, tree(triangles, matrix), [matrix @ p for t in triangles for p in t]))
    # What hangs or stands at an inner wall touches it with its back, so the walls are a hair thinner here.
    walls = [([v + 0.01 for v in one], [v - 0.01 for v in two]) for one, two in wanted["walls"]]
    # Halvor's two papers hang on the walls too.
    walls += wanted["papers"]
    for number, (name, ours, one, corners) in enumerate(put):
        if not ours:
            continue
        out = max(max(low[k] - p[k], p[k] - high[k]) for p in corners for k in (0, 2))
        say(out <= 0.001, f"{name} is inside of the house {round(out, 3) if out > 0 else ''}")
        others = [other for k, (other, _, two, _) in enumerate(put) if k != number and "small_rug" not in (name, other) and one.overlap(two)]
        cut = any(reaches(one, corners, wall) for wall in walls)
        say(not others and not cut, f"{name} stands free {others or ''}{' but not of a wall or a paper' if cut else ''}")
    for what, room in wanted["free"].items():
        there = sorted({name for name, _, one, corners in put if name not in ("small_rug", "home") and reaches(one, corners, room)})
        say(not there, f"free: {what} {there or ''}")
    for name in wanted["windows"]:
        say(models[name].box()[1][1] <= wanted["window"] + 0.001, f"{name} ends under the curtains")
    total = sum(len(models[name].all) * len(spots) for name, spots in wanted["places"].items())
    say(total <= wanted["together"], f"triangles of all the furniture, each as often as it stands there: {total} of {wanted['together']}")
    for name, under in wanted["on"].items():
        x, y, z, _ = (wanted["places"].get(name) or wanted["standing"][name])[0]
        hit = tree(models[under].all, place(*wanted["places"][under][0])).ray_cast(Vector((x, y + 0.6, z)), Vector((0, -1, 0)), 3)[0]
        say(hit and abs(hit.y - y) < 0.03, f"{name} stands on the {under}, which is at {round(hit.y, 3) if hit else None} there, wanted {y}")
    print(f"  meshes in the house: {sum(len(models[name].meshes) * len(spots) for name, spots in wanted['places'].items())}")
    print("Every line says yes" if not check_farm.bad else f"{check_farm.bad} lines say no")


if __name__ == "__main__":
    main()
