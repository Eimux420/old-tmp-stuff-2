"""The four spark plugs, in their holes over the pipes of the exhaust manifold."""

import sys

sys.dont_write_bytecode = True

from mathutils import Vector

import coats
from fitting import at_home
from shared import post
from textures import Coat, rgb, smooth

SIDE, Y, OUT = -0.334, 2.221, Vector((-1, 0, 0))
PLACES = (-4.54, -4.18, -3.82, -3.46)


def build():
    shapes, nuts = [], []
    for z in PLACES:
        at = Vector((SIDE, Y, z))
        shapes += [post("ring", at, OUT, 0.040, 0.02, 6, "nut"), post("white", at + OUT * 0.055, OUT, 0.024, 0.075, 6, "white", end=0.018), post("tip", at + OUT * 0.128, OUT, 0.012, 0.022, 4, "nut")]
        # The key goes over the whole plug, so the bolt is at its tip.
        nuts.append((post("nut", at + OUT * 0.015, OUT, 0.037, 0.045, 6, "nut"), at + OUT * 0.15))
    return at_home("plugs", {"Plugs": shapes}, nuts, {"ring.foot": 0.2})


SURFACES = {"white": lambda some: Coat(some, rgb("#ECE9E0")).add(rgb("#8A7C69"), 0.4 * smooth(0.012, 0.0, some.corner)).shade(0.5 + 0.5 * some.light), "nut": lambda some: coats.metal(some, "#B4B2AC", 900, rust=0.2)}
