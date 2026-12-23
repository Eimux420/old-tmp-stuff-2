"""The stove of the house, 3 x 4 x 3 studs like the grey one, with its door to the front (-z), and its pipe.

The door is a mesh of its own and turns around `DoorHinge`, with `GlowDoor`. `GlowFire` lies behind it. Both are for the
material Neon, and the game shows them only while the stove burns. The pipe goes up to the ceiling, 10 studs above the ground.
"""

import sys

sys.dont_write_bytecode = True

import math

import numpy as np

import coats
from carve import Carved
from shared import box, lathe, post
from textures import rgb, smooth

TOP = 4.0
# The pipe ends at the ceiling. The stove stands 0.2 studs above the ground.
CEILING = 9.8


def build():
    body = Carved(box("body", (-1.36, 0.62, -1.30), (1.36, 3.76, 1.30), "iron"))
    body.cut(box("hearth", (-0.86, 1.52, -1.6), (0.86, 2.86, 0.7), "brick"))
    stove = [
        body.faces(),
        box("foot", (-1.5, 0.44, -1.5), (1.5, 0.64, 1.5), "iron", top=(0.06, 0.06)),
        box("plate", (-1.5, 3.74, -1.5), (1.5, TOP, 1.5), "top", bottom=(0.05, 0.05)),
        *(box("leg", (x - 0.16, 0, z - 0.16), (x + 0.16, 0.46, z + 0.16), "iron", bottom=(0.05, 0.05)) for x in (-1.25, 1.25) for z in (-1.25, 1.25)),
        # The drawer for the ash, and a rail to dry mittens on
        box("drawer", (-0.78, 0.86, -1.37), (0.78, 1.26, -1.28), "iron"), box("knob", (-0.22, 1.02, -1.50), (0.22, 1.10, -1.36), "brass"),
        post("rail", (-1.2, 3.42, -1.62), (1, 0, 0), 0.05, 2.4, 6, "brass"),
        *(box("arm", (x - 0.05, 3.37, -1.62), (x + 0.05, 3.47, -1.29), "iron") for x in (-1.1, 1.1)),
    ]
    rings = [lathe("ring", ((0, 0.62), (0.035, 0.60)), 14, (("side", "strip", "iron"),), at=(-0.5, TOP - 0.005, -0.55), axis=(0, 1, 0), caps=(("under", "iron"), ("ring", "rings"))),
             lathe("ring", ((0, 0.44), (0.035, 0.42)), 12, (("side", "strip", "iron"),), at=(0.75, TOP - 0.005, -0.45), axis=(0, 1, 0), caps=(("under", "iron"), ("ring", "rings")))]
    kettle = [lathe("kettle", ((0, 0.40), (0.10, 0.46), (0.42, 0.40), (0.56, 0.20)), 12, (("side", "strip", "enamel"), ("side", "strip", "enamel"), ("cone", "disc", "enamel")),
                    at=(0.75, TOP + 0.03, -0.45), axis=(0, 1, 0), caps=(("foot", "iron"), ("lid", "enamel"))),
              post("knob", (0.75, TOP + 0.58, -0.45), (0, 1, 0), 0.06, 0.12, 6, "iron"), post("spout", (0.38, TOP + 0.20, -0.45), (-1, 0.9, 0), 0.085, 0.36, 6, "enamel", 0.045),
              box("handle", (0.40, TOP + 0.86, -0.49), (1.10, TOP + 0.93, -0.41), "iron"),
              *(box("handle", (x - 0.03, TOP + 0.42, -0.48), (x + 0.03, TOP + 0.87, -0.42), "iron") for x in (0.43, 1.07))]
    pipe = [post("pipe", (0, TOP - 0.02, 0.8), (0, 1, 0), 0.35, CEILING - TOP + 0.03, 12, "pipe"),
            *(post("cuff", (0, y, 0.8), (0, 1, 0), 0.39, 0.14, 12, "pipe") for y in (TOP, 6.6)),
            post("rose", (0, CEILING - 0.10, 0.8), (0, 1, 0), 0.62, 0.10, 12, "pipe")]
    door = [box("door", (-0.98, 1.40, -1.44), (0.98, 2.98, -1.31), "door"), box("hinge", (-1.06, 1.60, -1.42), (-0.92, 1.80, -1.32), "iron"), box("hinge", (-1.06, 2.58, -1.42), (-0.92, 2.78, -1.32), "iron"),
            post("latch", (0.80, 2.19, -1.42), (0, 0, -1), 0.05, 0.14, 6, "brass"), box("latch", (0.74, 1.95, -1.60), (0.86, 2.43, -1.54), "brass")]
    fire = [box("glow", (-0.84, 1.53, 0.0), (0.84, 2.2, 0.66), "glow", top=(0.2, 0.2))]
    # Bars of light in the slots of the door. They turn with the door, and the game shows them only while it burns.
    light = [box("glow", (x - 0.052, 1.83, -1.446), (x + 0.052, 2.55, -1.43), "glow") for x in (-0.315, -0.105, 0.105, 0.315)]
    return {"meshes": {"GlowDoor": light, "Stove": stove + rings + kettle, "Pipe": pipe, "Door": door, "GlowFire": fire}, "models": {"stove": ("Stove", "Pipe", "Door", "GlowDoor", "GlowFire")},
            "points": {"stove": {"DoorHinge": ((-0.99, 2.19, -1.375), (-1.0, 0.0, 0.0)), "Fire": ((0.0, 2.1, -0.2), (0.0, 0.0, -1.0)), "Smoke": ((0.0, CEILING, 0.8), (0.0, 1.0, 0.0))}},
            "sizes": {"hearth": 0.35, "body.bottom": 0.1, "body.top": 0.1, "body.back": 0.5, "foot.bottom": 0.1, "plate.bottom": 0.15, "pipe": 0.45, "leg": 0.6, "door.back": 0.5, "door.front": 1.3, "rose": 0.5,
                      "cuff": 0.5, "rail": 0.6}}


def iron(some, base="#33363B", seed=370):
    coat = coats.oily(some, base, seed)
    return coat.add(rgb("#7A4A30"), 0.25 * smooth(0.6, 0.8, coats.clouds(some.place, 0.35, seed + 2)))


def door(some):
    """Cast iron with a frame, and a window through which the fire shines: a grid of small dark holes."""
    coat = iron(some, "#3A3D42", 372)
    x, y, z = some.place.T
    front = np.abs(some.normal[:, 2]) > 0.7
    a, b = np.abs(x) - 0.80, np.abs(y - 2.19) - 0.62
    coat.add(rgb("#8D9095"), 0.5 * front * smooth(0.03, 0.01, np.abs(np.maximum(a, b))))
    inside = (np.abs(x) < 0.52) & (np.abs(y - 2.19) < 0.38)
    slots = smooth(0.32, 0.26, np.abs((x / 0.21) % 1 - 0.5)) * (np.abs(x) < 0.42)
    return coat.add(rgb("#0D0B0B"), 0.95 * front * inside * slots)


def rings(some):
    coat = iron(some, "#26282C", 374)
    r = np.hypot(some.spot[:, 0], some.spot[:, 1])
    return coat.add(rgb("#7D8085"), 0.6 * smooth(0.02, 0.008, np.abs((r + 0.02) % 0.17 - 0.08)))


SURFACES = {
    "iron": iron, "door": door, "rings": rings,
    "top": lambda some: coats.metal(some, "#4A4C50", 375, rust=0.35),
    "pipe": lambda some: coats.metal(some, "#3B3D41", 376, rust=0.35),
    "brick": lambda some: coats.metal(some, "#5A3A2C", 377, rust=0.2, shine=0),
    "brass": lambda some: coats.metal(some, "#B9954A", 378, rust=0.1),
    "enamel": lambda some: coats.enamel(some, "#B5402E", 379, 0.3),
}
