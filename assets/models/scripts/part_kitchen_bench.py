"""The kitchen bench: 8 studs wide, 2.7 high and 2 deep, with a wooden top and in its middle a white enamel sink with a tap.

It stands on the floor in its middle, and its back is at z 1, against the wall. Nothing on it is higher than 2.7, because a window with
curtains is over it. Under the sink hangs a piece of the window's curtain in place of a door, as old kitchens have it.
"""

import sys

sys.dont_write_bytecode = True

import math

import numpy as np
from mathutils import Matrix

import coats
from carve import Carved
from home_paint import CREAM, RED, cloth, field, glaze, painted, pine
from shared import box, loft, mirrored, moved, post, prism
from textures import Coat, clouds, rgb, smooth

TOP = 2.36
# On the side of plus x three drawers and a door, on the other one two doors: from x to x, and the drawers from y to y
DRAWERS, ROWS, DOORS = (1.44, 2.62), ((0.40, 1.04), (1.10, 1.62), (1.68, 2.08)), ((2.70, 3.88), (-2.62, -1.44), (-3.88, -2.70))
LOW, HIGH = 0.40, 2.08


def square(x, y, z, r):
    return [(x - r, y - r * 0.7, z - r * 0.7), (x + r, y - r * 0.7, z - r * 0.7), (x + r, y + r * 0.7, z + r * 0.7), (x - r, y + r * 0.7, z + r * 0.7)]


def pull(x, y, upright=False):
    """A handle: a small bar with three sides. All of them share their pixels."""
    bar = prism("pull", [(-0.17, -0.045, 0), (-0.17, 0.045, 0), (-0.17, 0, -0.07)], (0.34, 0, 0), "iron")
    return moved(bar, Matrix.Translation((x, y, -0.93)) @ Matrix.Rotation(math.radians(90 if upright else 0), 4, "Z"))


def build():
    side = [box("body", (1.34, 0.28, -0.86), (3.95, 2.20, 0.98), "cream"), box("work", (1.34, 2.20, -1.0), (4.0, TOP, 1.0), "work")]
    fronts = [box(name, (a, 0.34, -0.93), (b, 2.14, -0.86), "front") for name, a, b in (("one", 1.39, 3.91), ("two", -3.91, -1.39))]
    sink = Carved(box("sink", (-1.34, 1.52, -0.95), (1.34, 2.42, 1.0), "sink")).cut(box("basin", (-1.12, 1.80, -0.72), (1.12, 3.0, 0.50), "basin",
                                                                                        bottom=(0.10, 0.08))).faces(mirror=False)
    neck = loft("neck", [square(0, y, z, r) for y, z, r in ((2.40, 0.76, 0.075), (2.58, 0.74, 0.055), (2.655, 0.56, 0.05), (2.60, 0.06, 0.045))], "chrome")
    turns = [post("turn", (s * 0.22, 2.41, 0.76), (0, 1, 0), 0.05, 0.17, 3, "chrome", 0.10) for s in (-1, 1)]
    board = moved(box("board", (-0.72, 0, -0.42), (0.72, 0.08, 0.42), "board"),
                  Matrix.Translation((2.75, TOP + 0.002, 0.12)) @ Matrix.Rotation(math.radians(9), 4, "Y"))
    return {"meshes": {"kitchen_bench/Home": [*side, *(mirrored(s) for s in side), *fronts, sink, neck, *turns, board,
                                              box("plinth", (-3.86, 0, -0.72), (3.86, 0.28, 0.9), "dark"),
                                              box("drape", (-1.34, 0.31, -0.90), (1.34, 1.52, -0.84), "drape"),
                                              box("towel", (-0.98, 1.26, -1.0), (-0.34, 2.36, -0.95), "towel"),
                                              *(pull(2.03, b - 0.20) for _, b in ROWS), *(pull(x, 1.75, True) for x in (2.84, -2.48, -2.84))]},
            "models": {"kitchen_bench": ("kitchen_bench/Home",)},
            "sizes": {"body.front": 0.25, "body.back": 0.03, "body.top": 0.03, "body.bottom": 0.03, "body.left": 0.03, "work.bottom": 0.03,
                      "work.back": 0.03, "work.left": 0.03, "work.right": 0.6, "one.back": 0.03, "two.back": 0.03,
                      "one.front": 1.15, "two.front": 1.15, "sink.y-": 0.03, "sink.z+": 0.03, "sink.x": 0.05, "plinth.front": 0.35, "plinth": 0.03,
                      "drape.back": 0.03, "drape": 1.0, "towel.back": 0.03, "towel": 1.2, "board.bottom": 0.05, "pull": 0.8}}


def front(some):
    """Doors and drawers with a sunk panel, grey around the handles where hands go."""
    x, y, _ = some.place.T
    coat = painted(some, CREAM, 904, worn=0.8)
    look = some.normal[:, 2] < -0.7
    far, gap = np.full(some.count, 9.0), np.full(some.count, 9.0)
    for a, b in DOORS:
        far = np.where((x > a - 0.03) & (x < b + 0.03), np.maximum(np.abs(x - (a + b) / 2) - (b - a) / 2 + 0.17,
                                                                   np.abs(y - (LOW + HIGH) / 2) - (HIGH - LOW) / 2 + 0.17), far)
        gap = np.minimum(gap, np.abs(np.maximum(np.abs(x - (a + b) / 2) - (b - a) / 2 - 0.01, np.abs(y - (LOW + HIGH) / 2) - (HIGH - LOW) / 2 - 0.01)))
    for a, b in ROWS:
        inside = (x > DRAWERS[0] - 0.03) & (x < DRAWERS[1] + 0.03)
        box_ = np.maximum(np.abs(x - 2.03) - 0.59, np.abs(y - (a + b) / 2) - (b - a) / 2)
        far = np.where(inside & (y > a - 0.02) & (y < b + 0.02), box_ + 0.09, far)
        gap = np.minimum(gap, np.abs(box_ - 0.01))
    field(coat, np.where(look, far, 9.0), 0.8, 0.03)
    coat.add(rgb("#2A2119"), 0.85 * look * smooth(0.034, 0.012, gap))
    for hx, hy in ((2.86, 1.75), (-2.46, 1.75), (-2.86, 1.75), *((2.03, b - 0.20) for _, b in ROWS)):
        coat.add(rgb("#6B5A3E"), 0.35 * look * smooth(0.45, 0.08, np.hypot((x - hx) * 0.8, y - hy + 0.06) + 0.25 * clouds(some.place, 0.2, 905)))
    # Water and shoes have worn the lower edge.
    return coat.add(rgb("#7A6A4E"), 0.45 * smooth(0.72, 0.36, y + 0.35 * clouds(some.place, 0.3, 907)))


def sink(some):
    """White enamel with a blue edge. Where the pans hit it, the black iron shows."""
    x, y, z = some.place.T
    coat = glaze(some, seed=914, chips=1.0)
    edge = smooth(0.055, 0.040, some.edge + 0.010 * clouds(some.place, 0.3, 915)) * ((y > 2.3) | (some.normal[:, 2] < -0.7))
    coat.add(rgb("#41607A"), 0.85 * edge * smooth(0.055, 0.065, some.edge + 0.16 * clouds(some.place, 0.24, 916)))
    # A thin brown line of water beside the towel
    return coat.add(rgb("#8A5B34"), 0.30 * (some.normal[:, 2] < -0.7) * smooth(0.045, 0.0, np.abs(x - 0.55 - 0.03 * np.sin(y * 9))) * smooth(2.30, 1.90, y))


def basin(some):
    x, y, z = some.place.T
    coat = glaze(some, "#EAE6D8", 917)
    low = (some.normal[:, 1] > 0.7) & (y < 2.0)
    hole = np.hypot(x, z + 0.10)
    coat.add(rgb("#A08A66"), 0.40 * low * smooth(0.60, 0.10, hole + 0.25 * clouds(some.place, 0.2, 918)))
    coat.add(rgb("#1D1E1F"), 0.95 * low * smooth(0.13, 0.11, hole))
    return coat.add(rgb("#B9BDBE"), 0.8 * low * smooth(0.03, 0.01, np.abs(hole - 0.15)))


def work(some):
    """Both halves share these pixels, so the board on one of them must not leave its shadow here."""
    some.light = np.where(some.normal[:, 1] > 0.7, 1.0, some.light)
    return pine(some, "#A06C3A", 936, worn=1.2)


def drape(some):
    """The same orange cloth as at the windows, gathered on a string."""
    x, y, _ = some.place.T
    fold = 0.5 + 0.5 * np.sin(x * 15 + 1.6 * np.sin(x * 4.3) + 0.5 * np.sin(y * 3 + x * 2))
    band = ((y > 0.50) & (y < 0.58)) | ((y > 0.64) & (y < 0.68))
    colour = np.where(band[:, None], rgb("#E3CFA2"), rgb("#C9683A"))
    coat = Coat(some, colour * (0.62 + 0.42 * fold + 0.06 * clouds(some.place, 0.4, 919))[:, None])
    coat.add(rgb("#5B2A16"), 0.45 * smooth(1.40, 1.52, y))
    return coat.shade(0.5 + 0.5 * some.light)


def checked(some):
    x, y, _ = some.place.T
    a, b = np.abs((x / 0.16) % 1 - 0.5) < 0.25, np.abs((y / 0.16) % 1 - 0.5) < 0.25
    colour = np.where((a & b)[:, None], rgb(RED), np.where((a | b)[:, None], rgb("#C98C78"), rgb("#EDE5D2")))
    return cloth(some, colour, 934, 0.3)


SURFACES = {
    "front": front, "sink": sink, "basin": basin, "drape": drape, "towel": checked, "chrome": coats.chrome,
    "work": work, "board": lambda some: pine(some, "#CDA56C", 938, worn=0.6),
}
