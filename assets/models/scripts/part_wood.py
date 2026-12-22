"""block_wood: one of the four stacks of beams on which the Kettu stands in the barn, until its wheels are on.

It is no part of the car. Its zero point is the middle of its bottom.
"""

import sys

sys.dont_write_bytecode = True

import numpy as np

import kettu_shape as k
from coats import grained, lines
from shared import box
from textures import Coat, clouds, noise, rgb, smooth

HALF = (k.SILL - 0.004) / 2


def build():
    low = [box("low", (-0.60, 0, z - 0.17), (0.60, HALF, z + 0.17), "wood", left="end", right="end") for z in (-0.27, 0.27)]
    high = [box("high", (x - 0.21, HALF, -0.45), (x + 0.21, 2 * HALF, 0.45), "wood", front="end", back="end")
            for x in (-0.36, 0.34)]
    return {"meshes": {"Wood": [*low, *high]}, "sizes": {"low.bottom": 0.2, "high.bottom": 0.2}, "bolts": []}


def paint_wood(some):
    """Old beams from the barn: grey on top, with oil and mud on them, and lighter where the edges broke."""
    coat = grained(some, "#93714A", np.where(some.on("low"), 0, 2), 41)
    spots = clouds(some.place, 0.35, 42)
    coat.add(rgb("#8C877D"), 0.55 * smooth(0.35, 0.75, spots))
    coat.add(rgb("#2A1E14"), 0.40 * smooth(0.45, 0.85, clouds(some.place * (1, 0.4, 1), 0.60, 47)))
    coat.add(rgb("#C9A878"), 0.45 * smooth(0.022, 0.0, some.edge + 0.02 * spots))
    return coat.shade(0.35 + 0.65 * some.light)


def paint_end(some):
    """The sawn end: the rings of the years around a middle below the beam, and cracks towards it."""
    across = np.where(some.on("low"), np.abs(some.place[:, 2]) - 0.27, np.abs(some.place[:, 0]) - 0.35)
    up = some.place[:, 1] % HALF
    r = np.hypot(across + 0.05, up + 0.06) + 0.02 * clouds(some.place, 0.12, 44)
    coat = Coat(some, rgb("#AC8C5F") * (0.78 + 0.30 * noise(some.place, 0.02, 45))[:, None])
    coat.add(rgb("#5D4325"), 0.55 * lines(r / 0.034, 0.32))
    turn = np.arctan2(up + 0.06, across + 0.05)
    split = np.minimum(np.abs(turn - 1.35), np.abs(turn - 2.15)) * r
    coat.add(rgb("#1D140C"), 0.85 * smooth(0.010, 0.003, split) * smooth(0.12, 0.17, r))
    coat.add(rgb("#7C776D"), 0.4 * smooth(0.4, 0.8, clouds(some.place, 0.2, 46)))
    return coat.shade(0.35 + 0.65 * some.light)


SURFACES = {"wood": paint_wood, "end": paint_end}
