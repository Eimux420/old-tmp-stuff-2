"""The thermostat in its housing on the front of the cylinder head. The upper hose of the radiator goes to it."""

import sys

sys.dont_write_bytecode = True

from mathutils import Vector

from fitting import at_home, nut, pipe
from paint_engine import alloy, oil
from shared import loft, post

FACE, Y = -4.796, 2.216


def build():
    ring = lambda z, w, h: [Vector((x * w, Y + y * h, z)) for x, y in ((-1, -0.45), (-0.45, -1), (0.45, -1), (1, -0.45), (1, 0.45), (0.45, 1), (-0.45, 1), (-1, 0.45))]
    shapes = [loft("flange", [ring(FACE, 0.21, 0.10), ring(FACE - 0.04, 0.21, 0.10)], "alloy"), loft("dome", [ring(FACE - 0.035, 0.105, 0.10), ring(FACE - 0.13, 0.090, 0.092)], "alloy"),
              pipe("neck", ((0, Y + 0.02, FACE - 0.08), (0, 2.285, FACE - 0.18), (0, 2.30, FACE - 0.285)), 0.055, 8, "alloy")]
    nuts = [nut((s * 0.155, Y, FACE - 0.04), (0, 0, -1), 0.036, 0.035) for s in (-1, 1)]
    return at_home("thermostat", {"Thermostat": shapes}, nuts, {"flange.start": 0.2, "dome.start": 0.1})


SURFACES = {"alloy": lambda some: oil(alloy(some, "#A9A9A4", 860), some, 861, 0.4)}
