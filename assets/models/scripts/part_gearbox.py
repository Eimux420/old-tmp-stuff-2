"""The gearbox with its bell, which has room for the clutch, and the gear lever that comes out of the tunnel."""

import sys

sys.dont_write_bytecode = True

import math

import numpy as np
from mathutils import Vector

import coats
from fitting import at_home, nut, pipe
from paint_engine import alloy, oil
from shared import box, lathe, loft, post
from textures import rgb, smooth

CRANK, FRONT = 1.24, -3.122
LEVER = Vector((0, 1.45, -0.60))


def case():
    rings = []
    for z, half, low, high in ((-2.70, 0.27, 0.86, 1.46), (-2.50, 0.30, 0.80, 1.36), (-2.10, 0.30, 0.80, 1.28), (-1.66, 0.22, 0.83, 1.17)):
        cut = 0.10
        rings.append([Vector((x, y, z)) for x, y in ((-half + cut, low), (half - cut, low), (half, low + cut), (half, high - cut), (half - cut, high), (-half + cut, high), (-half, high - cut), (-half, low + cut))])
    return loft("case", rings, "case")


def build():
    # Its front is a cup, in which the clutch turns. The rear plate of the block has the holes for the bolts.
    ring = lambda z, y, r: [Vector((r * math.sin(a), y - r * math.cos(a), z)) for a in (math.tau * (k + 0.5) / 12 for k in range(12))]
    bell = loft("bell", [ring(FRONT + 0.30, 1.25, 0.33), ring(FRONT, 1.335, 0.40), ring(FRONT, 1.37, 0.56), ring(FRONT + 0.045, 1.37, 0.56), ring(FRONT + 0.10, 1.36, 0.44), ring(FRONT + 0.46, 1.17, 0.31)], "case")
    tail = post("tail", (0, 1.0, -1.70), (0, 0, 1), 0.165, 0.80, 8, "case", end=0.12)
    flange = post("flange", (0, 1.0, -0.91), (0, 0, 1), 0.14, 0.045, 10, "steel")
    foot = [box("foot", (-0.405, 0.665, -1.36), (0.405, 0.735, -1.20), "black"), box("rubber", (-0.10, 0.73, -1.33), (0.10, 0.88, -1.23), "rubber")]
    nuts = [nut((s * x, CRANK + y, FRONT + 0.045), (0, 0, 1), 0.036, 0.05) for s in (-1, 1) for x, y in ((0.468, 0.05), (0.480, 0.27), (0.360, -0.22))]
    way = Vector((0, 0.956, 0.292))
    lever = [pipe("rod", (Vector((0, 1.12, -1.12)), Vector((0, 1.22, -0.72)), LEVER, LEVER + way * 0.30, LEVER + way * 0.60), 0.022, 5, "steel"),
             lathe("knob", ((0.0, 0.028), (0.03, 0.060), (0.085, 0.062), (0.12, 0.036)), 8, (("a", "disc", "knob"), ("b", "strip", "knob"), ("c", "disc", "knob")),
                   at=LEVER + way * 0.58, axis=way, caps=(("low", "knob"), ("top", "knob")))]
    boot = loft("boot", [[Vector((x * w, y, -0.60 + z * w)) for x, z in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for y, w in ((1.325, 0.17), (1.35, 0.17), (1.40, 0.10), (1.52, 0.04))], "boot")
    return at_home("gearbox", {"Gearbox": [bell, case(), tail, flange, *foot], "Lever": lever, "Boot": [boot]}, nuts,
                   {"bell.start": 0.4, "flange.foot": 0.4, "foot": 0.4, "tail.foot": 0.4, "boot.bottom": 0.4, "nut.foot": 0.5},
                   {"Turn": (tuple(LEVER), (1.0, 0.0, 0.0))})


def paint_case(some):
    """Light metal with ribs along the case, dark from oil."""
    coat = alloy(some, "#A3A39F", 780)
    z = some.place[:, 2]
    rib = np.abs(z / 0.13 - np.round(z / 0.13)) * 0.13
    where = some.on("case") * (np.abs(some.normal[:, 2]) < 0.5)
    coat.add(rgb("#2F2B26"), 0.45 * where * smooth(0.034, 0.024, np.abs(rib - 0.045)))
    coat.add((1, 1, 1), 0.22 * where * smooth(0.012, 0.004, rib))
    oil(coat, some, 781, 0.6)
    return coat


SURFACES = {
    "case": paint_case, "black": lambda some: coats.enamel(some, "#2B2D30", 782, 0.7), "rubber": lambda some: coats.soft_rubber(some, "#232426", 783),
    "boot": lambda some: coats.soft_rubber(some, "#232326", 784), "knob": lambda some: coats.soft_rubber(some, "#1B1C1E", 785),
}
