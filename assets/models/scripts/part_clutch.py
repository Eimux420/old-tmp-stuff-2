"""The clutch on its flywheel, which turns in the bell of the gearbox."""

import sys

sys.dont_write_bytecode = True

import math

import numpy as np
from mathutils import Vector

import coats
from fitting import at_home, nut
from paint_engine import machined
from shared import lathe, post
from textures import rgb, smooth

Y, FACE = 1.24, -3.074


def build():
    wheel = lathe("wheel", ((0.0, 0.275), (0.060, 0.275), (0.060, 0.250), (0.095, 0.250)), 16, (("teeth", "strip", "teeth"), ("face", "disc", "plate"), ("edge", "strip", "plate")),
                  at=(0, Y, FACE), axis=(0, 0, 1), caps=(("back", "plate"), ("front", "plate")))
    cover = lathe("cover", ((0.09, 0.200), (0.165, 0.170), (0.165, 0.095), (0.130, 0.078)), 12, (("side", "strip", "cover"), ("top", "disc", "cover"), ("fingers", "disc", "fingers")),
                  at=(0, Y, FACE), axis=(0, 0, 1), caps=(("foot", "cover"), ("deep", "fingers")))
    nuts = [nut((0.225 * math.sin(a), Y + 0.225 * math.cos(a), FACE + 0.095), (0, 0, 1), 0.022, 0.03) for a in (math.tau * k / 6 for k in range(6))]
    return at_home("clutch", {"Clutch": [wheel, cover, post("hub", (0, Y, FACE + 0.12), (0, 0, 1), 0.045, 0.06, 6, "plate")]}, nuts, {"wheel.back": 0.4, "cover.foot": 0.1})


def paint_teeth(some):
    """The ring of teeth into which the starter motor grips."""
    coat = coats.metal(some, "#77787A", 920, rust=0.3)
    a = np.arctan2(some.place[:, 0], some.place[:, 1])
    return coat.add(rgb("#1C1A18"), 0.75 * smooth(0.1, 0.5, np.cos(a * 72)))


def paint_fingers(some):
    coat = machined(some, 921, "#8C8A86")
    a = np.arctan2(some.place[:, 0], some.place[:, 1])
    return coat.add(rgb("#1C1A18"), 0.8 * smooth(0.90, 0.97, np.cos(a * 12)))


SURFACES = {"teeth": paint_teeth, "fingers": paint_fingers, "plate": lambda some: machined(some, 922, "#9A9893"), "cover": lambda some: coats.enamel(some, "#3E4247", 923, 0.4)}
