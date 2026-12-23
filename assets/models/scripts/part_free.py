"""For a farm where nobody lives: boards over the windows of the house and of the barn, and the sign FREE FARM.

The zero point of the boards is the middle of a window on the outside of the wall, and they look to -z. The sign stands
on the ground, 7 studs wide, and reads the same from both sides.
"""

import sys

sys.dont_write_bytecode = True

import math

import numpy as np
from mathutils import Matrix

import coats
from part_crate import boards
from shared import box, moved
from textures import rgb, smooth, text, text_width

# One board after another: its height on the window, and how far it hangs, in degrees
HOUSE, BARN = ((-1.35, 2.0), (-0.05, -3.5), (1.3, 1.2)), ((-1.75, -1.6), (-0.45, 2.4), (0.80, -1.0), (2.0, 1.5))


def nailed(name, half, high):
    shapes = []
    for number, (y, slope) in enumerate(high):
        # The frame of a window sticks out 0.1 studs.
        plank = box(f"{name}{number}", (-half, -0.5, -0.24), (half, 0.5, -0.115), "plank")
        shapes.append(moved(plank, Matrix.Translation((0.12 * (-1) ** number, y, 0)) @ Matrix.Rotation(math.radians(slope), 4, "Z")))
    return shapes


def build():
    board = box("sign", (-3.5, 3.0, -0.14), (3.5, 5.9, 0.14), "sign")
    for face in board:
        if face.chart == "sign.back":
            face.chart = "sign.front"
    sign = [board, *(box("leg", (x - 0.2, -0.6, 0.14), (x + 0.2, 6.2, 0.42), "leg", top=(0.0, 0.0)) for x in (-2.6, 2.6))]
    return {"meshes": {"House": nailed("house", 2.75, HOUSE), "Barn": nailed("barn", 3.75, BARN), "Sign": sign},
            "models": {"boards_house": ("House",), "boards_barn": ("Barn",), "sign_free_farm": ("Sign",)},
            "sizes": {"sign.front": 1.6, "sign": 0.5, "leg": 0.6, **{f"{n}{k}.{side}": 0.12 for n in ("house", "barn") for k in range(4) for side in ("back", "left", "right")},
                      **{f"{n}{k}.{side}": 0.5 for n in ("house", "barn") for k in range(4) for side in ("top", "bottom")}}}


def plank(some):
    """Grey boards that nobody painted, nailed on in a hurry."""
    coat = coats.grained(some, "#93836E", 0, 430, 0.08)
    x, y = some.spot.T
    middle = np.abs(np.abs(some.place[:, 0]) - np.where(some.on("house"), 2.35, 3.3))
    centre = y - 0.0
    for k in (-0.22, 0.22):
        coat.add(rgb("#3A231A"), 0.9 * smooth(0.075, 0.045, np.hypot(middle, centre - k)) * (np.abs(some.normal[:, 2]) > 0.7))
    coat.add(rgb("#4A3D30"), 0.5 * smooth(0.55, 0.8, coats.clouds(some.place * (0.4, 1, 1), 0.3, 432)))
    return coat.add(rgb("#C9BBA4"), 0.4 * smooth(0.04, 0.0, some.edge))


def sign(some):
    coat = boards(some, "#D9C79E", 434, 0.97)
    x, y = some.spot.T
    front = np.abs(some.normal[:, 2]) > 0.7
    # On its chart up is minus, and the sign's middle is 4.45 studs high.
    y = -y - 4.45
    for words, up, high in (("FREE", 0.68, 0.92), ("FARM", -0.70, 0.92)):
        inside = text(x + text_width(words, 0.32) * high / 2, y - up + high / 2, words, high, 0.22, 0.32)
        coat.add(rgb("#7C2C22"), 0.95 * front * smooth(-0.02, 0.02, inside))
    return coat


SURFACES = {"plank": plank, "sign": sign, "leg": lambda some: boards(some, "#7C6248", 436, 5.0)}
