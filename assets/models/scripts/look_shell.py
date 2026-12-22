"""A quick look at the body with the parts of set 1 on it: in grey from the script, or painted.

bash blender.sh -b --factory-startup -P look_shell.py -- <folder for pictures> [names of views] [painted]

`painted` takes the finished file from ../upload. Without it the body is grey, and its skin gets measured.
"""

import sys

sys.dont_write_bytecode = True

import math
import os
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy
import numpy as np

import part_shell
import shared
import test_car
from check_models import fitted, skin_faults
from pictures import Stage
from pictures_01_kettu import Parts

# Each view: how far the doors and the bonnet are open, which slots are empty, the size, the eye and
# what it looks at, and the sun's side.
WIDE = (1300, 800)
# On the first day the Kettu stands on wooden blocks, and of set 1 only the left door is on it.
FIRST_DAY = "bonnet door_r battery carb wheel_fl wheel_fr wheel_rl wheel_rr"
NOTHING = FIRST_DAY + " door_l"
# These pictures stand in the cabin, so they need a wide view.
INDOORS, INDOORS_VIEW = ("seat", "rear_seat"), math.radians(75)
VIEWS = {
    "front": (0, "", WIDE, (-17.5, 7.6, -28.0), (-0.2, 2.35, 0.1), 1),
    "side": (0, "", WIDE, (-45.0, 5.2, 0.3), (0, 2.45, 0.3), 1),
    "back": (0, "", WIDE, (-17.0, 8.6, 29.0), (0.2, 2.35, 0.4), -1),
    "bay": (1, "", WIDE, (-4.4, 10.8, -14.2), (0.0, 1.95, -4.35), 1),
    "cabin": (1, "door_l", WIDE, (-14.0, 8.4, 2.4), (-0.1, 2.15, 0.35), 1),
    "under": (0, "", WIDE, (-11.0, -13.0, -11.0), (0, 0.8, 0), 1),
    "later": (0, "", WIDE, (-17.5, 7.6, -28.0), (-0.2, 2.35, 0.1), 1),
    "bare_front": (0, NOTHING, WIDE, (-17.5, 7.6, -28.0), (-0.2, 2.35, 0.1), 1),
    "bare_back": (0, NOTHING, WIDE, (-17.0, 8.6, 29.0), (0.2, 2.35, 0.4), -1),
    "seat": (0, "", WIDE, (-1.3, 3.9, 2.0), (0.3, 2.5, -3.0), 1),
    "rear_seat": (0, "", WIDE, (0.4, 3.9, -1.4), (0.2, 2.0, 3.0), 1),
    "arrival": (0, FIRST_DAY, WIDE, (19.5, 11.4, -25.5), (0.0, 2.15, -0.3), -1),
    "arrival_side": (0, FIRST_DAY, WIDE, (22.0, 8.2, 3.2), (0.0, 2.45, 0.2), -1),
}


def measure():
    """Triangles and faults of the grey body."""
    shared.empty_scene()
    made = part_shell.build()
    for name, shapes in made["meshes"].items():
        thing = shared.make_mesh(name, shapes, None, "test", made["soft"])
        corners = np.array([p for shape in shapes for face in shape for p in face.points])
        print(thing.name, "triangles", shared.triangles(shapes), "box", corners.min(0).round(3), corners.max(0).round(3),
              "faults", skin_faults(thing))
    kinds = {}
    for shape in made["meshes"]["Shell"]:
        for face in shape:
            kinds[face.surface] = kinds.get(face.surface, 0) + len(face.points) - 2
    print("by surface", dict(sorted(kinds.items(), key=lambda one: -one[1])))


def main():
    start = time.time()
    folder, *rest = sys.argv[sys.argv.index("--") + 1 :]
    is_painted = "painted" in rest
    rest = [one for one in rest if one != "painted"]
    names = rest[0].split(",") if rest else list(VIEWS)
    if not is_painted:
        measure()
    for name in names:
        opened, missing, size, eye, at, sun = VIEWS[name]
        shared.empty_scene()
        stage, parts = Stage(folder), Parts()
        if is_painted:
            parts.add(parts.wanted["car"]["body"])
        else:
            test_car.shell()
        if name in INDOORS:
            stage.camera.data.angle = INDOORS_VIEW
        if name == "later":
            test_car.later()
        if missing == FIRST_DAY:
            test_car.blocks()
        for slot, one in parts.wanted["slots"].items():
            if slot not in missing.split():
                parts.add(one["model"], fitted(one, opened))
        stage.shoot(name, size, eye, at, clear=name == "under", sun=sun)
    print("DONE in", round(time.time() - start, 1), "s")


main()
