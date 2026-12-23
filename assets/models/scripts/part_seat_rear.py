"""The rear seat: a bench for two with a hump over the tunnel. It has the vinyl and the checked cloth of the front seats."""

import sys

sys.dont_write_bytecode = True

import numpy as np
from mathutils import Vector

import coats
from fitting import at_home, nut
from shared import box, loft
from textures import clouds, noise, rgb, smooth

HALF, HUMP = 1.63, 0.59
# The front of the backrest, from its foot to its top, as (y, z)
LOW, TOP = Vector((0, 1.40, 2.93)), Vector((0, 2.93, 3.30))


def cushion():
    rings = []
    for x, i in ((-HALF, 0.05), (-HALF + 0.09, 0.0), (-HUMP - 0.04, 0.0), (-HUMP + 0.03, 0.0), (HUMP - 0.03, 0.0), (HUMP + 0.04, 0.0), (HALF - 0.09, 0.0), (HALF, 0.05)):
        low = 1.345 if abs(x) < HUMP else 0.965
        rings.append([Vector((x, y, z)) for y, z in ((low, 3.40), (low, 2.46 + 0.10 * (low < 1)), (1.41 - i, 2.40 + i), (1.50 - i, 2.52 + i), (1.42 - i, 3.40))])
    return loft("cushion", rings, "vinyl")


def backrest():
    way = (TOP - LOW).normalized()
    out = Vector((0, way.z, -way.y))
    rings = []
    for x, i in ((-HALF, 0.06), (-HALF + 0.10, 0.0), (-0.05, 0.0), (0.0, 0.05), (0.05, 0.0), (HALF - 0.10, 0.0), (HALF, 0.06)):
        a = Vector((x, 0, 0))
        rings.append([a + LOW - out * i, a + TOP - way * (0.10 + i) - out * i, a + TOP - way * i - out * 0.11, a + Vector((0, 2.80 - i, 3.80)), a + Vector((0, 1.44, 3.50))])
    return loft("back", rings, "vinyl")


def build():
    tabs = [box("tab", (s * 1.12 - 0.09, 1.02, 2.47), (s * 1.12 + 0.09, 1.16, 2.505), "steel") for s in (-1, 1)]
    nuts = [nut((s * 1.12, 1.09, 2.47), (0, 0.25, -1), 0.042, 0.035) for s in (-1, 1)]
    return at_home("seat_r", {"Seat": [cushion(), backrest(), *tabs]}, nuts, {"cushion.start": 0.4, "cushion.end": 0.4, "back.start": 0.4, "back.end": 0.4})


def paint_vinyl(some):
    x, y, z = some.place.T
    coat = coats.leather(some, 760, "#5B3A24")
    top = some.on("cushion") * (some.normal[:, 1] > 0.8) + some.on("back") * (some.normal[:, 2] < -0.85) * (y > 0.35)
    along = np.where(some.on("cushion"), z, y)
    side = np.abs(np.abs(x) - 0.80)
    weave = 0.5 + 0.5 * np.sin(x / 0.012) * np.sin(along / 0.012)
    middle = top * smooth(0.605, 0.595, side)
    coat.add(rgb("#B79E78") * (0.80 + 0.22 * weave + 0.20 * (noise(some.place, 0.02, 762) - 0.5))[:, None], middle)
    for value, first in ((x, 0.0), (along, 0.5)):
        far = np.abs(value / 0.25 - first - np.round(value / 0.25 - first)) * 0.25
        coat.add(rgb("#6B4A2F"), 0.55 * middle * smooth(0.042, 0.038, far))
        coat.add(rgb("#C4662B"), 0.80 * middle * smooth(0.010, 0.006, far))
    coat.add(rgb("#1B100A"), 0.8 * top * smooth(0.016, 0.006, np.abs(side - 0.61)))
    coat.add(rgb("#1B100A"), 0.5 * smooth(0.012, 0.004, some.corner))
    return coat.add(rgb("#2A1B10"), 0.35 * top * smooth(0.62, 0.80, clouds(some.place, 0.4, 763)))


SURFACES = {"vinyl": paint_vinyl}
