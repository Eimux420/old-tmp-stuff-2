"""brakes_rear: both rear brake drums, joined by their brake pipe. They sit on the ends of the axle and move with it."""

import sys

sys.dont_write_bytecode = True

import math

import kettu_shape as k
from coats import grey_coat
from shared import mirrored, post

OUT = (1, 0, 0)
# Where the drum starts and ends across the car, and the face on which the wheel lies.
INNER, FACE, FLANGE = 1.965, 2.295, k.TRACK - 0.012


def build():
    drum = post("drum", (INNER, 0, 0), OUT, 0.45, FACE - INNER, 12, "drum", end=0.42, top="face")
    flange = post("flange", (FACE - 0.01, 0, 0), OUT, 0.20, FLANGE - FACE + 0.01, 8, "hub", end=0.19)
    nuts, bolts = [], []
    for a in (0.0, math.pi):
        y, z = 0.31 * math.cos(a), 0.31 * math.sin(a)
        nuts.append(post("nut", (FACE - 0.005, y, z), OUT, 0.05, 0.05, 6, "nut"))
        bolts.append((FACE + 0.045, y, z))
    right = [drum, flange, *nuts]
    # It lies on the axle and goes through the housing of the gears.
    pipe = post("pipe", (-INNER - 0.02, 0.125, 0), OUT, 0.022, 2 * INNER + 0.04, 4, "steel")
    return {
        "meshes": {"Drums": [*right, *map(mirrored, right), pipe]},
        "sizes": {"nut.foot": 0.2, "pipe": 0.4, "flange.foot": 0.1, "drum.foot": 0.6, "nut": 1.2},
        "bolts": [(side * x, y, z) for side in (-1, 1) for x, y, z in bolts],
    }


SURFACES = {"drum": grey_coat("#5C5F64"), "face": grey_coat("#74777C"), "hub": grey_coat("#8A8D92")}
