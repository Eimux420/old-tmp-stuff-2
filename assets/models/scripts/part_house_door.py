"""The door of the house. Its zero point is the lower end of its hinge, and it reaches 4.4 studs to plus x."""

import sys

sys.dont_write_bytecode = True

import numpy as np

import coats
from shared import box, post
from textures import rgb, smooth

WIDE, HIGH = 4.4, 7.4


def build():
    a, b = 0.02, WIDE - 0.02
    low, top = 4.35, 6.75
    panes = ((0.72, 2.12), (2.28, 3.68))
    leaf = [
        box("lower", (a, 0.02, -0.15), (b, low, 0.15), "leaf"), box("upper", (a, top, -0.15), (b, HIGH - 0.02, 0.15), "leaf"),
        *(box("stile", (x0, low, -0.15), (x1, top, 0.15), "leaf") for x0, x1 in ((a, 0.72), (3.68, b), (2.12, 2.28))),
        *(box("bar", (x0, 5.50, -0.06), (x1, 5.62, 0.06), "leaf") for x0, x1 in panes),
        *(box("handle", (3.95, 3.45, z0), (4.13, 4.0, z1), "brass") for z0, z1 in ((-0.17, -0.14), (0.14, 0.17))),
        *(box("handle", (3.55, 3.72, z0), (4.09, 3.81, z1), "brass") for z0, z1 in ((-0.30, -0.22), (0.22, 0.30))),
        *(box("handle", (3.97, 3.70, z0), (4.07, 3.83, z1), "brass") for z0, z1 in ((-0.28, -0.16), (0.16, 0.28))),
        *(post("hinge", (0.03, y, -0.17), (0, 1, 0), 0.05, 0.5, 6, "brass") for y in (0.7, 6.0)),
    ]
    glass = [box("glass", (x0, low, -0.01), (x1, top, 0.01), "glass") for x0, x1 in panes]
    return {"meshes": {"Leaf": leaf, "Glass": glass}, "models": {"house_door": ("Leaf", "Glass")},
            "sizes": {"lower.back": 0.9, "lower.top": 0.4, "lower.bottom": 0.2, "lower.left": 0.4, "lower.right": 0.4, "handle": 1.4, "stile": 0.7, "bar": 0.7}}


def leaf(some):
    """Green paint on a door with two sunk panels, worn around the handle and scratched near the ground."""
    x, y, z = some.place.T
    coat = coats.grained(some, "#4E7462", 1, 390, 0.09)
    face = np.abs(some.normal[:, 2]) > 0.7
    for x0, x1 in ((0.55, 2.0), (2.4, 3.85)):
        far = np.maximum(np.abs(x - (x0 + x1) / 2) - (x1 - x0) / 2, np.abs(y - 1.95) - 1.35)
        coat.add(rgb("#16231D"), 0.6 * face * smooth(0.06, 0.0, np.abs(far)))
        coat.add(rgb("#B9D2C2"), 0.35 * face * smooth(0.04, 0.0, np.abs(far + 0.07)))
        coat.add(rgb("#16231D"), 0.12 * face * (far < 0))
    worn = coats.clouds(some.place * (1, 0.5, 1), 0.22, 392)
    coat.add(rgb("#A88A62"), 0.85 * face * smooth(0.60, 0.70, worn + 0.35 * smooth(0.7, 0.1, np.hypot(x - 4.0, y - 3.7)) + 0.25 * smooth(0.5, 0.0, y) - 0.12))
    coat.add(rgb("#A88A62"), 0.6 * smooth(0.03, 0.005, some.edge + 0.05 * worn))
    return coat.shade(0.4 + 0.6 * some.light)


SURFACES = {"leaf": leaf, "brass": lambda some: coats.metal(some, "#B9954A", 394, rust=0.15)}
