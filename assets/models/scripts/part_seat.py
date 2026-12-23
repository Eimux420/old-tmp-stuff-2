"""seat_front: the driver's seat with its belt, on two rails. The passenger's one is its mirror image.

Its zero point is on the floor in its middle. The belt lies over it from the door's side.
"""

import sys

sys.dont_write_bytecode = True

import math

from mathutils import Vector

from coats import grey_coat
from shared import box, loft, mirrored, post, prism

HALF = 0.79
# The rails: across, and the ends of their feet, where the bolts are.
RAIL, FEET = 0.52, (-0.90, 0.93)
# The backrest from the side: along the lean, how far its middle is back and how high.
LEAN = math.radians(14)
UP, BACK = Vector((0, math.cos(LEAN), math.sin(LEAN))), Vector((0, -math.sin(LEAN), math.cos(LEAN)))
HINGE = Vector((0, 0.42, 0.62))


def on_back(x, up, deep):
    return HINGE + UP * up + BACK * deep + Vector((x, 0, 0))


def cushion():
    rings = []
    for z, low, high, i in ((-0.80, 0.27, 0.44, 0.06), (-0.70, 0.21, 0.55, 0.0), (0.20, 0.21, 0.50, 0.0), (0.66, 0.21, 0.46, 0.02)):
        w = HALF - i
        rings.append([(-w, low, z), (w, low, z), (w, high - 0.07, z), (w - 0.13, high, z), (-w + 0.13, high, z), (-w, high - 0.07, z)])
    return loft("cushion", rings, "vinyl")


def backrest():
    rings = []
    for up, i, front, rear in ((-0.02, 0.05, 0.15, 0.15), (0.35, 0.0, 0.20, 0.15), (1.45, 0.03, 0.17, 0.13), (1.78, 0.16, 0.09, 0.10)):
        w = HALF - i
        rings.append([on_back(-w, up, rear), on_back(-w, up, -front + 0.08), on_back(-w + 0.12, up, -front), on_back(w - 0.12, up, -front),
                      on_back(w, up, -front + 0.08), on_back(w, up, rear)])
    return loft("back", rings, "vinyl")


def strap(points, wide):
    """A flat band through points. Each has its place, the way across the band, and the way out of the cloth."""
    rings = []
    for at, across, out in points:
        a, o = Vector(across).normalized() * wide / 2, Vector(out).normalized() * 0.020
        rings.append([at - a, at + a, at + a + o, at - a + o])
    return loft("belt", rings, "belt")


def belt():
    """From the shoulder on the door's side down to the buckle, and from there across the lap back to the rail."""
    out = -BACK
    over = Vector((-0.75, -0.55, 0.0))
    shoulder = strap([(on_back(-0.50, 1.70, -0.105), over, out), (on_back(-0.36, 1.45, -0.175), over, out),
                      (on_back(0.62, 0.36, -0.205), over, out)], 0.13)
    lap = strap([(Vector((0.60, 0.515, 0.32)), (0, 0, 1), (0, 1, 0)), (Vector((-0.60, 0.515, 0.25)), (0, 0, 1), (0, 1, 0)),
                 (Vector((-0.80, 0.42, 0.25)), (0, 0.5, 1), (-1, 0.4, 0)), (Vector((-0.80, 0.12, 0.36)), (0, 0.5, 1), (-1, 0, 0))], 0.13)
    buckle = box("buckle", (0.66, 0.40, 0.20), (0.75, 0.64, 0.36), "buckle", top=(0.02, 0.02), top_side="button")
    return [shoulder, lap, buckle]


def build():
    rail = [box("rail", (RAIL - 0.055, 0.02, FEET[0] + 0.07), (RAIL + 0.055, 0.11, FEET[1] - 0.07), "steel"),
            *(box("foot", (RAIL - 0.085, 0.004, z - 0.085), (RAIL + 0.085, 0.045, z + 0.085), "steel") for z in FEET),
            *(post("nut", (RAIL, 0.04, z), (0, 1, 0), 0.055, 0.05, 6, "nut") for z in FEET)]
    frame = box("frame", (-0.66, 0.095, -0.62), (0.66, 0.23, 0.63), "frame")
    rest = loft("rest", [[on_back(s * w, up, d) for s, d in ((-1, 0.10), (-1, -front), (1, -front), (1, 0.10))]
                         for up, w, front in ((1.84, 0.36, 0.08), (1.95, 0.40, 0.13), (2.28, 0.33, 0.09))], "vinyl")
    stems = [post("stem", on_back(s * 0.20, 1.70, 0.02), UP, 0.022, 0.20, 5, "steel") for s in (-1, 1)]
    top = 0.04 + 0.05
    return {
        "meshes": {"Seat": [cushion(), backrest(), rest, *stems, frame, *rail, *map(mirrored, rail), *belt()]},
        "sizes": {"nut.foot": 0.15, "cushion.side": 1.0, "frame.top": 0.1, "frame.bottom": 0.2, "foot.bottom": 0.2, "rail.bottom": 0.2,
                  "stem.foot": 0.1, "stem.top": 0.1, "back.start": 0.2, "belt.start": 0.3, "belt.end": 0.3},
        "bolts": [(s * RAIL, top, z) for s in (-1, 1) for z in FEET],
    }


GREYS = {"vinyl": "#8A7A6C", "belt": "#3C3F44", "buckle": "#2C2E31", "button": "#A33A32", "frame": "#54585D", "steel": "#8E9398", "nut": "#C9A24A"}
SURFACES = {name: grey_coat(code) for name, code in GREYS.items()}
