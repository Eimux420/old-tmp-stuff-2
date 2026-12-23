"""Mirja's food as things in a hand: rye bread, meat pie, cinnamon bun, a pack of coffee, a cup of coffee and a thermos.

Each stands on its zero point and has the size of its grey one in `FoodSamples.luau`. The mesh has the name of the grey piece that
carries the button: Loaf, Pastry, Bun, Mug. The point `Hold` is where a hand holds it.
"""

import sys

sys.dont_write_bytecode = True

import math

import numpy as np

import coats
from part_mirja import flat_pieces
from shared import box, lathe, loft, post
from shop_paint import CREAM, RED, cup as drawn_cup, written
from textures import Coat, clouds, noise, rgb, smooth

UP = (0, 1, 0)


def bread():
    ring = lambda x, w, h: [(x, 0.0, -w * 0.97), (x, h * 0.34, -w), (x, h * 0.74, -w * 0.80), (x, h, -w * 0.32), (x, h, w * 0.32), (x, h * 0.74, w * 0.80), (x, h * 0.34, w), (x, 0.0, w * 0.97)]
    return [flat_pieces(loft("loaf", [ring(x, w, h) for x, w, h in ((-0.75, 0.24, 0.50), (-0.66, 0.35, 0.68), (-0.40, 0.40, 0.78), (0.0, 0.40, 0.80), (0.40, 0.40, 0.78), (0.66, 0.35, 0.68), (0.75, 0.24, 0.50))], "crust"))]


def pie():
    line = ((0.0, 0.50), (0.25, 0.63), (0.29, 0.65), (0.33, 0.63), (0.33, 0.54), (0.41, 0.36), (0.45, 0.14))
    return [lathe("pie", line, 16, (("dish", "strip", "foil"), ("rim", "strip", "foil"), ("edge", "disc", "pastry"), ("lid", "disc", "pastry"), ("lid", "disc", "pastry"), ("lid", "disc", "pastry")), axis=UP, caps=(("under", "foil"), ("lid", "pastry")))]


def cinnamon_bun():
    line = ((0.0, 0.40), (0.12, 0.475), (0.28, 0.46), (0.38, 0.34), (0.42, 0.12))
    return [lathe("bun", line, 14, (("side", "strip", "dough"), ("side", "strip", "dough"), ("top", "disc", "dough"), ("top", "disc", "dough")), axis=UP, caps=(("under", "dough"), ("top", "dough")))]


def pack():
    ring = lambda y, w, d: [(-w, y, -d), (w, y, -d), (w, y, d), (-w, y, d)]
    return [loft("pack", [ring(0.0, 0.375, 0.25), ring(0.96, 0.375, 0.25), ring(1.06, 0.36, 0.09), ring(1.10, 0.36, 0.05)], "pack", split=True),
            box("clip", (-0.38, 1.045, -0.085), (0.38, 1.12, 0.085), "cream")]


def mug():
    shapes = [lathe("mug", ((0.0, 0.225), (0.04, 0.262), (0.70, 0.275), (0.70, 0.235), (0.60, 0.232)), 14, (("wall", "strip", "china"), ("wall", "strip", "china"), ("lip", "disc", "china"), ("inside", "strip", "china")), axis=UP, caps=(("under", "china"), ("coffee", "coffee")))]
    ways = ((0.255, 0.56), (0.42, 0.55), (0.47, 0.36), (0.40, 0.18), (0.25, 0.16))
    rings = []
    for k, (x, y) in enumerate(ways):
        (x0, y0), (x1, y1) = ways[max(k - 1, 0)], ways[min(k + 1, 4)]
        a, b = x1 - x0, y1 - y0
        long = math.hypot(a, b)
        nx, ny = b / long * 0.032, -a / long * 0.032
        rings.append([(x + nx, y + ny, -0.045), (x + nx, y + ny, 0.045), (x - nx, y - ny, 0.045), (x - nx, y - ny, -0.045)])
    return [*shapes, flat_pieces(loft("ear", rings, "china"))]


def thermos():
    line = ((0.0, 0.27), (0.03, 0.30), (0.14, 0.30), (1.10, 0.30), (1.22, 0.235), (1.26, 0.25), (1.66, 0.225), (1.72, 0.17))
    flask = lathe("flask", line, 14, (("foot", "strip", "steel"), ("foot", "strip", "steel"), ("body", "strip", "plaid"), ("neck", "strip", "steel"), ("neck", "strip", "steel"), ("cap", "strip", "red"), ("cap", "strip", "red")), axis=UP, caps=(("under", "steel"), ("top", "red")))
    grip = [box("grip", (0.44, 0.40, -0.05), (0.50, 0.98, 0.05), "red"), *(box("grip", (0.27, y, -0.05), (0.44, y + 0.07, 0.05), "red") for y in (0.40, 0.91))]
    return [flask, *grip]


def build():
    meshes = {"Loaf": bread(), "Pastry": pie(), "Bun": cinnamon_bun(), "CoffeePack": pack(), "Mug": mug(), "Thermos": thermos()}
    models = dict(zip(("rye_bread", "meat_pie", "cinnamon_bun", "coffee_pack", "coffee_cup", "thermos"), ((name,) for name in meshes)))
    holds = {"rye_bread": (0, 0.40, 0), "meat_pie": (0, 0.20, 0), "cinnamon_bun": (0, 0.20, 0), "coffee_pack": (0, 0.5, 0), "coffee_cup": (0.45, 0.37, 0), "thermos": (0.47, 0.69, 0)}
    return {"meshes": meshes, "models": models, "points": {name: {"Hold": (at, (0.0, 0.0, -1.0))} for name, at in holds.items()},
            "sizes": {"loaf.start": 0.7, "loaf.end": 0.7, "pie.under": 0.25, "bun.under": 0.3, "mug.under": 0.3, "flask.under": 0.25, "pack.side2": 0.4, "pack.start": 0.2, "pie.dish": 0.5, "mug.inside": 0.4}}


def crust(some):
    """Dark rye crust with cuts across, flour on top, and the paler crumb where it was cut."""
    x, y, z = some.place.T
    coat = Coat(some, rgb("#7A4B2C") * (0.70 + 0.45 * clouds(some.place, 0.22, 770) + 0.12 * noise(some.place, 0.03, 771))[:, None])
    high = smooth(0.45, 0.72, y)
    cut = np.abs((x + 0.28 * z + 0.19) % 0.38 - 0.19)
    coat.add(rgb("#C99D66"), 0.75 * high * smooth(0.050, 0.030, cut) * smooth(0.36, 0.30, np.abs(z)))
    coat.add(rgb("#3A2012"), 0.6 * high * smooth(0.014, 0.0, np.abs(cut - 0.052)) * smooth(0.36, 0.30, np.abs(z)))
    coat.add(rgb("#EFE4CF"), 0.62 * high * smooth(0.42, 0.72, clouds(some.place, 0.16, 773)) * smooth(0.04, 0.07, cut))
    # Its low sides lean out a little, and the ground's shadow made one dark patch with hard edges there. So it gets a soft foot.
    return coat.shade(0.78 + 0.22 * smooth(0.0, 0.35, y))


def pastry(some):
    """Golden pastry, browner on top, with crimps around its edge and three slits for the steam."""
    x, y, z = some.place.T
    r, turn = np.hypot(x, z), np.arctan2(x, z)
    coat = Coat(some, rgb("#DDA558") * (0.84 + 0.24 * clouds(some.place, 0.18, 776))[:, None])
    coat.add(rgb("#9A5A24"), 0.60 * smooth(0.40, 0.75, clouds(some.place, 0.26, 777) + 0.25 * smooth(0.3, 0.0, r)))
    crimp = np.abs((turn / math.tau * 28) % 1.0 - 0.5)
    coat.add(rgb("#8A4E20"), 0.65 * (r > 0.535) * smooth(0.28, 0.46, crimp))
    coat.add(rgb("#8A4E20"), 0.5 * smooth(0.02, 0.0, np.abs(r - 0.53)))
    for k in range(3):
        slit = np.hypot((x - 0.13 * (k - 1)) / 0.022, z / 0.13)
        coat.add(rgb("#E8BE7C"), 0.8 * smooth(1.7, 1.2, slit) * (y > 0.3))
        coat.add(rgb("#4E2412"), 0.95 * smooth(1.1, 0.8, slit) * (y > 0.3))
    return coat.shade(0.55 + 0.45 * some.light)


def dough(some):
    x, y, z = some.place.T
    r = np.hypot(x, z)
    coat = Coat(some, rgb("#CE8C48") * (0.84 + 0.26 * clouds(some.place, 0.15, 780))[:, None])
    coat.add(rgb("#E9C283"), 0.5 * smooth(0.12, 0.02, y))
    top = smooth(0.24, 0.30, y)
    turn = np.arctan2(x, z) / math.tau
    line = np.abs((r / 0.135 - turn) % 1.0 - 0.5)
    coat.add(rgb("#5E2E16"), 0.92 * top * smooth(0.22, 0.12, line))
    side = np.abs((y / 0.13 + turn) % 1.0 - 0.5)
    coat.add(rgb("#5E2E16"), 0.55 * (1 - top) * smooth(0.12, 0.04, side) * (y > 0.03))
    # Coarse sugar
    grain = noise(some.place, 0.038, 782)
    return coat.shade(0.55 + 0.45 * some.light).add((0.97, 0.96, 0.92), 0.95 * top * smooth(0.80, 0.86, grain) * smooth(0.42, 0.36, r))


def pack_paint(some):
    """The same red pack that stands on her shelves, with a cup on its front."""
    x, y, z = some.place.T
    coat = Coat(some, rgb("#8E2F26") * (0.92 + 0.14 * clouds(some.place, 0.2, 785))[:, None])
    front = np.abs(some.normal[:, 2]) > 0.7
    across = np.where(front, x * np.sign(some.normal[:, 2]), 99.0)
    coat.add(rgb("#2E1D16"), front * smooth(0.006, -0.006, np.abs(y - 0.60) - 0.13))
    written(coat, across, y - 0.60, "COFFEE", 0.132, 0.032, CREAM, soft=0.006)
    drawn_cup(coat, across, y - 0.27, 0.27, CREAM, "#2E1D16")
    written(coat, across, y - 0.82, "MIRJA'S", 0.085, 0.020, "#E4B04E", soft=0.006)
    wrinkle = clouds(some.place * (1, 1, 1), 0.09, 787)
    coat.add((1, 1, 1), 0.16 * smooth(0.62, 0.75, wrinkle) + 0.25 * smooth(0.02, 0.0, some.edge))
    return coat.shade(0.5 + 0.5 * some.light)


def china(some):
    """A thick white cup with a blue line, as in every village café."""
    y = some.place[:, 1]
    coat = Coat(some, rgb("#ECE8DD") * (0.96 + 0.06 * clouds(some.place, 0.2, 790))[:, None])
    wall = some.on("mug.wall")
    coat.add(rgb("#3E6C8C"), 0.9 * wall * smooth(0.006, 0.0, np.abs(y - 0.60) - 0.020))
    coat.add(rgb("#3E6C8C"), 0.9 * wall * smooth(0.006, 0.0, np.abs(y - 0.545) - 0.006))
    coat.add(rgb("#7A5030"), 0.5 * some.on("mug.inside") * smooth(0.66, 0.60, y))
    return coat.shade(0.6 + 0.4 * some.light)


def coffee(some):
    x, _, z = some.place.T
    r = np.hypot(x, z)
    coat = Coat(some, rgb("#3A2114") * np.ones((some.count, 1)))
    coat.add(rgb("#A8713E"), 0.75 * smooth(0.185, 0.225, r + 0.02 * noise(some.place, 0.05, 792)))
    return coat.add(rgb("#C9A27A"), 0.35 * smooth(0.60, 0.8, clouds(some.place, 0.10, 793)))


def plaid(some):
    """Red and blue squares with thin cream lines."""
    a, y = some.spot[:, 0], some.place[:, 1]
    # Nine squares fit around it, so that they meet behind
    u, v = a / (math.tau * 0.30) * 9, (y - 0.14) / 0.209
    tall, flat = np.abs(u % 1.0 - 0.5), np.abs(v % 1.0 - 0.5)
    coat = Coat(some, rgb("#9A2E27") * np.ones((some.count, 1)))
    coat.add(rgb("#27405A"), 0.55 * smooth(0.27, 0.24, tall))
    coat.add(rgb("#27405A"), 0.55 * smooth(0.27, 0.24, flat))
    coat.add(rgb(CREAM), 0.75 * np.maximum(smooth(0.47, 0.485, tall), smooth(0.47, 0.485, flat)))
    worn = clouds(some.place, 0.12, 796)
    coat.add(rgb("#A9ABAC"), 0.8 * smooth(0.80, 0.85, worn))
    return coat.shade(0.5 + 0.5 * some.light)


SURFACES = {"crust": crust, "foil": lambda some: coats.metal(some, "#B9BDC0", 798, rust=0.0), "pastry": pastry, "dough": dough, "pack": pack_paint, "china": china, "coffee": coffee, "plaid": plaid,
            "cream": lambda some: Coat(some, rgb(CREAM) * np.ones((some.count, 1))).shade(0.6 + 0.4 * some.light), "steel": lambda some: coats.metal(some, "#A6A9AB", 799, rust=0.05),
            "red": lambda some: coats.enamel(some, RED, 800, 0.0)}
