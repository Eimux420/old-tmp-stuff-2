"""The thin pipes under the car: `build` is the fuel lines, and `part_brakelines.py` asks this file for the brake lines.

Clips with a bolt hold them under the floor.
"""

import sys

sys.dont_write_bytecode = True

import coats
from fitting import at_home, nut, pipe
from shared import box, post

FLOOR = 0.614


def clip(x, z):
    """A small plate under the floor, across the pipe, and its nut."""
    return box("clip", (x - 0.035, FLOOR - 0.046, z - 0.05), (x + 0.125, FLOOR, z + 0.05), "steel"), nut((x + 0.080, FLOOR - 0.046, z), (0, -1, 0), 0.026, 0.028)


def build():
    x, y = 0.86, FLOOR - 0.030
    shapes = [pipe("line", ((0.80, 1.05, 5.33), (0.80, 1.10, 5.16), (0.80, 1.60, 4.92), (0.80, 1.655, 4.70), (0.82, 1.655, 3.85), (0.85, 1.05, 3.64), (x, 0.66, 3.57), (x, y, 3.47), (x, y, -2.74), (0.88, 0.67, -2.83), (0.94, 1.10, -3.00), (0.94, 1.36, -3.55),
                             (0.72, 1.405, -3.84), (0.614, 1.405, -3.915)), 0.019, 5, "line"),
              pipe("line", ((0.614, 1.405, -4.205), (0.64, 1.44, -4.28), (0.72, 1.66, -4.30), (0.74, 1.90, -4.20)), 0.019, 5, "hose")]
    clips = [clip(x, z) for z in (2.9, 1.1, -0.7, -2.3)]
    return at_home("fuellines", {"Lines": [*shapes, *(shape for shape, _ in clips)]}, [one for _, one in clips], {"line": 1.0, "clip.top": 0.1})


def brakes():
    x, y = -1.16, FLOOR - 0.030
    left, right = (-0.985, 1.10, -3.62), (0.985, 1.10, -3.62)
    shapes = [pipe("line", ((-0.992, 1.762, -2.555), (-0.985, 1.50, -2.60), (-0.985, 1.16, -2.80), (-0.985, 1.12, -3.40), left), 0.015, 4, "line"),
              pipe("line", ((-0.992, 1.745, -2.735), (-0.93, 1.745, -2.72), (-0.89, 1.90, -2.52), (-0.80, 1.96, -2.446), (0.86, 1.96, -2.446), (0.985, 1.80, -2.50), (0.985, 1.16, -2.80), (0.985, 1.12, -3.40), right), 0.015, 4, "line"),
              pipe("line", ((-0.975, 1.60, -2.62), (-0.955, 1.20, -2.70), (-0.955, 0.75, -2.80), (-0.965, 0.64, -2.80), (-1.0, y, -2.72), (x, y, -2.30), (x, y, 3.47), (x, 0.66, 3.57), (-1.16, 1.05, 3.64), (-1.16, 1.655, 3.85), (-0.70, 1.665, 3.86), (-0.62, 1.60, 3.86)), 0.015, 4, "line")]
    ends = []
    for s, at in ((-1, left), (1, right)):
        shapes.append(box("union", (min(s * 0.965, s * 1.012), at[1] - 0.035, at[2] - 0.10), (max(s * 0.965, s * 1.012), at[1] + 0.035, at[2] + 0.02), "steel"))
        ends.append(nut((s * 0.965, at[1], at[2] - 0.055), (-s, 0, 0), 0.028, 0.03))
    clips = [clip(x, z) for z in (3.0, 1.2, -0.6, -2.1)]
    return at_home("brakelines", {"Lines": [*shapes, *(shape for shape, _ in clips)]}, [*ends, *(one for _, one in clips)], {"line": 1.0, "clip.top": 0.1})


SURFACES = {"line": lambda some: coats.metal(some, "#9A8A62", 960, rust=0.3), "hose": lambda some: coats.soft_rubber(some, "#26272A", 961)}
