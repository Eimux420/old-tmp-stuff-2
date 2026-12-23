"""The models of the road (set 7) and of the village (set 8), which are covered with strips that repeat, or painted on sheets of their own.

bash blender.sh -b --factory-startup -P set_07_road.py -- [another folder than ../upload] [shapes] [road|village]

`shapes` leaves the sheets as they are, because they take long. `road_points.json` and `village_points.json` have the middle
and the size of every mesh, and the named points.
"""

import sys

sys.dont_write_bytecode = True

import importlib
import json
import os

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import strips_map
from farm_paint import sheet
from hall import Strips
from set_06_farm import paint_things, save, strip_sheet
from shared import MODELS
from textures import save_png

SETS = {"road": ("part_trees", "part_roadside"), "village": ("part_street_lamp", "part_homes")}


# What is painted side by side, as on the farm: its script, its sheet, and its room there
THINGS = {"road": ({"signs": ("part_signs", "road_things", (0, 0, 512, 250)), "moose": ("part_moose", "road_things", (0, 250, 512, 262))}, {"road_things": 512}),
          "village": ({}, {})}


def main():
    after = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    folder = next((a for a in after if a not in ("shapes", *SETS)), os.path.join(MODELS, "upload"))
    os.makedirs(folder, exist_ok=True)
    for name in [a for a in after if a in SETS] or SETS:
        models = {}
        for part in SETS[name]:
            for model, made in importlib.import_module(part).build().items():
                models[model] = save(folder, model, made["meshes"], Strips(), strip_sheet, made.get("points", {}))
        models.update(paint_things(*THINGS[name], folder))
        if "shapes" not in after:
            save_png(os.path.join(folder, name + ".png"), sheet(name, strips_map.RULES))
        with open(os.path.join(folder, name + "_points.json"), "w", encoding="utf-8", newline="\n") as file:
            json.dump({"models": models}, file, indent=1)
            file.write("\n")
    print("DONE")


if __name__ == "__main__":
    main()
