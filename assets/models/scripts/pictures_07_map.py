"""Pictures of the road and of the village (sets 7 and 8).

bash blender.sh -b --factory-startup -P pictures_07_map.py -- <folder> [view,view] [folder with the files]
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

# View: picture size, eye, target, angle, sun
VIEWS = {
    "first": (PHONE, (0, 7.0, 68), (1, 12.0, 0), 62, -1),
    "signs": (WIDE, (2, 6.5, 48), (0, 7.5, 0), 62, -1),
    "moose": (WIDE, (-13, 6.0, 15), (0.5, 5.2, 0), 46, -1),
    "trees": (WIDE, (0, 6, 62), (0, 17, 0), 58, -1),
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
    """One of each, for a first look."""
    files.add("house_c", place(-31, 0, -6, 180 + 24), "#70848F")
    files.add("house_c_snow", place(-31, 0, -6, 180 + 24))
    files.add("home_door", place(-31, 0, -6, 180 + 24) @ place(0, 4.4, -10.5))
    tree(files, "spruce_a", 29, -12, 40)
    tree(files, "birch", 8, -18, 10)
    for x in (14.0, 34.0, 54):
        files.add("snow_bank_a" if x < 20 else "snow_bank_b", place(x, 0, 4, 180))
    files.add("marker_pole", place(3, 0, 8))
    files.add("street_lamp", place(-9, 0, 8, -112))
    files.add("street_lamp_snow", place(-9, 0, 8, -112))
    car(["kettu_shell"], "kettu", place(19, 0, 20, 68), FOX)
    stage.player(-10, 18, 200)


def trees(files, stage):
    for k, name in enumerate(("spruce_a", "spruce_b", "spruce_far_winter", "spruce_far", "birch", "birch_far")):
        tree(files, name, -42 + 17 * k, 0, 20)
    stage.player(-8, 12)


def signs(files, stage):
    for name, x, z, turn in (("signpost_3", -24, -4, 0), ("sign_frostvik", 1, -8, 0), ("sign_closed", 24, -6, 0), ("sign_moose", -7, 12, 0), ("signpost_1", 14, 10, 160)):
        files.add(name, place(x, 0, z, turn + 180))
    files.add("snow_wall", place(0, 0, -30))
    stage.player(3, 14, 180)


def moose(files, stage):
    files.add("moose", place())
    stage.player(4.5, 3, 90)


SCENES = {"signs": signs, "moose": moose, "first": first, "trees": trees}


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
