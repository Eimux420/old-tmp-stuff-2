"""What stands beside the road by the hundred: banks of ploughed snow, and the poles that show where the road goes.

A bank lies along x and looks to the road with its front, -z. It is 23 long like the grey one, and 5.4 wide: the game
stretches it in z for the widths from 4.4 to 6.4. Its zero point is on the ground in its middle. Each end gets lower inside
the next bank, so a row of them has no gaps and the last one ends softly.
`snow_bank_bend_out` turns away from the road in its middle, and `snow_bank_bend_in` toward it, each by 20 degrees. An end
gets lower to its left or its right, for somebody who looks at it from the road.
A corner stands where a lane leaves the road. Its zero point is where the middle lines of the two rows of banks cross. One arm
goes to +x along the road, the other to +z along the lane. Turned by 90 degrees it is the corner on the other side.
A pole stands in its zero point. Its `GlowBand` is for the material Neon, like the grey `Band`.
"""

import sys

sys.dont_write_bytecode = True

import math
import random

from mathutils import Matrix, Vector

import strips_road  # noqa: F401
from hall import STRIPS, facing
from part_trees import tube

LONG = 23.0
# Studs from the crossing of two rows of banks to where the straight ones begin
CORNER = 10.0
# How high a bank is at the places along it, as a part of its full height, by the kind of its end: into the next bank, or
# down to the ground
INTO, DOWN = ((0.0, 0.42), (0.05, 0.90)), ((0.0, 0.05), (0.12, 0.34), (0.32, 0.66), (0.52, 0.90))


def bank(seed, long=LONG, turn=0.0, left=INTO, right=INTO, step=4.2):
    """`turn` bends it around up, in degrees. Above 0 its ends go away from the road."""
    chance = random.Random(seed)
    first, last = left[-1][0], 1 - right[-1][0]
    between = max(round((last - first) * long / step), 1)
    places = [(k * 1.0, size) for k, size in left] + [(first + (last - first) * n / between, 1.0) for n in range(1, between)] + [(1 - k, size) for k, size in reversed(right)]
    # From the foot at the road to the foot in the forest: z, height
    line = ((-2.7, -0.25), (-2.25, 0.75), (-1.35, 1.55), (-0.1, 1.90), (1.3, 1.45), (2.7, -0.25))
    rings = []
    for number, (part, size) in enumerate(places):
        ring, edge = [], number in (0, len(places) - 1)
        for k, (z, y) in enumerate(line):
            loose = 0 if k in (0, 5) or edge else size
            ring.append(Vector(((part - 0.5) * long + loose * chance.uniform(-0.5, 0.5) * (size == 1), max(-0.25, y * size + loose * chance.uniform(-0.28, 0.30)), z * (0.8 + 0.2 * size) + loose * chance.uniform(-0.22, 0.22))))
        rings.append(ring)
    high, shapes = STRIPS["bank"].high, []
    ups = [high * k / (len(line) - 1) for k in range(len(line))]
    for one, two in zip(rings, rings[1:]):
        for k in range(len(line) - 1):
            a, b, c, d = one[k], two[k], two[k + 1], one[k + 1]
            spots = [(a.x, ups[k]), (b.x, ups[k]), (c.x, ups[k + 1]), (d.x, ups[k + 1])]
            # Cut the way that makes a lump and not a hole
            parts = ((0, 1, 2), (0, 2, 3)) if (k + len(shapes)) % 2 else ((0, 1, 3), (1, 2, 3))
            p = (a, b, c, d)
            shapes += [facing([p[i] for i in part], [spots[i] for i in part], Vector((0, 1.0, (k - 2) * 0.8)), "bank") for part in parts]
    for ring, way in ((rings[0], -1), (rings[-1], 1)):
        shapes.append(facing(list(ring), [(p.x, u) for p, u in zip(ring, ups)], (way, 0, 0), "bank"))
    if turn:
        bow = math.radians(turn) / long
        for shape in shapes:
            for face in shape:
                face.points = [Vector((math.sin(bow * p.x) * (1 / bow - p.z), p.y, 1 / bow - math.cos(bow * p.x) * (1 / bow - p.z))) for p in face.points]
    return shapes


def corner():
    shapes = bank(11, math.pi / 2 * CORNER + 2.0, 90 * (1 + 2.0 / (math.pi / 2 * CORNER)))
    middle = CORNER * (1 - math.sqrt(0.5))
    where = Matrix.Translation((middle, 0, middle)) @ Matrix.Rotation(math.radians(45), 4, "Y")
    for shape in shapes:
        for face in shape:
            face.points = [where @ p for p in face.points]
    return shapes


def pole():
    up = lambda y: Vector((0, y, 0))
    post = tube([up(0), up(4.62)], [0.20, 0.19], 6, "orange") + tube([up(5.38), up(5.88), up(6.0)], [0.19, 0.18, 0.0], 6, "orange")
    return {"Pole": post, "GlowBand": tube([up(4.6), up(5.4)], [0.23, 0.23], 6, "band")}


def wall():
    """The snow that closes the road, for the place and the turn of the grey `SnowWall`: it begins in the zero point and goes
    on to -z. The road is 30 wide, and the wall 150."""
    chance = random.Random(9)
    line = ((2.0, -0.4), (0.6, 4.5), (-2.8, 8.0), (-4.6, 13.5), (-11, 17.5), (-20, 18.5), (-36, -0.4))
    columns = [-75 + 10 * k for k in range(16)]
    grid = [[Vector((x + (chance.uniform(-1.6, 1.6) if 0 < k < 15 else 0), y * (0.72 + 0.28 * math.sin(math.pi * k / 15) + chance.uniform(-0.09, 0.09)) if 0 < n < 6 else y, z + chance.uniform(-1.9, 1.9) * (0 < n < 6)))
             for n, (z, y) in enumerate(line)] for k, x in enumerate(columns)]
    shapes = []
    for one, two in zip(grid, grid[1:]):
        for n in range(6):
            p, up = (one[n], two[n], two[n + 1], one[n + 1]), (n % 2 * 4, n % 2 * 4, 4 - n % 2 * 4, 4 - n % 2 * 4)
            # Below is what the plough pushed there, with the dirt of the road in it.
            strip, up = ("bank", ((0, 0, 4.0, 4.0), (4.0, 4.0, 8.0, 8.0))[n]) if n < 2 else ("drift", up)
            for part in (((0, 1, 2), (0, 2, 3)) if len(shapes) % 4 else ((0, 1, 3), (1, 2, 3))):
                shapes.append(facing([p[i] for i in part], [(p[i].x * 0.5, up[i]) for i in part], (0, 1.0, 1.5 - 0.7 * n), strip))
    for column, way in ((grid[0], -1), (grid[-1], 1)):
        shapes.append(facing(list(column), [(p.z * 0.4, max(0, min(4, p.y * 0.25))) for p in column], (way, 0, 0), "drift"))
    return shapes


def build():
    banks = {
        "a": bank(1), "b": bank(5), "bend_out": bank(3, turn=20), "bend_in": bank(4, turn=-20), "corner": corner(),
        "end_left": bank(6, 15.0, left=DOWN), "end_right": bank(7, 15.0, right=DOWN),
    }
    return {"snow_wall": {"meshes": {"SnowWall": wall()}}, "marker_pole": {"meshes": pole()}, **{f"snow_bank_{name}": {"meshes": {"Snowbank": one}} for name, one in banks.items()}}
