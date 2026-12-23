"""The steering wheel. It sits on the end of the column, which came with the steering rack (`part_rack.py`).

Its zero point is that end. The point `Turn` is there too and looks at the driver along the column, so the game turns the
wheel around that line.
"""

import sys

sys.dont_write_bytecode = True

import math

import numpy as np

import coats
from fitting import at_home, nut, stick
from part_rack import FOOT, HEAD
from shared import frame_of, lathe
from textures import clouds, rgb, smooth

AXIS = (HEAD - FOOT).normalized()
MIDDLE = HEAD + AXIS * 0.125
RADIUS, GRIP = 0.60, 0.044


def build():
    _, up, side = frame_of(AXIS)
    circle = [(GRIP * math.sin(a), RADIUS + GRIP * math.cos(a)) for a in (math.tau * k / 5 for k in range(5))]
    rim = lathe("grip", circle, 18, tuple(("grip", "strip", "grip") for _ in circle), at=MIDDLE, axis=AXIS, closed=True)
    pad = lathe("pad", ((-0.11, 0.10), (-0.05, 0.17), (0.005, 0.165), (0.03, 0.13)), 10, (("under", "strip", "black"), ("edge", "strip", "black"), ("edge", "disc", "pad")),
                at=MIDDLE, axis=AXIS, caps=(("back", "black"), ("face", "pad")))
    spokes = []
    for a in (90, 270, 180):
        way = up * math.cos(math.radians(a)) + side * math.sin(math.radians(a))
        spokes.append(stick("spoke", MIDDLE - AXIS * 0.055 + way * 0.13, MIDDLE - AXIS * 0.004 + way * (RADIUS - 0.02), 0.15, 0.022, AXIS, "spoke", (0.075, 0.022)))
    nuts = [nut(MIDDLE + AXIS * 0.03, AXIS, 0.042, 0.03)]
    return at_home("wheel_steer", {"Wheel": [rim, pad, *spokes]}, nuts, {"pad.back": 0.3, "grip": 0.8}, {"Turn": (tuple(HEAD), tuple(AXIS))})


def paint_grip(some):
    """Hard black plastic, polished where the hands lie, with a groove behind each finger."""
    coat = coats.soft_rubber(some, "#26262A", 740)
    _, up, side = frame_of(AXIS)
    a = np.arctan2(some.place @ np.array(side), some.place @ np.array(up))
    coat.add(rgb("#0F0F11"), 0.5 * smooth(0.35, 0.8, np.cos(a * 60)))
    return coat.add(rgb("#5A5048"), 0.45 * smooth(0.5, 0.1, np.abs(np.abs(a) - 0.95)) * clouds(some.place, 0.1, 741))


SURFACES = {"grip": paint_grip, "pad": lambda some: coats.soft_rubber(some, "#2B2B2F", 742), "black": lambda some: coats.soft_rubber(some, "#27282B", 743), "spoke": lambda some: coats.metal(some, "#A7ABAF", 744, rust=0.15)}
