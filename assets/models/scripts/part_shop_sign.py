"""The sign over the door of the shop, painted by hand, and the night bell beside the door. Both count from the shop's zero point.

The grey sign is 4 studs high and goes into the roof. This one ends under the roof, so it is 3 studs high.
"""

import sys

sys.dont_write_bytecode = True

import numpy as np

import coats
from shared import box, post
from shop_paint import CREAM, RED, bun, cup, written
from textures import rgb, smooth

X, LOW, TOP = 13.0, 11.42, 14.42
BELL = (-4.3, 4.9)


def build():
    x, y = BELL
    sign = [box("sign", (-X, LOW, -20.75), (X, TOP, -20.4), "sign"), *(box("iron", (s * 9 - 0.2, 12.2, -20.4), (s * 9 + 0.2, 12.6, -20.0), "iron") for s in (-1, 1)),
            box("bell", (x - 0.65, y - 0.45, -20.1), (x + 0.65, y + 0.45, -20.0), "bell"), post("knob", (x, y - 0.17, -20.1), (0, 0, -1), 0.13, 0.12, 8, "brass", end=0.10)]
    return {"meshes": {"Sign": sign}, "models": {"shop_sign": ("Sign",)},
            "points": {"shop_sign": {"NightBell": ((x, y - 0.17, -20.22), (0.0, 0.0, -1.0))}},
            "sizes": {"sign.front": 1.0, "sign.back": 0.05, "sign": 0.2, "bell.front": 1.9, "bell": 0.3, "iron": 0.25, "knob": 1.0}}


def sign(some):
    # Somebody who looks at it stands before it and sees minus x on the right.
    x, y = -some.place[:, 0], some.place[:, 1] - (LOW + TOP) / 2
    ahead = some.normal[:, 2] < -0.7
    coat = coats.grained(some, "#345266", 0, 650, 0.05)
    row = (y + 1.5) % 1.0
    coat.add(rgb("#101B26"), 0.65 * ahead * smooth(0.035, 0.01, np.minimum(row, 1 - row)))
    line = np.maximum(np.abs(x) - X, np.abs(y) - 1.5)
    coat.add(rgb(CREAM), ahead * smooth(0.03, 0.0, np.abs(line + 0.20) - 0.045))
    letters = dict(high=1.62, stroke=0.36, gap=0.34, wobble=0.12, seed=7)
    written(coat, x - 0.08, y + 0.03, "MIRJA'S SHOP", colour=RED, **letters)
    written(coat, x, y - 0.04, "MIRJA'S SHOP", colour=CREAM, **letters)
    cup(coat, x + 10.6, y, 1.9, CREAM, "#5A3320")
    bun(coat, x - 10.6, y, 1.9, "#D9A05A", "#6E3B1E")
    worn = coats.clouds(some.place * (0.5, 1, 1), 0.35, 651)
    coat.add(rgb("#7F7567"), 0.55 * smooth(0.70, 0.80, worn))
    coat.add(rgb("#8B8172"), 0.6 * smooth(0.10, 0.0, some.edge + 0.12 * worn))
    return coat.shade(0.5 + 0.5 * some.light)


def bell(some):
    x, y = BELL[0] - some.place[:, 0], some.place[:, 1] - BELL[1]
    coat = coats.enamel(some, "#E9E2CF", 652, 0.5)
    ahead = some.normal[:, 2] < -0.7
    written(coat, x, y - 0.25, "NIGHT BELL", 0.17, 0.035, "#22384A", soft=0.012)
    return coat.add(rgb("#22384A"), ahead * smooth(0.012, 0.0, np.abs(np.hypot(x, y + 0.17) - 0.19) - 0.012))


SURFACES = {"sign": sign, "bell": bell, "iron": lambda some: coats.enamel(some, "#33353A", 653, 0.6), "brass": lambda some: coats.metal(some, "#B9954A", 654, rust=0.1)}
