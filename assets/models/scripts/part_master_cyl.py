"""The brake master cylinder with its bottle, on the wall behind the engine, in front of the driver."""

import sys

sys.dont_write_bytecode = True

import numpy as np
from mathutils import Vector

import coats
from fitting import at_home, nut, pipe
from shared import box, post
from textures import Coat, clouds, rgb, smooth

WALL = -2.424


def build():
    x, y = -1.16, 2.12
    shapes = [box("plate", (x - 0.228, y - 0.085, WALL - 0.035), (x + 0.228, y + 0.085, WALL), "steel"), post("cylinder", (x, y, WALL - 0.03), (0, 0, -1), 0.082, 0.42, 8, "cast"),
              post("end", (x, y, WALL - 0.44), (0, 0, -1), 0.060, 0.05, 6, "nut"), post("neck", (x, y + 0.06, WALL - 0.24), (0, 1, 0), 0.05, 0.06, 6, "rubber"),
              box("bottle", (x - 0.095, y + 0.105, WALL - 0.42), (x + 0.095, y + 0.265, WALL - 0.14), "bottle", bottom=(0.03, 0.05)),
              post("cap", (x, y + 0.262, WALL - 0.28), (0, 1, 0), 0.085, 0.045, 8, "rubber")]
    shapes += [pipe("line", ((x + 0.06, y, z), (x + 0.14, y, z), (x + 0.17, y - 0.10, z), (x + 0.17, y - 0.34, z + 0.03)), 0.017, 4, "nut") for z in (WALL - 0.16, WALL - 0.34)]
    nuts = [nut((x + s * 0.175, y, WALL - 0.035), (0, 0, -1), 0.036, 0.075) for s in (-1, 1)]
    return at_home("master", {"Cylinder": shapes}, nuts, {"plate.back": 0.2, "cylinder.foot": 0.1})


def paint_bottle(some):
    """Milky plastic. One sees the fluid through it, up to the line."""
    y = some.place[:, 1]
    coat = Coat(some, rgb("#D9D5C4") * (0.9 + 0.12 * clouds(some.place, 0.1, 841))[:, None])
    level = y.min() + 0.60 * (y.max() - y.min())
    coat.add(rgb("#B08A3C"), 0.70 * smooth(level + 0.004, level - 0.004, y))
    coat.add(rgb("#3A3A38"), 0.8 * smooth(0.005, 0.002, np.abs(y - level - 0.022)) * (np.abs(some.normal[:, 1]) < 0.5))
    return coat.shade(0.5 + 0.5 * some.light)


SURFACES = {"bottle": paint_bottle, "cast": lambda some: coats.oily(some, "#6B6C6B", 842), "rubber": lambda some: coats.soft_rubber(some, "#202124", 843)}
