"""The skid plate under the engine: thick steel, bolted under both frame rails."""

import sys

sys.dont_write_bytecode = True

import numpy as np
from mathutils import Vector

import coats
from fitting import at_home, nut
from shared import box, prism
from textures import clouds, rgb, smooth

RAIL, THICK = 0.614, 0.035
FRONT, BACK = (-5.07, -4.89), (-3.62, -3.34)


def build():
    top = RAIL
    # Its front edge is bent up, so that it slides over a stone.
    side = [(top - THICK, -5.02), (top - THICK, -3.20), (top, -3.20), (top, -5.00), (top + 0.085, -5.17), (top + 0.065, -5.20)]
    shapes = [prism("plate", [(-1.0, y, z) for y, z in side], (2.0, 0, 0), "plate")]
    nuts = []
    for s in (-1, 1):
        for a, b in (FRONT, BACK):
            shapes.append(box("ear", (min(s * 0.98, s * 1.34), top - THICK + 0.006, a), (max(s * 0.98, s * 1.34), top - 0.004, b), "plate"))
            nuts.append(nut((s * 1.22, top - THICK + 0.006, (a + b) / 2), (0, -1, 0), 0.042, 0.03))
    return at_home("skidplate", {"Plate": shapes}, nuts, {"plate": 0.7, "ear.top": 0.2})


def paint_plate(some):
    """Bare steel with pressed ribs and long scratches from stones."""
    coat = coats.metal(some, "#85898D", 990, rust=0.5, shine=0.35)
    x, _, z = some.place.T
    flat = np.abs(some.normal[:, 1]) > 0.8
    rib = np.abs(x / 0.40 - np.round(x / 0.40)) * 0.40
    coat.add(rgb("#2B2D30"), 0.45 * flat * smooth(0.012, 0.004, np.abs(rib - 0.045)) * (np.abs(z - z.mean()) < 0.72))
    return coat.add((1, 1, 1), 0.45 * flat * smooth(0.66, 0.72, clouds(some.place * (1, 1, 0.06), 0.035, 991)))


SURFACES = {"plate": paint_plate}
