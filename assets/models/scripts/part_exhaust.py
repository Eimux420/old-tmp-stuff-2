"""The exhaust: a pipe from the manifold under the floor and the rear axle to the silencer beside the tank."""

import sys

sys.dont_write_bytecode = True

import math

from mathutils import Vector

import coats
from fitting import at_home, nut, pipe
from shared import box, lathe, loft
from textures import clouds, rgb, smooth

TOP = Vector((-0.62, 0.86, -3.02))


def build():
    path = (TOP - Vector((0, 0.018, 0)), (-0.62, 0.70, -2.98), (-0.63, 0.555, -2.80), (-0.66, 0.520, -2.50), (-0.86, 0.510, 1.0), (-0.88, 0.500, 3.4), (-0.88, 0.500, 4.72), (-0.98, 0.62, 5.00), (-1.12, 0.84, 5.20), (-1.12, 0.86, 5.34))
    front = pipe("pipe", path, 0.075, 8, "pipe")
    # The silencer is flat, so that it hangs no lower than the tank.
    ring = lambda z, k: [Vector((-1.12 + 0.165 * k * math.cos(a), 0.86 + 0.145 * k * math.sin(a), z)) for a in (math.tau * n / 10 for n in range(10))]
    silencer = loft("silencer", [ring(5.30, 0.55), ring(5.36, 1), ring(6.56, 1), ring(6.62, 0.55)], "silencer")
    tail = pipe("tail", ((-1.12, 0.86, 6.58), (-1.12, 0.84, 6.86), (-1.12, 0.74, 7.12), (-1.12, 0.73, 7.46)), 0.058, 8, "tail")
    flange = loft("flange", [[Vector((-0.62 + x * 0.17, y, -3.02 + z * 0.085)) for x, z in ((-1, -0.5), (-0.5, -1), (0.5, -1), (1, -0.5), (1, 0.5), (0.5, 1), (-0.5, 1), (-1, 0.5))] for y in (0.835, 0.865)], "steel")
    straps = [box("strap", (-1.08, 0.588, 1.44), (-0.66, 0.614, 1.56), "steel"), box("hook", (-0.90, 0.56, 1.47), (-0.83, 0.598, 1.53), "rubber"),
              box("strap", (-1.18, 1.140, 6.44), (-1.06, 1.172, 6.92), "steel"), box("hook", (-1.155, 0.99, 6.47), (-1.085, 1.155, 6.53), "rubber")]
    nuts = [nut((-0.62 + s * 0.125, 0.835, -3.02), (0, -1, 0), 0.034, 0.035) for s in (-1, 1)] + [nut((-1.03, 0.588, 1.50), (0, -1, 0), 0.034, 0.03), nut((-1.12, 1.140, 6.85), (0, -1, 0), 0.034, 0.03)]
    return at_home("exhaust", {"Exhaust": [front, silencer, tail, flange, *straps]}, nuts, {"pipe": 0.6, "silencer": 0.8, "strap": 0.4, "strap.top": 0.1},
                   {"Smoke": ((-1.12, 0.73, 7.46), (0.0, 0.0, 1.0))})


def paint_pipe(strong, seed):
    """Steel that lived over salted roads: more rust than metal."""
    def paint(some):
        coat = coats.metal(some, "#7D7C79", seed, rust=0.9)
        coats.rust_on(coat, some, strong * smooth(0.25, 0.65, clouds(some.place * (1, 1, 0.45), 0.26, seed + 1)))
        return coat.add(rgb("#2E1D14"), 0.35 * smooth(0.55, 0.85, clouds(some.place, 0.11, seed + 2)))
    return paint


SURFACES = {"pipe": paint_pipe(0.75, 800), "silencer": paint_pipe(0.55, 803), "tail": paint_pipe(0.4, 806), "rubber": lambda some: coats.soft_rubber(some, "#232426", 809)}
