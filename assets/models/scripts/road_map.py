"""The roads of the grey map in Python, and a forest as thick as the one in the game. For the pictures and the count of trees.

The numbers are typed in from `MapCatalog.luau`, `RoadCurve.luau` and `_Forest.luau`. The game's own dice fall another way,
so single trees stand elsewhere, but there are as many of them.

python road_map.py      counts how many trees are in view along the loop road
"""

import math
import random

import numpy as np


def at(east, north):
    return np.array((east - 4000.0, -north - 2000.0))


LOOP = [at(*p) for p in ((4350, 905), (4000, 900), (3650, 905), (3300, 935), (2950, 900), (2600, 865), (2200, 905), (1800, 960), (1450, 1080), (1180, 1300), (960, 1560),
                         (810, 1880), (735, 2230), (710, 2600), (725, 2950), (760, 3300), (850, 3640), (965, 3930), (1090, 4180), (1230, 4400))]
LANES = {"F1": [at(*p) for p in ((717, 2841), (800, 2830), (920, 2802), (1040, 2790), (1110, 2790))],
         "F2": [at(*p) for p in ((1042, 4090), (960, 4096), (840, 4130), (740, 4144), (650, 4140), (580, 4140))]}
PLOTS = ((at(1190, 2790), (300, 260)), (at(500, 4140), (300, 260)))
VILLAGE = (at(4000, 900), (760, 330))
FIELDS = ((at(4000, 900), (520, 300)), (at(2350, 800), (330, 190)), (at(1190, 2790), (290, 260)), (at(500, 4140), (220, 200)), (at(560, 2300), (170, 260)),
          (at(4000, 3200), (2600, 1700)), (at(1650, 1750), (350, 300)))
SPACING, MOVED, NEAR, FREE, BIRCH = 36, 13, 130, 34, 0.18
# How far the game loads the land, and how wide a phone looks (70 degrees up and down, 20 to 9)
RADIUS, HALF_VIEW = 1024, math.atan(math.tan(math.radians(35)) * 20 / 9)


def walk(points, gap=8.0):
    """Places along the smooth curve, `gap` studs apart, and the way there."""
    line = []
    for k in range(len(points) - 1):
        a, b = points[max(k - 1, 0)], points[k]
        c, d = points[k + 1], points[min(k + 2, len(points) - 1)]
        for t in np.arange(0, 1, 2 / np.linalg.norm(c - b)):
            line.append(0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t**2 + (3 * b - a - 3 * c + d) * t**3))
    line = np.array(line + [points[-1]])
    long = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(line, axis=0), axis=1))])
    along = np.arange(0, long[-1], gap)
    places = np.column_stack([np.interp(along, long, line[:, k]) for k in (0, 1)])
    ways = np.gradient(places, axis=0)
    return places, ways / np.linalg.norm(ways, axis=1)[:, None]


def from_box(places, middle, size):
    return np.linalg.norm(np.maximum(np.abs(places - middle) - np.array(size) / 2, 0), axis=1)


def forest(seed=1995):
    """x, z, turn, height, width, whether a birch, whether near: a line for each tree within reach of the loop road."""
    loop, _ = walk(LOOP)
    low, high = loop.min(0) - RADIUS - 50, loop.max(0) + RADIUS + 50
    chance = np.random.default_rng(seed)
    x, z = np.meshgrid(np.arange(low[0], high[0], SPACING), np.arange(low[1], high[1], SPACING))
    places = np.column_stack([x.ravel(), z.ravel()])
    places = places + chance.uniform(-MOVED, MOVED, places.shape)
    roads = np.concatenate([loop[::4], *(walk(lane)[0][::4] for lane in LANES.values())])
    far = np.concatenate([np.linalg.norm(part[:, None] - roads, axis=2).min(1) for part in np.array_split(places, 40)])
    for middle, size in (VILLAGE, *PLOTS):
        far = np.minimum(far, from_box(places, middle, size))
    free = far > FREE
    for middle, radius in FIELDS:
        free &= np.linalg.norm((places - middle) / np.array(radius), axis=1) > 1
    size, kind = chance.random(len(places)), chance.random(len(places))
    trees = np.column_stack([places, 6 * size, 26 + 18 * size, 12 + 6 * kind, kind < BIRCH, far < NEAR])
    return trees[free]


def count():
    trees, (places, ways) = forest(), walk(LOOP)
    lines = []
    for k in range(0, len(places), 10):
        for heading in (1, -1):
            offset = trees[:, :2] - places[k]
            far = np.linalg.norm(offset, axis=1)
            seen = (far < RADIUS) & ((offset @ (heading * ways[k])) > np.cos(HALF_VIEW) * far)
            near, birch = trees[seen, 6] > 0, trees[seen, 5] > 0
            lines.append((k * 8, heading, near.sum(), (near & birch).sum(), (~near).sum()))
    return trees, np.array(lines)


if __name__ == "__main__":
    import json
    import os
    import struct

    here = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "upload")

    def weight(name):
        with open(os.path.join(here, name + ".glb"), "rb") as file:
            file.seek(12)
            long = struct.unpack("<I4s", file.read(8))[0]
            words = json.loads(file.read(long))
        return sum(words["accessors"][p["indices"]]["count"] // 3 for m in words["meshes"] for p in m["primitives"])

    spruce = np.mean([weight(f"spruce_{k}") + weight(f"spruce_{k}_snow") for k in "abc"])
    birch, far = np.mean([weight(f"birch_{k}") for k in "ab"]), max(weight(f"spruce_{k}_far_winter") for k in "abc")
    trees, lines = count()
    heavy = (lines[:, 2] - lines[:, 3]) * spruce + lines[:, 3] * birch + lines[:, 4] * (far + 1)
    print(f"{len(trees)} trees within {RADIUS} studs of the loop road, {int(trees[:, 6].sum())} of them near")
    for words, pick in (("most", heavy.argmax()), ("middle", np.argsort(heavy)[len(heavy) // 2])):
        along, heading, near, birches, others = lines[pick]
        print(f"{words}: at {along} studs, heading {heading}: {near} near ({birches} birches), {others} far, {heavy[pick]:.0f} triangles")
