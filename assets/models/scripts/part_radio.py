"""The cassette radio. Its face lies on the plate in the middle of the dashboard, and its case goes into the dashboard."""

import sys

sys.dont_write_bytecode = True

import numpy as np
from mathutils import Vector

import coats
from fitting import at_home, nut
from part_dash import on_face
from shared import post, prism
from textures import rgb, smooth

LOW, HIGH, HALF = 2.482, 2.658, 0.425
OUT = Vector((0, -abs(on_face(HIGH) - on_face(LOW)), HIGH - LOW)).normalized()
UP = Vector((0, OUT.z, -OUT.y))


def spot(x, y, out):
    return Vector((x, y, on_face(y))) + OUT * out


def build():
    face = prism("face", [spot(x, y, 0.026) for x, y in ((-HALF, LOW), (HALF, LOW), (HALF, HIGH), (-HALF, HIGH))], OUT * 0.045, "face")
    case = prism("case", [spot(x, y, 0.028) for x, y in ((-0.34, LOW + 0.012), (0.34, LOW + 0.012), (0.34, HIGH - 0.012), (-0.34, HIGH - 0.012))], OUT * -0.40, "case")
    knobs = [post("knob", spot(s * 0.305, 2.555, 0.068), OUT, 0.038, 0.055, 10, "knob", end=0.033) for s in (-1, 1)]
    nuts = [nut(spot(s * 0.392, 2.625, 0.071), OUT, 0.020, 0.022) for s in (-1, 1)]
    return at_home("radio", {"Radio": [face, *knobs], "Case": [case]}, nuts, {"face.back": 1.0, "face.front": 0.1, "case": 0.25, "knob.foot": 0.2})


def paint_face(some):
    """A slot for the tape, five keys, and the window with the numbers of the stations."""
    coat = coats.metal(some, "#3A3C40", 750, rust=0.0, shine=0.2)
    front = some.normal @ np.array(OUT) > 0.9
    x, y = some.place[:, 0], (some.place - np.array(some.place[front].mean(0) if front.any() else 0)) @ np.array(UP)
    inside = lambda x0, x1, y0, y1: np.minimum(np.minimum(x - x0, x1 - x), np.minimum(y - y0, y1 - y))
    slot, window = inside(-0.21, 0.21, -0.012, 0.050), inside(-0.21, 0.21, 0.058, 0.080)
    coat.add(rgb("#0C0C0E"), front * smooth(-0.002, 0.002, slot))
    coat.add(rgb("#8C8F92"), front * 0.7 * smooth(0.005, 0.002, np.abs(slot)))
    coat.add(rgb("#D9A24A"), front * smooth(-0.002, 0.002, window))
    coat.add(rgb("#3A2A14"), front * smooth(-0.001, 0.001, window) * (np.abs(x / 0.03 - np.round(x / 0.03)) < 0.10))
    coat.add(rgb("#C2352A"), front * smooth(0.004, 0.002, np.abs(x - 0.07)) * (window > 0))
    for k in range(5):
        key = inside(-0.20 + 0.082 * k, -0.128 + 0.082 * k, -0.074, -0.030)
        coat.add(rgb("#B9BBBC"), front * smooth(-0.002, 0.002, key))
        coat.add(rgb("#4B4D50"), front * 0.8 * smooth(0.004, 0.001, np.abs(key)))
    return coat


SURFACES = {"face": paint_face, "case": lambda some: coats.metal(some, "#8E9296", 751, rust=0.3), "knob": coats.chrome}
