"""pistons_1300: four pistons on their rods. The bolts hold the caps around the pins of the crankshaft."""

import sys

sys.dont_write_bytecode = True

import math

from mathutils import Vector

import engine_shape as e
from coats import grey_coat
from shared import lathe, loft, post, prism

# A rod's lower end around the pin, with two ears for the bolts: across and along the rod.
END = ((-0.130, 0.02), (-0.130, -0.045), (-0.058, -0.045), (-0.050, -0.090), (0.050, -0.090), (0.058, -0.045), (0.130, -0.045),
       (0.130, 0.02), (0.050, 0.075), (-0.050, 0.075))
EAR, DEEP = 0.088, 0.045


def one(z, side):
    """A piston on its rod, whose lower end is around the pin."""
    pin, wrist = Vector((side * e.THROW, 0, z)), Vector((0, e.WRIST, z))
    up = (wrist - pin).normalized()
    across = Vector((up.y, -up.x, 0))

    def at(a, b, deep=0.0):
        return pin + across * a + up * b + Vector((0, 0, deep))

    piston = lathe("piston", ((-0.075, 0.122), (0.09, 0.122)), 10, (("wall", "strip", "piston"),), at=wrist, axis=(0, 1, 0),
                   caps=(("foot", "hollow"), ("crown", "crown")))
    rod = loft("rod", [[at(s * wide, b, d) for s, d in ((-1, -thick), (1, -thick), (1, thick), (-1, thick))]
                       for b, wide, thick in ((0.05, 0.042, 0.026), (e.ROD - 0.02, 0.030, 0.022))], "rod")
    end = prism("end", [at(a, b, -DEEP) for a, b in END], (0, 0, 2 * DEEP), "rod")
    bolts = [at(s * EAR, -0.045) for s in (-1, 1)]
    nuts = [post("nut", p + up * 0.005, -up, 0.030, 0.040, 6, "nut") for p in bolts]
    return [piston, rod, end, *nuts], [p - up * 0.035 for p in bolts]


def build():
    made, bolts = [], []
    for z, side in zip(e.CYLINDERS, e.PINS):
        shapes, spots = one(z, side)
        made += shapes
        bolts += [e.spot("pistons", *p) for p in spots]
    return {
        "meshes": {"Pistons": e.home("pistons", made)},
        "soft": {"piston"},
        "sizes": {"nut.foot": 0.2, "rod.start": 0.1, "rod.end": 0.1, "piston.foot": 0.5, "piston.crown": 1.3},
        "bolts": bolts,
    }


GREYS = {"piston": "#C3C7CB", "crown": "#8C8F92", "hollow": "#6E7276", "rod": "#7C8187", "nut": "#C9A24A"}
SURFACES = {name: grey_coat(code) for name, code in GREYS.items()}
