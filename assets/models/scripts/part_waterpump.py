"""The water pump on the front of the engine, with its pulley and the fan. `Fan` turns around the point `Turn`."""

import sys

sys.dont_write_bytecode = True

import math

from mathutils import Vector

import coats
from fitting import at_home, nut, pipe
from paint_engine import alloy
from shared import lathe, loft, post, prism

AT, FACE = Vector((0.205, 1.66, 0)), -4.806


def blade(k):
    a = math.tau * k / 5
    out, side = Vector((math.cos(a), math.sin(a), 0)), Vector((-math.sin(a), math.cos(a), 0))
    ring = lambda r, w, t: [AT + Vector((0, 0, -5.235)) + out * r + side * (s * w) + Vector((0, 0, s * t + d * 0.008)) for s, d in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    return loft("blade", [ring(0.06, 0.045, 0.02), ring(0.20, 0.085, 0.045), ring(0.40, 0.105, 0.045)], "blade")


def build():
    spot = lambda x, y, z: AT + Vector((x, y, z))
    # The foot reaches out from behind the pulley, past the cover of the chain.
    outline = ((0.064, 1.80), (0.064, 1.885), (0.255, 1.890), (0.350, 1.80), (0.425, 1.70), (0.425, 1.58), (0.385, 1.46), (0.350, 1.435), (0.172, 1.435), (0.155, 1.52), (0.088, 1.66))
    foot = prism("plate", [(x, y, FACE) for x, y in outline], (0, 0, -0.04), "alloy")
    plate = lathe("body", ((0.03, 0.115), (0.135, 0.085)), 10, (("side", "strip", "alloy"),), at=spot(0, 0, FACE), axis=(0, 0, -1), caps=(("foot", "alloy"), ("front", "alloy")))
    neck = pipe("neck", (spot(0.04, 0.04, FACE - 0.099), spot(0.12, 0.11, FACE - 0.099), spot(0.232, 0.214, FACE - 0.099)), 0.050, 8, "alloy")
    fan = [lathe("pulley", ((0.0, 0.155), (0.022, 0.155), (0.036, 0.125), (0.056, 0.125), (0.070, 0.155), (0.092, 0.155)), 12,
                 (("rim", "strip", "black"), ("a", "disc", "black"), ("groove", "strip", "black"), ("b", "disc", "black"), ("rim", "strip", "black")),
                 at=spot(0, 0, -4.963), axis=(0, 0, -1), caps=(("back", "black"), ("front", "black"))),
           post("hub", spot(0, 0, -5.050), (0, 0, -1), 0.075, 0.220, 8, "steel"), *(blade(k) for k in range(5)), post("shaft", spot(0, 0, -4.93), (0, 0, -1), 0.035, 0.05, 6, "steel")]
    nuts = [nut((x, y, FACE - 0.04), (0, 0, -1), 0.028, 0.035) for x, y in ((0.110, 1.840), (0.215, 1.840), (0.385, 1.640), (0.335, 1.488))]
    return at_home("waterpump", {"Pump": [foot, plate, neck], "Fan": fan}, nuts, {"body.foot": 0.1, "plate.back": 0.2, "shaft": 0.2}, {"Turn": (tuple(spot(0, 0, -5.2)), (0.0, 0.0, -1.0))})


SURFACES = {"alloy": lambda some: alloy(some, "#9E9E99", 870), "black": lambda some: coats.enamel(some, "#2B2D30", 871, 0.4), "blade": lambda some: coats.enamel(some, "#D9A62E", 872, 0.4)}
