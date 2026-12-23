"""The work lamp in the barn, the lamps under its ceiling, and the lamp in the house.

The work lamp stands in its zero point like the grey one: the post 6 studs high, each leg 1.6 studs long. Its `Head`
turns around the point `Aim` and shines to -z. The two others hang from their zero point, which is on the ceiling.
A mesh called `Glow` is for the material Neon.
"""

import sys

sys.dont_write_bytecode = True

import math

import numpy as np
from mathutils import Matrix, Vector

import coats
from shared import box, lathe, loft, moved, post
from textures import rgb, smooth

AIM = 6.3


def bent(a, b, r, sides, name, surface):
    """A straight pipe from a to b."""
    a, b = Vector(a), Vector(b)
    return post(name, a, b - a, r, (b - a).length, sides, surface)


def work_lamp():
    stand = [post("pole", (0, 0.55, 0), (0, 1, 0), 0.09, 2.7, 8, "black"), post("pole", (0, 3.1, 0), (0, 1, 0), 0.06, 2.96, 8, "bare"),
             post("collar", (0, 3.0, 0), (0, 1, 0), 0.13, 0.3, 8, "black"), post("collar", (0, 1.5, 0), (0, 1, 0), 0.13, 0.22, 8, "black")]
    for k in range(3):
        a = k * math.tau / 3
        way = Vector((math.sin(a), 0, math.cos(a)))
        stand.append(bent(way * 0.06 + Vector((0, 1.62, 0)), way * 1.5 + Vector((0, 0.07, 0)), 0.055, 6, "leg", "black"))
        stand.append(bent(way * 0.05 + Vector((0, 0.62, 0)), way * 0.88 + Vector((0, 0.72, 0)), 0.035, 5, "stay", "black"))
        stand.append(post("foot", way * 1.5 + Vector((0, 0.0, 0)), (0, 1, 0), 0.10, 0.16, 6, "black"))
    # The fork that carries the head
    stand += [box("fork", (-0.86, 6.04, -0.05), (0.86, 6.10, 0.05), "black"),
              *(box("fork", (s * 0.83 - 0.03, 6.10, -0.05), (s * 0.83 + 0.03, 6.42, 0.05), "black") for s in (-1, 1))]
    y = AIM
    ring = lambda w, h, z: [(-w, y - h, z), (w, y - h, z), (w, y + h, z), (-w, y + h, z)]
    head = [loft("head", [ring(0.7, 0.5, -0.25), ring(0.7, 0.5, -0.14), ring(0.60, 0.40, 0.04), ring(0.34, 0.26, 0.20)], "yellow"),
            *(box("fin", (x - 0.02, y - 0.24, 0.10), (x + 0.02, y + 0.24, 0.25), "yellow") for x in (-0.24, -0.08, 0.08, 0.24)),
            *(box("knob", (min(s * 0.62, s * 0.80), y - 0.08, -0.08), (max(s * 0.62, s * 0.80), y + 0.08, 0.08), "black") for s in (-1, 1)),
            *(box("guard", (-0.68, y + h - 0.018, -0.33), (0.68, y + h + 0.018, -0.295), "black") for h in (-0.24, 0.0, 0.24)),
            *(box("guard", (x - 0.018, y - 0.48, -0.30), (x + 0.018, y + 0.48, -0.265), "black") for x in (-0.42, 0.0, 0.42)),
            box("handle", (-0.3, y + 0.62, -0.05), (0.3, y + 0.70, 0.05), "black"),
            *(box("handle", (x - 0.04, y + 0.44, -0.05), (x + 0.04, y + 0.62, 0.05), "black") for x in (-0.26, 0.26))]
    glow = [box("glow", (-0.62, y - 0.42, -0.268), (0.62, y + 0.42, -0.24), "glow")]
    return stand, head, glow


def hanging(cord, wide):
    """An enamel shade on a cord, `cord` studs under the ceiling, with a bulb in it."""
    shade = lathe("shade", ((-cord + 0.42, 0.10), (-cord + 0.30, 0.16), (-cord, wide), (-cord - 0.03, wide), (-cord + 0.24, 0.10)), 14,
                  (("cap", "strip", "enamel"), ("cone", "disc", "enamel"), ("rim", "strip", "enamel"), ("under", "disc", "pale")), axis=(0, 1, 0),
                  caps=(("top", "enamel"), ("deep", "pale")))
    parts = [shade, post("cord", (0, -cord + 0.40, 0), (0, 1, 0), 0.03, cord - 0.42, 5, "black"), post("rose", (0, -0.12, 0), (0, 1, 0), 0.16, 0.12, 8, "enamel")]
    bulb = [lathe("bulb", ((-cord + 0.24, 0.08), (-cord + 0.10, 0.17), (-cord - 0.06, 0.23), (-cord - 0.22, 0.17), (-cord - 0.28, 0.06)), 10,
                  tuple((f"b{k}", "strip", "glow") for k in range(4)), axis=(0, 1, 0))]
    return parts, bulb


def build():
    stand, head, glow = work_lamp()
    barn, barn_bulb = hanging(0.95, 0.80)
    down = {"Light": ((0.0, -1.0, 0.0), (0.0, -1.0, 0.0))}
    return {
        "meshes": {"Stand": stand, "Head": head, "GlowHead": glow, "Shade": barn, "GlowBulb": barn_bulb,
                   "ShadeHouse": [moved(s, Matrix.Translation((0, -1.25, 0))) for s in barn[:1]]
                                 + [post("cord", (0, -1.80, 0), (0, 1, 0), 0.03, 1.72, 5, "black"), barn[2]],
                   "GlowHouse": [moved(s, Matrix.Translation((0, -1.25, 0))) for s in barn_bulb]},
        "models": {"work_lamp": ("Stand", "Head", "GlowHead"), "barn_lamp": ("Shade", "GlowBulb"), "house_lamp": ("ShadeHouse", "GlowHouse")},
        "points": {"work_lamp": {"Aim": ((0.0, AIM, 0.0), (0.0, 0.0, -1.0))}, "barn_lamp": down,
                   "house_lamp": {"Light": ((0.0, -2.3, 0.0), (0.0, -1.0, 0.0))}},
        "sizes": {"pole": 0.7, "stay": 0.6, "foot": 0.7, "fork": 0.7, "cord": 0.5, "knob": 0.7, "guard": 0.7, "handle": 0.7, "shade.under": 0.7},
    }


SURFACES = {
    "black": lambda some: coats.enamel(some, "#33353A", 330, 0.5),
    "bare": lambda some: coats.metal(some, "#A6A7A8", 331, rust=0.3),
    "yellow": lambda some: coats.enamel(some, "#D6A02C", 332, 0.8),
    "enamel": lambda some: coats.enamel(some, "#3F6B5C", 333, 0.6),
    "pale": lambda some: coats.enamel(some, "#EDE8DA", 334, 0.2),
}
