"""The signs along the road (`_Signs.luau`): signposts for one, two and three lines, the name of the village, the closed road,
and the warning for the moose.

A sign stands in its zero point and looks to -z. Its board is just as big as the grey one and as high above the ground.
What a signpost says is worked out by the game, so its board is empty: the grey board stays there, clear, and carries the
writing 0.03 studs in front of this one.
"""

import sys

sys.dont_write_bytecode = True

import numpy as np

import coats
from shared import box, post, prism
from textures import rgb, smooth, text, text_width

LEG, LINE = 4.0, 2.6
WORDS = {"frostvik": (18.0, 4.0, (("FROSTVIK", 2.1, 0.0),)), "closed": (20.0, 6.0, (("ROAD CLOSED", 1.75, 1.25), ("SNOW", 1.75, -1.35)))}


def board(name, wide, high, face):
    """A plate with two rails behind it, on two posts of steel pipe."""
    x, low, top = wide / 2, LEG, LEG + high
    shapes = [box(name, (-x, low, -0.17), (x, top, -0.05), "back", front=face)]
    for y in (low + 0.22 * high, top - 0.22 * high):
        shapes.append(box("rail", (-0.46 * wide, y - 0.12, -0.05), (0.46 * wide, y + 0.12, 0.08), "zinc"))
    for s in (-1, 1):
        shapes.append(post("post", (s * wide * 0.4, -0.4, 0.27), (0, 1, 0), 0.19, top + 0.1, 8, "zinc"))
    return shapes


def build():
    meshes, models, sizes = {}, {}, {"post": 0.35, "rail": 0.3}
    for lines in (1, 2, 3):
        name = f"signpost_{lines}"
        meshes[name] = board(f"blue{lines}", 21.0, LINE * lines + 0.6, "blue")
        models[name] = (name,)
        sizes.update({f"blue{lines}.front": 0.42, f"blue{lines}": 0.12})
    for word, (wide, high, _) in WORDS.items():
        meshes[f"sign_{word}"] = board(word, wide, high, f"word_{word}")
        models[f"sign_{word}"] = (f"sign_{word}",)
        sizes.update({f"{word}.front": 1.0, word: 0.12})
    # A yellow triangle with a red edge
    a, b = 2.0, 1.75
    plate = prism("moose", [(-a, 5.4, -0.17), (a, 5.4, -0.17), (0, 5.4 + 2 * b, -0.17)], (0, 0, 0.08), "back")
    for face in plate:
        if face.normal().z < -0.9:
            face.surface = "moose"
    meshes["sign_moose"] = [plate, post("post", (0, -0.4, 0.05), (0, 1, 0), 0.15, 8.6, 8, "zinc")]
    models["sign_moose"] = ("sign_moose",)
    sizes.update({"moose.front": 1.5, "moose.back": 1.5, "moose": 0.2})
    return {"meshes": meshes, "models": models, "sizes": sizes}


def plate(some, code, seed):
    return coats.enamel(some, code, seed, 0.15)


def blue(some):
    coat = plate(some, "#1F4576", 600)
    for lines in (1, 2, 3):
        on, high = some.on(f"blue{lines}"), LINE * lines + 0.6
        x, y = some.spot.T
        line = np.maximum(np.abs(x) - 10.5, np.abs(np.abs(y) - LEG - high / 2) - high / 2)
        coat.add(rgb("#ECEBE4"), on * smooth(-0.30, -0.26, line) * smooth(-0.10, -0.14, line))
    return coat


def word(name):
    wide, high, lines = WORDS[name]

    def paint(some):
        coat = plate(some, "#1F4576" if name == "frostvik" else "#D9A62B", 602)
        ink = "#F1F0EA" if name == "frostvik" else "#26241F"
        x, y = some.spot.T
        line = np.maximum(np.abs(x) - wide / 2, np.abs(np.abs(y) - LEG - high / 2) - high / 2)
        coat.add(rgb(ink), smooth(-0.42, -0.38, line) * smooth(-0.14, -0.18, line))
        for words, tall, at in lines:
            inside = text(x + text_width(words) * tall / 2, np.abs(y) - (LEG + high / 2 + at - tall / 2), words, tall, 0.32)
            coat.add(rgb(ink), smooth(-0.03, 0.03, inside))
        # Snow and salt from the plough
        return coat.add(rgb("#DDE3E8"), 0.35 * smooth(0.62, 0.8, coats.clouds(some.place, 0.7, 604)))
    return paint


# A moose from the side, as straight strokes: from, to, how thick
MOOSE = (((-0.55, 0.62), (0.40, 0.70), 0.40), ((0.30, 0.80), (0.62, 1.00), 0.26), ((0.62, 1.02), (0.98, 0.82), 0.16),
         ((-0.62, 0.6), (-0.66, 0.0), 0.11), ((-0.45, 0.6), (-0.42, 0.0), 0.10), ((0.28, 0.6), (0.24, 0.0), 0.10), ((0.44, 0.6), (0.50, 0.0), 0.11),
         ((0.52, 1.08), (0.34, 1.30), 0.10), ((0.34, 1.30), (0.12, 1.34), 0.08), ((0.34, 1.30), (0.26, 1.50), 0.07), ((0.42, 1.24), (0.50, 1.48), 0.07))


def moose(some):
    coat = plate(some, "#E3B22E", 605)
    x, y = some.spot.T
    y = np.abs(y) - 5.4
    side = np.minimum(np.minimum(y, (3.5 - y - 1.75 * np.abs(x)) / np.hypot(1, 1.75)), 9)
    coat.add(rgb("#B2322A"), smooth(0.34, 0.30, side))
    best = np.full(len(x), -9.0)
    for (ax, ay), (bx, by), thick in MOOSE:
        k = 0.92
        px, py, wx, wy = x / k + 0.05 - ax, (y - 0.50) / k - ay, bx - ax, by - ay
        t = np.clip((px * wx + py * wy) / (wx * wx + wy * wy), 0, 1)
        best = np.maximum(best, thick / 2 - np.hypot(px - t * wx, py - t * wy))
    return coat.add(rgb("#26241F"), smooth(-0.02, 0.02, best))


SURFACES = {
    "zinc": lambda some: coats.metal(some, "#9BA1A6", 606, rust=0.2), "back": lambda some: coats.metal(some, "#8F959A", 607, rust=0.25),
    "blue": blue, "moose": moose, **{f"word_{name}": word(name) for name in WORDS},
}
