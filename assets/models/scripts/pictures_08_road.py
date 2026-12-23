"""Pictures of the road and the forest (set 8).

bash blender.sh -b --factory-startup -P pictures_08_road.py -- <folder> [view,view] [folder with the files]
"""

import sys

sys.dont_write_bytecode = True

import math
import os
import random

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from mathutils import Matrix

from check_models import fitted
from pictures import Stage, place
from pictures_01_kettu import FOX, UPLOAD, Parts
from pictures_06_farm import PHONE, WIDE, Files
from shared import empty_scene

VAN = "#7FA3AD"
# View: picture size, eye, target, angle, sun
VIEWS = {
    "first": (PHONE, (2, 6.5, 60), (2, 11.5, 0), 60, -1),
    "trees": (WIDE, (0, 6, 78), (0, 17, 0), 62, -1),
}


def scaled(x, z, turn, wide, high):
    return place(x, -0.4, z, turn) @ Matrix.Diagonal((wide, high, wide, 1))


def tree(files, kind, x, z, turn, wide=1.0, high=1.0, snow=True):
    where = scaled(x, z, turn, wide, high)
    files.add(kind, where)
    if snow and kind.startswith("spruce") and "far" not in kind:
        files.add(kind + "_snow", where)


def car(model, slots, where, paint):
    parts = Parts()
    for name in model:
        for thing in parts.add(name, where, paint):
            thing.hide_render = False
    for slot in parts.wanted[slots]["slots"].values() if slots == "van" else parts.wanted["slots"].values():
        parts.add(slot["model"], where @ fitted(slot), paint)


def first(files, stage):
    """One of each beside the van, for a first look."""
    tree(files, "spruce_a", 27, -10, 40)
    tree(files, "spruce_b", -34, -26, 10, 0.95, 0.85)
    tree(files, "birch_a", 6, -16, 10)
    for number, x in enumerate((-46, -26, -6, 14, 34, 54)):
        files.add("snow_bank_b" if number % 2 else "snow_bank_a", place(x, 0, -2, 180))
    files.add("marker_pole", place(12, 0, 3))
    car(["van_body", "van_inside"], "van", place(-14, 0, 17, 62), VAN)
    stage.player(3, 16, 200)


def trees(files, stage):
    names = ("spruce_a", "spruce_b", "spruce_c", "birch_a", "birch_b", "spruce_a_far_winter", "spruce_b_far_winter", "spruce_c_far_winter", "birch_a_far_winter")
    for k, name in enumerate(names):
        tree(files, name, -64 + 16 * k, 0, 20)
    stage.player(-8, 12)


SCENES = {"first": first, "trees": trees}


def main():
    folder, *rest = sys.argv[sys.argv.index("--") + 1 :]
    upload = rest[1] if len(rest) > 1 else UPLOAD
    for name in rest[0].split(",") if rest and rest[0] != "all" else VIEWS:
        size, eye, at, angle, sun = VIEWS[name]
        empty_scene()
        stage, files = Stage(folder), Files(upload)
        SCENES[name](files, stage)
        stage.camera.data.angle = math.radians(angle)
        stage.shoot(name, size, eye, at, sun=sun)
    print("DONE")


if __name__ == "__main__":
    main()
