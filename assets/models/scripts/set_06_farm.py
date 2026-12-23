"""The models of a farm (set 6): the barn, the house, the gate and what stands in them.

bash blender.sh -b --factory-startup -P set_06_farm.py -- [another folder than ../upload] [grey]

The buildings are covered with strips that repeat (`hall.py`, painted by `farm_paint.py`). `farm_points.json` has the
middle and the size of every mesh, and where each thing stands. `grey` leaves out the paint.
"""

import sys

sys.dont_write_bytecode = True

import importlib
import json
import os
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import numpy as np

from hall import SHEET, STRIPS, Strips
from set_01_kettu import GLASS, keep_old, points_of
from shared import MODELS, empty_scene, make_mesh, save_glb
from textures import rgb, save_png

BUILDINGS = ("part_barn",)
GREYS = {"red_foot": "#8E9299", "red": "#A3A7AE", "tar": "#6E737B", "raw": "#B5B2AC", "worn": "#9A978F", "stone": "#7C8088",
         "white": "#E6E8EA", "beam": "#85817A", "iron": "#4C5057", "snow": "#F4F7FA", "ochre": "#B4B0A2", "room_foot": "#C4C2BC",
         "room": "#D4D2CC", "floor": "#9E988C", "ceiling": "#DEDEDC", "brick": "#8A7F7A", "trim": "#EEEEEE"}


def grey_sheet(sheet):
    pixels = np.zeros((SHEET, SHEET, 3))
    for name, strip in STRIPS.items():
        if strip.sheet == sheet:
            pixels[strip.top : strip.top + strip.pixels] = rgb(GREYS[name])
    return pixels


def main():
    start = time.time()
    after = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    grey = "grey" in after
    folder = next((a for a in after if a != "grey"), os.path.join(MODELS, "upload"))
    os.makedirs(folder, exist_ok=True)
    models = {}
    for part in BUILDINGS:
        for name, made in importlib.import_module(part).build().items():
            empty_scene()
            path, old = os.path.join(folder, name + ".glb"), None
            if os.path.exists(path):
                with open(path, "rb") as file:
                    old = file.read()
            things = []
            for mesh, shapes in made["meshes"].items():
                clear = mesh.startswith(GLASS)
                sheets = {STRIPS[face.chart].sheet for shape in shapes for face in shape} if not clear else {"glass"}
                assert len(sheets) == 1, f"{name}, {mesh}: a mesh has only one picture, not {sheets}"
                things.append(make_mesh(mesh, shapes, None if clear else Strips(), sheets.pop()))
            size = save_glb(things, path)
            keep_old(path, old)
            models[name] = points_of(made["meshes"], (), made.get("points", {}))
            print(f"{name}.glb: {size / 1024:.0f} kB, {sum(len(f.points) - 2 for s in made['meshes'].values() for shape in s for f in shape)} triangles")
    for sheet in sorted({strip.sheet for strip in STRIPS.values()}):
        if grey:
            pixels = grey_sheet(sheet)
        else:
            import farm_paint
            pixels = farm_paint.sheet(sheet)
        save_png(os.path.join(folder, sheet + ".png"), pixels)
    with open(os.path.join(folder, "farm_points.json"), "w", encoding="utf-8", newline="\n") as file:
        json.dump({"models": models}, file, indent=1)
        file.write("\n")
    print(f"DONE in {time.time() - start:.1f} s")


if __name__ == "__main__":
    main()
