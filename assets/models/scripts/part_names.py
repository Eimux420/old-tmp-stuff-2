"""The two name boards for the gates, 18 x 3 studs as in `_Signs.luau`. They read the same from both sides.

A board's zero point is its middle. It hangs from the beam on two irons.
"""

import sys

sys.dont_write_bytecode = True

import numpy as np

import coats
from shared import box
from textures import rgb, smooth, text, text_width

NAMES = {"koivuranta": "KOIVURANTA", "granlund": "GRANLUND"}
X, Y = 9.0, 1.5


def build():
    meshes = {}
    for name in NAMES:
        # Both long sides share one piece of the sheet.
        board = box(name, (-X, -Y, -0.2), (X, Y, 0.2), f"word{name}")
        for face in board:
            if face.chart == f"{name}.back":
                face.chart = f"{name}.front"
        irons = [box("iron", (x - 0.1, Y, -0.1), (x + 0.1, Y + 0.25, 0.1), "steel") for x in (-6.5, 6.5)]
        meshes[name.title()] = [board, *irons]
    return {"meshes": meshes, "models": {f"name_{name}": (name.title(),) for name in NAMES},
            "sizes": {**{f"{name}.{side}": 0.3 for name in NAMES for side in ("left", "right", "top", "bottom")}, "iron": 0.4}}


def word(name):
    def paint(some):
        coat = coats.enamel(some, "#EBE4D2", 420, 0.0)
        x, y = some.spot.T
        words, high = NAMES[name], 1.5
        front = np.abs(some.normal[:, 2]) > 0.7
        line = np.maximum(np.abs(x) - X, np.abs(y) - Y)
        coat.add(rgb("#7C2C22"), front * smooth(-0.34, -0.30, line))
        inside = text(x + text_width(words) * high / 2, -y + high / 2, words, high, 0.27)
        worn = coats.clouds(some.place, 0.3, 421)
        coat.add(rgb("#2A2320"), 0.95 * front * smooth(-0.02, 0.02, inside))
        coat.add(rgb("#93816A"), 0.7 * smooth(0.68, 0.78, worn))
        coat.add(rgb("#5B4326"), 0.4 * smooth(0.06, 0.0, some.edge))
        return coat
    return paint


SURFACES = {f"word{name}": word(name) for name in NAMES}
