"""A soft old sofa, 6.4 x 3 x 2.8 studs. It stands on the floor in its middle, and its back is at z 1.4.

It is out of brown-red corduroy, pale where people sit. A blanket crocheted in the four colours of the beds lies over its back, and it has
two cushions.
"""

import sys

sys.dont_write_bytecode = True

import math

import numpy as np
from mathutils import Matrix

import coats
from home_paint import CREW, cloth
from shared import box, loft, mirrored, moved
from textures import Coat, clouds, rgb, smooth

RUST, SQUARE = "#8C4A2F", 0.34


def along(name, outline, x0, x1, surface):
    """A shape as one sees it from its side, from x to x. Each of its sides has its own chart, so those nobody sees can be small."""
    return loft(name, [[(x, y, z) for z, y in outline] for x in (x0, x1)], surface, split=True)


def build():
    seat = along("seat", [(0.62, 0.78), (-1.26, 0.78), (-1.35, 1.02), (-1.28, 1.33), (-1.02, 1.44), (0.62, 1.36)], 0.015, 2.50, "cord")
    back = along("back", [(0.44, 0.9), (0.62, 2.58), (0.84, 2.88), (1.20, 2.94), (1.40, 2.66), (1.40, 0.15)], -2.52, 2.52, "cord")
    arm = loft("arm", [[(x, y, z) for x, y in ((2.50, 0.10), (2.50, 1.78), (2.62, 2.06), (2.90, 2.16), (3.14, 2.02), (3.20, 1.74),
                                               (3.20, 0.10))] for z in (-1.36, 1.38)], "cord", split=True)
    # The blanket hangs from the back down to the seat and over its front edge.
    blanket = along("blanket", [(1.22, 2.99), (0.80, 2.94), (0.56, 2.60), (0.41, 1.45), (-1.03, 1.50), (-1.33, 1.37), (-1.40, 1.00), (-1.385, 0.46),
                                (-1.30, 0.46), (0.95, 1.00)], 0.72, 2.08, "blanket")
    def cushion(name, x, y, z, turn, lean):
        ring = lambda r, z: [(-r, -r, z), (r, -r, z), (r, r, z), (-r, r, z)]
        shape = loft(name, [ring(0.36, -0.17), ring(0.55, 0.0), ring(0.36, 0.17)], name, split=True)
        return moved(shape, Matrix.Translation((x, y, z)) @ Matrix.Rotation(math.radians(turn), 4, "Y") @ Matrix.Rotation(math.radians(lean), 4, "X"))
    # Of two halves that share their pixels, the first one is painted. That is the half without the blanket and its shadow.
    return {"meshes": {"Home": [box("base", (-2.54, 0.10, -1.20), (2.54, 0.90, 1.36), "base"),
                                box("feet", (-3.05, 0, -1.17), (3.05, 0.12, 1.2), "feet"), mirrored(seat), seat, back, arm, mirrored(arm), blanket,
                                cushion("one", -1.92, 1.96, 0.10, 16, 14), cushion("two", 2.02, 2.02, 0.02, -20, 16)]}, "models": {"sofa": ("Home",)},
            "sizes": {"base.front": 0.7, "base": 0.03, "feet.front": 0.15, "feet": 0.03, "seat.side0": 0.03, "seat.side5": 0.03, "seat.start": 0.15,
                      "seat.end": 0.03, "back.side0": 0.7, "back.side4": 0.05, "back.side5": 0.03, "back.side3": 0.5, "back.start": 0.06, "back.end": 0.06,
                      "arm.side0": 0.45, "arm.side5": 0.7, "arm.side6": 0.03, "arm.end": 0.1, "blanket.side0": 1.2, "blanket.side7": 0.03,
                      "blanket.side8": 0.03, "blanket.side9": 0.03, "blanket.start": 0.25, "blanket.end": 0.25, "blanket": 1.35,
                      "one.start": 1.3, "one.end": 0.2, "two.start": 1.3, "two.end": 0.2, "one": 0.9, "two": 0.9}}


def cord(some, base=RUST, seed=1040):
    """Corduroy: fine ribs, dark in the folds, rubbed pale where people sit and lean."""
    x, y, z = some.place.T
    up = some.normal[:, 1] > 0.6
    rib = 0.5 + 0.5 * np.sin(np.where(np.abs(some.normal[:, 0]) > 0.7, z, x) * 6.283 / 0.105)
    coat = Coat(some, rgb(base) * (0.80 + 0.16 * rib + 0.22 * clouds(some.place, 0.7, seed))[:, None])
    coat.add(rgb("#C98A5E"), 0.42 * up * smooth(0.40, 0.75, clouds(some.place, 0.9, seed + 1)))
    coat.add(rgb("#D9A277"), 0.45 * smooth(0.16, 0.0, some.edge + 0.10 * clouds(some.place, 0.2, seed + 2)))
    coat.add(rgb("#2C140C"), 0.45 * smooth(0.14, 0.0, some.corner))
    return coat.shade(0.34 + 0.66 * some.light)


def sofa(some):
    """The back has a seam in its middle and two rows of buttons."""
    x, y, z = some.place.T
    coat = cord(some)
    look = some.on("back.side0")
    coat.add(rgb("#2C140C"), 0.6 * look * smooth(0.05, 0.01, np.abs(x)))
    for a in (0.80, 1.72):
        far = np.hypot(np.abs(x) - a, (y - 2.12) * 0.98)
        coat.add(rgb("#2C140C"), 0.55 * look * smooth(0.26, 0.05, far)).add(rgb("#6A3421"), look * smooth(0.065, 0.050, far)).add(rgb("#C98A5E"),
            0.6 * look * smooth(0.03, 0.01, np.hypot(np.abs(x) - a, y - 2.14)))
    return coat


def base(some):
    """A braided edge with fringes along the floor."""
    x, y, _ = some.place.T
    coat = cord(some, seed=1044)
    look = some.normal[:, 2] < -0.7
    fringe = look * (y < 0.42)
    coat.add(rgb("#C09A5A") * (0.55 + 0.45 * np.abs(np.sin(x * 34)))[:, None], fringe * 0.9)
    return coat.add(rgb("#D9BC82"), look * smooth(0.05, 0.03, np.abs(y - 0.43)))


def blanket(some):
    """Squares, each crocheted in rings around its middle, and dark brown between them."""
    x = some.place[:, 0]
    # How far a place is along the blanket, from the back's top down to the hanging end
    line = np.array([(1.22, 2.99), (0.80, 2.94), (0.56, 2.60), (0.41, 1.45), (-1.03, 1.50), (-1.33, 1.37), (-1.40, 1.00), (-1.385, 0.46)])
    p, best, down = some.place[:, [2, 1]], np.full(some.count, 9.0), np.zeros(some.count)
    start = 0.0
    for a, b in zip(line, line[1:]):
        way, long = b - a, np.hypot(*(b - a))
        k = np.clip((p - a) @ way / long**2, 0, 1)
        far = np.hypot(*(p - a - k[:, None] * way).T)
        down = np.where(far < best, start + k * long, down)
        best = np.minimum(best, far)
        start += long
    i, j = np.floor((x - 0.72) / SQUARE).astype(int), np.floor(down / SQUARE).astype(int)
    a, b = ((x - 0.72) / SQUARE % 1.0 - 0.5) * 2, (down / SQUARE % 1.0 - 0.5) * 2
    r = np.maximum(np.maximum(np.abs(a), np.abs(b)), (np.abs(a) + np.abs(b)) * 0.72)
    four = np.stack([rgb(c) for c in CREW])
    one, two = four[(i + 2 * j) % 4], four[(i + 2 * j + 1 + (j % 2)) % 4]
    colour = np.where((r < 0.24)[:, None], two * 1.15, np.where((r < 0.46)[:, None], rgb("#EADFC4"), np.where((r < 0.80)[:, None], one * 1.12, rgb("#EADFC4"))))
    knot = 0.86 + 0.20 * coats.noise(some.place, 0.045, 1048)
    coat = Coat(some, np.clip(colour, 0, 1) * knot[:, None])
    coat.add(rgb("#3A261B"), 0.85 * smooth(0.90, 0.95, np.maximum(np.abs(a), np.abs(b))))
    return coat.shade(0.40 + 0.60 * some.light)


def cushion(name, back, seed):
    def paint(some):
        """In the middle a star, stitched in cream."""
        coat = cloth(some, back, seed, 0.4)
        x, y = some.spot[:, 0], some.spot[:, 1]
        look = some.on(name + ".start")
        turn, r = np.arctan2(y, x), np.hypot(x, y)
        star = r * (1 + 0.42 * np.cos(8 * turn))
        coat.add(rgb("#EADFC4"), 0.9 * look * smooth(0.245, 0.225, star)).add(rgb(back), look * smooth(0.115, 0.10, star)).add(rgb("#EADFC4"), look * smooth(0.045, 0.035, r))
        return coat.add(rgb("#EADFC4"), 0.8 * smooth(0.045, 0.030, some.edge) * (np.abs(some.normal[:, 2]) < 0.99))
    return paint


SURFACES = {"cord": sofa, "base": base, "feet": lambda some: Coat(some, rgb("#1E1612") * np.ones((some.count, 1))), "blanket": blanket,
            "one": cushion("one", CREW[2], 1050), "two": cushion("two", CREW[3], 1052)}
