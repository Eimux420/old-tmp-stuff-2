"""Checks the finished files of the village (set 10) against the grey one. Its numbers are in `wanted_village.json`.

bash blender.sh -b --factory-startup -P check_village.py -- [another folder than ../upload]
"""

import sys

sys.dont_write_bytecode = True

import json
import os

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import numpy as np
from mathutils import Matrix, Vector

import check_farm
from check_farm import Model, say, tree, ways
from check_models import flicker, read_png
from pictures import place
from shared import HERE, MODELS

# The street has 12 lamps, and in the picture of the village stand 36 steps of garden fence.
MANY = {"street_lamp": 12, "street_lamp_snow": 12, "mailbox": 6, "mailbox_snow": 6, "home_door": 2, "fence_garden": 36, "fence_garden_snow": 36, "fence_garden_post": 12, "fence_garden_post_snow": 12, "fence_yard": 0, "fence_yard_snow": 0}


def flickers(triangles):
    """Pairs of faces that lie on one plane. Only pairs that numpy finds close together get the slow look."""
    flat = ways(triangles)
    way = np.array([n for _, n in flat])
    corners = np.array([[tuple(p) for p in t] for t, _ in flat])
    low, high, found = corners.min(1), corners.max(1), []
    for k in range(len(flat) - 1):
        rest = slice(k + 1, None)
        near = np.abs(way[rest] @ way[k]) > 0.999
        near &= np.abs((corners[rest, 0] - corners[k, 0]) @ way[k]) < 0.05
        near &= ((low[rest] < high[k] + 0.02) & (high[rest] > low[k] - 0.02)).all(1)
        others = [flat[k + 1 + i] for i in np.nonzero(near)[0]]
        if others:
            found += flicker([flat[k]], others)
    return found


def corners_of(triangles):
    points = np.array([tuple(p) for t in triangles for p in t])
    return points.min(0), points.max(0)


def house(name, about, model, wanted):
    wide, high, deep = about["size"]
    say(sorted(model.meshes) == ["GlowWindows", "House"] + ["Room"] * about["room"], f"meshes: {sorted(model.meshes)}")
    say(len(model.all) <= wanted["house_at_most"], f"triangles: {len(model.all)} of {wanted['house_at_most']}")
    low, top = corners_of(model.all)
    # The slab of the roof reaches 1.4 studs over the walls, and the step 3.05 to the front.
    say(np.allclose((low[0], top[0]), (-wide / 2 - 1.4, wide / 2 + 1.4), atol=0.02) and abs(low[2] + deep / 2 + 3.05) < 0.02, f"wide {low[0]:.2f} to {top[0]:.2f}, its step reaches {low[2]:.2f}")
    # Rays from outside meet the walls at their grey places.
    skin = tree(model.meshes["House"])
    for at, way, far in (((wide * 0.15, 2.5, -40), (0, 0, 1), deep), ((wide * 0.15, 2.5, 40), (0, 0, -1), deep), ((-40, 2.5, 3), (1, 0, 0), wide), ((40, 2.5, 3), (-1, 0, 0), wide)):
        hit = skin.ray_cast(Vector(at), Vector(way))[0]
        there = abs(hit.dot(Vector(way))) if hit else 0
        say(abs(there - far / 2) < 0.02, f"the wall seen along {way} stands {there:.2f} from the middle")
    hit = skin.ray_cast(Vector((wide * 0.3, 90, 0.01)), Vector((0, -1, 0)))[0]
    say(hit and abs(hit.y - (high + about["rise"] + 0.6 / np.cos(np.arctan2(about["rise"], deep / 2)))) < 0.05, f"the ridge is {hit.y:.2f} high")
    top, hit = high + about["rise"] + 3.1, skin.ray_cast(Vector((wide * 0.22 + 0.4, 90, deep * 0.08 + 0.4)), Vector((0, -1, 0)))[0]
    say(hit and abs(hit.y - top) < 0.02, f"the chimney stands at its grey place, {hit.y:.2f} high")
    # Every window glows where the grey one is, 3.6 x 3.6.
    glow = tree(model.meshes["GlowWindows"])
    lost = []
    for s in (-1, 1):
        for way in (1, -1):
            for dx in (-1.7, 0.5, 1.7):
                for dy in (-1.7, 0.3, 1.7):
                    at = Vector((s * wide * 0.31 + dx, high * 0.52 + dy, -way * (deep / 2 + 5)))
                    hit = glow.ray_cast(at, Vector((0, 0, way)), 7)[0]
                    if not hit:
                        lost.append(tuple(round(v, 1) for v in at))
    say(not lost, f"all four windows glow at their grey places {lost[:3] or ''}")
    if about["room"]:
        whole, hits = tree(model.all), []
        for i in range(31):
            for j in range(31):
                at = Vector((-2.48 + 4.96 * i / 30, 0.62 + 7.56 * j / 30, -deep / 2 - 0.9))
                hit = whole.ray_cast(at, Vector((0, 0, 1)), 6)[0]
                if hit:
                    hits.append(tuple(round(v, 2) for v in hit))
        say(not hits, f"the doorway is free, 5 x 7.6 {hits[:3] or ''}")
        hit = whole.ray_cast(Vector((0.3, 5, 0.2)), Vector((0, -1, 0)))[0]
        over = whole.ray_cast(Vector((0.3, 5, 0.2)), Vector((0, 1, 0)))[0]
        say(hit and over and abs(hit.y - 0.6) < 0.01 and abs(over.y - (high - 0.4)) < 0.01, f"the floor is {hit.y:.2f} and the ceiling {over.y:.2f} high")


def main():
    after = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    folder = after[0] if after else os.path.join(MODELS, "upload")
    with open(os.path.join(HERE, "wanted_village.json"), encoding="utf-8") as file:
        wanted = json.load(file)
    with open(os.path.join(folder, "village_points.json"), encoding="utf-8") as file:
        points = json.load(file)["models"]
    for sheet, size in wanted["sheets"].items():
        picture = read_png(os.path.join(folder, sheet + ".png"))
        say(picture[0] == size and picture[1] == size, f"{sheet}.png is {size} x {size}")
    names = {*wanted["models"], *wanted["houses"], *(f"{n}_snow" for n in wanted["houses"])}
    say(set(points) == names, f"village_points.json has every model {set(points) ^ names or ''}")
    models, total = {}, 0
    for name in sorted(names):
        print(name)
        model = models[name] = Model(folder, name)
        total += len(model.all) * MANY.get(name, 1)
        if name in wanted["houses"]:
            house(name, wanted["houses"][name], model, wanted)
        elif name in wanted["models"]:
            about = wanted["models"][name]
            say(sorted(model.meshes) == about["meshes"], f"meshes: {sorted(model.meshes)}")
            say(len(model.all) <= about["triangles"], f"triangles: {len(model.all)} of {about['triangles']}")
            low, high = corners_of(model.all)
            say((low >= np.array(about["box"][:3])).all() and (high <= np.array(about["box"][3:])).all(), f"box: {low.round(2).tolist()} to {high.round(2).tolist()}")
        else:
            say(sorted(model.meshes) == ["Snow"] and len(model.all) <= wanted["house_snow_at_most"], f"triangles: {len(model.all)} of {wanted['house_snow_at_most']}")
        sheets = {m["name"] for m in model.words.get("materials", [])}
        say(sheets <= {*wanted["sheets"], "glass"} and not model.words.get("images"), f"sheets: {sorted(sheets)}")
        spots = flickers([t for mesh, some in model.meshes.items() if not mesh.startswith("Glow") for t in some])
        say(not spots, f"no flickering faces {len(spots)} {spots[:3] if spots else ''}")
        wrong = [mesh for mesh, about in points[name]["meshes"].items() if not np.allclose(about["size"], np.subtract(*corners_of(model.meshes[mesh])[::-1]), atol=0.01)]
        say(not wrong, f"village_points.json has the right sizes {wrong or ''}")
    print("the village")
    for name, about in wanted["houses"].items():
        if about["room"]:
            walls = tree([t for mesh in ("House", "Room") for t in models[name].meshes[mesh] if not all(p.y < 0.61 for p in t)])
            middle = Matrix.Translation((0, 4.4, 0.5 - about["size"][2] / 2))
            hinge = Matrix.Translation((2.4, 0, 0))
            touch = [turn for turn in range(-90, 91, 5) if tree(models["home_door"].all, middle @ hinge @ place(turn=turn) @ hinge.inverted()).overlap(walls)]
            say(not touch, f"the door of {name} swings both ways without touching the house {touch or ''}")
    say(total <= wanted["village_at_most"], f"triangles of the whole village: {total} of {wanted['village_at_most']}")
    print("Every line says yes" if not check_farm.bad else f"{check_farm.bad} lines say no")


if __name__ == "__main__":
    main()
