"""What else stands in the shop: the lamps, the table for coffee, a rail with warm jackets, the shelves in the windows, and a mat.

Each stands on the floor in its middle. The lamp hangs from its zero point, which is on the ceiling, 14.6 studs above the ground.
"""

import sys

sys.dont_write_bytecode = True

import math

import numpy as np
from mathutils import Matrix

import coats
from part_lamps import hanging
from shared import box, lathe, loft, moved, post
from shop_paint import CREAM, RED
from textures import Coat, clouds, rgb, smooth

JACKETS = ("#8E342C", "#34547C", "#566E46", "#B0843E")


def chair():
    legs = [box("leg", (x - 0.06, 0, z - 0.06), (x + 0.06, 1.5, z + 0.06), "wood") for x in (-0.58, 0.58) for z in (-0.58, 0.58)]
    back = [box("stay", (x - 0.06, 1.64, 0.52), (x + 0.06, 3.3, 0.64), "wood") for x in (-0.58, 0.58)]
    return [*legs, *back, box("seat", (-0.72, 1.5, -0.72), (0.72, 1.64, 0.72), "seat"), box("rail", (-0.67, 2.75, 0.46), (0.67, 3.2, 0.60), "wood")]


def table():
    shapes = [lathe("table", ((2.46, 1.55), (2.60, 1.55)), 14, (("rim", "strip", "cloth"),), axis=(0, 1, 0), caps=(("under", "wood"), ("cloth", "cloth"))),
              post("pole", (0, 0.12, 0), (0, 1, 0), 0.12, 2.36, 6, "iron"), post("base", (0, 0, 0), (0, 1, 0), 0.85, 0.14, 10, "iron", end=0.6)]
    for turn, away in ((90, 1.9), (-78, 2.05)):
        shapes += [moved(s, Matrix.Rotation(math.radians(turn), 4, "Y") @ Matrix.Translation((0, 0, away))) for s in chair()]
    return shapes


def jacket(number):
    """A warm jacket on a hanger, as wide as a player's shoulders, in the plane of x."""
    ring = lambda y, w, d: [(-w, y, -d * 0.5), (-w * 0.5, y, -d), (w * 0.5, y, -d), (w, y, -d * 0.5), (w, y, d * 0.5), (w * 0.5, y, d), (-w * 0.5, y, d), (-w, y, d * 0.5)]
    name = f"jacket{number}"
    shapes = [loft(name, [ring(2.15, 0.80, 0.30), ring(3.3, 0.76, 0.28), ring(4.35, 0.78, 0.24), ring(4.62, 0.32, 0.17)], name)]
    for s in (-1, 1):
        at = lambda x, y, r: [(s * x - r, y, -r), (s * x + r, y, -r), (s * x + r, y, r), (s * x - r, y, r)]
        shapes.append(loft(f"{name}sleeve", [at(1.02, 2.35, 0.16), at(0.92, 3.4, 0.19), at(0.74, 4.36, 0.17)], name))
    return shapes


def rail():
    shapes = [post("pole", (-2.9, 5.0, 0), (1, 0, 0), 0.06, 5.8, 6, "iron")]
    for s in (-1, 1):
        shapes += [post("pole", (s * 2.8, 0.16, 0), (0, 1, 0), 0.06, 4.86, 6, "iron"), box("foot", (s * 2.8 - 0.08, 0, -0.9), (s * 2.8 + 0.08, 0.16, 0.9), "iron")]
    for k in range(4):
        there = Matrix.Translation((-1.95 + 1.3 * k, 0, 0)) @ Matrix.Rotation(math.radians(82 + 7 * (k % 3)), 4, "Y")
        shapes += [moved(s, there) for s in jacket(k)]
        shapes.append(box("hook", (-1.98 + 1.3 * k, 4.6, -0.03), (-1.92 + 1.3 * k, 5.10, 0.03), "iron"))
    return shapes


def window():
    """The low shelf inside a shop window. The room's wall is at z -0.7."""
    shapes = [box("show", (-4.6, 0, -0.68), (4.6, 2.62, 0.7), "front"), box("sill", (-4.7, 2.62, -0.68), (4.7, 2.76, 0.8), "seat")]
    return shapes


def lantern(x, y, z):
    """A storm lantern."""
    at = (x, y, z)
    return [lathe("lantern", ((0, 0.34), (0.22, 0.34), (0.30, 0.20), (0.92, 0.20), (1.02, 0.30), (1.22, 0.10)), 8,
                  (("tank", "strip", "red"), ("neck", "strip", "red"), ("flame", "strip", "flame"), ("hood", "strip", "red"), ("hood2", "strip", "red")), at=at, axis=(0, 1, 0), caps=(("under", "red"), ("top", "red"))),
            *(box("wire", (x + s * 0.36 - 0.025, y + 0.1, z - 0.025), (x + s * 0.36 + 0.025, y + 1.2, z + 0.025), "iron") for s in (-1, 1)),
            box("wire2", (x - 0.385, y + 1.2, z - 0.025), (x + 0.385, y + 1.25, z + 0.025), "iron")]


def sledge(x, y, z):
    """A small wooden sledge that leans in the window."""
    flat = [box("runner", (s * 0.55 - 0.05, 0, -0.05), (s * 0.55 + 0.05, 2.7, 0.28), "red", top=(0, 0.08)) for s in (-1, 1)]
    flat += [box("slat", (-0.62, 0.35 + 0.42 * k, -0.13), (0.62, 0.65 + 0.42 * k, -0.05), "seat") for k in range(5)]
    return [moved(s, Matrix.Translation((x, y, z)) @ Matrix.Rotation(math.radians(9), 4, "X")) for s in flat]


def build():
    shade, bulb = hanging(1.95, 0.95)
    return {
        "meshes": {"Shade": shade, "GlowBulb": bulb, "CafeTable": table(), "Jackets": rail(),
                   "WindowThings": window() + lantern(-3.0, 2.76, 0.0) + lantern(-1.9, 2.76, 0.25) + sledge(1.6, 2.76, 0.0),
                   "WindowPlain": window() + lantern(3.95, 2.76, 0.1), "Mat": [box("mat", (-3.0, 0, -1.6), (3.0, 0.05, 1.6), "mat")]},
        "models": {"shop_lamp": ("Shade", "GlowBulb"), "cafe_table": ("CafeTable",), "jackets": ("Jackets",), "window_sledge": ("WindowThings",), "window_weather": ("WindowPlain",), "shop_mat": ("Mat",)},
        "points": {"shop_lamp": {"Light": ((0.0, -2.0, 0.0), (0.0, -1.0, 0.0))}},
        "sizes": {"show.back": 0.35, "show.front": 0.1, "show": 0.06, "sill.bottom": 0.02, "sill": 0.35, "mat.top": 0.5, "mat": 0.02, "table.under": 0.05, "table.cloth": 0.8, "seat": 0.5, "leg": 0.4, "stay": 0.4, "rail": 0.5,
                  "base": 0.3, "pole": 0.35, "foot": 0.35, "hook": 0.3, "wire": 0.5, "jacket": 0.75, "runner": 0.6, "slat": 0.6, "cord": 0.3, "rose": 0.4, "shade.under": 0.4, "shade": 0.7},
    }


def cloth(some):
    """An oilcloth with squares, red and cream."""
    x, _, z = some.place.T
    a, b = np.floor(x / 0.31) % 2, np.floor(z / 0.31) % 2
    colour = np.where((a + b == 2)[:, None], rgb(RED), np.where((a + b == 0)[:, None], rgb(CREAM), rgb("#CB8C7C")))
    return Coat(some, colour * (0.92 + 0.12 * clouds(some.place, 0.5, 710))[:, None]).shade(0.6 + 0.4 * some.light)


def quilted(code, number):
    """A padded jacket with seams across, a zip in the middle and a pale collar."""
    def paint(some):
        body, sleeve = some.on(f"jacket{number}.side"), some.on(f"jacket{number}sleeve.side")
        y = some.place[:, 1]
        wave = np.abs(((y + 0.02 * np.sin(some.spot[:, 0] * 9)) / 0.36) % 1.0 - 0.5)
        coat = Coat(some, rgb(code) * (0.86 + 0.20 * clouds(some.place, 0.35, 712 + number))[:, None])
        coat.add(rgb("#12100E"), 0.40 * smooth(0.36, 0.50, wave))
        coat.add((1, 1, 1), 0.12 * smooth(0.20, 0.0, wave))
        coat.add(rgb(CREAM), 0.75 * (np.abs(y - 3.62) < 0.13) * (number % 2 == 0))
        coat.add(rgb("#2A2622"), 0.8 * (body | sleeve) * (y < 2.42) * (number % 2))
        return coat.shade(0.4 + 0.6 * some.light)
    return paint


def mat(some):
    """A coarse mat with a stripe around it and the slush of the day."""
    x, _, z = some.place.T
    thread = 0.75 + 0.45 * coats.noise(some.place * (1, 1, 4), 0.12, 716)
    coat = Coat(some, rgb("#6E5A41") * thread[:, None])
    line = np.maximum(np.abs(x) - 3.0, np.abs(z) - 1.6)
    coat.add(rgb(RED), 0.8 * smooth(0.03, 0.0, np.abs(line + 0.28) - 0.07))
    return coat.add(rgb("#A9B4BA"), 0.40 * smooth(0.55, 0.80, clouds(some.place, 0.7, 717)))


def plank(some, base="#A97C4E", seed=720):
    along = np.where(np.abs(some.normal[:, 1]) > 0.7, 0, 1)
    coat = coats.grained(some, base, along, seed, 0.07)
    coat.add(rgb("#DDBD90"), 0.45 * smooth(0.04, 0.0, some.edge))
    return coat.shade(0.45 + 0.55 * some.light)


def flame(some):
    y = some.spot[:, 1]
    middle = (y.min() + y.max()) / 2
    coat = Coat(some, rgb("#C9D3CF") * np.ones((some.count, 1)))
    return coat.add(rgb("#F1C46A"), 0.8 * smooth(0.22, 0.05, np.abs(y - middle)))


def show(some):
    x = some.place[:, 0]
    coat = coats.grained(some, "#6F8B93", 1, 722, 0.07)
    near = np.abs((x / 0.6) % 1.0 - 0.5) * 0.6
    return coat.add(rgb("#1A2830"), 0.6 * smooth(0.035, 0.01, 0.3 - near)).shade(0.45 + 0.55 * some.light)


SURFACES = {
    "wood": lambda some: plank(some, "#7A5534", 724), "seat": plank, "iron": lambda some: coats.enamel(some, "#33353A", 726, 0.4), "cloth": cloth, "mat": mat, "front": show,
    "red": lambda some: coats.enamel(some, RED, 728, 0.35), "flame": flame, "black": lambda some: coats.enamel(some, "#33353A", 730, 0.2),
    "enamel": lambda some: coats.enamel(some, "#3E6076", 732, 0.4), "pale": lambda some: coats.enamel(some, "#EDE8DA", 734, 0.1),
    **{f"jacket{k}": quilted(code, k) for k, code in enumerate(JACKETS)},
}
