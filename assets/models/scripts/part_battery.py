"""battery_std: a 45 Ah starter battery on its tray, with our own label."""

import sys

sys.dont_write_bytecode = True

import numpy as np

from coats import hexagon, metal, photo
from shared import box, post
from textures import Coat, clouds, grey, noise, rgb, smooth, text, text_width

POLE = (0.245, 0.575, -0.19)
# How far in front of its pole the bolt of a cable clamp sits.
AHEAD = 0.072
CAPS = [(-0.25 + 0.1 * k, 0.03) for k in range(6)]


def build():
    """The label looks to the front of the car. The plus pole is on the car's left."""
    x, y, z = POLE
    case = box("case", (-0.35, 0.02, -0.275), (0.35, 0.48, 0.275), "case", front="label")
    foot = box("foot", (-0.37, 0, -0.305), (0.37, 0.07, 0.305), "case", top=(0.02, 0.03))
    lid = box("lid", (-0.38, 0.47, -0.32), (0.38, y, 0.32), "case", top=(0.018, 0.018), top_side="lid")
    strip = box("strip", (-0.31, 0.565, -0.045), (0.31, 0.625, 0.105), "case", top=(0.012, 0.012),
                top_side="caps")
    poles = [post("pole", (s * x, 0.565, z), (0, 1, 0), 0.040, 0.10, 5, "lead", end=0.034) for s in (-1, 1)]
    grips = [
        box("grip", (s * x - 0.07, 0.585, z - 0.115), (s * x + 0.07, 0.640, z + 0.075), "grip", top=(0.008, 0.008))
        for s in (-1, 1)
    ]
    # A flat bar holds the battery's foot down on its tray.
    bar = box("bar", (-0.13, 0.04, -0.32), (0.13, 0.10, -0.262), "bar", top=(0.02, 0.0))
    bolt = post("bolt", (0, 0.095, -0.288), (0, 1, 0), 0.032, 0.03, 6, "nut")
    return {
        "meshes": {"Battery": [case, foot, lid, strip, *poles, *grips, bar, bolt]},
        "sizes": {"case.bottom": 0.1, "case.top": 0.1, "foot.bottom": 0.4, "foot.top": 0.1,
                  "lid.bottom": 0.35, "strip.bottom": 0.1, "pole.foot": 0.1, "grip.top": 1.6, "grip.bottom": 0.2,
                  "bar.bottom": 0.2, "bar.back": 0.2, "bolt.foot": 0.2, "case.back": 0.8},
        # The clamp of the plus cable, the one of the minus cable, and the bar.
        "bolts": [(-x, 0.640, z - AHEAD), (x, 0.640, z - AHEAD), (0, 0.125, -0.288)],
    }


def paint_case(some):
    """Black hard rubber: grey where hands and tools rubbed it, dust on top."""
    grain = grey(some.photo(photo["rubber"], 9.0, (1.1, 1.4))) / 0.13
    coat = Coat(some, rgb("#2C2D30") * np.clip(grain, 0.7, 1.4)[:, None])
    spots = clouds(some.place, 0.14, 31)
    coat.add(rgb("#8B8A86"), 0.55 * smooth(0.022, 0.0, some.edge + 0.018 * spots))
    coat.add(rgb("#8A7C69"), 0.42 * smooth(0.4, 0.8, spots) * (0.35 + 0.65 * (some.normal[:, 1] > 0.6)))
    return coat.shade(0.35 + 0.65 * some.light)


def paint_lid(some):
    """The lid's top: a red and a blue ring for plus and minus, white crust around the poles."""
    coat = paint_case(some)
    x, z = some.place[:, 0], some.place[:, 2]
    crust = clouds(some.place, 0.07, 33)
    for side, colour, sign in ((-1, "#A8322A", "+"), (1, "#2F4F86", "-")):
        px = side * POLE[0]
        r = np.hypot(x - px, z - POLE[2])
        coat.add(rgb(colour), 0.9 * smooth(0.112, 0.104, r))
        coat.add(rgb("#D9DAD2"), 0.75 * smooth(0.13, 0.06, r + 0.09 * crust))
        # Seen from the front of the car, so x runs to the left.
        mark = text(-(x - px * 0.42) + 0.03, -(z - POLE[2]) + 0.05, sign, 0.10, 0.022)
        coat.add(rgb("#D8D4C6"), 0.85 * smooth(-0.004, 0.004, mark))
    return coat.shade(0.55 + 0.45 * some.light)


def paint_caps(some):
    """Six screw caps for the acid."""
    coat = paint_case(some)
    x, z = some.place[:, 0], some.place[:, 2]
    for cx, cz in CAPS:
        r = np.hypot(x - cx, z - cz)
        coat.add(rgb("#0D0C0C"), 0.8 * smooth(0.047, 0.041, r))
        coat.add(rgb("#BF9A3A") * (0.8 + 0.4 * noise(some.place, 0.05, 35))[:, None], smooth(0.040, 0.035, r))
        slot = np.maximum(np.abs(x - cx) - 0.022, np.abs(z - cz) - 0.006)
        coat.add(rgb("#4A3A16"), 0.85 * smooth(0.004, -0.002, slot))
    return coat


def paint_label(some):
    """The front of the case with an old paper label: NORDIA 12 V."""
    coat = paint_case(some)
    # Seen from the front of the car: x runs to the left, so the text has to run the other way.
    x, y = -some.place[:, 0], some.place[:, 1] - 0.13
    inside = np.minimum(0.29 - np.abs(x), np.minimum(y, 0.29 - y))
    worn = clouds(some.place, 0.09, 37)
    paper = smooth(0.0, 0.006, inside - 0.05 * smooth(0.62, 0.9, worn))
    dirt = np.clip(grey(some.photo(photo["grain"], 2.0)) / 0.40, 0.8, 1.15)[:, None]
    coat.add(np.where((y > 0.125)[:, None], rgb("#23406B"), rgb("#D9D0B8")) * dirt, paper)
    coat.add(rgb("#D9641E"), paper * smooth(0.013, 0.009, np.abs(y - 0.125)))
    left = text_width("NORDIA") * 0.105 / 2
    coat.add(rgb("#E6DFCB"), paper * smooth(-0.003, 0.003, text(x + left, y - 0.158, "NORDIA", 0.105, 0.021)))
    coat.add(rgb("#23406B"), paper * smooth(-0.003, 0.003, text(x + 0.255, y - 0.022, "12 V", 0.075, 0.017)))
    coat.add(rgb("#7A6A52"), 0.45 * paper * smooth(0.5, 0.8, worn))
    return coat.shade(0.5 + 0.5 * some.light)


def paint_grip(some):
    """A cable clamp: the slit between its two ears, and the bolt that pulls them together."""
    coat = metal(some, "#8F9297", 9, rust=0.15, shine=0.4)
    x, z = np.abs(some.place[:, 0]) - POLE[0], some.place[:, 2] - POLE[2]
    top = some.normal[:, 1] > 0.7
    coat.add(rgb("#141210"), 0.9 * top * smooth(0.008, 0.003, np.abs(x)) * (z < -0.03))
    head = hexagon(x, z + AHEAD, 0.034)
    coat.add(rgb("#14110F"), 0.8 * top * smooth(-0.014, 0.0, head))
    coat.add(rgb("#A9ABA9"), top * smooth(-0.002, 0.003, head))
    return coat.add(rgb("#5B5D5E"), 0.7 * top * smooth(0.018, 0.013, np.hypot(x, z + AHEAD)))


SURFACES = {
    "case": paint_case,
    "lid": paint_lid,
    "caps": paint_caps,
    "label": paint_label,
    "lead": lambda some: metal(some, "#8F9297", 9, rust=0.0, shine=0.45),
    "grip": paint_grip,
    "bar": lambda some: metal(some, "#4C4F53", 10, rust=0.35),
}
