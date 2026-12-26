"""Pictures of the Valko's cab: around the driver's feet, for the block that the developer found there, and of the dials.

bash blender.sh -b --factory-startup -P pictures_04_cab.py -- <folder> [names of views]

`feet` is the developer's own picture of 24 December: its camera was found from the corners of the gauges, the
pedals and the steering wheel, which it shows within 4 pixels of their places. So a picture made from here lies
exactly over theirs. `sheet_cab.py` puts the pictures together.
"""

import sys

sys.dont_write_bytecode = True

import math
import os

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import valko_shape as v
from pictures import Stage
from pictures_01_kettu import Parts
from pictures_04_van import BLUE, WIDE, add_van, road
from shared import empty_scene

# How many pixels of the developer's picture a tangent of 1 is. Theirs is a piece of a larger screen, whose
# middle is not its own. So a larger picture is made here, and `sheet_cab.py` cuts out the same piece.
SCREEN, SHARP = (1376, 1270), 928
DOWN = math.radians(42.9)
# Each view: its size, the eye, what it looks at, how wide it sees in degrees, the sun's side, and the open doors.
VIEWS = {
    "feet": (SCREEN, (-1.85, 5.17, -2.46), (-1.85, 5.17 - math.sin(DOWN), -2.46 - math.cos(DOWN)), 2 * math.degrees(math.atan(SCREEN[0] / 2 / SHARP)), 1, False),
    "pedals": (WIDE, (-0.55, 3.9, -1.55), (-1.95, 1.75, -3.75), 58, 1, False),
    "step": (WIDE, (-6.4, 4.4, 0.4), (-1.9, 1.9, -3.7), 36, 1, True),
    "dials": ((1300, 440), v.on_panel(0, 0, 2.2), v.on_panel(0, 0, 0), 48, 1, False),
    "friend_feet": (WIDE, (1.9, 5.1, -2.2), (1.75, 2.2, -4.0), 66, -1, False),
}


def main():
    folder, *rest = sys.argv[sys.argv.index("--") + 1 :]
    for name in rest[0].split(",") if rest else VIEWS:
        size, eye, at, angle, sun, opened = VIEWS[name]
        empty_scene()
        stage, parts = Stage(folder), Parts()
        add_van(parts, BLUE, opened)
        road()
        stage.camera.data.angle = math.radians(angle)
        stage.camera.data.clip_start = 0.02
        stage.shoot(name, size, eye, at, sun=sun)
    print("DONE")


if __name__ == "__main__":
    main()
