"""The wall shelf of the kitchen, 3.6 x 2 x 0.8 studs, and the phone on the wall, 1 x 1.6 x 0.6.

Both hang on a wall. Their zero point is in the middle of their back, on the wall's face, and they reach from there to minus z.
On the shelf's hooks hang two pans and two ladles.
"""

import sys

sys.dont_write_bytecode = True

import math

import numpy as np

import coats
from home_paint import BLUE, INK, glaze, pine
from shared import box, lathe, loft, prism
from shop_paint import written
from textures import Coat, clouds, rgb, smooth

# The jars on the shelf: a word, its x, its width and height, and its colour
JARS = (("TEA", 1.28, 0.40, 0.34, "#566E46"), ("SALT", 0.80, 0.36, 0.38, "#E6D9B4"), ("OATS", 0.30, 0.42, 0.40, "#93402F"))


def pan(name, x, r, surface):
    """A pan as it hangs: we see into it. Its handle is above."""
    y, z = -0.96 + r, -0.10
    disc = lathe(name, ((0, r * 0.82), (0.14, r)), 8, (("side", "strip", surface),), at=(x, y, z), axis=(0, 0, -1), caps=(("back", surface), ("face", surface)))
    grip = box(name + "grip", (x - 0.055, y + r * 0.8, z - 0.115), (x + 0.055, 0.27, z - 0.06), surface)
    return [disc, grip]


def ladle(x, low, surface):
    """A long spoon. The bowl hangs below."""
    ring = lambda y, r, z: [(x - r, y, z - r * 0.5), (x + r, y, z - r * 0.5), (x + r, y, z + r * 0.4), (x - r, y, z + r * 0.4)]
    return [box(surface + "stem", (x - 0.03, low + 0.14, -0.16), (x + 0.03, 0.26, -0.12), surface),
            loft(surface + "bowl", [ring(low, 0.085, -0.15), ring(low + 0.19, 0.155, -0.15)], surface)]


def shelf():
    brackets = [prism("arm", [(x, 0.50, -0.02), (x, 0.50, -0.62), (x, -0.06, -0.02)], (0.10, 0, 0), "plank") for x in (-1.66, 1.56)]
    jars = [box(word.lower(), (x - wide / 2, 0.605, -0.58), (x + wide / 2, 0.60 + high, -0.18), "jar", top=(0.02, 0.02)) for word, x, wide, high, _ in JARS]
    bowls = lathe("bowls", ((0, 0.17), (0.30, 0.34)), 6, (("side", "strip", "bowls"),), at=(-0.80, 0.605, -0.40), axis=(0, 1, 0),
                  caps=(("foot", "bowls"), ("in", "bowls")))
    return [box("plank", (-1.8, 0.50, -0.8), (1.8, 0.60, 0), "plank"), box("strip", (-1.78, 0.18, -0.09), (1.78, 0.38, 0), "strip"), *brackets, *jars, bowls,
            *pan("iron", 1.02, 0.46, "ironpan"), *pan("copper", 0.12, 0.36, "copperpan"), *ladle(-0.66, -0.80, "tinned"), *ladle(-1.18, -0.66, "blueware")]


def phone():
    """Black, with a dial. The receiver lies on its fork above, and its cord hangs in a bow."""
    y, z = 0.44, -0.58
    receiver = prism("receiver", [(0.48, y - 0.04, z), (0.50, y + 0.20, z), (0.30, y + 0.34, z), (-0.30, y + 0.34, z), (-0.50, y + 0.20, z),
                                  (-0.48, y - 0.04, z), (-0.26, y + 0.14, z), (0.26, y + 0.14, z)], (0, 0, 0.26), "bakelite")
    ring = lambda x, y, z: [(x - 0.03, y, z - 0.02), (x + 0.03, y, z - 0.02), (x, y, z + 0.03)]
    cord = loft("cord", [ring(0.44, 0.42, -0.45), ring(0.47, -0.40, -0.28), ring(0.36, -0.77, -0.18), ring(0.22, -0.66, -0.16)], "cord")
    dial = lathe("dial", ((0, 0.33), (0.07, 0.27)), 8, (("face", "disc", "dial"),), at=(0, -0.12, -0.425), axis=(0, 0.143, -1),
                 caps=(("foot", "dial"), ("face", "dial")))
    return [loft("set", [[(-0.40, -0.70, -0.52), (0.40, -0.70, -0.52), (0.40, -0.70, 0), (-0.40, -0.70, 0)],
                         [(-0.34, 0.42, -0.36), (0.34, 0.42, -0.36), (0.34, 0.42, 0), (-0.34, 0.42, 0)]], "bakelite"),
            box("fork", (-0.22, 0.40, -0.52), (0.22, 0.585, -0.12), "bakelite"), receiver, dial, cord]


def build():
    return {"meshes": {"shelf/Home": shelf(), "Phone": phone()}, "models": {"kitchen_shelf": ("shelf/Home",), "house_phone": ("Phone",)},
            "sizes": {"plank.back": 0.03, "plank": 0.8, "strip.back": 0.03, "strip": 0.9, "arm.side": 0.6, "arm": 0.7, "tea.front": 2.0,
                      "salt.front": 2.0, "oats.front": 2.0, "tea.back": 0.05, "salt.back": 0.05, "oats.back": 0.05, "tea": 0.7, "salt": 0.7, "oats": 0.7,
                      "iron.back": 0.05, "copper.back": 0.05, "irongrip": 0.8, "coppergrip": 0.8, "iron": 1.2, "copper": 1.2, "bowls.foot": 0.05,
                      "tinned": 0.8, "blueware": 0.8,
                      "receiver": 1.1, "set.start": 0.1, "set.end": 0.4, "set.side": 0.9, "fork": 0.5, "dial.foot": 0.05, "dial": 2.2, "cord": 0.8}}


def strip(some):
    """The board with the hooks. They are painted: two for the pans, two for the ladles, and two that are free."""
    x, y, _ = some.place.T
    coat = pine(some, "#B08048", 1150)
    look = some.normal[:, 2] < -0.7
    for at in (1.02, 0.12, -0.20, -0.66, -1.18, -1.56, 1.56):
        far = np.maximum(np.abs(x - at) - 0.018, np.abs(y - 0.265) - 0.055)
        coat.add(rgb("#1E1814"), look * smooth(0.012, 0.0, far)).add(rgb("#1E1814"), look * smooth(0.034, 0.026, np.hypot(x - at, y - 0.215)))
    return coat


def jar(some):
    x, y, _ = some.place.T
    coat = Coat(some, np.ones((some.count, 3)))
    for word, at, wide, high, colour in JARS:
        here = np.abs(x - at) < wide / 2 + 0.02
        coat.add(rgb(colour) * (0.90 + 0.14 * clouds(some.place, 0.25, 1152))[:, None], here)
        look = here * (some.normal[:, 2] < -0.7)
        written(coat, np.where(look, at - x, 99.0), y - 0.60 - high * 0.47, word, 0.090, 0.020, INK if word == "SALT" else "#F0E6CC", soft=0.006)
        coat.add(rgb("#B08048"), here * (y > 0.60 + high - 0.055))
    return coat.add(rgb("#1E1814"), 0.4 * smooth(0.014, 0.0, some.edge)).shade(0.5 + 0.5 * some.light)


def bowls(some):
    """Three bowls in each other, each with another edge."""
    y = some.place[:, 1] - 0.605
    coat = glaze(some, "#EDE7D6", 1154)
    side = np.abs(some.normal[:, 1]) < 0.7
    for high, colour in ((0.285, BLUE), (0.215, "#93402F"), (0.145, "#C08A35")):
        coat.add(rgb(colour), 0.9 * side * smooth(0.018, 0.010, np.abs(y - high)))
    r = np.hypot(some.spot[:, 0], some.spot[:, 1])
    return coat.add(rgb("#6A6252"), 0.6 * some.on("bowls.in") * smooth(0.30, 0.10, r)).add(rgb(BLUE), some.on("bowls.in") * smooth(0.285, 0.30, r))


def pan_paint(name, base, inside, shine):
    def paint(some):
        """The inside of a pan has rings from the spoon, and its edge is bright."""
        x, y = some.spot[:, 0], some.spot[:, 1]
        face = some.on(name + ".face")
        r = np.hypot(x, y)
        big = r[face].max() if face.any() else 1.0
        coat = Coat(some, rgb(base) * (0.82 + 0.30 * clouds(some.place, 0.35, 1156))[:, None])
        coat.add(rgb(inside), face * smooth(big * 0.84, big * 0.80, r)).add(rgb("#120E0C"), 0.55 * face * smooth(0.05, 0.0, np.abs(r - big * 0.83)))
        coat.add(rgb(shine), 0.35 * face * smooth(0.5, 0.9, 0.5 + 0.5 * np.sin(r * 70)) * (r < big * 0.8)).add(rgb(shine), 0.55 * smooth(0.02, 0.0, some.edge))
        # Light falls on it from the window beside it.
        coat.add(rgb(shine), 0.40 * face * smooth(0.22, 0.0, np.abs(x * 0.8 + y * 0.6 - 0.10)) * (r < big * 0.8))
        return coat.shade(0.55 + 0.45 * some.light)
    return paint


def set_(some):
    """Black bakelite: nearly black, with soft light on its edges."""
    coat = Coat(some, rgb("#26262A") * (0.85 + 0.35 * clouds(some.place, 0.35, 1160))[:, None])
    coat.add(rgb("#7C8089"), 0.40 * smooth(0.026, 0.0, some.edge)).add(rgb("#5E626B"), 0.25 * (some.normal[:, 1] > 0.5))
    return coat.shade(0.55 + 0.45 * some.light)


def dial(some):
    """Ten finger holes with their numbers, and a paper disc in the middle."""
    x, y = -some.place[:, 0], some.place[:, 1] + 0.12
    face = some.on("dial.face")
    r, turn = np.hypot(x, y), np.arctan2(y, x)
    coat = Coat(some, rgb("#D9DCDD") * (0.88 + 0.14 * clouds(some.place, 0.2, 1162))[:, None])
    coat.add(rgb("#2A2A2E"), face * smooth(0.285, 0.295, r))
    for k in range(10):
        way = math.radians(60 + 30 * k)
        a, b = x - 0.200 * math.cos(way), y - 0.200 * math.sin(way)
        coat.add(rgb("#5B5E63"), face * smooth(0.046, 0.040, np.hypot(a, b))).add(rgb("#F4EFE0"), face * smooth(0.038, 0.032, np.hypot(a, b)))
        written(coat, np.where(face, a, 99.0), b, str((k + 1) % 10), 0.040, 0.010, INK, soft=0.004)
    coat.add(rgb("#F4EFE0"), face * smooth(0.115, 0.107, r)).add(rgb("#5B5E63"), face * smooth(0.010, 0.004, np.abs(r - 0.115)))
    for high, half in ((0.022, 0.065), (-0.022, 0.045)):
        coat.add(rgb("#41527A"), 0.8 * face * smooth(0.010, 0.005, np.abs(y - high - 0.005 * np.sin(x * 160))) * (np.abs(x) < half))
    # The small hook that stops the finger
    return coat.add(rgb("#4A4C50"), face * smooth(0.016, 0.010, np.abs(y + 0.55 * x - 0.02)) * (x > 0.20) * (r < 0.31))


SURFACES = {
    "plank": lambda some: pine(some, "#B08048", 1164), "strip": strip, "jar": jar, "bowls": bowls,
    "ironpan": pan_paint("iron", "#2B2C30", "#3A3B40", "#8D939B"), "copperpan": pan_paint("copper", "#B4643A", "#C9A78A", "#F6CBA4"),
    "tinned": lambda some: coats.metal(some, "#AEB4B8", 1166, rust=0.05), "blueware": lambda some: glaze(some, "#3F6684", 1168, 0.6), "bakelite": set_,
    "dial": dial, "cord": lambda some: Coat(some, rgb("#232327") * (0.7 + 0.6 * (np.sin(some.spot[:, 1] * 120) > 0))[:, None]),
}
