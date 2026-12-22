"""axle_rear: the rear axle on its two leaf springs.

Its zero point is the middle between the two rear wheels. It has two meshes, because the axle moves up and
down with the wheels, while the ends of the springs stay on the body.
"""

import sys

sys.dont_write_bytecode = True

from mathutils import Matrix, Vector

import kettu_shape as k
from coats import grey_coat
from shared import box, lathe, loft, mirrored, moved, post

_, Y, Z = k.SLOTS["axle"][0]
# The springs lie under the axle, at this place across the car.
LEAF = 1.50
# A leaf spring from front to back: z, its middle's height, half its height.
BEND = ((3.70, 0.99, 0.030), (4.02, 0.885, 0.055), (4.55, 0.865, 0.065), (5.20, 0.905, 0.045), (6.07, 1.035, 0.028))


def springs():
    """The right one: the spring, and a bracket with a bolt at each of its ends."""
    leaf = loft("leaf", [[(LEAF + a * 0.085, y + b * high, z) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
                         for z, y, high in BEND], "leaf")
    front = box("front", (LEAF - 0.12, 0.90, 3.625), (LEAF + 0.12, 1.20, 3.80), "steel", bottom=(0, 0.03))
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
                  "front.top": 0.2, "rear.top": 0.2, "clamp.top": 0.2, "gears": 1.1},
        "bolts": [home @ Vector((side * x, y, z)) for side in (-1, 1) for x, y, z in bolts],
    }


SURFACES = {"leaf": grey_coat("#55585D"), "axle": grey_coat("#6A6E75"), "cover": grey_coat("#8A8D92")}
