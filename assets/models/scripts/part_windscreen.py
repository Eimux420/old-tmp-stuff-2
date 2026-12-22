"""windscreen: the big front glass in its rubber seal. `Cracks` is a mesh of its own, which a new glass hides.

Its zero point is the middle of its lower edge.
"""

import sys

sys.dont_write_bytecode = True

import math

from mathutils import Matrix, Vector

import kettu_shape as k
import part_shell as shell
from coats import soft_rubber
from shared import Face, flat, loft, moved, outward
from textures import Coat, clouds, rgb, smooth

X, Y, Z = k.SLOTS["windscreen"][0]
LOW, HIGH = shell.GLASS_LOW, shell.GLASS_HIGH
# The free room around the seal, how wide the rubber is, and how far it looks out of the metal.
FREE, RUBBER, PROUD = 0.012, 0.075, 0.018
# Where the icicle hit: across the car and up the glass, as a part of its height.
HIT = (0.62, 0.60)
# Each crack runs from there: its way in degrees, then for each piece its length and how much it bends.
CRACKS = ((8, (0.30, 0), (0.34, 16), (0.30, -9)), (62, (0.24, 0), (0.20, -14)), (118, (0.26, 0), (0.24, 12)),
          (171, (0.42, 0), (0.62, -10), (0.70, 13)), (222, (0.30, 0), (0.44, 17), (0.38, -12)), (283, (0.26, 0), (0.40, -11)),
          (330, (0.32, 0), (0.36, 13)))


def corners(inset, deep):
    """The four corners of the opening, made smaller by `inset`, and this deep in the wall."""
    low, high = LOW + inset, HIGH - inset
    lean = (k.cabin(low) - k.cabin(high)) / (high - low)
    side = inset * math.hypot(1, lean)
    return [Vector((s * (k.cabin(y) - shell.POST - side), y, k.windscreen(y) + deep))
            for s, y in ((-1, low), (1, low), (1, high), (-1, high))]


def ring(name, surface):
    """The seal: a closed frame around the glass."""
    out, back = corners(FREE, -PROUD), corners(FREE, 0.10)
    slim, slim_back = corners(FREE + RUBBER, -PROUD), corners(FREE + RUBBER, 0.10)
    shape = []
    for i in range(4):
        j = (i + 1) % 4
        for chart, points in (("front", (out[i], out[j], slim[j], slim[i])), ("inner", (slim[i], slim[j], slim_back[j], slim_back[i])),
                              ("back", (slim_back[i], slim_back[j], back[j], back[i])), ("outer", (back[i], back[j], out[j], out[i]))):
            shape.append(Face(points, flat(points), f"{name}.{chart}{i}", surface))
    return outward(shape)


def on_glass(x, up):
    """A place on the outer side of the glass."""
    y = LOW + (HIGH - LOW) * up
    return Vector((x, y, k.windscreen(y) + 0.03))


def crack(start, pieces):
    """One crack: a low ridge that gets thinner to its end."""
    right, up = Vector((1, 0, 0)), (on_glass(0, 1) - on_glass(0, 0)).normalized()
    out = up.cross(right)
    at, way, spots = on_glass(*HIT), math.radians(start), []
    at += (right * math.cos(way) + up * math.sin(way)) * 0.088
    total, gone = sum(long for long, _ in pieces), 0.0
    for long, bend in pieces:
        way += math.radians(bend)
        spots.append((at.copy(), way, 1 - gone / total))
        at = at + (right * math.cos(way) + up * math.sin(way)) * long
        gone += long
    spots.append((at, way, 0.12))
    rings = []
    for at, way, thick in spots:
        aside = (-right * math.sin(way) + up * math.cos(way)) * 0.013 * thick
        rings.append([at - aside - out * 0.004, at + aside - out * 0.004, at + out * 0.010])
    return loft("crack", rings, "crack")


def star():
    """The place where the icicle hit."""
    right, up = Vector((1, 0, 0)), (on_glass(0, 1) - on_glass(0, 0)).normalized()
    out, middle = up.cross(right), on_glass(*HIT)
    rings = [[middle + (right * math.cos(a) + up * math.sin(a)) * r * (1 + 0.35 * (n % 2)) + out * high
              for n, a in enumerate(math.tau * n / 8 for n in range(8))] for high, r in ((-0.010, 0.060), (0.019, 0.020))]
    return loft("star", rings, "crack")


def build():
    home = Matrix.Translation(-Vector((X, Y, Z)))
    pane = loft("glass", [corners(FREE + RUBBER - 0.025, 0.03), corners(FREE + RUBBER - 0.025, 0.07)], "glass")
    cracks = [crack(start, pieces) for start, *pieces in CRACKS]
    return {
        "meshes": {"Seal": [moved(ring("seal", "seal"), home)], "Glass": [moved(pane, home)],
                   "Cracks": [moved(shape, home) for shape in (*cracks, star())]},
        "sizes": {"seal": 0.35, "crack": 0.25, "star": 0.25},
        "bolts": [],
    }


def paint_crack(some):
    """Broken glass: white, and a little blue where it is thick."""
    coat = Coat(some, rgb("#F2F6F8"))
    return coat.add(rgb("#A9C3CF"), 0.6 * smooth(0.4, 0.7, clouds(some.place, 0.06, 81)))


SURFACES = {"seal": soft_rubber, "crack": paint_crack}
