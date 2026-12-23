"""The radiator with its two hoses to the engine. `Hoses` is a mesh of its own."""

import sys

sys.dont_write_bytecode = True

import numpy as np
from mathutils import Vector

import coats
from fitting import at_home, nut, pipe
from shared import box, post
from textures import Coat, clouds, rgb, smooth

HALF, FRONT, BACK = 0.86, -6.21, -5.99
# From the radiator to the thermostat, and from the radiator to the water pump
UPPER = ((0.42, 2.37, -5.98), (0.42, 2.38, -5.74), (0.27, 2.37, -5.46), (0.03, 2.31, -5.28), (0.0, 2.304, -5.108))
# It goes over the fan belt.
LOWER = ((0.55, 1.27, -5.98), (0.58, 1.28, -5.78), (0.66, 1.45, -5.60), (0.68, 1.80, -5.38), (0.62, 1.96, -5.16), (0.595, 2.02, -4.985), (0.468, 1.905, -4.905))


def build():
    shapes = [box("core", (-HALF + 0.05, 1.33, FRONT + 0.02), (HALF - 0.05, 2.28, BACK - 0.02), "core"),
              box("tank", (-HALF, 2.27, FRONT), (HALF, 2.46, BACK), "tank", top=(0.03, 0.03)), box("tank", (-HALF, 1.17, FRONT), (HALF, 1.34, BACK), "tank", bottom=(0.03, 0.03)),
              post("filler", (-0.40, 2.45, -6.10), (0, 1, 0), 0.075, 0.045, 8, "tank"), post("cap", (-0.40, 2.49, -6.10), (0, 1, 0), 0.095, 0.045, 8, "chrome", end=0.080)]
    shapes += [box("side", (min(s * HALF, s * (HALF - 0.055)), 1.335, FRONT + 0.01), (max(s * HALF, s * (HALF - 0.055)), 2.275, BACK - 0.01), "steel") for s in (-1, 1)]
    shapes += [box("ear", (s * 0.66 - 0.09, 2.462, -6.338), (s * 0.66 + 0.09, 2.494, FRONT + 0.06), "steel") for s in (-1, 1)]
    hoses, clamps = [pipe("hose", path, 0.068, 8, "hose") for path in (UPPER, LOWER)], []
    # The clamps, each with its screw on top.
    for path in (UPPER, LOWER):
        for a, b in ((path[0], path[1]), (path[-1], path[-2])):
            a, way = Vector(a), (Vector(b) - Vector(a)).normalized()
            hoses.append(post("ring", a + way * 0.045, way, 0.088, 0.05, 8, "nut"))
            clamps.append(nut(a + way * 0.07 + Vector((0, 0.082, 0)), (0, 1, 0), 0.026, 0.03))
    nuts = [nut((s * 0.66, 2.494, -6.295), (0, 1, 0), 0.036, 0.035) for s in (-1, 1)]
    return at_home("radiator", {"Radiator": shapes, "Hoses": hoses}, {"Radiator": nuts, "Hoses": clamps}, {"core.top": 0.1, "core.bottom": 0.1, "core.left": 0.1, "core.right": 0.1, "ear.bottom": 0.2, "core": 0.8})


def paint_core(some):
    """Thin fins between flat tubes, dark with road dust and a few bent fins."""
    x, y, _ = some.place.T
    tube = np.abs(x / 0.055 - np.round(x / 0.055)) * 0.055
    fin = 0.5 + 0.5 * np.cos(y / 0.017 * np.pi * 2)
    coat = Coat(some, rgb("#4B4D4F") * (0.65 + 0.40 * fin)[:, None])
    coat.add(rgb("#8E8A80"), 0.85 * smooth(0.009, 0.005, tube))
    return coat.add(rgb("#8A7C69"), 0.45 * smooth(0.5, 0.8, clouds(some.place, 0.22, 831)))


SURFACES = {"core": paint_core, "tank": lambda some: coats.enamel(some, "#2C2E31", 832, 0.4), "hose": lambda some: coats.soft_rubber(some, "#242527", 833)}
