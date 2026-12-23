"""Pictures of Mirja's shop (set 11), from the street and from inside.

bash blender.sh -b --factory-startup -P pictures_11_shop.py -- <folder> [view,view] [folder with the shop's files]
"""

import sys

sys.dont_write_bytecode = True

import math
import os

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from check_models import fitted
from pictures import Stage, place
from pictures_01_kettu import UPLOAD, Parts
from pictures_06_farm import Files, lamp
from shared import empty_scene

WIDE, PHONE = (1400, 800), (1600, 740)
VAN = "#7FA3AD"
# View: picture size, eye, target, angle, sun, what is there
VIEWS = {
    "street": (PHONE, (12, 6.8, -92), (-8, 8.6, 0), 50, 1, "snow,van,player"),
    "summer": (WIDE, (-44, 9.0, -66), (0, 11, 0), 46, -1, "player"),
    "sign": (WIDE, (6, 6.0, -44), (0, 9.2, -20), 40, 1, "snow,player"),
    "back": (WIDE, (52, 16, 58), (0, 11, 0), 44, 1, "snow"),
}


def van(at):
    parts = Parts()
    for thing in parts.add("van_body", at, VAN) + parts.add("van_inside", at, VAN):
        thing.hide_render = False
    for slot in parts.wanted["van"]["slots"].values():
        parts.add(slot["model"], at @ fitted(slot), VAN)


def main():
    folder, *rest = sys.argv[sys.argv.index("--") + 1 :]
    upload = rest[1] if len(rest) > 1 else UPLOAD
    for name in rest[0].split(",") if rest and rest[0] != "all" else VIEWS:
        size, eye, at, angle, sun, special = VIEWS[name]
        special = special.split(",")
        empty_scene()
        stage, files = Stage(folder), Files(upload)
        files.add("shop")
        files.add("shop_sign")
        files.add("shop_door", place(2.4, 0.7, -19.5, turn=75 if "open" in special else 0))
        if "snow" in special:
            files.add("shop_snow")
        if "van" in special:
            van(place(-19, 0, -36, 78))
        if "player" in special:
            stage.player(5.5, -25, 20)
        stage.camera.data.angle = math.radians(angle)
        stage.camera.data.clip_start = 0.05
        stage.shoot(name, size, eye, at, sun=sun)
    print("DONE")


if __name__ == "__main__":
    main()
