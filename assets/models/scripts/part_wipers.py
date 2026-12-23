"""The two wipers, and the small nozzle of the washer between them. They rest on the lower edge of the windscreen.

Each wiper is a mesh of its own and turns around its point, `Left` or `Right`, which looks out of the glass.
"""

import sys

sys.dont_write_bytecode = True

from mathutils import Vector

import coats
from fitting import at_home, nut, stick
from shared import box, post

# The outside of the glass: a place on it, the way up, and the way out
FOOT, UP = Vector((0, 3.285, -1.880)), Vector((0, 0.856, 0.517))
OUT = Vector((0, 0.517, -0.856))
PIVOTS = {"Left": -1.62, "Right": 0.08}
LONG = 1.30


def on_glass(x, up, out):
    return FOOT + Vector((x, 0, 0)) + UP * up + OUT * out


def wiper(x):
    foot = Vector((x, 3.225, -2.115))
    top = foot + Vector((0, 0.075, -0.02))
    tip = on_glass(x + LONG, 0.20, 0.093)
    return [post("hub", foot + Vector((0, 0.02, 0)), (0, 1, 0), 0.055, 0.075, 8, "black"),
            stick("arm", top, on_glass(x + 0.30, 0.10, 0.12), 0.055, 0.026, OUT, "black"), stick("arm", on_glass(x + 0.27, 0.095, 0.130), tip, 0.043, 0.020, OUT, "black", (0.028, 0.032)),
            stick("frame", on_glass(x + 0.50, 0.135, 0.062), on_glass(x + 2.02, 0.255, 0.062), 0.030, 0.024, OUT, "black"),
            stick("rubber", on_glass(x + 0.42, 0.130, 0.028), on_glass(x + 2.10, 0.260, 0.028), 0.014, 0.034, OUT, "rubber")]


def build():
    base, nuts = [], []
    for x in PIVOTS.values():
        base.append(box("plate", (x - 0.13, 3.186, -2.205), (x + 0.13, 3.232, -2.055), "black"))
        nuts.append(nut((x - 0.085, 3.232, -2.13), (0, 1, 0), 0.032, 0.03))
    base += [box("nozzle", (-0.80, 3.186, -2.17), (-0.72, 3.25, -2.09), "black", top=(0.015, 0.015))]
    points = {name: ((x, 3.32, -2.12), tuple(OUT)) for name, x in PIVOTS.items()}
    return at_home("wipers", {"Base": base, "WiperLeft": wiper(PIVOTS["Left"]), "WiperRight": wiper(PIVOTS["Right"])}, nuts, {"plate.bottom": 0.2}, points)


SURFACES = {"black": lambda some: coats.enamel(some, "#2B2D30", 730, 0.35), "rubber": lambda some: coats.soft_rubber(some, "#1E1F21", 731)}
