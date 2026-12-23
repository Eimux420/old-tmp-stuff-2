"""The handbrake on the tunnel between the front seats. `Lever` turns around the point `Turn`, up and back."""

import sys

sys.dont_write_bytecode = True

from mathutils import Vector

import coats
from fitting import at_home, nut, stick
from shared import box, loft, post

FLOOR, TURN = 1.327, Vector((0, 1.44, 1.10))


def build():
    base = [box("plate", (-0.17, FLOOR, 0.36), (0.17, FLOOR + 0.03, 1.24), "steel"),
            loft("boot", [[Vector((s * w, y, z)) for s, z in ((-1, a), (1, a), (1, b), (-1, b))] for y, w, a, b in ((FLOOR + 0.02, 0.10, 0.52, 1.16), (FLOOR + 0.13, 0.065, 0.60, 1.10))], "boot")]
    nuts = [nut((x, FLOOR + 0.03, z), (0, 1, 0), 0.036, 0.03) for x, z in ((-0.12, 0.43), (0.12, 0.43), (0.12, 1.19))]
    way = Vector((0, 0.30, -0.954)).normalized()
    a = TURN + way * 0.10
    lever = [stick("arm", a, TURN + way * 0.62, 0.050, 0.075, (0, 1, 0), "steel"), post("grip", TURN + way * 0.55, way, 0.062, 0.44, 8, "grip", end=0.055),
             post("button", TURN + way * 0.98, way, 0.026, 0.055, 6, "chrome")]
    return at_home("handbrake", {"Base": base, "Lever": lever}, nuts, {"plate.bottom": 0.2, "grip.foot": 0.3}, {"Turn": (tuple(TURN), (1.0, 0.0, 0.0))})


SURFACES = {"boot": lambda some: coats.soft_rubber(some, "#232326", 770), "grip": lambda some: coats.soft_rubber(some, "#1F2023", 771)}
