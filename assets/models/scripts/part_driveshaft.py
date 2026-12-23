"""The driveshaft: the tube from the gearbox to the rear axle, with a joint and two bolts at each end."""

import sys

sys.dont_write_bytecode = True

from mathutils import Vector

import coats
from fitting import at_home, nut
from shared import box, post

A, B = Vector((0, 1.0, -0.862)), Vector((0, 1.022, 3.862))


def end(at, z):
    """A flange, a fork and the cross in it."""
    lug = lambda s, low, high: box("fork", (min(s * 0.055, s * 0.10), at.y - 0.06, min(at.z + z * low, at.z + z * high)), (max(s * 0.055, s * 0.10), at.y + 0.06, max(at.z + z * low, at.z + z * high)), "steel")
    return [post("flange", at, (0, 0, z), 0.145, 0.04, 10, "steel"), *(lug(s, 0.035, 0.21) for s in (-1, 1)),
            post("cross", at + Vector((-0.115, 0, z * 0.15)), (1, 0, 0), 0.032, 0.23, 6, "nut"),
            post("yoke", at + Vector((0, 0, z * 0.175)), (0, 0, z), 0.050, 0.145, 6, "steel", end=0.085)]


def build():
    way = (B - A).normalized()
    shapes = [post("tube", A + way * 0.30, way, 0.085, (B - A).length - 0.60, 8, "tube"), *end(A, 1), *end(B, -1)]
    nuts = [nut(at + Vector((0, s * 0.110, z * 0.04)), (0, 0, z), 0.034, 0.04) for at, z in ((A, 1), (B, -1)) for s in (-1, 1)]
    return at_home("driveshaft", {"Shaft": shapes}, nuts, {"tube": 0.6, "tube.foot": 0.2, "tube.top": 0.2, "flange.foot": 0.3})


SURFACES = {"tube": lambda some: coats.enamel(some, "#35383C", 790, 0.8)}
