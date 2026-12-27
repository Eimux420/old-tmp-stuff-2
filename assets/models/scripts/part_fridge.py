"""A round old fridge, cream white: 2.4 x 5.4 x 2.3 studs. It stands on the floor in its middle, and its back is at z 1.15.

Two magnets hold two papers on its door: what is still to be bought, and a child's picture of the car in the snow.
"""

import sys

sys.dont_write_bytecode = True

import numpy as np

import coats
from home_paint import CREW, RED, glaze
from shared import box, loft
from shop_paint import written
from textures import Coat, clouds, rgb, smooth


def outline(z, inside=0.0, low=0.26):
    """The fridge as one sees it from its front: straight below, round above."""
    w, h = 1.2 - inside, 5.4 - inside
    return [(-w, low + inside, z), (w, low + inside, z), (w, h - 0.62, z), (w - 0.17, h - 0.19, z), (w - 0.60, h, z), (-w + 0.60, h, z),
            (-w + 0.17, h - 0.19, z), (-w, h - 0.62, z)]


def build():
    body = loft("case", [outline(-0.72), outline(1.15)], "case", split=True)
    door = loft("lid", [outline(-0.715, 0.035), outline(-0.93, 0.035), outline(-1.06, 0.14)], "lid")
    grip = box("grip", (-1.03, 3.02, -1.15), (-0.90, 4.02, -1.04), "chrome", bottom=(0.03, 0.02))
    papers = [box("list", (0.10, 3.10, -1.085), (0.62, 3.86, -1.058), "list"), box("drawing", (-0.62, 3.22, -1.085), (0.0, 3.70, -1.058), "drawing")]
    return {"meshes": {"Fridge": [body, door, grip, *papers, box("foot", (-1.08, 0, -0.66), (1.08, 0.27, 1.05), "rubber")]}, "models": {"fridge": ("Fridge",)},
            "sizes": {"case.side0": 0.03, "case.side1": 0.75, "case.side7": 0.75, "case.side": 0.6, "case.start": 0.03, "case.end": 0.03,
                      "lid.start": 0.03, "lid.side": 0.5, "foot.front": 0.3, "foot": 0.03,
                      "grip.back": 0.1, "grip": 0.8, "list.front": 2.3, "list": 0.2, "drawing.front": 2.3, "drawing": 0.2}}


def enamel(some):
    """Cream enamel, yellow with age, with a few chips and a rusty lower edge."""
    x, y, z = some.place.T
    coat = glaze(some, "#EBE2C8", 1000, 0.5)
    coat.add(rgb("#B08A4E"), 0.22 * smooth(0.55, 0.85, clouds(some.place, 0.9, 1002)))
    return coat.add(rgb("#7A4524"), 0.75 * smooth(0.62, 0.70, clouds(some.place, 0.22, 1004)) * smooth(0.95, 0.30, y))


def case(some):
    """Beside the door the rubber shows that keeps the cold in."""
    return enamel(some).add(rgb("#26272A"), smooth(0.055, 0.035, some.place[:, 2] + 0.72))


def lid(some):
    x, y, _ = some.place.T
    coat = enamel(some)
    look = some.on("lid.end")
    # A chrome strip with a snowflake, and grey around the handle where hands go
    coat.add(rgb("#6B5A3E"), 0.30 * look * smooth(0.60, 0.10, np.hypot((x + 0.80) * 1.1, (y - 3.5) * 0.7) + 0.25 * clouds(some.place, 0.2, 1006)))
    far = np.maximum(np.abs(x) - 0.52, np.abs(y - 4.62) - 0.055)
    coat.add(rgb("#4A4C50"), 0.6 * look * smooth(0.035, 0.0, far)).add(rgb("#C9CDD0"), look * smooth(0.010, -0.010, far)).add((1, 1, 1),
        0.8 * look * (far < 0) * smooth(0.02, 0.0, np.abs(y - 4.635)))
    a, b = x, y - 4.62
    r, turn = np.hypot(a, b), np.arctan2(b, a)
    coat.add(rgb("#41607A"), look * smooth(0.17, 0.155, r)).add(rgb("#E8F0F4"),
                                                                look * smooth(0.03, 0.012, r * np.abs(np.sin(3 * turn)) * 0.62) * smooth(0.14, 0.12, r))
    return coat


def sheet_(some, name, base):
    x, y = some.spot[:, 0], -some.spot[:, 1]
    look = some.on(name + ".front")
    x, y = x - (x[look].min() + x[look].max()) / 2, y - (y[look].min() + y[look].max()) / 2
    return Coat(some, rgb(base) * (0.95 + 0.07 * clouds(some.place, 0.3, 1008))[:, None]), np.where(look, x, 99.0), y, look


def magnet(coat, x, y, high, colour):
    r = np.hypot(x, y - high)
    coat.add(rgb("#3A3226"), 0.5 * smooth(0.085, 0.055, np.hypot(x, y - high + 0.012)))
    return coat.add(rgb(colour), smooth(0.062, 0.054, r)).add((1, 1, 1), 0.6 * smooth(0.022, 0.010, np.hypot(x + 0.018, y - high - 0.018)))


def shopping(some):
    coat, x, y, look = sheet_(some, "list", "#EFE8D2")
    for k in range(9):
        coat.add(rgb("#8FA9B8"), 0.6 * look * smooth(0.007, 0.003, np.abs(y - 0.245 + 0.075 * k)))
    for k, words in enumerate(("MATCHES", "MITTENS", "COFFEE", "FAN BELT")):
        written(coat, x + 0.0, y - 0.18 + 0.112 * k, words, 0.062, 0.013, "#2C3C66", soft=0.005, wobble=0.004, seed=1010 + k)
    # The first two are already bought.
    for k, half in ((0, 0.17), (1, 0.21)):
        coat.add(rgb(RED), 0.9 * look * smooth(0.010, 0.004, np.abs(y - 0.18 + 0.112 * k - 0.05 * x)) * (np.abs(x) < half))
    return magnet(coat, x, y, 0.325, "#B0402F").shade(0.7 + 0.3 * some.light)


def drawing(some):
    """A child drew the car in the snow, with a sun and everybody's hands."""
    coat, x, y, look = sheet_(some, "drawing", "#F2EEE2")
    crayon = 0.75 + 0.5 * coats.noise(np.stack([x * 1.0, y * 1.0 + x * 0.6, y * 0], 1), 0.022, 1016)
    def paint(colour, far):
        coat.add(rgb(colour), np.clip(look * smooth(0.010, -0.006, far) * crayon, 0, 1))
    paint("#7FB0CF", np.maximum(-(y - 0.02) + 0.0, np.abs(x) - 0.29))
    paint("#F0C23A", np.hypot(x - 0.20, y - 0.13) - 0.055)
    paint("#D9622B", np.maximum(np.abs(x + 0.03) - 0.17, np.abs(y + 0.055) - 0.045))
    paint("#D9622B", np.maximum(np.abs(x + 0.02) - 0.085, np.abs(y - 0.02) - 0.045))
    paint("#CFE6F2", np.maximum(np.abs(x + 0.02) - 0.060, np.abs(y - 0.022) - 0.022))
    for wheel in (-0.13, 0.07):
        paint("#26262A", np.hypot(x - wheel, y + 0.105) - 0.038)
    for k, colour in enumerate(CREW):
        a = x - (-0.255 + 0.045 * k if k < 1 else 0.155 + 0.042 * (k - 1))
        paint(colour, np.maximum(np.abs(a) - 0.013, np.abs(y + 0.09) - 0.04))
        paint("#E2B48C", np.hypot(a, y + 0.033) - 0.017)
    return magnet(coat, x, y, 0.185, "#3F5E77").shade(0.7 + 0.3 * some.light)


SURFACES = {"case": case, "lid": lid, "chrome": coats.chrome,
            "rubber": lambda some: Coat(some, rgb("#2A2B2D") * (0.8 + 0.4 * clouds(some.place, 0.3, 1018))[:, None]).shade(0.5 + 0.5 * some.light),
            "list": shopping, "drawing": drawing}
