"""The models of the road and the forest (set 8). Most are covered with strips that repeat. The signs and the moose have a
sheet of their own.

bash blender.sh -b --factory-startup -P set_08_road.py -- [another folder than ../upload] [shapes|paint|things]

`shapes` makes only the models with strips, `paint` only their sheet, `things` only the signs and the moose. Without a word it
makes everything. `road_points.json` has the middle and the size of every mesh, and the named points.
"""

import sys

sys.dont_write_bytecode = True

import importlib
import json
import os

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import strips_road
from farm_paint import sheet
from hall import Strips
from set_06_farm import paint_things, save, strip_sheet
from shared import MODELS
from textures import save_png

STEPS = ("shapes", "paint", "things")
SHAPES = ("part_trees", "part_roadside")
# What is painted side by side, as on the farm: its script, its sheet, and its room there
THINGS = {"signs": ("part_signs", "road_things", (0, 0, 512, 250)), "moose": ("part_moose", "road_things", (0, 250, 512, 262))}


def keep(path, models):
    with open(path, "w", encoding="utf-8", newline="\n") as file:
        json.dump({"models": dict(sorted(models.items()))}, file, indent=1)
        file.write("\n")


def main():
    after = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    folder = next((a for a in after if a not in STEPS), os.path.join(MODELS, "upload"))
    steps = [a for a in after if a in STEPS] or STEPS
    os.makedirs(folder, exist_ok=True)
    path, models = os.path.join(folder, "road_points.json"), {}
    if os.path.exists(path) and len(steps) < len(STEPS):
        with open(path, encoding="utf-8") as file:
            models = json.load(file)["models"]
    if "shapes" in steps:
        for part in SHAPES:
            for model, made in importlib.import_module(part).build().items():
                models[model] = save(folder, model, made["meshes"], Strips(), strip_sheet, made.get("points", {}))
        keep(path, models)
    if "paint" in steps:
        save_png(os.path.join(folder, "road.png"), sheet("road", strips_road.RULES))
    if "things" in steps:
        models.update(paint_things(THINGS, {"road_things": 512}, folder))
    keep(path, models)
    print("DONE")


if __name__ == "__main__":
    main()
