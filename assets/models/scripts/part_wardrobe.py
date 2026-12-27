"""A painted wardrobe with two doors, 3.8 x 6.6 x 1.6 studs, and the small table beside a bed, 1.4 x 1.7 x 1.3.

Both stand on the floor in their middle, with their back at plus z. The wardrobe is an heirloom of the farm: the year on it is 1894. It
stands in the house two times, and the small table three times.
"""

import sys

sys.dont_write_bytecode = True

import math

import numpy as np
from mathutils import Matrix

import coats
from carve import Carved
from home_paint import CREAM, CREW, RED, cloth, field, painted, pine
from part_dresser import flower
from shared import box, mirrored, moved, prism
from shop_paint import written
from textures import clouds, rgb, smooth

BODY, PANEL = "#7A3B2B", "#4C6D70"


def wardrobe():
    crown = prism("crown", [(1.9, 6.0, -0.8), (1.9, 6.22, -0.8), (0.95, 6.32, -0.8), (0.35, 6.6, -0.8), (-0.35, 6.6, -0.8), (-0.95, 6.32, -0.8),
                            (-1.9, 6.22, -0.8), (-1.9, 6.0, -0.8)], (0, 0, 1.6), "crown")
    leaf = box("leaf", (0.012, 0.44, -0.75), (1.66, 5.90, -0.68), "leaf")
    return [box("closet", (-1.78, 0.30, -0.68), (1.78, 6.02, 0.8), "closet"), box("foot", (-1.88, 0, -0.76), (1.88, 0.34, 0.8), "closet",
                                                                                  top=(0.05, 0.03)), crown, leaf, mirrored(leaf)]


def bedside():
    body = Carved(box("small", (-0.62, 0, -0.55), (0.62, 1.48, 0.65), "small")).cut(box("hole", (-0.50, 0.16, -1), (0.50, 0.80, 0.50), "hole")).faces(mirror=False)
    book = moved(box("book", (-0.24, 0, -0.17), (0.24, 0.12, 0.17), "book"),
                 Matrix.Translation((-0.22, 1.578, 0.08)) @ Matrix.Rotation(math.radians(24), 4, "Y"))
    return [body, box("tray", (-0.53, 0.90, -0.61), (0.53, 1.40, -0.55), "tray"), box("lid", (-0.7, 1.48, -0.65), (0.7, 1.575, 0.65), "lid"), book]


def build():
    return {"meshes": {"wardrobe/Home": wardrobe(), "bedside/Home": bedside()}, "models": {"wardrobe": ("wardrobe/Home",), "bedside": ("bedside/Home",)},
            "sizes": {"closet.front": 0.12, "closet.back": 0.02, "closet.top": 0.02, "closet.bottom": 0.02, "closet.right": 0.02, "closet": 0.8,
                      "foot.back": 0.02, "foot.top": 0.02, "foot.bottom": 0.02, "foot": 0.7, "crown.back": 0.02, "crown.side": 0.35,
                      "crown.front": 1.1, "leaf.back": 0.02, "leaf.front": 1.1, "leaf": 0.4,
                      "small.z+": 0.03, "small.y": 0.03, "small.x+": 0.9, "small.x-": 0.9, "hole.z": 1.1, "hole": 0.5, "tray.back": 0.03,
                      "lid.bottom": 0.03, "lid.back": 0.05, "book.bottom": 0.05, "book": 1.3}}


def closet(some, seed=1060):
    return painted(some, BODY, seed, bare="#9C6B3E", worn=0.8)


def crown(some):
    """The year in two halves, and a wreath in between."""
    x, y, _ = some.place.T
    coat = closet(some, 1062)
    look = some.normal[:, 2] < -0.7
    coat.add(rgb(CREAM), 0.8 * look * smooth(0.022, 0.010, np.abs(y - 6.06)))
    a = np.where(look, -x, 99.0)
    written(coat, a, y - 6.30, "1894", 0.23, 0.046, CREAM, soft=0.008, gap=0.42)
    for s in (-1, 1):
        for k in range(3):
            r = np.hypot((x - s * (0.82 + 0.26 * k)) / 0.105, (y - 6.195 + 0.012 * k) / 0.05)
            coat.add(rgb(CREW[k % 2 * 3] if k % 2 else CREAM), 0.85 * look * smooth(1.05, 0.85, r))
    return coat


def leaf(some):
    """A door with two sunk panels, blue-green: on the upper one a bunch of flowers, on the lower one a rose. The other door mirrors it."""
    x, y, _ = some.place.T
    coat = closet(some, 1064)
    look = some.normal[:, 2] < -0.7
    side = np.abs(x) - 0.84
    coat.add(rgb("#1E0E09"), 0.9 * look * smooth(0.034, 0.012, np.abs(x)))
    for middle, half in ((4.22, 1.40), (1.62, 0.92)):
        far = np.maximum(np.abs(side) - 0.60, np.abs(y - middle) - half)
        # The corners of a panel are cut round.
        far = np.maximum(far, 0.16 - np.hypot(np.abs(side) - 0.60, np.abs(y - middle) - half))
        inside = look * smooth(0.012, -0.012, far)
        coat.add(rgb(PANEL) * (0.88 + 0.10 * clouds(some.place, 0.5, 1066) + 0.10 * coats.noise(some.place * (1, 0.1, 1), 0.05, 1067))[:, None], 0.95 * inside)
        field(coat, np.where(look, far, 9.0), 1.0, 0.032)
        coat.add(rgb(CREAM), 0.75 * look * smooth(0.020, 0.010, np.abs(far + 0.13)))
        up = np.where(far < -0.02, 1.0, 0.0) * look
        if half > 1:
            for a, b, size, colour, bent in ((0, 0.30, 0.62, RED, 0.0), (-0.27, -0.10, 0.44, CREW[3], -1.0), (0.27, -0.10, 0.44, CREW[3], 1.0)):
                flower(coat, side - a, y - middle - b, size, up, colour, bent)
            # They stand in a vase.
            vase = np.maximum(np.abs(side) - 0.17 - 0.06 * np.cos((y - middle + 0.62) * 7), np.abs(y - middle + 0.62) - 0.21)
            coat.add(rgb(CREAM), 0.95 * up * smooth(0.012, -0.012, vase)).add(rgb(CREW[1]),
                                                                              0.85 * up * smooth(0.030, 0.018, np.abs(y - middle + 0.60)) * (vase < 0))
        else:
            r, turn = np.hypot(side, y - middle), np.arctan2(y - middle, side)
            petal = r / (0.33 * (0.72 + 0.28 * np.cos(6 * turn)))
            coat.add(rgb(CREAM), 0.9 * up * smooth(1.05, 0.95, petal)).add(rgb(RED), up * smooth(1.05, 0.90, petal / 0.62)).add(rgb(CREW[3]), up * smooth(0.075, 0.060, r))
    # A brass plate with a keyhole
    far = np.hypot((np.abs(x) - 0.125) / 0.050, (y - 3.02) / 0.115)
    coat.add(rgb("#1E0E09"), 0.5 * look * smooth(1.6, 1.0, far)).add(rgb("#C6A052"), look * smooth(1.08, 0.94, far))
    coat.add(rgb("#1E140A"), look * smooth(0.022, 0.014, np.hypot(np.abs(x) - 0.125, y - 3.035))).add(rgb("#1E140A"),
        look * smooth(0.012, 0.006, np.abs(np.abs(x) - 0.125)) * (np.abs(y - 3.000) < 0.035))
    coat.add(rgb("#4E3E2A"), 0.25 * look * smooth(0.62, 0.10, np.hypot(x, (y - 2.9) * 0.55) + 0.2 * clouds(some.place, 0.2, 1068)))
    return coat


def small(some):
    return painted(some, CREAM, 1070, worn=0.9)


def tray(some):
    x, y, _ = some.place.T
    coat = small(some)
    look = some.normal[:, 2] < -0.7
    field(coat, np.where(look, np.maximum(np.abs(x) - 0.44, np.abs(y - 1.15) - 0.17), 9.0), 0.8, 0.024)
    far = np.hypot(x, y - 1.15)
    coat.add(rgb("#4E3E2A"), 0.6 * look * smooth(0.12, 0.05, np.hypot(x, y - 1.12)))
    return coat.add(rgb("#C6A052"), look * smooth(0.070, 0.058, far)).add(rgb("#F6E3A8"), 0.9 * look * smooth(0.030, 0.010, np.hypot(x + 0.018, y - 1.17)))


def hole(some):
    """A pile of old car magazines lies in it."""
    x, y, z = some.place.T
    coat = small(some)
    look = some.normal[:, 2] < -0.7
    row = np.floor((y - 0.16) / 0.052)
    colours = np.stack([rgb(c) for c in ("#8E342C", "#E6D9B4", "#34547C", "#C08A35", "#D9D2C0", "#566E46", "#93402F")])[(row.astype(int) * 3) % 7]
    pile = look * (y < 0.53) * (np.abs(x - 0.03 * np.sin(row * 2.4)) < 0.38)
    coat.add(colours * (0.9 + 0.1 * clouds(some.place, 0.2, 1072))[:, None], pile).add(rgb("#2A2018"),
                                                                                       0.7 * pile * smooth(0.40, 0.48, np.abs((y - 0.16) / 0.052 % 1.0 - 0.5)))
    return coat


def lid(some):
    """A small crocheted cloth lies on it."""
    x, y, z = some.place.T
    coat = pine(some, "#A9773F", 1074)
    up = some.normal[:, 1] > 0.7
    r, turn = np.hypot(x, z), np.arctan2(z, x)
    edge = 0.50 + 0.025 * np.abs(np.sin(10 * turn))
    lace = 0.55 + 0.45 * smooth(0.10, 0.30, np.abs(np.sin(10 * turn) * np.sin(r * 38)))
    coat.add(rgb("#2A1C10"), 0.35 * up * smooth(edge + 0.05, edge, r))
    return coat.add(rgb("#EFE8D6"), up * smooth(edge, edge - 0.015, r) * np.where(r > 0.16, lace, 1.0))


def book(some):
    """A thick book with a red cover and yellow pages."""
    x, y = some.spot[:, 0], some.spot[:, 1]
    up = np.abs(some.normal[:, 1]) > 0.7
    pages = ~up & ~some.on("book.left")
    coat = cloth(some, "#8A3A30", 1076, 0.3)
    coat.add(rgb("#E4D6B0") * (0.86 + 0.14 * np.sin(y * 260))[:, None], pages * (np.abs(y - (y.min() + y.max()) / 2) < 9))
    return coat.add(rgb("#D9B45A"), 0.8 * some.on("book.top") * smooth(0.012, 0.005,
                                                                       np.abs(np.maximum(np.abs(x - x[up].mean()) - 0.18, np.abs(y - y[up].mean()) - 0.115))))


SURFACES = {"closet": closet, "crown": crown, "leaf": leaf, "small": small, "tray": tray, "hole": hole, "lid": lid, "book": book}
