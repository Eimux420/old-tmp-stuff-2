"""The bookshelf of the living room, 4.4 x 5.6 x 1.2 studs. It stands on the floor in its middle, and its back is at z 0.6.

It has car books and a small model of the Kettu. The shelf in the middle is EMPTY. A clean ring in its dust shows where Halvor's cup of
1979 stood until he moved out. The player wins it back in the last act.
"""

import sys

sys.dont_write_bytecode = True

import math

import numpy as np
from mathutils import Matrix

import coats
from carve import Carved
from home_paint import INK, cloth, pine
from shared import box, moved, prism
from shop_paint import written
from textures import Coat, clouds, noise, rgb, smooth

# The four shelves from below: from y to y. The third one is the empty one.
ROWS = ((0.26, 1.28), (1.38, 2.38), (2.48, 3.98), (4.08, 5.36))
WOOD = "#9A6638"
COVERS = ("#7E3329", "#2F4B66", "#B98A3E", "#4F5F42", "#D8CBAA", "#5E3A2A", "#3C3F45", "#A5562F", "#77704F", "#6A2F38")
# Blocks of books: the shelf, from x to x, how high, and how many. Those of the last one lean.
BOOKS = ((0, 0.10, 1.98, 0.84, 11), (0, -1.96, -0.62, 0.72, 8), (1, -0.42, 1.98, 0.78, 14), (3, 0.86, 1.98, 0.92, 6))


def car(x, y, z, turn):
    """The Kettu as a toy: its side cut out of wood, painted orange, with wheels painted on."""
    side = ((-0.44, 0.07), (0.44, 0.07), (0.45, 0.22), (0.24, 0.26), (0.10, 0.42), (-0.24, 0.42), (-0.38, 0.27), (-0.45, 0.25))
    return moved(prism("toy", [(a, b, -0.17) for a, b in side], (0, 0, 0.34), "toy"),
                 Matrix.Translation((x, y, z)) @ Matrix.Rotation(math.radians(turn), 4, "Y"))


def build():
    case = Carved(box("rack", (-2.1, 0, -0.5), (2.1, 5.44, 0.6), "rack")).cut(*(box("bay", (-1.99, a, -1), (1.99, b, 0.48), "bay") for a, b in ROWS)).faces(mirror=False)
    books = [box(f"books{k}", (a, ROWS[row][0] + 0.004, -0.36), (b, ROWS[row][0] + high, 0.30), f"books{k}") for k, (row, a, b, high, _) in enumerate(BOOKS)]
    lean = moved(box("leaning", (-0.09, 0, -0.33), (0.09, 0.80, 0.33), "leaning"),
                 Matrix.Translation((-0.40, ROWS[0][0] + 0.03, -0.02)) @ Matrix.Rotation(math.radians(-15), 4, "Z"))
    pile = [box("pile", (-1.80, ROWS[1][0] + 0.004, -0.40), (-0.92, ROWS[1][0] + 0.40, 0.26), "pile")]
    return {"meshes": {"Home": [case, box("cap", (-2.2, 5.44, -0.6), (2.2, 5.6, 0.6), "rack", bottom=(0.06, 0.04)), *books, lean, *pile, box("dust",
        (-1.985, ROWS[2][0] - 0.02, -0.478), (1.985, ROWS[2][0] + 0.018, 0.47), "dust"), car(-0.62, ROWS[3][0] + 0.004, -0.12, 14)]},
        "models": {"bookshelf": ("Home",)},
            "sizes": {"dust.top": 0.8, "dust": 0.05, "rack.z+": 0.02, "rack.z-": 0.45, "rack.y+": 0.05, "rack.y-": 0.03, "rack.x": 0.6,
                      "cap.back": 0.03, "cap.bottom": 0.15, "cap.top": 0.35, "cap": 0.7, "bay.z": 0.42, "bay.x": 0.35, "bay.y+": 0.5, "bay.y-": 0.12,
                      **{f"books{k}.{side}": 0.03 for k in range(4) for side in ("back", "bottom")}, "books": 1.0, "leaning.back": 0.05,
                      "leaning.bottom": 0.05, "leaning": 0.9, "pile.back": 0.03, "pile.bottom": 0.03, "pile": 0.9, "toy.back": 1.3, "toy.front": 1.3,
                      "toy": 0.8}}


def rack(some):
    return pine(some, WOOD, 1100, worn=0.8)


def bay(some):
    """The insides"""
    x, y, z = some.place.T
    coat = pine(some, "#8A5B32", 1102, worn=0.4)
    coat.add(rgb("#2C1A0E"), 0.5 * (some.normal[:, 2] < -0.7) * smooth(0.47, 0.49, np.abs((x + 2) / 0.8 % 1.0 - 0.5)))
    return coat


def dust(some):
    """The board of the empty shelf: grey with dust, but clean where the cup stood."""
    x, y, z = some.place.T
    coat = pine(some, "#8A5B32", 1103, worn=0.4)
    far = np.hypot(x, z + 0.04)
    coat.add(rgb("#CFC6B2"), 0.62 * smooth(0.35, 0.38, far) * (0.70 + 0.40 * clouds(some.place, 0.3, 1104)))
    return coat.add(rgb("#4A2C16"), 0.55 * smooth(0.03, 0.0, np.abs(far - 0.355)))


def spines(some, a, b, count, low, high, seed):
    """Books side by side: each has its own colour, height, bands and a title."""
    x, y, z = some.place.T
    k = (x - a) / (b - a) * count
    # The books are not all as thick as each other.
    k = k + 0.30 * np.sin(k * 6.283 / 2.0 + seed) * 0.5
    number, across = np.floor(k), k % 1.0 - 0.5
    luck = noise(np.stack([number * 3.1, number * 0, number * 0], 1), 1.0, seed)
    colours = np.stack([rgb(c) for c in COVERS])[(luck * 997).astype(int) % len(COVERS)]
    coat = Coat(some, colours * (0.86 + 0.18 * clouds(some.place, 0.3, seed + 1))[:, None])
    look = some.normal[:, 2] < -0.7
    top = some.normal[:, 1] > 0.7
    tall = low + (high - low) * (0.80 + 0.20 * noise(np.stack([number * 5.7, number * 0, number * 0], 1), 1.0, seed + 2))
    # Rounded backs, dark between two books and above the lower ones
    coat.colour *= (1.0 - 0.55 * look * smooth(0.18, 0.5, np.abs(across)))[:, None]
    up = (y - low) / (tall - low)
    gold = look * ((np.abs(up - 0.84) < 0.022) | (np.abs(up - 0.20) < 0.022))
    coat.add(rgb("#D9B968"), 0.75 * gold)
    title = look * (np.abs(up - 0.56) < 0.17) * (np.abs(across) < 0.20) * (coats.noise(np.stack([number, np.floor(y / 0.045), number * 0], 1), 0.9, seed + 3) > 0.35)
    coat.add(np.where((colours.mean(1) > 0.6)[:, None], rgb(INK), rgb("#EADDB8")), 0.75 * title)
    coat.add(rgb("#1A100A"), 0.96 * look * smooth(-0.006, 0.006, y - tall))
    pages = 0.80 + 0.2 * np.sin(x * 260)
    return coat.add(rgb("#D6C8A2") * pages[:, None], 0.9 * top * (np.abs(across) < 0.38)).shade(0.42 + 0.58 * some.light)


def books(k):
    row, a, b, high, count = BOOKS[k]
    return lambda some: spines(some, a, b, count, ROWS[row][0], ROWS[row][0] + high, 1110 + 7 * k)


def pile(some):
    """Four thick handbooks lie on each other."""
    x, y, z = some.place.T
    k = (y - ROWS[1][0]) / 0.10
    number = np.floor(k).astype(int)
    colours = np.stack([rgb(c) for c in (COVERS[1], COVERS[7], COVERS[4], COVERS[3], COVERS[0])])[number % 5]
    coat = cloth(some, colours, 1140, 0.3)
    side = np.abs(some.normal[:, 1]) < 0.7
    coat.add(rgb("#160E08"), 0.8 * side * smooth(0.40, 0.49, np.abs(k % 1.0 - 0.5)))
    look = some.normal[:, 2] < -0.7
    coat.add(rgb("#EADDB8"), 0.75 * look * (np.abs(k % 1.0 - 0.5) < 0.16) * (np.abs(x + 1.36) < 0.24) * (coats.noise(np.stack([np.floor(x / 0.035), number, number * 0], 1), 0.9, 1142) > 0.3))
    return coat.add(rgb("#D6C8A2") * (0.8 + 0.2 * np.sin(y * 300))[:, None], (np.abs(some.normal[:, 0]) > 0.7) * (np.abs(k % 1.0 - 0.5) < 0.36))


def toy(some):
    """Orange, with dark windows, wheels, and the number 7 on its door."""
    x, y = some.spot[:, 0], -some.spot[:, 1]
    coat = Coat(some, rgb("#D9622B") * (0.92 + 0.12 * clouds(some.place, 0.2, 1144))[:, None])
    for name in ("toy.back", "toy.front"):
        here = some.on(name)
        if not here.any():
            continue
        a, b = x - (x[here].min() + x[here].max()) / 2, y - y[here].min()
        glass = here * (np.abs(a - 0.07 * (1 if name == "toy.back" else -1)) < 0.21 - 0.45 * np.maximum(b - 0.20, 0)) * (b > 0.20) * (b < 0.315)
        coat.add(rgb("#2B3A46"), glass)
        for wheel in (-0.27, 0.27):
            r = np.hypot(a - wheel, b - 0.055)
            coat.add(rgb("#1C1C1E"), here * smooth(0.100, 0.088, r)).add(rgb("#C9CDD0"), here * smooth(0.045, 0.036, r))
        coat.add(rgb("#F2EDE0"), here * smooth(0.070, 0.060, np.hypot(a, b - 0.115)))
        written(coat, np.where(here, a, 99.0), b - 0.115, "7", 0.075, 0.018, INK, soft=0.006)
    return coat.shade(0.5 + 0.5 * some.light)


SURFACES = {"rack": rack, "bay": bay, "dust": dust, **{f"books{k}": books(k) for k in range(4)},
            "leaning": lambda some: cloth(some, "#2F4B66", 1146, 0.3).add(rgb("#D9B968"),
                                                                          0.7 * (some.normal[:, 2] < -0.7) * (np.abs(np.abs(some.place[:, 1] - 0.70) - 0.26) < 0.02)), "pile": pile, "toy": toy}
