"""What stands beside the road by the hundred: banks of ploughed snow, and the poles that show where the road goes.

A bank lies along x and looks to the road with its front, -z. It is 23 long like the grey one, and 5.4 wide: the game
stretches it in z for the widths from 4.4 to 6.4. Its zero point is on the ground in its middle. Each end gets lower inside
the next bank, so a row of them has no gaps and the last one ends softly.
A pole stands in its zero point. Its `GlowBand` is for the material Neon, like the grey `Band`.
"""

import sys

sys.dont_write_bytecode = True

import math
import random

from mathutils import Vector

import strips_road  # noqa: F401
from hall import STRIPS, facing
from part_trees import tube

LONG, WIDE = 23.0, 5.4


def bank(seed):
    chance = random.Random(seed)
    places = (-11.5, -10.4, -6.2, -2.0, 2.2, 6.4, 10.4, 11.5)
    # From the foot at the road to the foot in the forest: z, height
    line = ((-2.7, -0.25), (-2.25, 0.75), (-1.35, 1.55), (-0.1, 1.90), (1.3, 1.45), (2.7, -0.25))
    rings = []
    for number, x in enumerate(places):
        size = 0.42 if number in (0, 7) else 0.90 if number in (1, 6) else 1.0
        ring = []
        for k, (z, y) in enumerate(line):
            loose = 0 if k in (0, 5) or number in (0, 7) else 1
            ring.append(Vector((x + loose * chance.uniform(-0.5, 0.5) * (size == 1), max(-0.25, y * size + loose * chance.uniform(-0.28, 0.30)), z * (0.8 + 0.2 * size) + loose * chance.uniform(-0.22, 0.22))))
        rings.append(ring)
    high, shapes = STRIPS["bank"].high, []
    ups = [high * k / (len(line) - 1) for k in range(len(line))]
    for one, two in zip(rings, rings[1:]):
        for k in range(len(line) - 1):
            a, b, c, d = one[k], two[k], two[k + 1], one[k + 1]
            spots = [(a.x, ups[k]), (b.x, ups[k]), (c.x, ups[k + 1]), (d.x, ups[k + 1])]
            out = Vector((0, 1.0, (k - 2) * 0.8))
            # Cut the way that makes a lump and not a hole
            if (k + len(shapes)) % 2:
                parts = ((0, 1, 2), (0, 2, 3))
            else:
                parts = ((0, 1, 3), (1, 2, 3))
            p = (a, b, c, d)
            shapes += [facing([p[i] for i in part], [spots[i] for i in part], out, "bank") for part in parts]
    for ring, way in ((rings[0], -1), (rings[-1], 1)):
        shapes.append(facing(list(ring), [(p.x, u) for p, u in zip(ring, ups)], (way, 0, 0), "bank"))
    return shapes


def pole():
    up = lambda y: Vector((0, y, 0))
    post = tube([up(0), up(4.62)], [0.20, 0.19], 6, "orange") + tube([up(5.38), up(5.88), up(6.0)], [0.19, 0.18, 0.0], 6, "orange")
    return {"Pole": post, "GlowBand": tube([up(4.6), up(5.4)], [0.23, 0.23], 6, "band")}


def wall():
    """The snow that closes the road, for the place and the turn of the grey `SnowWall`: it begins in the zero point and goes
    on to -z. The road is 30 wide, and the wall 150."""
    chance = random.Random(9)
    line = ((1.5, -0.4), (-0.5, 5.5), (-3.5, 11.0), (-9.5, 17.0), (-18, 19.0), (-28, 15.0), (-36, -0.4))
    columns = [-75 + 12.5 * k for k in range(13)]
    grid = [[Vector((x + (chance.uniform(-2.5, 2.5) if 0 < k < 12 else 0), y * (0.72 + 0.28 * math.sin(math.pi * k / 12) + chance.uniform(-0.09, 0.09)) if 0 < n < 6 else y, z + chance.uniform(-1.3, 1.3) * (0 < n < 6)))
             for n, (z, y) in enumerate(line)] for k, x in enumerate(columns)]
    shapes = []
    for one, two in zip(grid, grid[1:]):
        for n in range(6):
            p, up = (one[n], two[n], two[n + 1], one[n + 1]), (n % 2 * 4, n % 2 * 4, 4 - n % 2 * 4, 4 - n % 2 * 4)
            for part in ((0, 1, 2), (0, 2, 3)):
                shapes.append(facing([p[i] for i in part], [(p[i].x * 0.5, up[i]) for i in part], (0, 1.0, 1.5 - 0.7 * n), "drift"))
    for column, way in ((grid[0], -1), (grid[-1], 1)):
        shapes.append(facing(list(column), [(p.z * 0.4, max(0, min(4, p.y * 0.25))) for p in column], (way, 0, 0), "drift"))
    return shapes


def build():
    return {"snow_wall": {"meshes": {"Snow": wall()}}, "snow_bank_a": {"meshes": {"Bank": bank(1)}}, "snow_bank_b": {"meshes": {"Bank": bank(5)}}, "marker_pole": {"meshes": pole()}}
