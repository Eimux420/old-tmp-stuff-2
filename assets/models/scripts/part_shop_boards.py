"""The two boards of the shop: the price board high on the back wall, and the weather board in the shop window.

They are black boards with chalk. The price board has the prices of Phase 1 (`Shared/Data`). The weather board has only its
title, and the game writes under it at the point `Weather`: 2.9 studs wide and 1.45 high. A board's zero point is the middle of
its back for the price board, and the middle of its foot for the weather board. Both look to minus z.
"""

import sys

sys.dont_write_bytecode = True

import numpy as np

import coats
from shared import box, prism
from shop_paint import CREAM, bun, cup, written
from textures import Coat, rgb, smooth

X, Y = 8.0, 1.9
PRICES = (("BATTERY", "120 D"), ("OIL PUMP", "140 D"), ("HEAD GASKET", "45 D")), (("RYE BREAD", "12 D"), ("MEAT PIE", "18 D"), ("CINNAMON BUN", "6 D"), ("CUP OF COFFEE", "5 D"))


def rim(name, x0, x1, y0, y1, z0, z1, wide):
    return [box(name, (x0, y0, z0), (x1, y0 + wide, z1), "wood"), box(name, (x0, y1 - wide, z0), (x1, y1, z1), "wood"),
            box(name, (x0, y0 + wide, z0), (x0 + wide, y1 - wide, z1), "wood"), box(name, (x1 - wide, y0 + wide, z0), (x1, y1 - wide, z1), "wood")]


def build():
    prices = [box("prices", (-X + 0.2, -Y + 0.2, -0.12), (X - 0.2, Y - 0.2, 0.0), "prices"), *rim("rim", -X, X, -Y, Y, -0.22, 0.0, 0.22)]
    weather = [box("weather", (-1.6, 0.35, -0.06), (1.6, 2.75, 0.06), "weather"), *rim("edge", -1.75, 1.75, 0.2, 2.9, -0.1, 0.1, 0.16),
               *(prism("leg", [(x, 0, -0.5), (x, 0, -0.3), (x, 0.36, 0.06), (x, 0.36, -0.06)], (0.14, 0, 0), "wood") for x in (-1.3, 1.16)),
               *(prism("leg", [(x, 0, 0.5), (x, 0, 0.3), (x, 0.36, -0.02), (x, 0.36, 0.08)], (0.14, 0, 0), "wood") for x in (-1.1, 0.96))]
    return {"meshes": {"PriceBoard": prices, "WeatherBoard": weather}, "models": {"price_board": ("PriceBoard",), "weather_board": ("WeatherBoard",)},
            "points": {"weather_board": {"Weather": ((0.0, 1.25, -0.07), (0.0, 0.0, -1.0))}},
            "sizes": {"prices.front": 1.0, "prices": 0.05, "weather.front": 1.0, "weather.back": 0.2, "weather": 0.1, "rim": 0.3, "edge": 0.4, "leg": 0.4}}


def chalk(some, seed):
    """A black board that was wiped many times."""
    wiped = coats.clouds(some.place * (0.35, 1, 1), 0.8, seed)
    coat = Coat(some, rgb("#28302E") * np.ones((some.count, 1)))
    return coat.add(rgb("#AEB6B0"), 0.22 * smooth(0.35, 0.85, wiped))


def prices(some):
    x, y = -some.place[:, 0], some.place[:, 1]
    coat, front = chalk(some, 700), some.normal[:, 2] < -0.7
    x = np.where(front, x, 99.0)
    look = dict(wobble=0.05, soft=0.02)
    written(coat, x, y - 1.30, "MIRJA'S PRICES", 0.42, 0.085, "#F0C878", **look)
    coat.add(rgb("#DDE3DC"), 0.8 * smooth(0.02, 0.0, np.abs(y - 0.93 - 0.02 * np.sin(x * 2)) - 0.012) * (np.abs(x) < 7.2))
    for column, rows in zip((-7.2, 0.9), PRICES):
        for k, (what, price) in enumerate(rows):
            high = 0.42 - k * 0.56
            written(coat, x - column, y - high, what, 0.36, 0.070, CREAM, middle=False, seed=k + 3, **look)
            written(coat, x - column - 4.55, y - high, price, 0.36, 0.070, "#F0C878", middle=False, seed=k + 9, **look)
    cup(coat, x + 4.2, y - 1.32, 0.66, CREAM, "#5A3320")
    return bun(coat, x - 4.2, y - 1.32, 0.60, "#D9A05A", "#6E3B1E")


def weather(some):
    x, y = -some.place[:, 0], some.place[:, 1]
    coat, front = chalk(some, 704), some.normal[:, 2] < -0.7
    x = np.where(front, x, 99.0)
    written(coat, x, y - 2.38, "WEATHER", 0.32, 0.07, "#F0C878", wobble=0.05, soft=0.02)
    return coat.add(rgb("#DDE3DC"), 0.8 * smooth(0.02, 0.0, np.abs(y - 2.10) - 0.012) * (np.abs(x) < 1.35))


SURFACES = {"prices": prices, "weather": weather, "wood": lambda some: coats.grained(some, "#7A5534", np.where(np.abs(some.normal[:, 0]) > 0.7, 1, 0), 706, 0.06).shade(0.45 + 0.55 * some.light)}
