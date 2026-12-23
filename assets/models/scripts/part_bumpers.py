"""Both bumpers: thin chrome with a black rubber strip, two overriders and a number plate. The front one brings the grille.

`build` is the front one. `part_bumper_rear.py` asks this file for the other.
"""

import sys

sys.dont_write_bytecode = True

import numpy as np
from mathutils import Vector

import coats
from fitting import at_home, nut
from shared import box, loft
from textures import Coat, clouds, rgb, smooth, text, text_width

MIDDLE = 1.19
# The flat front and back of the body
FRONT, BACK = -6.735, 7.352
PLATE = "KTU-327"
# From its upper to its lower edge: up, and how far out
BLADE = ((0.165, 0.0), (0.165, 0.045), (0.125, 0.115), (0.050, 0.150), (-0.050, 0.150), (-0.125, 0.115), (-0.165, 0.045), (-0.165, 0.0))


def blade(end, way, corner):
    """`corner` has the places of the bend on the right: across, along the car from the flat face, the way out, how thick."""
    stops = [(-x, z, -a, b, k) for x, z, a, b, k in reversed(corner)] + list(corner)
    rings = []
    for x, z, a, b, k in stops:
        out = Vector((a, 0, b * way)).normalized()
        rings.append([Vector((x, MIDDLE + y, end + way * z)) + out * deep * k for y, deep in BLADE])
    return loft("blade", rings, "bumper")


def overrider(x, end, way):
    ring = lambda y, half, deep: [Vector((x + i * half, MIDDLE + y, end + way * j)) for i, j in ((-1, 0.10), (1, 0.10), (0.6, deep), (-0.6, deep))]
    return loft("horn", [ring(-0.21, 0.05, 0.14), ring(-0.13, 0.075, 0.188), ring(0.14, 0.075, 0.188), ring(0.22, 0.05, 0.14)], "horn")


def plate(end, way, y, deep):
    return box("plate", (-0.56, y - 0.12, min(end + way * deep, end + way * (deep + 0.045))), (0.56, y + 0.12, max(end + way * deep, end + way * (deep + 0.045))), "plate")


def build():
    corner = ((2.54, 0.012, 0, 1, 1.0), (2.68, -0.060, 0.75, 0.66, 0.95), (2.715, -0.33, 1, 0.08, 0.70))
    shapes = [blade(FRONT, -1, corner), *(overrider(s * 1.02, FRONT, -1) for s in (-1, 1)), plate(FRONT, -1, MIDDLE, 0.140)]
    # The grille lies in the recess between the lamps: a chrome frame with flat bars, through which the radiator shows.
    x, low, top, back, face = 1.52, 1.765, 2.575, -6.675, -6.80
    for y in (low + 0.035, top - 0.035):
        shapes.append(box("frame", (-x, y - 0.035, face), (x, y + 0.035, back), "chrome"))
    for s in (-1, 1):
        shapes.append(box("frame", (min(s * x, s * (x - 0.07)), low + 0.071, face), (max(s * x, s * (x - 0.07)), top - 0.071, back), "chrome"))
    for k in range(5):
        y = low + 0.07 + (top - low - 0.14) * (k + 1) / 6
        shapes.append(box("bar", (-x + 0.07, y - 0.017, face + 0.02), (x - 0.07, y + 0.017, back - 0.02), "bar"))
    shapes.append(box("badge", (0.62, 2.10, face - 0.005), (1.22, 2.24, face + 0.03), "badge"))
    nuts = [nut((s * 1.75, MIDDLE, FRONT - 0.15), (0, 0, -1)) for s in (-1, 1)] + [nut((0, low + 0.035, face), (0, 0, -1), 0.034, 0.03)]
    return at_home("bumper_f", {"Bumper": shapes}, nuts, SIZES)


SIZES = {"plate.front": 1.6, "plate.back": 1.6, "plate": 0.2, "blade.start": 0.4, "blade.end": 0.4, "blade": 0.62, "badge": 1.4, "bar.back": 0.1, "bar.top": 0.3, "bar.bottom": 0.3,
         "bar.left": 0.2, "bar.right": 0.2, "bar": 0.6, "frame.back": 0.1, "frame": 0.6}


def rear():
    corner = ((2.54, 0.012, 0, 1, 1.0), (2.68, -0.060, 0.75, 0.66, 0.95), (2.715, -0.33, 1, 0.08, 0.70))
    shapes = [blade(BACK, 1, corner), *(overrider(s * 1.12, BACK, 1) for s in (-1, 1))]
    # The plate stands over the bumper on its own iron, with a small lamp on each side.
    shapes += [box("holder", (-0.62, MIDDLE + 0.17, BACK + 0.012), (0.62, 1.76, BACK + 0.035), "black"), plate(BACK, 1, 1.60, 0.028)]
    shapes += [box("lamp", (min(s * 0.625, s * 0.72), 1.55, BACK + 0.012), (max(s * 0.625, s * 0.72), 1.67, BACK + 0.10), "black") for s in (-1, 1)]
    nuts = [nut((s * 1.80, MIDDLE, BACK + 0.15), (0, 0, 1)) for s in (-1, 1)]
    return at_home("bumper_r", {"Bumper": shapes}, nuts, {**SIZES, "holder": 0.5, "holder.back": 0.1, "holder.front": 0.1})


def paint_bumper(some):
    """Chrome that seventeen winters of salt have been at, and the rubber strip along its middle."""
    coat = coats.chrome(some)
    y = some.place[:, 1]
    coat.add(rgb("#6D4128"), 0.55 * smooth(0.60, 0.78, clouds(some.place * (0.5, 1, 1), 0.22, 701)))
    strip = np.abs(y) < 0.052 if np.abs(y).max() < 0.5 else np.abs(y - np.median(y)) < 0.052
    coat.add(rgb("#26272A") * (0.85 + 0.3 * clouds(some.place, 0.09, 702))[:, None], 0.96 * strip)
    return coat.add(rgb("#141416"), 0.7 * smooth(0.010, 0.003, np.abs(np.abs(y) - 0.052)))


def paint_plate(some):
    """Black letters on white. The plate says nothing that means something."""
    coat = Coat(some, rgb("#E9E9E3") * (0.92 + 0.10 * clouds(some.place, 0.12, 705))[:, None])
    x, y = some.spot.T
    face = np.abs(some.normal[:, 2]) > 0.7
    middle = (y[face].min() + y[face].max()) / 2 if face.any() else 0.0
    high = 0.135
    dash = PLATE.index("-")
    first, second = PLATE[:dash], PLATE[dash + 1 :]
    wide = text_width(first) + text_width(second) + 0.62
    left, up = x + wide * high / 2, middle - y + high / 2
    inside = np.maximum(text(left, up, first, high, 0.024), text(left - (text_width(first) + 0.62) * high, up, second, high, 0.024))
    inside = np.maximum(inside, 0.011 - np.maximum(np.abs(left - (text_width(first) + 0.31) * high) - 0.018, np.abs(middle - y)))
    coat.add(rgb("#1B1C1F"), smooth(-0.003, 0.003, inside) * face)
    coat.add(rgb("#1B1C1F"), smooth(0.022, 0.018, some.edge) * smooth(0.008, 0.012, some.edge) * face)
    return coat.add(rgb("#8A7C69"), 0.45 * smooth(0.55, 0.85, clouds(some.place, 0.2, 706)))


def paint_badge(some):
    coat = coats.chrome(some)
    if (some.normal[:, 2] < -0.7).any():
        front = some.normal[:, 2] < -0.7
        x, y = some.spot.T
        cx, cy, high = (x[front].min() + x[front].max()) / 2, (y[front].min() + y[front].max()) / 2, 0.075
        coat.add(rgb("#1D1F23"), front * smooth(0.012, 0.016, some.edge))
        coat.add(rgb("#E8E6DE"), front * smooth(-0.002, 0.002, text(x - cx + text_width("KETTU") * high / 2, cy - y + high / 2, "KETTU", high, 0.014)))
    return coat


SURFACES = {
    "bumper": paint_bumper, "horn": lambda some: coats.soft_rubber(some, "#2A2B2E", 703), "plate": paint_plate, "badge": paint_badge,
    "bar": lambda some: coats.metal(some, "#B9BDC1", 704, rust=0.25), "black": lambda some: coats.enamel(some, "#26282B", 707, 0.4),
}
