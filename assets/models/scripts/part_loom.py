"""The wiring loom: the fuse box on the left of the engine bay and the thick black cables from it, with nine plugs.

The points `Plug1` to `Plug9` are the ends of the plugs.
"""

import sys

sys.dont_write_bytecode = True

import numpy as np
from mathutils import Vector

import coats
from fitting import at_home, pipe
from shared import box, loft
from textures import Coat, noise, rgb, smooth

L, F, W = 2.503, -6.372, -2.468
TOP = 2.545


def plug(at, way, colour):
    at, way = Vector(at), Vector(way).normalized()
    side = way.cross(Vector((0, 1, 0)) if abs(way.y) < 0.9 else Vector((1, 0, 0))).normalized()
    up = side.cross(way)
    ring = lambda d, w, h: [at + way * d + side * (a * w) + up * (b * h) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    return loft("plug", [ring(-0.01, 0.038, 0.026), ring(0.03, 0.048, 0.034), ring(0.13, 0.048, 0.034)], colour)


def build():
    # Along the left ledge to the front, past the radiator, and to the battery on the right.
    main = [((-1.80, 2.590, -3.13), (-1.55, L, -3.40), (-1.46, L, -3.75), (-1.46, L, -4.95), (-1.47, L, -5.3), (-1.50, L, -6.15), (-1.46, L, F), (-0.9, 2.515, F - 0.005), (0.9, 2.515, F - 0.005), (1.42, L, F), (1.74, L, F)),
            # Along the wall behind the engine
            ((-1.80, 2.590, -2.90), (-1.62, 2.53, W), (-1.30, TOP, W), (1.15, TOP, W), (1.62, L, -2.56), (1.80, L, -2.75))]
    shapes = [pipe("cable", path, r, 6, "tape") for path, r in zip(main, (0.032, 0.034))]
    ends = [((-1.76, L, F + 0.022), (-1, 0, 0), "white", (-1.48, L, F)), ((1.82, L, F + 0.022), (1, 0, 0), "white", (1.74, L, F)), ((1.62, 2.52, -6.24), (0, 0, 1), "red", (1.55, L, F)),
            ((0.62, 2.36, -2.78), (0, -0.5, -1), "black", (0.62, TOP, W)), ((0.28, 2.40, -2.80), (0, -0.4, -1), "green", (0.28, TOP, W)), ((-0.25, 2.42, -2.76), (0, -0.4, -1), "blue", (-0.25, TOP, W)),
            ((1.80, L, -2.86), (0, 0, -1), "green", (1.80, L, -2.75)), ((-1.98, L, -3.28), (0, 0, -1), "blue", (-1.98, L, -3.18)), ((-2.10, L, -2.78), (0, 0, 1), "black", (-2.10, L, -2.86))]
    points = {}
    for number, (at, way, colour, root) in enumerate(ends, 1):
        shapes.append(plug(at, way, colour))
        a, b = Vector(root), Vector(at)
        middle = (a + b) / 2 + Vector((0, 0.03 if abs(a.y - b.y) > 0.05 else 0, 0))
        if (a - b).length > 0.01:
            shapes.append(pipe("wire", (a, middle, b), 0.016, 4, "tape"))
        points[f"Plug{number}"] = (tuple(b + Vector(way).normalized() * 0.13), tuple(Vector(way).normalized()))
    fuses = [box("base", (-2.16, 2.464, -3.20), (-1.76, 2.562, -2.84), "box"), box("lid", (-2.13, 2.550, -3.17), (-1.79, 2.62, -2.87), "lid", top=(0.02, 0.02))]
    return at_home("loom", {"Loom": [*fuses, *shapes]}, [], {"cable": 0.7, "base.bottom": 0.4, "lid.bottom": 0.4}, points)


def paint_tape(some):
    """Black cloth tape, wound around the wires."""
    grain = noise(some.place, 0.02, 851)
    x, y, z = some.place.T
    turn = 0.5 + 0.5 * np.cos((x + y + z) / 0.055 * np.pi * 2)
    return Coat(some, rgb("#2A2B2E") * (0.75 + 0.25 * grain + 0.30 * turn)[:, None]).shade(0.5 + 0.5 * some.light)


def paint_lid(some):
    """The lid of the fuse box: smoky plastic with the coloured fuses under it."""
    coat = coats.soft_rubber(some, "#35373B", 852)
    x, _, z = some.place.T
    top = some.normal[:, 1] > 0.9
    if top.any():
        a, b = (x - x[top].mean()) / 0.052, (z - z[top].mean()) / 0.11
        inside = top * (np.abs(a) < 2.5) * (np.abs(b) < 1.0) * (np.abs(a - np.round(a)) < 0.30) * (np.abs(np.abs(b) - 0.5) < 0.34)
        for k, code in enumerate(("#B8322A", "#C98B2A", "#3F6BA3")):
            coat.add(rgb(code), 0.85 * inside * (np.round(a + 9 * (b > 0) + 30).astype(int) % 3 == k))
    return coat


SURFACES = {"tape": paint_tape, "lid": paint_lid, "box": lambda some: coats.soft_rubber(some, "#1F2023", 853),
            **{name: (lambda code: lambda some: coats.soft_rubber(some, code, 854))(code) for name, code in
               {"white": "#D8D5C8", "red": "#B8322A", "black": "#26272A", "green": "#4E7A4A", "blue": "#3F6BA3"}.items()}}
