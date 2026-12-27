"""The kitchen dresser: doors and drawers below, open shelves above, 4.2 x 6.6 x 1.5 studs. It stands on the floor in its middle, and
its back is at z 0.75.

On its shelves stand plates, three tins, and four mugs in the colours of the four beds.
"""

import sys

sys.dont_write_bytecode = True

import math

import numpy as np

from carve import Carved
from home_paint import BLUE, CREAM, CREW, china, field, painted, pine
from shared import box, lathe, prism
from shop_paint import written
from textures import Coat, clouds, rgb, smooth

# The shelf with the mugs and the one with the plates: from y to y
LOW, HIGH = (2.84, 4.30), (4.42, 6.08)
TINS = (("COFFEE", 1.52, 0.86, "#8E342C"), ("SUGAR", 0.99, 0.70, "#3F5E77"), ("FLOUR", 0.50, 0.58, "#B0843E"))
MUGS = (-0.12, -0.58, -1.04, -1.50)
PLATES = (1.24, 0.0, -1.24)


def build():
    case = Carved(box("case", (-2.0, 2.66, -0.12), (2.0, 6.36, 0.75), "case")).cut(*(box("shelf", (-1.84, a, -1), (1.84, b, 0.62), "shelf") for a, b in (LOW, HIGH))).faces(mirror=False)
    things = []
    for word, x, high, _ in TINS:
        name = word.lower()
        things.append(box(name, (x - 0.22, LOW[0] + 0.004, -0.02), (x + 0.22, LOW[0] + high, 0.42), "tin", top=(0.02, 0.02)))
    for k, x in enumerate(MUGS):
        y, z = LOW[0] + 0.004, 0.13
        things.append(lathe(f"mug{k}", ((0, 0.135), (0.32, 0.165)), 6, (("side", "strip", f"mug{k}"),), at=(x, y, z), axis=(0, 1, 0),
                            caps=(("foot", f"mug{k}"), ("in", "coffee"))))
        things.append(prism(f"ear{k}", [(x - 0.13, y + 0.05, z - 0.03), (x - 0.13, y + 0.29, z - 0.03), (x - 0.29, y + 0.19, z - 0.03)], (0, 0, 0.05),
                            f"mug{k}"))
    # One plate leans before the others, which are painted on the back.
    lean = math.radians(12)
    things.append(lathe("plate", ((0, 0.62), (0.07, 0.36)), 8, (("face", "disc", "plate"),), at=(-0.62, HIGH[0] + 0.62, 0.30),
                        axis=(0, math.sin(lean), math.cos(lean)), caps=(("face", "plate"), ("back", "plate"))))
    return {"meshes": {"Home": [box("chest", (-2.04, 0, -0.68), (2.04, 2.52, 0.75), "case"),
                                box("doors", (-1.93, 0.30, -0.73), (1.93, 2.44, -0.68), "doors"),
                                box("counter", (-2.1, 2.52, -0.75), (2.1, 2.67, 0.75), "counter"), case,
                                box("crown", (-2.1, 6.36, -0.26), (2.1, 6.6, 0.75), "crown", bottom=(0.09, 0.0)), *things]}, "models": {"dresser": ("Home",)},
            "sizes": {"chest.front": 0.25, "chest.back": 0.03, "chest.top": 0.02, "chest.bottom": 0.03, "chest.right": 0.02, "chest": 0.8,
                      "case.z-": 0.5, "case.y": 0.03, "case.z+": 0.03, "case.x": 0.55, "doors.back": 0.02, "doors": 1.0, "counter.back": 0.03,
                      "counter.bottom": 0.03, "counter": 0.8,
                      "crown.back": 0.03, "crown.top": 0.25, "crown.bottom": 0.1, "shelf.x": 0.5, "shelf.y-": 0.3, "shelf.y+": 0.6, "shelf.z": 1.0,
                      "coffee.front": 2.2, "sugar.front": 2.2, "flour.front": 2.2, "coffee": 0.3, "sugar": 0.3, "flour": 0.3,
                      **{f"mug{k}.foot": 0.1 for k in range(4)}, "mug": 0.9, "ear": 0.7, "plate.back": 0.05, "plate": 1.0}}


def flower(coat, x, y, size, look, colour, turned=0.0):
    """A tulip as they were painted on farm furniture: a flower on a bent stem, with two leaves."""
    a, b = x / size, y / size
    a = a - 0.16 * np.sin(b * 2.2) * turned
    # Each leaf is long and narrow, and leans out from the foot of the stem.
    c, d = (np.abs(a) - 0.21) * 0.85 - (b + 0.42) * 0.52, (np.abs(a) - 0.21) * 0.52 + (b + 0.42) * 0.85
    coat.add(rgb("#3F5A3C"), look * smooth(0.12, -0.12, np.hypot(c / 0.085, d / 0.42) - 1)).add(rgb("#3F5A3C"),
                                                                                                look * smooth(0.06, 0.03, np.abs(a)) * (b < 0.25) * (b > -0.85))
    cup = np.hypot(a / 0.34, (b - 0.36) / 0.36) - 1
    coat.add(rgb(colour), look * smooth(0.08, -0.08, cup))
    return coat.add(rgb("#F1E4C4"), 0.75 * look * smooth(0.10, 0.03, np.abs(np.hypot(a / 0.17, (b - 0.33) / 0.26) - 1)) * (cup < 0))


def doors(some):
    """Two drawers over two doors. A bunch of flowers is painted on each door."""
    x, y, _ = some.place.T
    coat = painted(some, BLUE, 1020, worn=0.9)
    look = some.normal[:, 2] < -0.7
    side = np.abs(x) - 0.965
    door, drawer = np.maximum(np.abs(side) - 0.955, np.abs(y - 1.07) - 0.75), np.maximum(np.abs(side) - 0.955, np.abs(y - 2.135) - 0.275)
    coat.add(rgb("#16222B"), 0.85 * look * smooth(0.034, 0.012, np.minimum(np.abs(door), np.abs(drawer))))
    inner = door + 0.20
    coat.add(rgb(CREAM) * (0.93 + 0.1 * clouds(some.place, 0.3, 1022))[:, None], 0.92 * look * smooth(0.012, -0.012, inner))
    field(coat, np.where(look, inner, 9.0), 0.9, 0.032)
    field(coat, np.where(look, drawer + 0.09, 9.0), 0.7, 0.026)
    for a, b, size, colour, bent in ((0, -0.02, 0.50, CREW[0], 0.0), (-0.36, -0.14, 0.38, CREW[3], -1.0), (0.36, -0.14, 0.38, CREW[3], 1.0)):
        flower(coat, side - a, y - 1.08 - b, size, look * (inner < 0), colour, bent)
    for kx, ky in ((0.16, 1.32), (0.965, 2.135)):
        far = np.hypot(np.abs(x) - kx, y - ky)
        coat.add(rgb("#16222B"), 0.6 * look * smooth(0.12, 0.06, np.hypot(np.abs(x) - kx, y - ky + 0.03)))
        coat.add(rgb("#C6A052"), look * smooth(0.075, 0.063, far)).add(rgb("#F6E3A8"),
                                                                       0.9 * look * smooth(0.034, 0.012, np.hypot(np.abs(x) - kx + 0.02, y - ky - 0.02)))
    return coat


def ware(coat, r, turn, look, blue="#3F6684"):
    """A plate from its front: cream, a blue edge, and a wreath of small leaves. `r` is 1 at its edge."""
    base = rgb("#EFEAD9") * (0.92 + 0.08 * smooth(1.0, 0.2, r))[:, None]
    coat.add(base, look * smooth(1.01, 0.98, r))
    coat.add(rgb("#8F8A7A"), 0.50 * look * smooth(0.05, 0.0, np.abs(r - 0.60)))
    coat.add(rgb(blue), 0.9 * look * smooth(0.050, 0.030, np.abs(r - 0.93)))
    return coat.add(rgb(blue), 0.8 * look * smooth(0.10, 0.04, np.abs(r - 0.77 - 0.05 * np.sin(8 * turn))) * (np.cos(16 * turn) > -0.2))


def shelf(some):
    """The inside is cream. Three big plates and some small ones stand at its back."""
    x, y, z = some.place.T
    coat = painted(some, "#DCCB9F", 1024, worn=0.25, dirt=0.8)
    back = (some.normal[:, 2] < -0.7)
    board = np.abs((x + 1.84) / 0.46 % 1.0 - 0.5)
    coat.add(rgb("#4E3E2A"), 0.45 * back * smooth(0.465, 0.488, board))
    for k, at in enumerate(PLATES):
        a, b = x - at, y - HIGH[0] - 0.60
        coat.add(rgb("#2E2416"), 0.50 * back * smooth(0.70, 0.50, np.hypot(a + 0.05, b + 0.05)))
        ware(coat, np.hypot(a, b) / 0.585, np.arctan2(b, a), back)
    for at in (-0.35, -0.98, -1.55):
        a, b = x - at, y - LOW[0] - 0.80
        coat.add(rgb("#2E2416"), 0.45 * back * smooth(0.36, 0.24, np.hypot(a + 0.03, b + 0.03)))
        ware(coat, np.hypot(a, b) / 0.285, np.arctan2(b, a), back, "#8E342C")
    return coat


def plate(some):
    x, y = some.spot[:, 0], some.spot[:, 1]
    coat = china(some)
    return ware(coat, np.hypot(x, y) / 0.62, np.arctan2(y, x), np.ones(some.count)).shade(0.75 + 0.25 * some.light)


def tin(some):
    """A tin for each thing, with its word on a cream label."""
    x, y, _ = some.place.T
    coat = Coat(some, np.ones((some.count, 3)) * rgb("#888888"))
    for word, at, high, colour in TINS:
        here = np.abs(x - at) < 0.24
        coat.add(rgb(colour) * (0.85 + 0.25 * clouds(some.place, 0.25, 1026))[:, None], here)
        look = here * (some.normal[:, 2] < -0.7)
        a, b = -(x - at), y - LOW[0] - high * 0.46
        coat.add(rgb("#EFE4C6"), look * smooth(0.008, -0.008, np.maximum(np.abs(a) - 0.195, np.abs(b) - 0.085)))
        written(coat, np.where(look, a, 99.0), b, word, 0.085, 0.017, "#2E2620", soft=0.005)
        coat.add(rgb("#EFE4C6"), 0.8 * look * smooth(0.016, 0.008, np.abs(y - LOW[0] - high * 0.86)))
    coat.add(rgb("#F6E9CC"), 0.5 * smooth(0.02, 0.0, some.edge)).add(rgb("#5A3A20"),
                                                                     0.6 * smooth(0.035, 0.02, some.edge + 0.05 * clouds(some.place, 0.1, 1028)))
    return coat.shade(0.5 + 0.5 * some.light)


def crown(some):
    """A wavy line and small hearts, painted by hand."""
    x, y, _ = some.place.T
    coat = painted(some, BLUE, 1030, worn=0.9)
    look = some.normal[:, 2] < -0.5
    coat.add(rgb(CREAM), 0.85 * look * smooth(0.022, 0.010, np.abs(y - 6.48 - 0.045 * np.sin(x * 11.4))))
    dot = np.hypot((x / 0.551 + 0.5) % 1.0 * 0.551 - 0.2755, y - 6.48)
    return coat.add(rgb(CREW[0]), 0.9 * look * smooth(0.045, 0.030, dot))


SURFACES = {
    "case": lambda some: painted(some, BLUE, 1032), "doors": doors, "counter": lambda some: pine(some, "#A9773F", 1034, worn=1.3), "shelf": shelf,
    "crown": crown, "tin": tin, "plate": plate,
    "coffee": lambda some: Coat(some, rgb("#5C5348") * np.ones((some.count, 1))),
    **{f"mug{k}": (lambda some, k=k: china(some, CREW[k], 1036 + k)) for k in range(4)},
}
