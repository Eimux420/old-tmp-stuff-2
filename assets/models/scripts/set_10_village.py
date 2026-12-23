"""The models of the village (set 10).

bash blender.sh -b --factory-startup -P set_10_village.py -- [another folder than ../upload] [shapes]

`shapes` leaves the picture `village.png` as it is, because it takes long. `village_points.json` has the middle and the size of
every mesh and the named points.
"""

import sys

sys.dont_write_bytecode = True

import importlib
import json
import os

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import numpy as np

import coats
import strips_village
from farm_paint import sheet
from hall import SHEET, Strips
from set_06_farm import save, strip_sheet
from shared import MODELS, Plan
from textures import Texels, finish, save_png

PARTS = [p for p in ("part_village_houses", "part_village_church", "part_village_street", "part_village_snow") if os.path.exists(os.path.join(os.path.dirname(os.path.abspath(__file__)), p + ".py"))]


def clean(shapes):
    """Without the slivers that are left where a wall ends just at the edge of a strip."""
    done = []
    for shape in shapes:
        kept = []
        for face in shape:
            pairs = [(p, s) for k, (p, s) in enumerate(zip(face.points, face.spots)) if (p - face.points[k - 1]).length > 1e-3]
            if len(pairs) > 2:
                face.points, face.spots = [p for p, _ in pairs], [s for _, s in pairs]
                if face.normal().length > 0.5:
                    kept.append(face)
        if kept:
            done.append(kept)
    return done


def main():
    after = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    folder = next((a for a in after if a != "shapes"), os.path.join(MODELS, "upload"))
    os.makedirs(folder, exist_ok=True)
    models = {}
    for part in PARTS:
        for name, made in importlib.import_module(part).build().items():
            models[name] = save(folder, name, {m: clean(shapes) for m, shapes in made["meshes"].items()}, Strips(), strip_sheet, made.get("points", {}))
    things = importlib.import_module("part_village_things")
    made, room = things.build(), (0, strips_village.THINGS_TOP, SHEET, SHEET - strips_village.THINGS_TOP)
    skins = [shape for shapes in made["meshes"].values() for shape in shapes]
    plan = Plan(skins, room, SHEET, made["sizes"])
    for name, meshes in made["models"].items():
        models[name] = save(folder, name, {m: made["meshes"][m] for m in meshes}, plan, lambda *_: "village_things", made["points"].get(name, {}))
    if "shapes" not in after:
        texels = Texels(skins, plan)
        done = [(some, things.SURFACES[name](some)) for name, some in ((n, texels.only(n)) for n in texels.names)]
        pixels = np.ones((SHEET, SHEET, 3))
        pixels[: room[1]] = sheet("village_things", strips_village.RULES)[: room[1], :, :3]
        pixels[room[1] :] = finish(texels, done)[..., :3]
        save_png(os.path.join(folder, "village_things.png"), pixels)
        save_png(os.path.join(folder, "village.png"), sheet("village", strips_village.RULES))
    with open(os.path.join(folder, "village_points.json"), "w", encoding="utf-8", newline="\n") as file:
        json.dump({"models": models}, file, indent=1)
        file.write("\n")
    print("DONE")


if __name__ == "__main__":
    main()
