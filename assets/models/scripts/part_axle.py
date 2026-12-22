"""axle_rear: the rear axle on its two leaf springs.

Its zero point is the middle between the two rear wheels. It has two meshes, because the axle moves up and
down with the wheels, while the ends of the springs stay on the body.
"""

import sys

sys.dont_write_bytecode = True

import math

import numpy as np
from mathutils import Matrix, Vector

import kettu_shape as k
from coats import enamel, lines, metal, oily, rust_on
from shared import box, lathe, loft, mirrored, moved, post, prism
from textures import clouds, rgb, smooth

_, Y, Z = k.SLOTS["axle"][0]
# The springs lie under the axle, at this place across the car.
LEAF = 1.50
# A leaf spring from front to back: z, its middle's height, half its height.
BEND = ((3.70, 0.99, 0.030), (4.02, 0.885, 0.055), (4.55, 0.865, 0.065), (5.20, 0.905, 0.045), (6.07, 1.035, 0.028))


def springs():
    """The right one: the spring, and a bracket with a bolt at each of its ends."""
    leaf = loft("leaf", [[(LEAF + a * 0.085, y + b * high, z) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
                         for z, y, high in BEND], "leaf")
    # The wall in front of it leans back.
    front = prism("front", [(LEAF - 0.12, y, z) for y, z in ((0.90, 3.550), (1.20, 3.608), (1.20, 3.80), (0.90, 3.77))],
                  (0.24, 0, 0), "steel")
    rear = box("rear", (LEAF - 0.12, 0.95, 6.00), (LEAF + 0.12, 1.174, 6.16), "steel", bottom=(0, 0.03))
    nuts, bolts = [], []
    for y, z in ((1.01, 3.713), (1.045, 6.08)):
        nuts.append(post("nut", (LEAF - 0.115, y, z), (-1, 0, 0), 0.055, 0.06, 6, "nut"))
        bolts.append((LEAF - 0.175, y, z))
    return [front, rear, leaf, *nuts], bolts


def axle():
    """The tube with the gears in the middle. The driveshaft comes in from the front."""
    tube = post("tube", (-1.955, Y, Z), (1, 0, 0), 0.10, 3.91, 7, "axle")
    gears = lathe("gears", ((-0.27, 0.17), (-0.09, 0.37), (0.10, 0.37), (0.24, 0.20)), 10,
                  (("front", "disc", "axle"), ("around", "strip", "axle"), ("back", "disc", "cover")),
                  at=(0, Y, Z), axis=(0, 0, 1), caps=(("front", "axle"), ("back", "cover")), repeat=2)
    nose = post("nose", (0, Y, Z - 0.25), (0, 0, -1), 0.13, 0.17, 6, "axle", end=0.085)
    clamp = box("clamp", (LEAF - 0.12, 0.78, Z - 0.16), (LEAF + 0.12, Y + 0.02, Z + 0.16), "steel", top=(0.02, 0.05))
    return [tube, gears, nose, clamp, mirrored(clamp)]


def build():
    home = Matrix.Translation(-Vector((0, Y, Z)))
    right, bolts = springs()
    both = [*right, *map(mirrored, right)]
    return {
        "meshes": {"Springs": [moved(shape, home) for shape in both], "Axle": [moved(shape, home) for shape in axle()]},
        "sizes": {"nut.foot": 0.2, "nose.foot": 0.1, "tube.foot": 0.2, "tube.top": 0.2, "tube.side": 0.7,
                  "rear.top": 0.2, "clamp.top": 0.2, "gears": 1.1},
        "bolts": [home @ Vector((side * x, y, z)) for side in (-1, 1) for x, y, z in bolts],
    }


def paint_leaf(some):
    """Four flat springs that lie on each other, with rust between them."""
    places, middles, highs = zip(*BEND)
    z = some.place[:, 2] + Z
    up = (some.place[:, 1] + Y - np.interp(z, places, middles)) / np.interp(z, places, highs)
    coat = metal(some, "#55585D", 21, rust=0.6)
    gap = lines((up + 1) * 2, 0.16) * (np.abs(up) < 0.9) * (np.abs(some.normal[:, 0]) > 0.7)
    coat.add(rgb("#1A1411"), 0.8 * gap)
    return rust_on(coat, some, 0.6 * smooth(0.42, 0.68, clouds(some.place, 0.25, 22)))


def paint_axle(some):
    """Black paint over steel, oily around the gears."""
    coat = enamel(some, "#3F4247", 23, rust=0.8)
    near = smooth(0.75, 0.25, np.abs(some.place[:, 0]))
    return coat.add(rgb("#1D1611"), 0.55 * near * smooth(0.35, 0.65, clouds(some.place, 0.22, 24)))


def paint_cover(some):
    """The round cover on the back of the gears: eight small bolts, and the plug for the oil."""
    x, y = some.place[:, 0], some.place[:, 1]
    r, back = np.hypot(x, y), some.normal[:, 2] > 0.5
    coat = oily(some, "#7E8186", 25)
    turn = (np.arctan2(y, x) / math.tau * 8) % 1 - 0.5
    bolt = np.hypot(r - 0.275, turn / 8 * math.tau * r)
    coat.add(rgb("#1A1512"), 0.7 * back * smooth(0.036, 0.028, bolt))
    coat.add(rgb("#9A9890"), 0.9 * back * smooth(0.026, 0.020, bolt))
    plug = np.hypot(x, y - 0.02)
    coat.add(rgb("#1A1512"), 0.7 * back * smooth(0.054, 0.046, plug))
    return coat.add(rgb("#8F7A4A"), 0.9 * back * smooth(0.042, 0.036, plug))


SURFACES = {"leaf": paint_leaf, "axle": paint_axle, "cover": paint_cover}
