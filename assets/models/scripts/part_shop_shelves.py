"""The shelves of the shop with their goods: one with food and one with things for cars, 8.4 studs wide, for the back wall, and a
low one to walk around. Every packet of a kind shares its pixels. All names on them are our own.

A shelf's zero point is on the floor, in its middle. The high ones look to minus z, and their back is at z 0.75.
"""

import sys

sys.dont_write_bytecode = True

import math
import random

import numpy as np
from mathutils import Matrix

import coats
from shared import box, lathe, moved
from shop_paint import CREAM, long_of, written
from textures import Coat, rgb, smooth

# Packets: width, height, depth, colour, colour of the band, words, colour of the words
PACKS = {
    "oats": (0.95, 1.30, 0.55, "#D9B65A", "#8A3B2A", "OATS", CREAM), "crisp": (1.15, 0.62, 0.80, "#7B4A2B", "#E4CF9C", "RYE", "#5A2F1C"),
    "coffee": (0.75, 1.10, 0.50, "#8E2F26", "#2E1D16", "COFFEE", CREAM), "cocoa": (0.72, 0.95, 0.60, "#5A3A2C", "#D8A24A", "COCOA", "#3A2018"),
    "sugar": (0.80, 0.72, 0.60, "#E6E3DA", "#4B7391", "SUGAR", CREAM), "matches": (0.95, 0.36, 0.60, "#3E6A86", "#E0B23C", "MATCHES", "#26323C"),
    "oil": (1.00, 1.45, 0.62, "#31506B", "#D9782E", "OIL", CREAM), "plugs": (0.95, 0.48, 0.60, "#DAD5C6", "#A33226", "PLUGS", CREAM),
    "bulbs": (0.66, 0.66, 0.60, "#DDB23F", "#2C3C49", "BULB", CREAM), "belt": (1.25, 0.40, 0.95, "#8C8F92", "#26323C", "FAN BELT", CREAM),
    "grit": (1.55, 0.60, 1.05, "#A08D6D", "#5E4A33", "GRIT", CREAM),
}
# Round goods: radius, height, colour, colour of the label, words, colour of the words, and whether it is a bottle
ROUND = {
    "soup": (0.36, 0.86, "#A9ABAC", "#5C7A44", "PEA SOUP", CREAM, False), "juice": (0.27, 1.35, "#7E2431", "#E9DFC4", "JUICE", "#7E2431", True),
    "deicer": (0.27, 1.30, "#5F93AD", "#E8E6DE", "DE-ICER", "#31506B", True),
}
LOW_ONES = {"crisp", "sugar", "plugs", "matches", "belt", "bulbs", "grit"}
FOOD, CAR = ("oats", "soup", "coffee", "crisp", "juice", "sugar", "cocoa", "matches"), ("oil", "plugs", "deicer", "belt", "bulbs", "grit")


def one(name):
    """One packet, tin or bottle. It stands on its zero point and looks to minus z."""
    if name in PACKS:
        w, h, d = PACKS[name][:3]
        return box(f"{name}", (-w / 2, 0, -d / 2), (w / 2, h, d / 2), name)
    r, h, *_, bottle = ROUND[name]
    line = ((0, r), (h * 0.62, r), (h * 0.80, r * 0.42), (h, r * 0.42)) if bottle else ((0, r), (h, r))
    return lathe(name, line, 8, tuple((c, "strip", name) for c in ("side", "neck", "cap")[: len(line) - 1]), axis=(0, 1, 0), caps=((("foot"), name), ("top", name)))


def wide_of(name):
    return PACKS[name][0] if name in PACKS else 2 * ROUND[name][0]


def high_of(name):
    return PACKS[name][1] if name in PACKS else ROUND[name][1]


def stock(names, wide, free, dice, front=-1):
    """Goods side by side on a board of this width, in groups, with gaps where somebody bought one."""
    shapes, x, k = [], -wide / 2, dice.randrange(len(names))
    while True:
        name = names[k % len(names)]
        k += 1
        step = wide_of(name) + 0.07
        for _ in range(dice.choice((2, 3, 3))):
            if x + step > wide / 2:
                return shapes
            layers = 2 if name in LOW_ONES and 2 * high_of(name) < free and dice.random() < 0.65 else 1
            if dice.random() > 0.08:
                for layer in range(layers):
                    turn = Matrix.Rotation(math.radians(dice.uniform(-5, 5)) + (math.pi if front > 0 else 0), 4, "Y")
                    shapes.append(moved(one(name), Matrix.Translation((x + step / 2, layer * (high_of(name) + 0.02), dice.uniform(-0.07, 0.07))) @ turn))
            x += step
        x += dice.uniform(0.1, 0.35)


def high_shelf(names, seed):
    dice, shapes = random.Random(seed), []
    for s in (-1, 1):
        shapes.append(box("side", (min(s * 4.0, s * 4.2), 0, -0.75), (max(s * 4.0, s * 4.2), 9.0, 0.75), "wood"))
    shapes.append(box("back", (-4.0, 0.3, 0.65), (4.0, 9.0, 0.75), "wood"))
    for y in (0.3, 2.3, 4.3, 6.3):
        shapes.append(box("board", (-4.0, y, -0.72), (4.0, y + 0.14, 0.65), "wood"))
        shapes += [moved(s, Matrix.Translation((0, y + 0.15, -0.10))) for s in stock(names, 7.7, 1.75, dice)]
    shapes.append(box("crown", (-4.3, 9.0, -0.85), (4.3, 9.2, 0.75), "wood"))
    return shapes


def low_shelf():
    dice, shapes = random.Random(21), []
    for s in (-1, 1):
        shapes.append(box("end", (min(s * 4.3, s * 4.5), 0, -1.3), (max(s * 4.3, s * 4.5), 3.7, 1.3), "wood"))
    shapes.append(box("middle", (-4.3, 0.3, -0.06), (4.3, 3.7, 0.06), "wood"))
    for side in (-1, 1):
        for y in (0.3, 2.0):
            shapes.append(box("ledge", (-4.3, y, min(side * 0.06, side * 1.25)), (4.3, y + 0.14, max(side * 0.06, side * 1.25)), "wood"))
            shapes += [moved(s, Matrix.Translation((0, y + 0.15, side * 0.66))) for s in stock(FOOD if y > 1 else ("grit", "sugar", "oats", "crisp"), 8.3, 1.5, dice, side)]
    return shapes


def build():
    names = (*PACKS, *ROUND)
    return {"meshes": {"ShelfFood": high_shelf(FOOD, 5), "ShelfFood2": high_shelf(FOOD[::-1], 8), "ShelfCar": high_shelf(CAR, 11), "ShelfLow": low_shelf()},
            "models": {"shelf_food": ("ShelfFood",), "shelf_food_2": ("ShelfFood2",), "shelf_car": ("ShelfCar",), "shelf_low": ("ShelfLow",)},
            "sizes": {**{f"{n}.{side}": 0.08 for n in names for side in ("bottom", "back", "foot")}, **{f"{n}.{side}": 0.3 for n in names for side in ("left", "right", "top")},
                      "board": 0.16, "ledge": 0.16, "side": 0.2, "back": 0.2, "crown": 0.16, "end": 0.25, "middle": 0.16}}


def packet(name):
    w, h, _, base, band, words, ink = PACKS[name]

    def paint(some):
        x, y = some.spot[:, 0], -some.spot[:, 1]
        front = some.on(f"{name}.front")
        coat = Coat(some, rgb(base) * (0.92 + 0.12 * coats.clouds(some.place, 0.4, 670))[:, None])
        middle, half = h * 0.56, min(h * 0.24, 0.24)
        coat.add(rgb(band), front * smooth(0.012, -0.012, np.abs(y - middle) - half))
        size = min(half * 1.15, (w - 0.14) / long_of(words))
        written(coat, np.where(front, x, 99.0), y - middle, words, size, size * 0.24, ink, soft=0.008)
        # A little line and a seal, so that a packet looks printed from further away
        coat.add(rgb(band), 0.8 * front * smooth(0.012, -0.004, np.abs(y - h * 0.16) - 0.018) * (np.abs(x) < w * 0.34))
        coat.add(rgb(ink), 0.8 * front * smooth(0.01, -0.01, np.hypot(x, y - h * 0.90) - h * 0.045) * (h > 0.6))
        coat.add((1, 1, 1), 0.25 * smooth(0.03, 0.0, some.edge))
        return coat.shade(0.5 + 0.5 * some.light)
    return paint


def can(name):
    r, h, base, label, words, ink, bottle = ROUND[name]
    around = math.tau * r

    def paint(some):
        x, y = (some.spot[:, 0] + around / 2) % around - around / 2, some.spot[:, 1]
        side = some.on(f"{name}.side")
        coat = Coat(some, rgb(base) * (0.9 + 0.15 * coats.clouds(some.place, 0.3, 671))[:, None])
        low, high = (h * 0.12, h * 0.52) if bottle else (h * 0.12, h * 0.88)
        coat.add(rgb(label), side * smooth(0.012, -0.012, np.maximum(low - y, y - high)))
        size = min((high - low) * 0.42, around * 0.36 / long_of(words))
        written(coat, np.where(side, x, 99.0), y - (low + high) / 2, words, size, size * 0.24, ink, soft=0.008)
        if bottle:
            coat.add(rgb("#E3DDCB"), some.on(f"{name}.cap") + some.on(f"{name}.top"))
        return coat.shade(0.5 + 0.5 * some.light)
    return paint


def wood(some):
    """Shelves painted cream long ago, worn through on their front edges."""
    coat = coats.enamel(some, "#CFC3A4", 672, 0.0)
    worn = coats.clouds(some.place * (0.5, 1, 1), 0.3, 673)
    coat.add(rgb("#8B6A45"), 0.75 * smooth(0.05, 0.01, some.edge + 0.07 * worn))
    return coat.shade(0.45 + 0.55 * some.light)


SURFACES = {"wood": wood, **{n: packet(n) for n in PACKS}, **{n: can(n) for n in ROUND}}
