"""The starter motor on the right of the engine, in front of the bell of the gearbox."""

import sys

sys.dont_write_bytecode = True

from mathutils import Vector

import coats
from fitting import at_home, nut
from paint_engine import alloy
from shared import box, loft, post

X, Y, FACE = 0.665, 1.10, -3.135


def build():
    ahead = (0, 0, -1)
    plate = loft("plate", [[Vector((X + a, Y + b, z)) for a, b in ((-0.10, -0.23), (0.05, -0.23), (0.235, -0.09), (0.235, 0.05), (0.08, 0.17), (-0.10, 0.17))] for z in (FACE, FACE - 0.045)], "alloy")
    shapes = [plate, post("nose", (X, Y, FACE - 0.04), ahead, 0.105, 0.14, 8, "alloy", end=0.125), post("motor", (X, Y, FACE - 0.175), ahead, 0.130, 0.36, 10, "motor"), post("end", (X, Y, FACE - 0.53), ahead, 0.125, 0.04, 10, "alloy", end=0.09),
              post("switch", (X + 0.04, Y + 0.185, FACE - 0.17), ahead, 0.066, 0.25, 8, "steel"), box("bridge", (X, Y + 0.09, FACE - 0.30), (X + 0.08, Y + 0.15, FACE - 0.20), "alloy"),
              post("pole", (X + 0.04, Y + 0.185, FACE - 0.41), ahead, 0.02, 0.05, 6, "nut")]
    nuts = [nut((X + a, Y + b, FACE - 0.045), ahead, 0.042, 0.045) for a, b in ((-0.02, -0.180), (0.168, -0.02))]
    return at_home("starter", {"Starter": shapes}, nuts, {"plate.start": 0.3, "nose.foot": 0.1, "end.foot": 0.1})


SURFACES = {"alloy": lambda some: alloy(some, "#A3A39F", 930), "motor": lambda some: coats.enamel(some, "#2E3135", 931, 0.6)}
