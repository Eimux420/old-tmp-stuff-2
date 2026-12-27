"""What hangs on the walls: the photo of Halvor's crew of 1979 (3 x 2.2 studs), the one of his Kettu (2.4 x 1.8), the pennant of that
year's Ice Cup (2.8 x 1.5) and the calendar of 1995 (1.4 x 2).

Each has its zero point in the middle of its back, on the wall's face, and reaches from there to minus z. The photos are small pictures
of our own models: `photos_home.py` takes them.
"""

import sys

sys.dont_write_bytecode = True

import os

import numpy as np

from home_paint import CREAM, CREW, INK, RED, cloth, pine
from shared import MODELS, box, loft, prism
from shop_paint import written
from textures import Coat, Photo, clouds, grey, mix, rgb, smooth

HOME = os.path.join(MODELS, "textures", "home")
# A photo on its paper: half its width, its upper and its lower edge, and the words on the white strip below
CREW_PHOTO, KETTU_PHOTO = (1.28, 0.88, -0.72), (1.00, 0.70, -0.542)


def frame(name, wide, high, bar):
    """A frame that slopes inward to its picture."""
    ring = lambda w, h, z: [(-w, -h, z), (w, -h, z), (w, h, z), (-w, h, z)]
    return loft(name, [ring(wide / 2, high / 2, 0), ring(wide / 2, high / 2, -0.12), ring(wide / 2 - bar, high / 2 - bar, -0.055)], "frame",
                ends=("frame", name), split=True)


def build():
    flag = prism("flag", [(1.30, 0.70, -0.075), (1.30, -0.70, -0.075), (-1.40, 0.0, -0.075)], (0, 0, 0.045), "flag")
    return {"meshes": {"crew/Home": [frame("crew", 3.0, 2.2, 0.17)], "kettu/Home": [frame("kettu", 2.4, 1.8, 0.15)],
                       "pennant/Home": [flag, box("rod", (1.27, -0.75, -0.1), (1.40, 0.75, -0.0), "rod")],
                       "calendar/Home": [box("card", (-0.7, -1.0, -0.045), (0.7, 1.0, 0), "card"),
                                         box("pad", (-0.63, -0.94, -0.1), (0.63, -0.03, -0.045), "pad")]},
            "models": {"photo_crew": ("crew/Home",), "photo_kettu": ("kettu/Home",), "ice_cup_pennant": ("pennant/Home",), "calendar_1995": ("calendar/Home",)},
            "sizes": {"crew.start": 0.02, "kettu.start": 0.02, "crew.end": 1.0, "kettu.end": 1.0, "crew.side": 0.45, "kettu.side": 0.45,
                      "flag.back": 0.03, "flag.front": 0.75, "flag.side": 0.2, "rod.back": 0.05, "rod": 0.3,
                      "card.front": 1.15, "card": 0.1, "pad.front": 1.25, "pad.back": 0.03, "pad": 0.2}}


def old(colour, faded=1.0):
    """Sixteen years on a wall: warmer, paler, with less contrast."""
    light = grey(colour)
    colour = mix(colour, np.stack([light * 1.10, light, light * 0.80], 1), 0.30 * faded)
    return np.clip(0.09 * faded + colour * (1 - 0.17 * faded) * np.array([1.03, 0.99, 0.90]), 0, 1)


def photo(name, place, words, high):
    half, top, low = place

    def paint(some):
        """A print with a white edge. Somebody wrote on it below."""
        x, y = -some.place[:, 0], some.place[:, 1]
        coat = Coat(some, rgb("#EFE7D3") * (0.95 + 0.06 * clouds(some.place, 0.7, 1200))[:, None])
        source = Photo(os.path.join(HOME, name + ".png"))
        k = source.wide / (2 * half)
        inside = (np.abs(x) < half) & (y < top) & (y > low)
        coat.add(old(source.at((x + half) * k, (top - y) * k, 1)), inside)
        written(coat, x, y - (low - 0.105), words, high, high * 0.17, "#3B4668", soft=0.006, wobble=0.012, seed=1202)
        # The glass is dusty in its corners.
        return coat.add(rgb("#C9BC9C"), 0.35 * smooth(0.16, 0.0, some.corner + 0.10 * clouds(some.place, 0.3, 1204))).shade(0.72 + 0.28 * some.light)
    return paint


def flag(some):
    """Blue felt with a cream edge. It narrows, and so do its words."""
    x, y = -some.place[:, 0], some.place[:, 1]
    coat = cloth(some, "#2F4A6B", 1206, 0.5)
    look = some.on("flag.front")
    x = np.where(look, x, 99.0)
    half = 0.70 * (1.40 - x) / 2.70
    coat.add(rgb(CREAM), look * smooth(0.075, 0.060, half - np.abs(y)) * smooth(0.0, 0.015, half - np.abs(y) - 0.012))
    written(coat, x + 0.52, y - 0.095, "ICE CUP", 0.27, 0.058, CREAM, soft=0.012, wobble=0.004, seed=1208)
    written(coat, x + 0.52, y + 0.185, "FROSTVIK 1979", 0.135, 0.028, "#E0813A", soft=0.010, wobble=0.004, seed=1210)
    # A snowflake towards its point
    a, b = x - 0.62, y - 0.01
    r, turn = np.hypot(a, b), np.arctan2(b, a)
    return coat.add(rgb(CREAM), look * smooth(0.028, 0.014, r * np.abs(np.sin(3 * turn)) * 0.55) * smooth(0.135, 0.12, r))


def card(some):
    """The shop gives such a calendar to everybody. Over the months it has a picture of the village."""
    x, y = -some.place[:, 0], some.place[:, 1]
    coat = Coat(some, rgb("#EDE3C8") * (0.95 + 0.06 * clouds(some.place, 0.5, 1212))[:, None])
    look = some.on("card.front")
    source = Photo(os.path.join(HOME, "village.png"))
    half, top = 0.61, 0.76
    k = source.wide / (2 * half)
    inside = look & (np.abs(x) < half) & (y < top) & (y > 0.0)
    coat.add(old(source.at((x + half) * k, (top - y) * k, 1), 0.45), inside)
    written(coat, np.where(look, x, 99.0), y - 0.865, "MIRJA'S SHOP", 0.105, 0.022, RED, soft=0.006)
    coat.add(rgb("#4A3E30"), look * smooth(0.030, 0.022, np.hypot(x, y - 0.965)))
    return coat.shade(0.70 + 0.30 * some.light)


def pad(some):
    """All twelve months of 1995, with one day in a red ring."""
    x, y = -some.place[:, 0], some.place[:, 1]
    look = some.on("pad.front")
    coat = Coat(some, rgb("#F3ECDA") * (0.96 + 0.05 * clouds(some.place, 0.4, 1214))[:, None])
    x = np.where(look, x, 99.0)
    written(coat, x, y + 0.145, "1995", 0.135, 0.028, RED, soft=0.006, gap=0.4)
    # Four months in each row: a dark bar with its name, and under it five weeks of seven days
    wide, high = 0.295, 0.215
    column, row = np.floor((x + 0.59) / wide), np.floor((-y - 0.245) / high)
    a, b = (x + 0.59) % wide - wide / 2, (-y - 0.245) % high
    here = look * (column >= 0) * (column < 4) * (row >= 0) * (row < 3)
    coat.add(rgb(CREW[1]), 0.85 * here * smooth(0.006, 0.0, np.maximum(np.abs(a) - 0.125, np.abs(b - 0.022) - 0.013)))
    day, week = np.floor((a + 0.126) / 0.036), np.floor((b - 0.052) / 0.030)
    dot = np.maximum(np.abs((a + 0.126) % 0.036 - 0.018) - 0.009, np.abs((b - 0.052) % 0.030 - 0.015) - 0.007)
    first = (column + 4 * row) * 3 % 7
    number = week * 7 + day - first
    days = here * (day >= 0) * (day < 7) * (week >= 0) * (week < 5) * (number >= 0) * (number < 30)
    coat.add(np.where((day == 6)[:, None], rgb(RED), rgb(INK)), 0.75 * days * smooth(0.004, -0.004, dot))
    ring = np.hypot(x - 0.17, y + 0.36)
    coat.add(rgb("#C22A20"), look * smooth(0.014, 0.007, np.abs(ring - 0.036)))
    return coat.shade(0.72 + 0.28 * some.light)


SURFACES = {"frame": lambda some: pine(some, "#6E4526", 1216, worn=0.7), "crew": photo("crew", CREW_PHOTO, "HALVOR AND HIS CREW 1979", 0.105),
            "kettu": photo("kettu", KETTU_PHOTO, "HALVOR'S KETTU 1979", 0.100),
            "flag": flag, "rod": lambda some: pine(some, "#A97B49", 1218), "card": card, "pad": pad}
