"""What makes the room a home, and is in nobody's way: curtains at every window, and a rug under the lamp.

It counts from the middle of the house, like the house itself. Nothing of it stops a player.
"""

import sys

sys.dont_write_bytecode = True

import math

import numpy as np
from mathutils import Matrix

import coats
from shared import box, moved, post, prism
from textures import Coat, clouds, rgb, smooth

# How far the inner side of each wall is from the middle, the turn, and the windows on it
WALLS = ((14.2, 0, (-12.0, 12.0)), (14.2, 180, (0.0,)), (19.2, 90, (0.0,)), (19.2, -90, (0.0,)))


def curtain(side):
    """One curtain with soft folds, hanging to the side of a window that looks to -z. Its folds are a zigzag."""
    x = [side * (1.15 + 0.235 * k) for k in range(7)]
    front = [(a, 7.25, 0.16 + 0.10 * (k % 2)) for k, a in enumerate(x)]
    back = [(a, 7.25, z - 0.03) for a, _, z in reversed(front)]
    return prism("curtain", front + back, (0, -4.3, 0), "cloth")


def build():
    meshes = []
    for away, turn, windows in WALLS:
        for at in windows:
            there = Matrix.Rotation(math.radians(turn), 4, "Y") @ Matrix.Translation((at, 0, -away))
            for shape in (curtain(-1), curtain(1), post("rod", (-2.9, 7.33, 0.2), (1, 0, 0), 0.05, 5.8, 6, "rod")):
                meshes.append(moved(shape, there))
    rug = [box("rug", (-6.0, 0.20, -4.0), (6.0, 0.25, 4.0), "rug")]
    return {"meshes": {"Home": meshes + rug}, "models": {"home": ("Home",)},
            "sizes": {"rug.top": 0.9, "rug.bottom": 0.02, "rug": 0.2, "curtain.front": 0.1, "curtain.back": 0.1, "curtain": 0.45, "rod": 0.15}}


def cloth(some):
    v = some.spot[:, 1]
    coat = Coat(some, rgb("#C9683A") * (0.9 + 0.16 * clouds(some.place, 0.4, 400))[:, None])
    coat.add(rgb("#F0DDB0"), 0.85 * (smooth(0.13, 0.10, np.abs(v - 3.75)) + smooth(0.05, 0.03, np.abs(v - 3.45))))
    fold = (some.spot[:, 0] / 0.255) % 2
    coat.add(rgb("#3A1A0E"), 0.28 * smooth(0.4, 1.0, np.abs(fold - 1)))
    return coat


def rug(some):
    """Woven from old clothes: stripes of many colours that run across it."""
    x, y, z = some.place.T
    codes = ("#8E3B2E", "#D8C79C", "#3F5E77", "#C18A3A", "#5B6E4B", "#D8C79C", "#6E4A5A", "#8E3B2E", "#2F3F4C", "#D8C79C", "#C18A3A")
    number = np.floor((x + 6.0) / 0.42 + 0.25 * np.sin(z * 5 + x * 3) * 0.15).astype(int)
    coat = Coat(some, np.stack([rgb(c) for c in codes])[(number * 7 + number // 5) % len(codes)])
    thread = 0.80 + 0.35 * coats.noise(some.place * (1, 1, 0.25), 0.10, 402)
    coat.colour *= thread[:, None]
    coat.add(rgb("#1E1712"), 0.3 * coats.lines(z / 0.16, 0.35))
    return coat.add(rgb("#D8C79C"), 0.9 * (np.abs(x) > 5.75))


SURFACES = {"cloth": cloth, "rug": rug, "rod": lambda some: coats.metal(some, "#6B4A2C", 404, rust=0.0)}
