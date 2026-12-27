"""The furniture of the house (set 13): the kitchen, the sofa, what stands in the bedrooms, and what hangs on the walls.

bash blender.sh -b --factory-startup -P set_13_home.py -- [another folder than ../upload] [only=part,part]

All of it shares one sheet, `farm_home`. `home_points.json` has the middle and the size of every mesh, the named points, and
where each thing stands. With `only`, everything else stays as it is in the folder.
"""

import sys

sys.dont_write_bytecode = True

import importlib
import json
import os
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import numpy as np
from mathutils import Matrix

import coats
import home_paint
from set_06_farm import PLAIN, save
from set_11_shop import old_sheet
from shared import MODELS, Plan, moved
from textures import Texels, finish, save_png

SHEET, SIZE = "farm_home", 1024
# How far the models of one script stand from each other while they are painted
APART = 30
# Part: its script, and its room on the sheet as x, y, width and height in pixels
PARTS = {
    "kitchen": ("part_kitchen_bench", (0, 656, 288, 368)),
    "table": ("part_kitchen_table", (0, 160, 640, 256)),
    "sofa": ("part_sofa", (0, 0, 640, 160)),
    "fridge": ("part_fridge", (0, 416, 640, 96)),
    "dresser": ("part_dresser", (640, 368, 384, 288)),
    "wardrobe": ("part_wardrobe", (640, 0, 384, 208)),
    "sideboard": ("part_sideboard", (288, 656, 192, 368)),
    "pictures": ("part_wall_pictures", (672, 656, 352, 368)),
    "bookshelf": ("part_bookshelf", (0, 512, 640, 144)),
    "shelf": ("part_kitchen_shelf", (480, 656, 192, 320)),
    "boots": ("part_boots", (640, 208, 384, 160)),
}
# Where each thing stands, from the house's zero point: x, y, z, and how far it is turned around up, in degrees. The floor is at 0.2.
PLACES = {
    "kitchen_bench": ((-18.15, 0.2, 0, -90),), "fridge": ((-17.95, 0.2, -5.4, -90),), "dresser": ((-18.4, 0.2, -9.4, -90),),
    "kitchen_table": ((-12, 0.2, -9.8, 0),),
    "kitchen_shelf": ((-19.2, 5.8, 6, -90),), "sofa": ((4.55, 0.2, -0.35, 90),), "bookshelf": ((5.4, 0.2, 11.1, 90),),
    "sideboard": ((0, 0.2, 13.4, 0),), "house_radio": ((-0.6, 2.9, 13.3, 0),),
    "photo_crew": ((6.05, 5.9, -2, 90),), "calendar_1995": ((6.05, 5.2, -11.6, 90),), "house_phone": ((4.3, 4.8, -14.2, 180),),
    "boots": ((-6, 0.2, -13.4, 180),),
    "wardrobe": ((18.35, 0.2, -12.1, 90), (9.3, 0.2, -2.4, 180)), "bedside": ((18.45, 0.2, -9.2, 90), (18.45, 0.2, 2.85, 90), (18.45, 0.2, 8.55, 90)),
    "writing_desk": ((12, 0.2, -12.5, 180),),
    "small_rug": ((9.25, 0.2, -8.8, 0), (9.2, 0.2, 8.55, 90)), "photo_kettu": ((6.45, 5.6, 0, -90),), "ice_cup_pennant": ((6.45, 5.8, 11.4, -90),),
}


def mesh_name(key):
    """Several models of one script may each have a mesh of the same name: "chair/Home" is the mesh Home."""
    return key.split("/")[-1]


def painted_places(made, plan):
    """The pixels of all models of a script. While their light is counted, the models stand far from each other, because all of them
    have the same zero point and would stand in each other's shadow. After that each place counts from its model's own zero point."""
    shapes, shifts, seen = [], [], set()
    for number, meshes in enumerate(made["models"].values()):
        for mesh in meshes:
            if mesh in seen or mesh_name(mesh).startswith(PLAIN):
                continue
            seen.add(mesh)
            for shape in made["meshes"][mesh]:
                shapes.append(moved(shape, Matrix.Translation((APART * number, 0, 0))))
                shifts += [APART * number] * len(shape)
    texels = Texels(shapes, plan)
    texels.place[:, 0] -= np.array(shifts)[texels.face]
    return texels


def main():
    start = time.time()
    after = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    only = next((a[5:].split(",") for a in after if a.startswith("only=")), None)
    folder = next((a for a in after if not a.startswith("only=")), os.path.join(MODELS, "upload"))
    os.makedirs(folder, exist_ok=True)
    path, models = os.path.join(folder, "home_points.json"), {}
    if only and os.path.exists(path):
        with open(path, encoding="utf-8") as file:
            models = json.load(file)["models"]
    picture = os.path.join(folder, SHEET + ".png")
    sheet = old_sheet(picture, SIZE) if only else np.ones((SIZE, SIZE, 4))
    for part, (script, room) in PARTS.items():
        if only and part not in only:
            continue
        script = importlib.import_module(script)
        made = script.build()
        skins = [shape for key, shapes in made["meshes"].items() if not mesh_name(key).startswith(PLAIN) for shape in shapes]
        plan = Plan(skins, room, SIZE, made["sizes"])
        texels = painted_places(made, plan)
        rules = {**coats.COMMON, **home_paint.SURFACES, **script.SURFACES}
        done = [(some, rules[name](some)) for name, some in ((n, texels.only(n)) for n in texels.names)]
        x, y, wide, high = room
        sheet[y : y + high, x : x + wide] = finish(texels, done)
        print(f"{part}: {plan.density:.0f} pixels for a stud, {time.time() - start:.0f} s")
        for name, meshes in made["models"].items():
            models[name] = save(folder, name, {mesh_name(m): made["meshes"][m] for m in meshes}, plan, lambda *_: SHEET, made.get("points", {}).get(name, {}))
    # Nothing on this sheet is see-through, so it has no fourth colour.
    save_png(picture, sheet[..., :3])
    with open(path, "w", encoding="utf-8", newline="\n") as file:
        json.dump({"models": dict(sorted(models.items())), "places": PLACES}, file, indent=1)
        file.write("\n")
    print(f"DONE in {time.time() - start:.1f} s")


if __name__ == "__main__":
    main()
