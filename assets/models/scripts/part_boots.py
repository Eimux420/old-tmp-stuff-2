"""Four pairs of winter boots on a low tray, 5 x 1.1 x 1.1 studs, and the small rug of the bedrooms, 5.6 x 0.06 x 3.4.

Both lie on the floor around their middle. Each pair has the colour of a bed. The tips of the boots point to minus z.
"""

import sys

sys.dont_write_bytecode = True

import math

import numpy as np
from mathutils import Matrix

import coats
from home_paint import CREW
from shared import box, mirrored, moved, prism
from textures import Coat, clouds, rgb, smooth

# The middle of each pair, how far its boots are from it, and how far each is turned. Each stands under the coat of its colour (`jackets`).
PAIRS = ((-1.86, 0.25, 3, -2), (-0.64, 0.25, -5, 6), (0.62, 0.26, 2, -9), (1.86, 0.25, 5, 1))


def boot(number):
    """One boot from its side. The other one of the pair is its mirror image."""
    side = ((0.38, 0.07), (-0.47, 0.07), (-0.46, 0.30), (-0.10, 0.50), (-0.06, 1.06), (0.36, 1.10))
    return prism(f"boot{number}", [(-0.17, y, z) for z, y in side], (0.34, 0, 0), f"boot{number}")


def boots():
    shapes = [box("tray", (-2.5, 0, -0.55), (2.5, 0.09, 0.55), "tray", top=(0.02, 0.02))]
    for number, (x, off, left, right) in enumerate(PAIRS):
        for shape, s, turn in ((boot(number), 1, left), (mirrored(boot(number)), -1, right)):
            shapes.append(moved(shape, Matrix.Translation((x + s * off, 0, 0.01)) @ Matrix.Rotation(math.radians(turn), 4, "Y")))
    return shapes


def build():
    return {"meshes": {"boots/Home": boots(), "rug/Home": [box("mat", (-2.8, 0, -1.7), (2.8, 0.06, 1.7), "mat")]},
            "models": {"boots": ("boots/Home",), "small_rug": ("rug/Home",)},
            "sizes": {"tray.bottom": 0.02, "tray.top": 0.6, "tray": 0.5, "boot": 0.95, "mat.top": 0.72, "mat.bottom": 0.02, "mat": 0.3}}


def boot_paint(number):
    def paint(some):
        """Rubber around the foot, cloth in the colour of a bed above it, and a grey felt edge."""
        y = some.place[:, 1]
        z = some.place[:, 2]
        coat = Coat(some, rgb(CREW[number]) * (0.98 + 0.20 * clouds(some.place, 0.25, 1220 + number))[:, None])
        foot = smooth(0.012, -0.012, y - 0.43 - 0.06 * np.sin(z * 5))
        coat.add(rgb(CREW[number]) * 0.42 + 0.10, foot).add(rgb("#EDE4CE"), 0.7 * smooth(0.020, 0.010, np.abs(y - 0.45 - 0.06 * np.sin(z * 5))))
        # The sole has a tread.
        coat.add(rgb("#1F1D1C"), smooth(0.012, -0.012, y - 0.17 + 0.025 * (np.sin(z * 60) > 0)))
        # A white stripe, and laces before
        coat.add(rgb("#EDE4CE"), 0.85 * smooth(0.034, 0.022, np.abs(y - 0.76)))
        front = (some.normal[:, 2] < -0.5) * (y > 0.45)
        coat.add(rgb("#EDE4CE"), 0.6 * front * smooth(0.36, 0.46, np.abs((y / 0.11) % 1.0 - 0.5)) * (y < 0.94))
        felt = smooth(0.95, 0.965, y)
        coat.add(rgb("#A7A297") * (0.86 + 0.28 * coats.noise(some.place, 0.05, 1226))[:, None], felt)
        # Above it is open and dark.
        coat.add(rgb("#231D1A"), (some.normal[:, 1] > 0.8) * smooth(0.02, 0.05, some.edge) * (y > 1.0))
        # Salt and dried snow
        coat.add(rgb("#DDE0DF"), 0.35 * smooth(0.62, 0.80, clouds(some.place, 0.16, 1228 + number)) * smooth(0.60, 0.20, y))
        return coat.shade(0.45 + 0.55 * some.light)
    return paint


def tray(some):
    """Black rubber with a raised edge. Melted snow stands on it."""
    x, y, z = some.place.T
    up = some.normal[:, 1] > 0.7
    coat = Coat(some, rgb("#3A3C3F") * (0.85 + 0.25 * clouds(some.place, 0.3, 1230))[:, None])
    rim = np.minimum(2.48 - np.abs(x), 0.53 - np.abs(z))
    coat.add(rgb("#16171A"), 0.7 * up * smooth(0.10, 0.075, rim) * smooth(0.045, 0.060, rim)).add(rgb("#7E8286"), 0.5 * smooth(0.05, 0.0, rim))
    pool = clouds(some.place, 0.45, 1232)
    return coat.add(rgb("#8FA6B3"), 0.55 * up * smooth(0.56, 0.60, pool) * (rim > 0.1)).add(rgb("#DDE8EE"),
                                                                                            0.6 * up * smooth(0.015, 0.0, np.abs(pool - 0.60)) * (rim > 0.1))


def mat(some):
    """Woven from old clothes like the big rug, in stripes, with fringes at both ends."""
    x, y, z = some.place.T
    codes = ("#D8C79C", "#8E3B2E", "#3F5E77", "#D8C79C", "#C18A3A", "#5B6E4B", "#2F3F4C", "#D8C79C", "#8E3B2E", "#6E4A5A", "#C18A3A")
    number = np.floor((np.abs(x) + 0.02 * np.sin(z * 6 + x)) / 0.215).astype(int)
    coat = Coat(some, np.stack([rgb(c) for c in codes])[number % len(codes)])
    coat.colour *= (0.80 + 0.35 * coats.noise(some.place * (1, 1, 0.25), 0.10, 1234))[:, None]
    coat.add(rgb("#1E1712"), 0.3 * coats.lines(z / 0.16, 0.35))
    end = np.abs(x) > 2.52
    thread = 0.5 + 0.5 * np.sin(z * 58)
    coat.add(rgb("#D8C79C") * (0.45 + 0.55 * smooth(0.2, 0.6, thread))[:, None], end)
    return coat.add(rgb("#7A5A36"), 0.7 * smooth(0.03, 0.01, np.abs(np.abs(x) - 2.52)))


SURFACES = {**{f"boot{k}": boot_paint(k) for k in range(4)}, "tray": tray, "mat": mat}
