"""The alternator, and the fan belt around the wheels of the crankshaft, the water pump and the alternator itself.

`Belt` is a mesh of its own.
"""

import sys

sys.dont_write_bytecode = True

import math

import numpy as np
from mathutils import Vector

import coats
from fitting import at_home, nut, stick
from paint_engine import alloy
from shared import box, lathe, loft, post
from textures import rgb, smooth

X, Y, GROOVE = 0.80, 1.30, -5.009
# The wheels in the belt: across, up, radius
WHEELS = ((0.0, 1.24, 0.152), (X, Y, 0.104), (0.205, 1.66, 0.154))


def loop():
    """The belt, along the outline around the three wheels."""
    spots = sorted((x + r * math.cos(a), y + r * math.sin(a)) for x, y, r in WHEELS for a in (math.tau * k / 14 for k in range(14)))
    outline = []
    for some in (spots, spots[::-1]):
        half = []
        for p in some:
            while len(half) > 1 and (half[-1][0] - half[-2][0]) * (p[1] - half[-2][1]) - (half[-1][1] - half[-2][1]) * (p[0] - half[-2][0]) <= 0:
                half.pop()
            half.append(p)
        outline += half[:-1]
    # Where the belt is as good as straight, it is one bar.
    turn = lambda a, b, c: abs(math.remainder(math.atan2(c[1] - b[1], c[0] - b[0]) - math.atan2(b[1] - a[1], b[0] - a[0]), math.tau))
    k = 0
    while k < len(outline):
        if turn(outline[k - 1], outline[k], outline[(k + 1) % len(outline)]) < 0.15:
            del outline[k]
            k = 0
        else:
            k += 1
    # Each ring lies halfway between two bars. The last one stops just before the first.
    rings = []
    for k in range(len(outline) + 1):
        a, b, c = (Vector((*outline[(k + n) % len(outline)], 0)) for n in (-1, 0, 1))
        out = ((b - a).normalized() + (c - b).normalized()).normalized()
        out = Vector((out.y, -out.x, 0))
        b = b + (a - b).normalized() * (0.004 if k == len(outline) else 0)
        rings.append([b + out * d + Vector((0, 0, GROOVE + z)) for d, z in ((0, -0.011), (0.016, -0.011), (0.016, 0.011), (0, 0.011))])
    return loft("belt", rings, "belt")


def build():
    ahead = (0, 0, -1)
    body = lathe("body", ((0.0, 0.10), (0.035, 0.150), (0.27, 0.150), (0.30, 0.10)), 10, (("a", "disc", "alloy"), ("side", "strip", "alloy"), ("b", "disc", "alloy")), at=(X, Y, -4.62), axis=ahead, caps=(("back", "alloy"), ("front", "alloy")))
    wheel = lathe("pulley", ((0.0, 0.105), (0.018, 0.105), (0.032, 0.082), (0.050, 0.082), (0.064, 0.105), (0.080, 0.105)), 10,
                  (("rim", "strip", "black"), ("a", "disc", "black"), ("groove", "strip", "black"), ("b", "disc", "black"), ("rim", "strip", "black")), at=(X, Y, GROOVE + 0.041), axis=ahead, caps=(("back", "black"), ("front", "black")))
    shapes = [body, wheel, post("shaft", (X, Y, -4.91), ahead, 0.03, 0.07, 6, "steel"), post("nut_front", (X, Y, GROOVE - 0.038), ahead, 0.036, 0.035, 6, "steel")]
    # Two irons carry it: one under it, and one with a slot over it, for the tension of the belt.
    shapes += [box("arm", (0.428, 1.105, -4.76), (X - 0.02, 1.165, -4.70), "steel"), stick("slot", (0.40, 1.580, -4.775), (X - 0.03, 1.455, -4.775), 0.055, 0.040, ahead, "steel"), box("pad", (0.385, 1.55, -4.766), (0.45, 1.62, -4.70), "steel")]
    nuts = [nut((0.55, 1.135, -4.76), ahead, 0.036, 0.04), nut((0.60, 1.508, -4.795), ahead, 0.036, 0.04)]
    return at_home("alternator", {"Alternator": shapes, "Belt": [loop()]}, nuts, {"belt": 0.5})


def paint_body(some):
    """Light metal with slots all around, through which the copper wire shows."""
    coat = alloy(some, "#A9A9A5", 940)
    x, y, z = some.place.T
    side = np.abs(some.normal[:, 2]) < 0.5
    a = np.arctan2(y - (Y - 1.30), x)
    slot = side * smooth(0.10, 0.35, np.cos(a * 20)) * smooth(0.055, 0.045, np.abs(z - z.mean()))
    return coat.add(rgb("#5A2E1C"), 0.9 * slot)


SURFACES = {"alloy": paint_body, "black": lambda some: coats.enamel(some, "#2B2D30", 941, 0.4), "belt": lambda some: coats.soft_rubber(some, "#1C1D1F", 942)}
