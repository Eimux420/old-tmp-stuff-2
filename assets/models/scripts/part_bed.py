"""A bed, 3.6 x 7 studs like the grey one, with its head at plus z. Its zero point is on the floor in the middle.

The paint of the `Blanket` is see-through, so that the game can give each of the four beds its own colour.
"""

import sys

sys.dont_write_bytecode = True

import numpy as np

import coats
from shared import box, loft, post
from textures import Coat, clouds, rgb, smooth


def build():
    bed = [
        *(box("side", (s * 1.72 - 0.08, 0.55, -3.36), (s * 1.72 + 0.08, 1.15, 3.36), "wood") for s in (-1, 1)),
        box("headboard", (-1.62, 0.7, 3.38), (1.62, 2.45, 3.52), "wood"), box("footboard", (-1.62, 0.55, -3.52), (1.62, 1.5, -3.38), "wood"),
        box("rail", (-1.80, 2.42, 3.32), (1.80, 2.60, 3.58), "wood", top=(0.05, 0.05)),
        box("rail", (-1.80, 1.48, -3.58), (1.80, 1.64, -3.32), "wood", top=(0.05, 0.05)),
        *(box("post", (s * 1.68 - 0.13, 0, z - 0.13), (s * 1.68 + 0.13, high, z + 0.13), "wood") for s in (-1, 1) for z, high in ((3.45, 2.42), (-3.45, 1.48))),
    ]
    ring = lambda x, y, z0, z1: [(-x, y, z0), (x, y, z0), (x, y, z1), (-x, y, z1)]
    linen = [loft("mattress", [ring(1.58, 1.0, -3.30, 3.32), ring(1.64, 1.1, -3.32, 3.34), ring(1.64, 1.52, -3.32, 3.34), ring(1.56, 1.62, -3.26, 3.28)], "linen", split=True),
             loft("pillow", [ring(1.05, 1.60, 1.95, 3.05), ring(1.25, 1.80, 1.75, 3.20), ring(1.18, 1.98, 1.82, 3.14), ring(0.80, 2.10, 2.10, 2.90)], "linen", split=True)]
    # The blanket hangs over both sides, with its upper end folded back.
    def across(y, more):
        return [(-1.90 - more, 0.86 - more, 0), (-1.88 - more, 1.62, 0), (-1.60, 1.78 + y, 0), (0.1, 1.84 + y, 0), (1.60, 1.78 + y, 0), (1.88 + more, 1.62, 0), (1.90 + more, 0.86 - more, 0),
                (1.84 + more / 2, 0.86 - more, 0), (1.80 + more / 2, 1.58, 0), (1.52, 1.66 + more / 2, 0), (-1.52, 1.66 + more / 2, 0), (-1.80 - more / 2, 1.58, 0), (-1.84 - more / 2, 0.86 - more, 0)]
    def cloth(name, stops, surface):
        return loft(name, [[(x, high, z) for x, high, _ in across(y, more)] for z, y, more in stops], surface)
    blanket = [cloth("blanket", ((-3.30, 0.0, 0.0), (0.35, 0.04, 0.0), (1.10, 0.02, 0.0)), "wool")]
    fold = [cloth("fold", ((0.62, 0.11, 0.05), (1.22, 0.12, 0.05)), "linen")]
    return {"meshes": {"Bed": bed + linen + fold, "Blanket": blanket}, "models": {"bed": ("Bed", "Blanket")},
            "sizes": {"mattress.start": 0.1, "mattress": 0.55, "headboard.back": 0.4, "footboard": 0.8, "post": 0.6, "rail": 0.7, "side": 0.6, "blanket.start": 0.5, "blanket.end": 0.4, "fold.start": 0.4, "fold.end": 0.4, "pillow.start": 0.1}}


def wood(some):
    along = np.where(some.on("post"), 1, np.where(some.on("side"), 2, 0))
    coat = coats.grained(some, "#8A5A32", along, 360, 0.08)
    coat.add(rgb("#D9A868"), 0.35 * smooth(0.03, 0.0, some.edge))
    return coat.shade(0.35 + 0.65 * some.light)


def linen(some):
    coat = Coat(some, rgb("#E6E0D2") * (0.90 + 0.14 * clouds(some.place * (1, 1, 0.6), 0.45, 362))[:, None])
    x, y, z = some.place.T
    # Blue stripes on the mattress only
    coat.add(rgb("#7C93AD"), 0.6 * some.on("mattress") * smooth(0.18, 0.14, np.abs((x / 0.4) % 1 - 0.5)) * (np.abs(some.normal[:, 0]) < 0.6))
    return coat.shade(0.45 + 0.55 * some.light)


def wool(some):
    """Only threads, stripes and folds are painted. The colour comes from the part in the game."""
    x, y, z = some.place.T
    coat = Coat(some)
    coat.add(rgb("#FFF6E4"), 0.55 * smooth(0.13, 0.10, np.abs(z + 2.55)) + 0.55 * smooth(0.05, 0.03, np.abs(z + 2.25)) + 0.55 * smooth(0.05, 0.03, np.abs(z + 2.85)))
    fold = clouds(some.place * (1, 1, 0.45), 0.5, 364)
    coat.add(rgb("#120D0A"), 0.40 * smooth(0.55, 0.25, fold))
    coat.add(rgb("#FFF6E4"), 0.16 * smooth(0.55, 0.85, fold))
    weave = coats.lines(x / 0.10, 0.5) * 0.5 + coats.lines(z / 0.10, 0.5) * 0.5
    coat.add(rgb("#120D0A"), 0.10 * weave)
    return coat.shade(0.5 + 0.5 * some.light)


SURFACES = {"wood": wood, "linen": linen, "wool": wool}
