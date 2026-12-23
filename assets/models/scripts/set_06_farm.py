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

import coats
from hall import SHEET, STRIPS, Strips
from set_01_kettu import GLASS, keep_old, points_of
from shared import MODELS, Plan, empty_scene, make_mesh, save_glb
from textures import Texels, finish, rgb, save_png

BUILDINGS = ("part_barn", "part_house", "part_gate")
# What stands in the buildings has sheets of its own. Part: its script, its sheet, and its room there as x, y, width and
# height in pixels. One part can become several models that share its paint.
THINGS = {"farm_things": 1024, "farm_signs": 512}
PARTS = {
    "crate": ("part_crate", "farm_things", (0, 0, 400, 400)),
    "workbench": ("part_workbench", "farm_things", (400, 0, 368, 400)),
    "bed": ("part_bed", "farm_things", (0, 400, 400, 352)),
    "stove": ("part_stove", "farm_things", (400, 400, 272, 352)),
    "woodbox": ("part_woodbox", "farm_things", (672, 400, 352, 240)),
    "house_door": ("part_house_door", "farm_things", (672, 640, 352, 384)),
    "home": ("part_home", "farm_things", (0, 752, 400, 272)),
    "names": ("part_names", "farm_signs", (0, 0, 512, 200)),
    "free": ("part_free", "farm_signs", (0, 200, 512, 312)),
    "lamps": ("part_lamps", "farm_things", (768, 0, 256, 304)),
}
# A mesh whose name starts like this has no picture on it. Roblox makes it clear, or lets it shine.
PLAIN = (GLASS, "Glow")
GREYS = {"red_foot": "#8E9299", "red": "#A3A7AE", "tar": "#6E737B", "raw": "#B5B2AC", "worn": "#9A978F", "stone": "#7C8088",
         "white": "#E6E8EA", "beam": "#85817A", "iron": "#4C5057", "snow": "#F4F7FA", "ochre": "#B4B0A2", "room_foot": "#C4C2BC",
         "room": "#D4D2CC", "floor": "#9E988C", "ceiling": "#DEDEDC", "brick": "#8A7F7A", "trim": "#EEEEEE", "tiles": "#6E737B", "dark": "#3A4046"}


def grey_sheet(sheet):
    pixels = np.zeros((SHEET, SHEET, 3))
    for name, strip in STRIPS.items():
        if strip.sheet == sheet:
            pixels[strip.top : strip.top + strip.pixels] = rgb(GREYS[name])
    return pixels


def save(folder, name, meshes, plan, sheet_of, points):
    empty_scene()
    path, old = os.path.join(folder, name + ".glb"), None
    if os.path.exists(path):
        with open(path, "rb") as file:
            old = file.read()
    things = []
    for mesh, shapes in meshes.items():
        clear = mesh.startswith(PLAIN)
        things.append(make_mesh(mesh, shapes, None if clear else plan, "glass" if clear else sheet_of(mesh, shapes)))
    size = save_glb(things, path)
    keep_old(path, old)
    count = sum(len(f.points) - 2 for shapes in meshes.values() for shape in shapes for f in shape)
    print(f"{name}.glb: {size / 1024:.0f} kB, {count} triangles")
    return points_of(meshes, (), points)


def strip_sheet(mesh, shapes):
    sheets = {STRIPS[face.chart].sheet for shape in shapes for face in shape}
    assert len(sheets) == 1, f"{mesh}: a mesh has only one picture, not {sheets}"
    return sheets.pop()


def paint_things(parts, things, folder, grey=False):
    """The small models, whose every side has its own room on a sheet. Saves them and their sheets."""
    sheets = {name: np.ones((size, size, 4)) for name, size in things.items()}
    models = {}
    for part, sheet, room in parts.values():
        script = importlib.import_module(part)
        made = script.build()
        skins = [shape for name, shapes in made["meshes"].items() if not name.startswith(PLAIN) for shape in shapes]
        plan = Plan(skins, room, things[sheet], made["sizes"])
        texels = Texels(skins, plan)
        rules = {**coats.COMMON, **script.SURFACES}
        done = [(some, (coats.grey_coat("#A9ADB3") if grey else rules[name])(some)) for name, some in ((n, texels.only(n)) for n in texels.names)]
        x, y, wide, high = room
        sheets[sheet][y : y + high, x : x + wide] = finish(texels, done)
        for name, meshes in made["models"].items():
            models[name] = save(folder, name, {m: made["meshes"][m] for m in meshes}, plan, lambda *_, sheet=sheet: sheet, made.get("points", {}).get(name, {}))
    for sheet, pixels in sheets.items():
        save_png(os.path.join(folder, sheet + ".png"), pixels)
    return models


def main():
    start = time.time()
    after = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    grey = "grey" in after
    folder = next((a for a in after if a not in ("grey", "things")), os.path.join(MODELS, "upload"))
    os.makedirs(folder, exist_ok=True)
    models = {}
    for part in BUILDINGS:
        for name, made in importlib.import_module(part).build().items():
            models[name] = save(folder, name, made["meshes"], Strips(), strip_sheet, made.get("points", {}))
    models.update(paint_things(PARTS, THINGS, folder, grey))
    for sheet in ("farm_barn", "farm_house"):
        # The strips take long. "things" keeps them as they are.
        if "things" in after:
            continue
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
