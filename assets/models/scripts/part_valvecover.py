"""The valve cover: painted tin over the rockers, with the cap for the oil."""

import sys

sys.dont_write_bytecode = True

import numpy as np
from mathutils import Vector

import coats
from fitting import at_home, nut
from shared import box, loft, post
from textures import rgb, smooth, text, text_width

LOW, Z = 2.320, -4.0


def build():
    ring = lambda y, w, l: [Vector((x * w - 0.008, y, Z + z * l)) for x, z in ((-1, -0.95), (-0.72, -1), (0.72, -1), (1, -0.95), (1, 0.95), (0.72, 1), (-0.72, 1), (-1, 0.95))]
    shapes = [loft("cover", [ring(LOW, 0.180, 0.765), ring(LOW + 0.20, 0.180, 0.765), ring(LOW + 0.275, 0.135, 0.725)], "tin"),
              post("neck", (0, LOW + 0.27, Z - 0.40), (0, 1, 0), 0.075, 0.03, 8, "chrome"), post("cap", (0, LOW + 0.295, Z - 0.40), (0, 1, 0), 0.095, 0.05, 8, "black", end=0.085)]
    nuts = [nut((-0.008, LOW + 0.275, Z + z), (0, 1, 0), 0.034, 0.035) for z in (-0.64, -0.235, 0.30, 0.64)]
    return at_home("valvecover", {"Cover": shapes}, nuts, {"cover.start": 0.15, "cap.foot": 0.1, "neck.foot": 0.1})


def paint_tin(some):
    """Red paint, burnt darker in the middle, with the car's name pressed into the top."""
    coat = coats.enamel(some, "#A5382A", 880, 0.35)
    x, _, z = some.place.T
    top = some.normal[:, 1] > 0.9
    high = 0.10
    name = text(-(z - 0.035) + text_width("KETTU") * high / 2, x + 0.008 + high / 2, "KETTU", high, 0.018)
    coat.add(rgb("#E8E2D2"), 0.92 * top * smooth(-0.002, 0.002, name) * (np.abs(z - 0.035) < 0.19))
    return coat.add(rgb("#1B120B"), 0.5 * smooth(0.024, 0.004, some.place[:, 1]) * (np.abs(some.normal[:, 1]) < 0.7))


SURFACES = {"tin": paint_tin, "black": lambda some: coats.soft_rubber(some, "#1F2023", 881)}
