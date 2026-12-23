"""The models of the land (set 9): the rocks and the far hills.

bash blender.sh -b --factory-startup -P set_09_land.py -- [another folder than ../upload] [rocks,hills]

`land_points.json` has the middle and the size of every mesh. The shape of the land itself comes from `land_file.py`, and the
pictures of the ground from `ground_paint.py`. Both need no Blender.
"""

import sys

sys.dont_write_bytecode = True

import json
import os
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import numpy as np

import part_rocks
from set_01_kettu import points_of
from set_06_farm import save as save_model
from shared import MODELS, Plan
from textures import Texels, finish, save_png

SHEET = 1024
ROOMS = {"boulder_3": (0, 0, 400, 352), "boulder_4": (400, 0, 624, 352), "boulder_1": (0, 352, 208, 288), "boulder_2": (208, 352, 304, 288),
         "rock_face_1": (512, 352, 512, 288), "rock_face_2": (0, 640, 1024, 384)}


def shown(shapes):
    """Without the faces that nobody can see."""
    return [[face for face in shape if not face.chart.startswith("hide")] for shape in shapes]


def rocks(folder, points):
    sheet = np.ones((SHEET, SHEET, 4))
    for name, made in part_rocks.build().items():
        skins = [shape for shapes in made["meshes"].values() for shape in shapes]
        plan = Plan(skins, ROOMS[name], SHEET, made["sizes"])
        texels = Texels(skins, plan)
        x, y, wide, high = ROOMS[name]
        sheet[y : y + high, x : x + wide] = finish(texels, [(some, part_rocks.SURFACES[n](some)) for n, some in ((n, texels.only(n)) for n in texels.names)])
        points[name] = save_model(folder, name, {m: shown(s) for m, s in made["meshes"].items()}, plan, lambda *_: "land_rocks", {})
    save_png(os.path.join(folder, "land_rocks.png"), sheet)


def main():
    start = time.time()
    after = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    folder = after[0] if after else os.path.join(MODELS, "upload")
    wanted = after[1].split(",") if len(after) > 1 else ["rocks", "hills"]
    os.makedirs(folder, exist_ok=True)
    path, points = os.path.join(folder, "land_points.json"), {}
    if os.path.exists(path):
        with open(path, encoding="utf-8") as file:
            points = json.load(file)["models"]
    if "rocks" in wanted:
        rocks(folder, points)
    if "hills" in wanted:
        import part_hills

        part_hills.make(folder, points)
    with open(path, "w", encoding="utf-8", newline="\n") as file:
        json.dump({"models": dict(sorted(points.items()))}, file, indent=1)
        file.write("\n")
    print(f"DONE in {time.time() - start:.1f} s")


if __name__ == "__main__":
    main()
