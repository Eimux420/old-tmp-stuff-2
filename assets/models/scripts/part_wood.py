"""block_wood: one of the four stacks of beams on which the Kettu stands in the barn, until its wheels are on.

It is no part of the car. Its zero point is the middle of its bottom.
"""

import sys

sys.dont_write_bytecode = True

import kettu_shape as k
from coats import grey_coat
from shared import box

HALF = (k.SILL - 0.004) / 2


def build():
    low = [box("low", (-0.60, 0, z - 0.17), (0.60, HALF, z + 0.17), "wood", left="end", right="end") for z in (-0.27, 0.27)]
    high = [box("high", (x - 0.21, HALF, -0.45), (x + 0.21, 2 * HALF, 0.45), "wood", front="end", back="end")
            for x in (-0.36, 0.34)]
    return {"meshes": {"Wood": [*low, *high]}, "sizes": {"low.bottom": 0.2, "high.bottom": 0.2}, "bolts": []}


SURFACES = {"wood": grey_coat("#8B6B45"), "end": grey_coat("#A58658")}
