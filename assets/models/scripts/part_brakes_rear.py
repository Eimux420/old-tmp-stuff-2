"""brakes_rear: both rear brake drums, joined by their brake pipe. They sit on the ends of the axle and move with it."""

import sys

sys.dont_write_bytecode = True

import math

import numpy as np

import kettu_shape as k
from coats import oily, rust_on
from part_corner import paint_hub
from shared import mirrored, post
from textures import clouds, rgb, smooth

OUT = (1, 0, 0)
# Where the drum starts and ends across the car, and the face on which the wheel lies.
INNER, FACE, FLANGE = 1.965, 2.295, k.TRACK - 0.012


def build():
    drum = post("drum", (INNER, 0, 0), OUT, 0.45, FACE - INNER, 12, "drum", end=0.42, top="face")
    flange = post("flange", (FACE - 0.01, 0, 0), OUT, 0.262, FLANGE - FACE + 0.01, 8, "hub", end=0.25)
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


def paint_drum(some):
    """Cast iron with a film of rust. Two rings run around it."""
    coat = oily(some, "#64676C", 26)
    around = np.abs(some.normal[:, 0]) < 0.7
    x = np.abs(some.place[:, 0])
    coat.add(rgb("#1C1512"), 0.6 * around * np.maximum(smooth(0.014, 0.005, np.abs(x - 2.05)), smooth(0.014, 0.005, np.abs(x - 2.20))))
    return rust_on(coat, some, 0.8 * smooth(0.36, 0.66, clouds(some.place, 0.24, 27)))


def paint_face(some):
    """The front of the drum: rust in the middle ring, and bright spots where the wheel lay on it."""
    r = np.hypot(some.place[:, 1], some.place[:, 2])
    coat = oily(some, "#74777C", 28)
    spots = clouds(some.place, 0.22, 29)
    rust_on(coat, some, 0.85 * smooth(0.40, 0.66, spots + 0.12 * smooth(0.10, 0.0, np.abs(r - 0.30))))
    coat.add(rgb("#1C1512"), 0.55 * smooth(0.010, 0.004, np.abs(r - 0.385)))
    return coat


SURFACES = {"drum": paint_drum, "face": paint_face, "hub": paint_hub}
