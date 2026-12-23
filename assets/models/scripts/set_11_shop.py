"""The models of Mirja's shop (set 11): the shop, what stands in it, Mirja, and her food.

bash blender.sh -b --factory-startup -P set_11_shop.py -- [another folder than ../upload] [only=part,part]

The shop is covered with strips that repeat, like the farm. `shop_points.json` has the middle and the size of every mesh,
the named points, and where each thing stands. With `only`, everything else stays as it is in the folder. `walls` is the
sheet of the strips, which takes the longest.
"""

import sys

sys.dont_write_bytecode = True

import importlib
import json
import os
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy
import numpy as np

import coats
import shop_paint
from hall import Strips
from set_06_farm import PLAIN, save, strip_sheet
from shared import MODELS, Plan
from textures import Texels, finish, save_png

THINGS = {"shop_things": 1024, "shop_food": 512, "mirja": 512}
# Part: its script, its sheet, and its room there as x, y, width and height in pixels
PARTS = {
    "sign": ("part_shop_sign", "shop_things", (0, 0, 1024, 152)),
    "door": ("part_shop_door", "shop_things", (0, 152, 240, 296)),
    "counter": ("part_shop_counter", "shop_things", (376, 448, 184, 576)),
    "boards": ("part_shop_boards", "shop_things", (240, 152, 784, 296)),
    "shelves": ("part_shop_shelves", "shop_things", (0, 448, 376, 576)),
    "room": ("part_shop_room", "shop_things", (560, 448, 464, 576)),
    "mirja": ("part_mirja", "mirja", (0, 0, 512, 512)),
    "food": ("part_shop_food", "shop_food", (0, 0, 512, 512)),
}
# Where each thing stands, from the shop's zero point: x, y, z, and how far it is turned around up, in degrees
PLACES = {
    "shop_sign": ((0, 0, 0, 0),), "shop_door": ((2.4, 0.7, -19.5, 0),), "counter": ((0, 0.6, 6, 0),), "counter_shelf": ((0, 3.8, 6, 0),),
    "till_desk": ((10.1, 0.6, 6.3, 0),), "price_board": ((0, 12.0, 18.95, 0),), "weather_board": ((-17.2, 3.36, -18.2, 0),),
    "shelf_food": ((8.8, 0.6, 18.2, 0),), "shelf_food_2": ((-8.8, 0.6, 18.2, 0),), "shelf_car": ((0, 0.6, 18.2, 0),), "shelf_low": ((15.5, 0.6, -4, 90), (-15.5, 0.6, -4, -90)),
    "shop_lamp": ((15, 14.6, 0, 0), (-15, 14.6, 0, 0)), "cafe_table": ((-22, 0.6, 9, 0),), "jackets": ((26, 0.6, 2, 90),),
    "window_sledge": ((18.6, 0.6, -18.25, 0),), "window_weather": ((-18.6, 0.6, -18.25, 0),), "mirja": ((9.6, 0.6, 8.6, 12),), "shop_mat": ((0, 0.6, -16.8, 0),),
}


def old_sheet(path, size):
    """The pixels of a sheet that is there already, as RGBA from the top, or white."""
    if not os.path.exists(path):
        return np.ones((size, size, 4))
    image = bpy.data.images.load(path)
    pixels = np.empty(size * size * 4, np.float32)
    image.pixels.foreach_get(pixels)
    bpy.data.images.remove(image)
    return pixels.reshape(size, size, 4)[::-1].astype(np.float64)


def main():
    start = time.time()
    after = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    only = next((a[5:].split(",") for a in after if a.startswith("only=")), None)
    folder = next((a for a in after if not a.startswith("only=")), os.path.join(MODELS, "upload"))
    os.makedirs(folder, exist_ok=True)
    path, models = os.path.join(folder, "shop_points.json"), {}
    if only and os.path.exists(path):
        with open(path, encoding="utf-8") as file:
            models = json.load(file)["models"]
    if not only or "shop" in only:
        for name, made in importlib.import_module("part_shop").build().items():
            models[name] = save(folder, name, made["meshes"], Strips(), strip_sheet, made.get("points", {}))
    parts = {name: about for name, about in PARTS.items() if not only or name in only}
    sheets = {name: old_sheet(os.path.join(folder, name + ".png"), THINGS[name]) if only else np.ones((THINGS[name], THINGS[name], 4)) for name in {p[1] for p in parts.values()}}
    for part, (script, sheet, room) in parts.items():
        script = importlib.import_module(script)
        made = script.build()
        skins = [shape for name, shapes in made["meshes"].items() if not name.startswith(PLAIN) for shape in shapes]
        plan = Plan(skins, room, THINGS[sheet], made["sizes"])
        texels = Texels(skins, plan)
        rules = {**coats.COMMON, **script.SURFACES}
        done = [(some, rules[name](some)) for name, some in ((n, texels.only(n)) for n in texels.names)]
        x, y, wide, high = room
        sheets[sheet][y : y + high, x : x + wide] = finish(texels, done)
        print(f"{part}: {plan.density:.0f} pixels for a stud")
        for name, meshes in made["models"].items():
            models[name] = save(folder, name, {m: made["meshes"][m] for m in meshes}, plan, lambda *_, sheet=sheet: sheet, made.get("points", {}).get(name, {}))
    for sheet, pixels in sheets.items():
        save_png(os.path.join(folder, sheet + ".png"), pixels)
    if not only or "walls" in only:
        import farm_paint
        save_png(os.path.join(folder, "shop_walls.png"), farm_paint.sheet("shop_walls"))
    with open(path, "w", encoding="utf-8", newline="\n") as file:
        json.dump({"models": dict(sorted(models.items())), "places": PLACES}, file, indent=1)
        file.write("\n")
    print(f"DONE in {time.time() - start:.1f} s")


if __name__ == "__main__":
    main()
