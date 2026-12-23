"""The paint of the Kettu's front seats: dark brown vinyl at the sides, a pale checked cloth in the middle."""

import math

import numpy as np
from mathutils import Vector

from coats import enamel, leather, lines, soft_rubber
from textures import Coat, clouds, noise, rgb, smooth

# The backrest leans back. These are its way up, its way to the back, and the place around which it turns.
LEAN = math.radians(14)
UP, BACK = Vector((0, math.cos(LEAN), math.sin(LEAN))), Vector((0, -math.sin(LEAN), math.cos(LEAN)))
HINGE = Vector((0, 0.42, 0.62))


def paint_vinyl(some):
    x, y, z = some.place.T
    up = (some.place - np.array(HINGE)) @ np.array(UP)
    out = some.normal @ np.array(BACK)
    cushion, back = some.on("cushion"), some.on("back")
    face = (cushion * (some.normal[:, 1] > 0.8) + back * (out < -0.9)).astype(float)
    along = np.where(cushion, z + 0.80, up)
    coat = leather(some, 281, "#5B3A24")
    # The cloth, woven in squares, with one orange thread like the car's paint.
    weave = 0.5 + 0.5 * np.sin(x / 0.012) * np.sin(along / 0.012)
    cloth = rgb("#B79E78") * (0.80 + 0.22 * weave + 0.20 * (noise(some.place, 0.02, 282) - 0.5))[:, None]
    middle = face * smooth(0.505, 0.495, np.abs(x))
    coat.add(cloth, middle)
    across, down = np.abs(x / 0.25 - np.round(x / 0.25)) * 0.25, np.abs(along / 0.25 - 0.5 - np.round(along / 0.25 - 0.5)) * 0.25
    for far in (across, down):
        coat.add(rgb("#6B4A2F") * (0.8 + 0.3 * weave)[:, None], 0.60 * middle * smooth(0.042, 0.038, far))
        coat.add(rgb("#C4662B") * (0.8 + 0.3 * weave)[:, None], 0.85 * middle * smooth(0.010, 0.006, far))
    # The seam around the cloth, with its stitches, and the piping along the edges.
    seam = np.abs(np.abs(x) - 0.515)
    coat.add(rgb("#1B100A"), 0.8 * face * smooth(0.016, 0.006, seam))
    coat.add(rgb("#D9B98A"), 0.75 * face * smooth(0.006, 0.003, np.abs(np.abs(x) - 0.545)) * (np.abs(along / 0.05 - np.round(along / 0.05)) < 0.32))
    coat.add(rgb("#1B100A"), 0.5 * smooth(0.012, 0.004, some.corner))
    # Worn pale where somebody sat for seventeen years, with a dark spot of oil, and silver tape over a tear.
    worn = np.exp(-((x / 0.38) ** 2 + ((z + 0.05) / 0.42) ** 2)) * cushion * face
    coat.add(rgb("#D8C6A2"), 0.38 * worn * smooth(0.25, 0.7, clouds(some.place, 0.3, 283)))
    coat.add(rgb("#2A1B10"), 0.45 * face * smooth(0.62, 0.80, clouds(some.place, 0.35, 284)))
    a, b = (x + 0.50) * 0.85 + (z + 0.45) * 0.52, (z + 0.45) * 0.85 - (x + 0.50) * 0.52
    tape = np.maximum(np.abs(a) - 0.20, np.abs(b) - 0.065) + 9 * (1 - cushion * (some.normal[:, 1] > 0.5))
    coat.add(rgb("#A4A6A7") * (0.92 + 0.12 * noise(some.place, 0.04, 285))[:, None], 0.96 * smooth(0.004, -0.004, tape))
    coat.add(rgb("#55585A"), 0.6 * smooth(0.008, 0.0, np.abs(tape)))
    return coat


def paint_belt(some):
    """Black webbing with a fine weave. A pale line runs along both edges."""
    grain = noise(some.place, 0.018, 286)
    coat = Coat(some, rgb("#2C2F34") * (0.75 + 0.5 * grain)[:, None])
    coat.add(rgb("#8D8A80"), 0.55 * smooth(0.008, 0.003, np.abs(some.edge - 0.020)))
    return coat.shade(0.5 + 0.5 * some.light)


SEAT = {
    "vinyl": paint_vinyl, "belt": paint_belt, "buckle": lambda some: soft_rubber(some, "#1F2124", 287),
    "button": lambda some: Coat(some, rgb("#B8322A")).add((1, 1, 1), 0.3 * smooth(0.012, 0.0, some.edge)),
    "frame": lambda some: enamel(some, "#2E3034", 288, rust=0.8),
}
