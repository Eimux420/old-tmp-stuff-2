"""The two headlights in their square rims, and the two amber lamps under them.

`Lens` is the glass of both headlights, and each amber lamp is a mesh of its own, so that the game can light them. The
points `Left` and `Right` look ahead from the middle of each lens.
"""

import sys

sys.dont_write_bytecode = True

import numpy as np

import coats
from fitting import at_home, nut
from shared import box, lathe, post
from textures import Coat, clouds, rgb, smooth

X, Y, RIM, FACE = 1.98, 2.17, 0.415, -6.79


def build():
    shapes, lens, amber, nuts = [], [], {}, []
    for name, s in (("Left", -1), ("Right", 1)):
        x = s * X
        shapes.append(box("rim", (x - RIM, Y - RIM, FACE), (x + RIM, Y + RIM, -6.675), "rim", top=(0.0, 0.0)))
        shapes.append(lathe("ring", ((0.0, 0.375), (0.050, 0.365), (0.060, 0.330), (0.020, 0.325)), 12, (("out", "strip", "chrome"), ("lip", "disc", "chrome"), ("in", "strip", "chrome")),
                            at=(x, Y, FACE + 0.005), axis=(0, 0, -1), caps=(("foot", "chrome"), ("deep", "chrome"))))
        shapes.append(post("pot", (x, Y, -6.68), (0, 0, 1), 0.31, 0.20, 8, "steel", end=0.17))
        lens.append(lathe("lens", ((0.0, 0.320), (0.045, 0.300), (0.075, 0.170), (0.083, 0.02)), 12, (("a", "disc", "lens"), ("a", "disc", "lens"), ("a", "disc", "lens")),
                          at=(x, Y, FACE - 0.032), axis=(0, 0, -1), caps=(("back", "lens"), ("a", "lens"))))
        nuts += [nut((x + a * 0.345, Y + b * 0.345, FACE), (0, 0, -1), 0.032, 0.025) for a, b in ((-1, 1), (1, -1))]
        low, high = sorted((s * 1.62, s * 2.34))
        shapes.append(box("base", (low, 1.45, -6.765), (high, 1.65, -6.742), "black"))
        amber[f"Amber{name}"] = [box("amber", (low + 0.02, 1.47, -6.82), (high - 0.02, 1.63, -6.762), "amber")]
    return at_home("headlights", {"Lamps": shapes, "Lens": lens, **amber}, nuts,
                   {"pot": 0.3, "rim.back": 0.1, "rim": 0.7, "ring.foot": 0.1, "ring.deep": 0.1, "lens.back": 0.1, "lens": 1.3, "base": 0.3, "amber.front": 0.2, "amber": 0.9},
                   {"Left": ((-X, Y, FACE - 0.09), (0.0, 0.0, -1.0)), "Right": ((X, Y, FACE - 0.09), (0.0, 0.0, -1.0))})


def paint_lens(some):
    """Thick glass with upright ribs, a bright reflector behind it and the bulb in its middle."""
    x, y = some.spot.T
    r = np.hypot(x, y)
    rib = 0.5 + 0.5 * np.cos(x / 0.052 * np.pi * 2)
    sky = smooth(0.25, -0.25, y)
    coat = Coat(some, rgb("#AEB9C0") * (0.72 + 0.22 * sky + 0.20 * rib)[:, None])
    coat.add(rgb("#F6F8F6"), 0.65 * smooth(0.17, 0.02, r))
    coat.add(rgb("#59636A"), 0.55 * smooth(0.012, 0.004, np.abs(np.abs(y) - 0.13)) * (r < 0.30))
    coat.add(rgb("#59636A"), 0.75 * smooth(0.285, 0.325, r))
    coat.add(rgb("#FFFFFF"), 0.75 * smooth(0.055, 0.02, np.hypot((x + 0.12) * 0.6, y + 0.17)))
    return coat.add(rgb("#8A7C69"), 0.25 * smooth(0.5, 0.85, clouds(some.place, 0.2, 712)))


def paint_glass(code, seed):
    """The ribbed plastic of a small lamp, dark in its grooves and bright where the light catches it."""
    def paint(some):
        x, y = some.place[:, 0], some.place[:, 1]
        coat = Coat(some, rgb(code) * (0.80 + 0.28 * (0.5 + 0.5 * np.cos(y / 0.028 * np.pi * 2)) + 0.10 * np.cos(x / 0.05 * np.pi * 2))[:, None])
        coat.add((1, 1, 1), 0.30 * smooth(0.020, 0.004, some.edge))
        return coat.add(rgb("#8A7C69"), 0.28 * smooth(0.55, 0.85, clouds(some.place, 0.16, seed))).shade(0.6 + 0.4 * some.light)
    return paint


SURFACES = {
    "lens": paint_lens, "amber": paint_glass("#E08A1E", 713), "rim": lambda some: coats.enamel(some, "#2A2C2F", 710, 0.3), "black": lambda some: coats.enamel(some, "#26282B", 711, 0.3),
}
