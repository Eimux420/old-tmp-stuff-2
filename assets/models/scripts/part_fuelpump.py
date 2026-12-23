"""The mechanical fuel pump on the right side of the engine."""

import sys

sys.dont_write_bytecode = True

from mathutils import Vector

import coats
from fitting import at_home, nut, pipe
from paint_engine import alloy
from shared import lathe, loft

SIDE, Y, Z = 0.424, 1.33, -4.06


def build():
    flange = loft("flange", [[Vector((x, Y + b, Z + a)) for a, b in ((-0.165, -0.03), (-0.06, -0.075), (0.06, -0.075), (0.165, -0.03), (0.165, 0.03), (0.06, 0.075), (-0.06, 0.075), (-0.165, 0.03))] for x in (SIDE, SIDE + 0.032)], "alloy")
    arm = pipe("arm", ((SIDE + 0.02, Y, Z), (SIDE + 0.17, Y - 0.01, Z)), 0.055, 6, "alloy")
    drum = lathe("drum", ((0.0, 0.050), (0.05, 0.105), (0.080, 0.118), (0.105, 0.118), (0.15, 0.080), (0.185, 0.070)), 10,
                 (("low", "disc", "alloy"), ("side", "strip", "alloy"), ("seam", "strip", "steel"), ("top", "disc", "alloy"), ("lid", "strip", "steel")), at=(SIDE + 0.19, Y - 0.08, Z), axis=(0, 1, 0), caps=(("foot", "alloy"), ("top", "steel")))
    stubs = [pipe("stub", ((SIDE + 0.19, Y + 0.075, Z), (SIDE + 0.19, Y + 0.075, Z + s * 0.125)), 0.020, 5, "nut") for s in (-1, 1)]
    nuts = [nut((SIDE + 0.032, Y, Z + s * 0.120), (1, 0, 0), 0.032, 0.035) for s in (-1, 1)]
    return at_home("fuelpump", {"Pump": [flange, arm, drum, *stubs]}, nuts, {"flange.start": 0.2, "drum.foot": 0.2})


SURFACES = {"alloy": lambda some: alloy(some, "#A3A39F", 950)}
