"""The door of the shop. Its zero point is the lower end of its hinge, and it reaches 4.8 studs to minus x.

The grey leaf has its hinge in the middle of its height. So this zero point lies 3.7 studs under that hinge.
"""

import sys

sys.dont_write_bytecode = True

import numpy as np

import coats
from shared import box, mirrored, post
from textures import rgb, smooth

WIDE, HIGH = 4.8, 7.4


def build():
    a, b = 0.02, WIDE - 0.02
    low, top = 2.9, 6.7
    leaf = [
        box("lower", (a, 0.02, -0.15), (b, low, 0.15), "leaf"), box("upper", (a, top, -0.15), (b, HIGH - 0.02, 0.15), "leaf"),
        *(box("stile", (x0, low, -0.15), (x1, top, 0.15), "leaf") for x0, x1 in ((a, 0.75), (4.05, b))),
        box("bar", (0.75, 5.35, -0.07), (4.05, 5.49, 0.07), "leaf"),
        *(box("plate", (0.35, 0.10, z0), (4.45, 0.75, z1), "brass") for z0, z1 in ((-0.175, -0.15), (0.15, 0.175))),
        # A long handle to pull and to push, on both sides
        *(post("handle", (4.42, 3.3, z), (0, 1, 0), 0.06, 1.3, 6, "brass") for z in (-0.32, 0.32)),
        *(box("foot", (4.33, y, z0 * 1.12), (4.51, y + 0.1, z1 * 1.12), "brass") for y in (3.4, 4.4) for z0, z1 in ((-0.32, -0.15), (0.15, 0.32))),
        *(post("hinge", (0.03, y, -0.17), (0, 1, 0), 0.05, 0.5, 6, "brass") for y in (0.7, 6.0)),
    ]
    glass = [box("glass", (0.75, low, -0.01), (4.05, top, 0.01), "glass")]
    return {"meshes": {"Leaf": [mirrored(s) for s in leaf], "Glass": [mirrored(s) for s in glass]}, "models": {"shop_door": ("Leaf", "Glass")},
            "sizes": {"lower.top": 0.3, "lower.bottom": 0.2, "lower.left": 0.4, "lower.right": 0.4, "lower.back": 0.9, "plate": 0.4, "foot": 0.6, "stile": 0.7, "bar": 0.7, "hinge": 0.6}}


def leaf(some):
    """The blue of the shop front, with one sunk panel, worn around the handle and scratched near the ground."""
    x, y = -some.place[:, 0], some.place[:, 1]
    coat = coats.grained(some, "#3B5C72", 1, 660, 0.09)
    face = np.abs(some.normal[:, 2]) > 0.7
    far = np.maximum(np.abs(x - 2.4) - 1.65, np.abs(y - 1.85) - 0.75)
    coat.add(rgb("#0F1A24"), 0.6 * face * smooth(0.06, 0.0, np.abs(far)))
    coat.add(rgb("#AFC8DA"), 0.30 * face * smooth(0.04, 0.0, np.abs(far + 0.07)))
    worn = coats.clouds(some.place * (1, 0.5, 1), 0.22, 661)
    coat.add(rgb("#A08F78"), 0.8 * face * smooth(0.62, 0.72, worn + 0.32 * smooth(0.6, 0.1, np.abs(x - 4.4) + 0.4 * np.abs(y - 3.9)) + 0.2 * smooth(0.5, 0.0, y) - 0.12))
    coat.add(rgb("#A08F78"), 0.6 * smooth(0.03, 0.005, some.edge + 0.05 * worn))
    return coat.shade(0.4 + 0.6 * some.light)


SURFACES = {"leaf": leaf, "brass": lambda some: coats.metal(some, "#B9954A", 662, rust=0.12)}
