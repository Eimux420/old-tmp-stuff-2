"""The workbench of the barn, 12 studs long as the grey one, with a vice, a few things on it, and a board of tools
on the wall behind it. Its zero point is on the floor in its middle, and the player stands at its -z side."""

import sys

sys.dont_write_bytecode = True

import numpy as np

import coats
from part_crate import boards
from shared import box, lathe, post
from textures import rgb, smooth

TOP = 3.2


def build():
    bench = [
        *(box("top", (-6.0, TOP - 0.4, z), (6.0, TOP, z + 0.74), "plank") for z in (-1.5, -0.745, 0.01, 0.765)),
        box("apron", (-5.7, TOP - 0.95, -1.36), (5.7, TOP - 0.40, -1.22), "plank"),
        box("shelf", (-5.6, 0.70, -1.0), (5.6, 0.82, 1.2), "plank"),
        *(box("leg", (s * 5.6 - 0.25, 0, z), (s * 5.6 + 0.25, TOP - 0.4, z + 0.5), "plank") for s in (-1, 1) for z in (-1.22, 0.9)),
    ]
    vice = [
        box("vice", (-4.5, TOP, -1.2), (-3.6, TOP + 0.16, -0.3), "vice"),
        box("vice", (-4.4, TOP + 0.16, -0.85), (-3.7, TOP + 0.78, -0.45), "vice", top=(0.04, 0.10)),
        box("vice", (-4.4, TOP + 0.10, -1.62), (-3.7, TOP + 0.78, -1.28), "vice", top=(0.04, 0.08)),
        box("slide", (-4.2, TOP + 0.20, -1.4), (-3.9, TOP + 0.46, -0.8), "bare"),
        post("screw", (-4.05, TOP + 0.33, -1.58), (0, 0, -1), 0.07, 0.34, 8, "bare"),
        box("lever", (-4.55, TOP + 0.29, -1.88), (-3.55, TOP + 0.36, -1.81), "bare"),
    ]
    things = [
        # A tool box with a handle, an oil can, two jars and a paint pot
        box("case", (1.2, TOP, 0.2), (3.0, TOP + 0.62, 1.05), "case"), box("case", (1.16, TOP + 0.62, 0.16), (3.04, TOP + 0.80, 1.09), "case", top=(0.10, 0.16)),
        box("grip", (1.75, TOP + 0.92, 0.58), (2.45, TOP + 0.99, 0.67), "bare"),
        *(box("grip", (x, TOP + 0.76, 0.59), (x + 0.07, TOP + 0.92, 0.66), "bare") for x in (1.75, 2.38)),
        lathe("can", ((0, 0.24), (0.34, 0.24), (0.52, 0.07), (0.95, 0.03)), 10, (("side", "strip", "oilcan"), ("cone", "disc", "oilcan"), ("spout", "strip", "oilcan")), at=(-1.9, TOP, 0.6), axis=(0, 1, 0)),
        *(lathe("jar", ((0, 0.17), (0.36, 0.17), (0.36, 0.18), (0.44, 0.18)), 9, (("side", "strip", "jar"), ("lip", "disc", "bare"), ("lid", "strip", "bare")), at=(x, TOP, 0.85), axis=(0, 1, 0)) for x in (-0.7, -0.2)),
        lathe("pot", ((0, 0.30), (0.56, 0.30)), 12, (("side", "strip", "pot"),), at=(4.6, TOP, 0.6), axis=(0, 1, 0), caps=(("foot", "pot"), ("lid", "bare"))),
        lathe("pot", ((0, 0.30), (0.56, 0.30)), 12, (("side", "strip", "pot"),), at=(-3.2, 0.82, 0.3), axis=(0, 1, 0), caps=(("foot", "pot"), ("lid", "bare"))),
        box("case", (2.4, 0.82, -0.4), (4.4, 1.44, 0.6), "case"),
    ]
    wall = [box("board", (-1.7, 4.3, 1.48), (5.8, 7.3, 1.58), "toolboard")]
    return {
        "meshes": {"Bench": bench, "Things": vice + things, "Tools": wall},
        "models": {"workbench": ("Bench", "Things", "Tools")},
        "sizes": {"top.top": 0.9, "top.bottom": 0.2, "top": 0.6, "apron.front": 0.7, "apron": 0.2, "shelf.bottom": 0.2, "shelf": 0.5, "leg": 0.45, "vice": 1.6, "case": 0.9,
                  "slide": 0.8, "lever": 0.8, "grip": 0.8, "board.front": 1.3, "board": 0.1},
    }


def stroke(x, y, points, wide):
    """How far each place is inside a line through some points."""
    best = np.full(len(x), 9.0)
    for (ax, ay), (bx, by) in zip(points, points[1:]):
        wx, wy = bx - ax, by - ay
        k = np.clip(((x - ax) * wx + (y - ay) * wy) / (wx * wx + wy * wy), 0, 1)
        best = np.minimum(best, np.hypot(x - ax - k * wx, y - ay - k * wy))
    return wide / 2 - best


def toolboard(some):
    """A painted board with the tools hanging on it. They are only painted, with a shadow under each."""
    x, y, z = some.place.T
    coat = coats.enamel(some, "#6C8791", 340, 0.1)
    front = some.normal[:, 2] < -0.7
    x = -x
    done = []
    for k, size in enumerate((1.0, 0.86, 0.74, 0.62)):
        # Spanners, from big to small
        a, high = -5.3 + 0.44 * k, 6.95
        low = high - 1.7 * size
        ring = np.minimum(stroke(x, y, ((a, high), (a, high - 0.01)), 0.34 * size), -stroke(x, y, ((a, high), (a, high - 0.01)), 0.17 * size))
        mouth = np.minimum(stroke(x, y, ((a, low), (a, low - 0.01)), 0.38 * size), -stroke(x, y, ((a, low - 0.05), (a, low - 0.4)), 0.17 * size))
        done.append((np.maximum(np.maximum(ring, mouth), stroke(x, y, ((a, high - 0.16 * size), (a, low + 0.14 * size)), 0.11 * size)), "#B9BCBF"))
    done += [
        (stroke(x, y, ((-3.0, 6.7), (-3.0, 5.0)), 0.15), "#A87B43"), (stroke(x, y, ((-3.36, 6.82), (-2.70, 6.82)), 0.28), "#63676D"),
        (stroke(x, y, ((-2.1, 6.9), (-2.1, 5.9)), 0.09), "#B9BCBF"), (stroke(x, y, ((-2.1, 5.75), (-2.1, 5.15)), 0.24), "#B0402E"),
        (stroke(x, y, ((-1.6, 6.9), (-1.6, 6.1)), 0.08), "#B9BCBF"), (stroke(x, y, ((-1.6, 5.98), (-1.6, 5.45)), 0.20), "#D1A03A"),
        # Pliers
        (stroke(x, y, ((-0.95, 5.2), (-0.92, 5.8), (-0.72, 6.35)), 0.12), "#B0402E"), (stroke(x, y, ((-0.45, 5.2), (-0.50, 5.8), (-0.70, 6.35)), 0.12), "#B0402E"),
        (stroke(x, y, ((-0.71, 6.35), (-0.71, 6.75)), 0.20), "#7C8086"),
        # A saw
        (np.minimum(np.minimum(6.62 - y, y - 5.80 - 0.26 * (x - 0.3) - 0.05 * np.abs((x / 0.09) % 2 - 1)), np.minimum(x - 0.28, 1.62 - x)), "#B9BCBF"),
        (np.minimum(stroke(x, y, ((0.12, 5.86), (0.12, 6.46)), 0.62), -stroke(x, y, ((0.08, 6.02), (0.08, 6.30)), 0.24)), "#A87B43"),
    ]
    for inside, code in done:
        coat.add(rgb("#1E2628"), 0.45 * front * smooth(-0.10, 0.03, inside))
    for inside, code in done:
        coat.add(rgb(code), front * smooth(-0.012, 0.012, inside))
        coat.add((1, 1, 1), 0.25 * front * smooth(0.0, 0.02, inside) * smooth(0.06, 0.03, inside))
    coat.add(rgb("#8B7350"), 0.9 * smooth(0.13, 0.11, some.edge) * front)
    return coat


def pot(some):
    """A pot of barn paint. Some of it ran down."""
    x, y, z = some.place.T
    coat = coats.enamel(some, "#C9C4B6", 342, 0.5)
    side = np.abs(some.normal[:, 1]) < 0.5
    high = np.where(y > 2.5, y - TOP, y - 0.82)
    coat.add(rgb("#C6933F"), side * smooth(0.0, 0.02, high - 0.42 + 0.30 * coats.noise(np.stack([x, z, 0 * x], 1), 0.10, 343)))
    return coat


SURFACES = {
    "plank": lambda some: boards(some, "#A47E4E", 345, 0.75),
    "vice": lambda some: coats.enamel(some, "#3E5F86", 346, 0.9),
    "bare": lambda some: coats.metal(some, "#9B9C9E", 347, rust=0.4),
    "case": lambda some: coats.enamel(some, "#A93A2B", 348, 0.9),
    "oilcan": lambda some: coats.metal(some, "#B7A05A", 349, rust=0.3),
    "jar": lambda some: coats.metal(some, "#8A9A8E", 350, rust=0.5),
    "toolboard": toolboard, "pot": pot,
}
