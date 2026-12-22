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
# An icicle hit the upper edge, and the glass tore from there. Each crack: where it starts, across the car and up
# the glass as a part of its height, its way in degrees, then for each piece its length and how much it bends.
# No star with a hole in its middle, because that looks like a gunshot.
CRACKS = (((0.44, 0.93), 196, (0.40, 0), (0.52, 17), (0.60, -13), (0.50, 12)),
          ((0.53, 0.93), 233, (0.34, 0), (0.42, -18), (0.46, 20), (0.34, -14)),
          ((0.62, 0.93), 268, (0.30, 0), (0.30, 16), (0.38, -21)),
          ((0.71, 0.93), 306, (0.32, 0), (0.44, -15), (0.36, 24)),
          ((0.80, 0.93), 341, (0.36, 0), (0.40, -19)))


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


def crack(start, turn, pieces):
    """One crack: a low ridge that gets thinner to its end."""
    right, up = Vector((1, 0, 0)), (on_glass(0, 1) - on_glass(0, 0)).normalized()
    out = up.cross(right)
    at, way, spots = on_glass(*start), math.radians(turn), []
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


def build():
    home = Matrix.Translation(-Vector((X, Y, Z)))
    pane = loft("glass", [corners(FREE + RUBBER - 0.025, 0.03), corners(FREE + RUBBER - 0.025, 0.07)], "glass")
    cracks = [crack(start, turn, pieces) for start, turn, *pieces in CRACKS]
    return {
        "meshes": {"Seal": [moved(ring("seal", "seal"), home)], "Glass": [moved(pane, home)],
                   "Cracks": [moved(shape, home) for shape in cracks]},
        "sizes": {"seal": 0.35, "crack": 0.25},
        "bolts": [],
    }


def paint_crack(some):
    """Broken glass: white, and a little blue where it is thick."""
    coat = Coat(some, rgb("#F2F6F8"))
    return coat.add(rgb("#A9C3CF"), 0.6 * smooth(0.4, 0.7, clouds(some.place, 0.06, 81)))


SURFACES = {"seal": soft_rubber, "crack": paint_crack}
