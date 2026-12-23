"""The fuel tank under the floor of the boot, in two steel bands. The neck on its right goes to the cap outside."""

import sys

sys.dont_write_bytecode = True

import numpy as np
from mathutils import Vector

import coats
from fitting import at_home, nut, pipe
from shared import box, loft, post
from textures import rgb, smooth

LOW, HIGH, LEFT, RIGHT, FRONT, REAR = 0.75, 1.15, -0.88, 1.24, 5.36, 6.74


def build():
    ring = lambda y, i: [Vector((x, y, z)) for x, z in ((LEFT + i, FRONT + i + 0.1), (LEFT + i + 0.1, FRONT + i), (RIGHT - i - 0.1, FRONT + i), (RIGHT - i, FRONT + i + 0.1),
                                                        (RIGHT - i, REAR - i - 0.1), (RIGHT - i - 0.1, REAR - i), (LEFT + i + 0.1, REAR - i), (LEFT + i, REAR - i - 0.1))]
    # The seam goes around the middle, where both halves are welded together.
    shapes = [loft("tank", [ring(LOW, 0.07), ring(LOW + 0.07, 0.0), ring(HIGH - 0.05, 0.0), ring(HIGH, 0.05)], "tank"),
              loft("seam", [ring(0.945, -0.025), ring(0.965, -0.025)], "tank"), post("plug", (0.95, LOW + 0.01, 6.45), (0, -1, 0), 0.06, 0.035, 6, "steel")]
    nuts = []
    for x in (-0.42, 0.62):
        path = [(1.168, FRONT - 0.15), (1.168, FRONT - 0.03), (LOW + 0.06, FRONT - 0.03), (LOW - 0.014, FRONT + 0.05), (LOW - 0.014, REAR - 0.05), (LOW + 0.06, REAR + 0.03), (1.168, REAR + 0.03), (1.168, REAR + 0.15)]
        inner = [(1.140, FRONT - 0.15), (1.140, FRONT - 0.045), (LOW + 0.055, FRONT - 0.045), (LOW - 0.028, FRONT + 0.045), (LOW - 0.028, REAR - 0.045), (LOW + 0.055, REAR + 0.045), (1.140, REAR + 0.045), (1.140, REAR + 0.15)]
        shapes.append(loft("band", [[Vector((x + a, *path[k])), Vector((x + b, *path[k])), Vector((x + b, *inner[k])), Vector((x + a, *inner[k]))] for k in range(8) for a, b in ((-0.06, 0.06),)], "band"))
        nuts += [nut((x, 1.140, z), (0, -1, 0), 0.036, 0.035) for z in (FRONT - 0.10, REAR + 0.10)]
    shapes.append(pipe("neck", ((1.18, 1.06, 6.45), (1.34, 1.07, 6.45), (1.46, 1.09, 6.45)), 0.055, 6, "rubber"))
    return at_home("tank", {"Tank": shapes}, nuts, {"tank.top": 0.3, "tank.end": 0.3, "band": 0.6})


def paint_tank(some):
    """Dull black paint with pressed ribs, stone chips and a wet spot around the plug."""
    coat = coats.enamel(some, "#33363A", 810, 0.9)
    x, _, z = some.place.T
    under = some.normal[:, 1] < -0.8
    rib = np.abs(x / 0.30 - np.round(x / 0.30)) * 0.30
    coat.add((1, 1, 1), 0.16 * under * smooth(0.012, 0.004, np.abs(rib - 0.05)) * (np.abs(z - z.mean()) < 0.52))
    coat.add(rgb("#101113"), 0.40 * under * smooth(0.05, 0.03, rib) * (np.abs(z - z.mean()) < 0.52))
    return coat


SURFACES = {"tank": paint_tank, "band": lambda some: coats.metal(some, "#77797C", 811, rust=0.9), "rubber": lambda some: coats.soft_rubber(some, "#232426", 812)}
