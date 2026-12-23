"""The woodbox, 5 x 2 x 2.6 studs like the grey one, and one log of ten. The log lies along x, 2 studs long, with its
zero point in its middle. The box stands in its zero point. Ten logs lie in it at the places of `buildHouse.luau`."""

import sys

sys.dont_write_bytecode = True

import math

import numpy as np

import coats
from part_crate import boards
from shared import box, loft
from textures import rgb, smooth


def build():
    crate = [box("bottom", (-2.36, 0.09, -1.2), (2.36, 0.24, 1.2), "boards"),
             *(box("long", (-2.4, 0.05, z), (2.4, 2.0, z + 0.14), "boards") for z in (-1.3, 1.16)),
             *(box("short", (x, 0.05, -1.16), (x + 0.14, 2.0, 1.16), "boards") for x in (-2.4, 2.26)),
             *(box("post", (x, 0, z), (x + 0.2, 2.08, z + 0.18), "leg") for x in (-2.5, 2.3) for z in (-1.36, 1.18))]
    # A split log: bark on the round side, pale wood on the two flat ones
    r = 0.38
    round_ = [(math.sin(a) * r, math.cos(a) * r - 0.05) for a in (math.radians(d) for d in range(-105, 106, 35))]
    outline = [*round_, (0.0, -0.33)]
    # It lies on its bark, so that a pale split side looks up.
    a = math.radians(140)
    outline = [(z * math.cos(a) - y * math.sin(a), z * math.sin(a) + y * math.cos(a)) for z, y in outline]
    log = loft("log", [[(x, y, z) for z, y in outline] for x in (-1.0, 1.0)], "log", ends=("ends", "ends"))
    return {"meshes": {"Woodbox": crate, "Log": [log]}, "models": {"woodbox": ("Woodbox",), "log": ("Log",)},
            "sizes": {"bottom": 0.4, "post": 0.7, "long.back": 0.6, "log": 0.9}}


def log(some):
    x, y, z = some.place.T
    turn = math.radians(140)
    # The two split sides look away from the bark.
    flat = -some.normal[:, 2] * math.sin(turn) + some.normal[:, 1] * math.cos(turn) < -0.2
    bark = coats.grained(some, "#6B5644", 0, 380, 0.10)
    inside = coats.grained(some, "#D2AA72", 0, 382, 0.05)
    bark.add(rgb("#CFC8BA"), 0.3 * smooth(0.55, 0.75, coats.clouds(some.place * (0.5, 1, 1), 0.16, 384)))
    bark.add(inside.colour, flat)
    bark.add(rgb("#4A3524"), 0.5 * smooth(0.03, 0.0, some.edge) * flat)
    return bark.shade(0.6 + 0.4 * some.light)


def ends(some):
    x, y, z = some.place.T
    turn = math.radians(140)
    # The heart of the tree was where the two split sides meet.
    z, y = z * math.cos(turn) + y * math.sin(turn), -z * math.sin(turn) + y * math.cos(turn)
    r = np.hypot(z, y + 0.33)
    coat = coats.grained(some, "#DDB87F", 0, 386, 0.05)
    coat.add(rgb("#9A6E3C"), 0.45 * coats.lines(r / 0.075, 0.30))
    return coat.add(rgb("#5A4431"), 0.9 * smooth(0.045, 0.025, some.edge) * (y > -0.12))


SURFACES = {"boards": lambda some: boards(some, "#A9793F", 388, 0.62), "leg": lambda some: boards(some, "#8B6032", 389, 5.0), "log": log, "ends": ends}
