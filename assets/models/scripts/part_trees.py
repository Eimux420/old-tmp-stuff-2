"""The trees of the forest: spruces and birches, near and far, with their snow and their leaves.

Every tree stands in its zero point, which `_Forest.luau` puts 0.6 studs into the ground. The game stretches each one.
A spruce here is 15 wide and 39 high, so a tree of `Trees.luau` has the scale (Width / 15, (Height + 4) / 39, Width / 15).
A birch is 14.25 wide and 28 high: (Width / 15, Height / 35, Width / 15).

A near tree is bare, and its snow and its leaves are models of their own. Of a far one there are whole copies for winter
and for summer, because the game changes whole pieces of forest there.
"""

import sys

sys.dont_write_bytecode = True

import math
import random

from mathutils import Vector

import strips_road  # noqa: F401  It adds the strips of the road.
from hall import STRIPS, facing

UP = Vector((0, 1, 0))


def around(a, r, y):
    return Vector((r * math.sin(a), y, r * math.cos(a)))


def tube(path, radii, sides, strip, start=0.0):
    """A bent pipe without ends. Its picture runs along it."""
    shapes, along, high = [], start, STRIPS[strip].high
    rings = []
    for k, (p, r) in enumerate(zip(path, radii)):
        way = (path[min(k + 1, len(path) - 1)] - path[max(k - 1, 0)]).normalized()
        one = way.cross(Vector((0.3, 0.1, 1.0))).normalized()
        two = way.cross(one)
        rings.append([p + (one * math.cos(t) + two * math.sin(t)) * r for t in (math.tau * n / sides for n in range(sides))])
    for k in range(len(path) - 1):
        long = (path[k + 1] - path[k]).length
        for n in range(sides):
            m = (n + 1) % sides
            low, top = high * n / sides, high * (n + 1) / sides
            if radii[k + 1] < 0.02:
                points, spots = [rings[k][n], rings[k][m], path[k + 1]], [(along, low), (along, top), (along + long, (low + top) / 2)]
            else:
                points = [rings[k][n], rings[k][m], rings[k + 1][m], rings[k + 1][n]]
                spots = [(along, low), (along, top), (along + long, top), (along + long, low)]
            middle = sum(points, Vector()) / len(points)
            shapes.append(facing(points, spots, middle - (path[k] + path[k + 1]) / 2, strip))
        along += long
    return shapes


class Tier:
    """One row of branches: each hangs from the trunk at `top` to its tip at about `low`. Two triangles are one branch."""

    def __init__(self, chance, n, radius, low, top, ragged=1.0):
        self.n, self.apex, turn, step = n, UP * top, chance.random() * math.tau, math.tau / n
        angles = [turn + step * (k + 0.16 * ragged * chance.uniform(-1, 1)) for k in range(n)]
        self.tips, self.notches = [], []
        for k, a in enumerate(angles):
            reach = radius * (1 - 0.24 * ragged * chance.random())
            self.tips.append(around(a + step * 0.5, reach, low + (radius - reach) * 0.5 + 0.035 * radius * chance.uniform(-1, 1) * ragged))
            self.notches.append(around(a, radius * chance.uniform(0.56, 0.68), low + radius * chance.uniform(0.10, 0.22)))

    def branch(self, k):
        return self.notches[k], self.tips[k], self.notches[(k + 1) % self.n]

    def skin(self, strip, first=0):
        shapes, high = [], STRIPS[strip].high
        for k in range(self.n):
            a, tip, b = self.branch(k)
            u, out = first + k, Vector((tip.x, 3.0, tip.z))
            shapes.append(facing([a, tip, self.apex], [(u, 0.24 * high), (u + 0.5, 0), (u + 0.5, high)], out, strip))
            shapes.append(facing([tip, b, self.apex], [(u + 0.5, 0), (u + 1, 0.24 * high), (u + 0.5, high)], out, strip))
        return shapes

    def below(self, whole):
        """The dark side that somebody sees who stands under the tree. Only the lowest row needs its middle."""
        middle, shapes = UP * (self.notches[0].y + 1.2), []
        for k in range(self.n):
            a, tip, b = self.branch(k)
            shapes.append(facing([a, tip, b], [(k, 0.6), (k + 0.5, 0), (k + 1, 0.6)], -UP, "under"))
            if whole:
                shapes.append(facing([a, b, middle], [(k, 0.6), (k + 1, 0.6), (k + 0.5, 2)], -UP, "under"))
        return shapes

    def snow(self, chance, much):
        """A cushion on nearly every branch. Its edge goes down between the needles."""
        shapes = []
        for k in range(self.n):
            if chance.random() > much:
                continue
            a, tip, b = self.branch(k)
            inner, outer = self.apex.lerp(tip, chance.uniform(0.26, 0.36)), self.apex.lerp(tip, chance.uniform(0.84, 0.97))
            left, right = (self.apex.lerp(tip, 0.70).lerp(self.apex.lerp(side, 0.84), chance.uniform(0.62, 0.92)) for side in (a, b))
            down = 0.10 * UP
            wide = (right - left).length
            crown = self.apex.lerp(tip, chance.uniform(0.60, 0.70)) + (UP * 0.75 + Vector((tip.x, 0, tip.z)).normalized() * 0.5) * (0.16 + 0.17 * wide)
            corners = [inner - down, left - down, outer - down * 0.5, right - down]
            u = chance.random() * 8
            spots = [(u, 3.8), (u - 0.9, 2.0), (u, 0.2), (u + 0.9, 2.0)]
            for i in range(4):
                j = (i + 1) % 4
                shapes.append(facing([corners[i], corners[j], crown], [spots[i], spots[j], (u, 2.2)], Vector((tip.x, 4.0, tip.z)), "drift"))
        return shapes


def spruce(seed, rows, much=0.92, ragged=1.0):
    chance = random.Random(seed)
    tiers = [Tier(chance, *row, ragged) for row in rows]
    foot = max(rows[0][2] + 2.5, 6.0)
    tree = tube([Vector((0, 0, 0)), Vector((0, foot, 0))], [0.65, 0.5], 5, "bark")
    snow = []
    for number, tier in enumerate(tiers):
        tree += tier.skin("spruce", number * 3) + tier.below(number == 0)
        snow += tier.snow(chance, much)
    return tree, snow


# Rows of branches: how many, how far they reach, how high their tips are, and where they hang from.
# A broad old tree, a slim one with short branches, and one that lost its lowest branches.
SPRUCES = {
    "a": (1, 0.94, 0.8, ((9, 7.5, 3.4, 12.0), (9, 6.9, 7.2, 16.6), (8, 6.1, 11.4, 21.0), (8, 5.1, 15.8, 25.4), (7, 4.1, 20.4, 29.6), (6, 3.1, 25.0, 33.6), (5, 2.1, 29.6, 36.8), (4, 1.1, 34.0, 39.0))),
    "b": (2, 0.86, 1.25, ((8, 7.5, 4.6, 12.6), (7, 5.7, 9.4, 17.8), (8, 5.8, 13.6, 22.6), (7, 4.3, 18.6, 27.2), (6, 3.9, 23.2, 31.6), (5, 2.5, 28.4, 35.6), (4, 1.4, 33.2, 39.0))),
    "c": (6, 0.92, 1.0, ((7, 6.6, 9.6, 17.0), (8, 7.5, 12.4, 21.6), (8, 6.3, 16.8, 26.0), (7, 4.9, 21.4, 30.2), (6, 3.6, 26.2, 34.0), (5, 2.2, 31.0, 37.0), (4, 1.1, 35.0, 39.0))),
}
FAR = {
    "a": ((6, 7.5, 3.4, 17.0), (5, 6.0, 11.4, 26.0), (5, 4.2, 20.0, 33.6), (4, 2.4, 28.4, 39.0)),
    "b": ((5, 7.5, 4.6, 17.0), (5, 5.6, 12.6, 26.5), (5, 3.9, 21.4, 34.0), (4, 2.0, 30.0, 39.0)),
    "c": ((6, 7.5, 10.0, 22.6), (5, 6.0, 16.8, 29.0), (5, 4.0, 23.4, 35.0), (4, 2.2, 30.4, 39.0)),
}


def far_spruce(kind, strip):
    chance, shapes, high = random.Random(SPRUCES[kind][0] + 20), [], STRIPS[strip].high
    for number, (n, radius, low, top) in enumerate(FAR[kind]):
        tier = Tier(chance, n, radius, low, top, 0.6)
        for k in range(n):
            # Only the tips make the edge, so one branch is one triangle.
            a, b, u = tier.tips[k], tier.tips[(k + 1) % n], number * 3 + k
            shapes.append(facing([a, b, tier.apex], [(u + 0.5, 0), (u + 1.5, 0), (u + 1, high)], Vector((a.x + b.x, 3, a.z + b.z)), strip))
    foot = FAR[kind][0][2] + 3
    return shapes + tube([Vector((0, 0, 0)), Vector((0, foot, 0))], [0.65, 0.6], 3, "bark")


def birch(seed=8, branches=13, twigs=5, path=None):
    chance = random.Random(seed)
    path = path or [Vector((0.0, 0, 0)), Vector((0.10, 5, 0.05)), Vector((-0.15, 11, 0.15)), Vector((0.2, 17, -0.1)), Vector((0.0, 22.5, 0.1)), Vector((0.25, 28, 0))]
    radii = [0.52, 0.42, 0.36, 0.27, 0.16, 0.015]
    shapes, ends = tube(path, radii, 5, "birch"), []

    def on_trunk(y):
        for a, b in zip(path, path[1:]):
            if a.y <= y <= b.y:
                return a.lerp(b, (y - a.y) / (b.y - a.y))

    for k in range(branches):
        high = 8.5 + 15.0 * k / (branches - 1) + chance.uniform(-0.4, 0.4)
        a, foot = k * 2.4 + chance.uniform(-0.3, 0.3), on_trunk(high)
        # The crown is a ball, and every branch ends on it.
        reach = 6.9 * math.sqrt(max(0.08, 1 - ((high + 4.0 - 18.5) / 9.4) ** 2)) * chance.uniform(0.80, 1.0)
        # It climbs, and then its end gets heavy and level.
        elbow, end = foot + around(a, reach * 0.52, reach * 0.85), foot + around(a + 0.15, reach, reach * 1.15)
        elbow.y, end.y = min(elbow.y, 26.6), min(end.y, 27.4)
        thick = 0.17 - 0.006 * k
        shapes += tube([foot, elbow, end], [thick, thick * 0.62, 0.012], 3, "birch" if k < 5 else "twig", 9.0)
        for n in range(twigs):
            at = foot.lerp(elbow, 0.45 + 0.25 * n) if n < 2 else elbow.lerp(end, (n - 1.6) / (twigs - 1.3))
            side = a + (1 if n % 2 else -1) * chance.uniform(0.4, 1.2)
            long = chance.uniform(2.2, 3.8)
            # The thin ones reach up near the trunk and hang down at the end.
            lift = chance.uniform(0.35, 0.8) if n < 3 else chance.uniform(-0.95, -0.1)
            shapes += tube([at, at + around(side, long * math.sqrt(1 - lift * lift), lift * long)], [0.065, 0.0], 3, "twig", n * 1.3)
        ends.append(end)
    return shapes, ends


BIRCHES = {
    "a": (8, None),
    # This one leans, as many do that grew up in the shade.
    "b": (15, [Vector((0.0, 0, 0)), Vector((0.55, 5, 0.1)), Vector((1.3, 11, -0.1)), Vector((1.5, 17, 0.2)), Vector((1.1, 22.5, 0.1)), Vector((0.9, 28, 0.2))]),
}


def ball(middle, size, seed, strip="leaves", n=7, levels=((-0.55, 0.78), (0.15, 1.0), (0.72, 0.66))):
    """A rough ball of leaves."""
    chance, wide = random.Random(seed), 14 / n
    rings = [[middle + Vector((size.x * r * math.sin(math.tau * (k + 0.5 * i) / n), size.y * y, size.z * r * math.cos(math.tau * (k + 0.5 * i) / n))) * chance.uniform(0.97, 1.03) for k in range(n)]
             for i, (y, r) in enumerate(levels)]
    shapes = []
    for i in range(len(rings) - 1):
        for k in range(n):
            a, b, c, d = rings[i][k], rings[i][(k + 1) % n], rings[i + 1][(k + 1) % n], rings[i + 1][k]
            spots = [(k * wide, i * 1.6), ((k + 1) * wide, i * 1.6), ((k + 1.5) * wide, i * 1.6 + 1.6), ((k + 0.5) * wide, i * 1.6 + 1.6)]
            shapes += [facing([p[0] for p in q], [p[1] for p in q], a + c - middle * 2, strip) for q in (list(zip((a, b, c), spots)), [(a, spots[0]), (c, spots[2]), (d, spots[3])])]
    for ring, tip, y in ((rings[0], -0.95, 0.4), (rings[-1], 1.0, 2.8)):
        end = middle + UP * size.y * tip
        for k in range(n):
            shapes.append(facing([ring[k], ring[(k + 1) % n], end], [(k * wide, y), ((k + 1) * wide, y), ((k + 0.5) * wide, y + 1.2)], ring[k] + end - middle * 2, strip))
    return shapes


def birch_leaves(kind):
    shift = 1.2 if kind == "b" else 0.0
    shapes = []
    for k, (x, y, z, wide, high) in enumerate(((0.3, 23.6, 0, 4.6, 4.4), (3.0, 18.6, 1.2, 4.1, 4.2), (-2.8, 19.4, 1.8, 4.2, 4.2), (-0.6, 17.6, -3.0, 4.1, 4.4), (0.2, 15.6, 2.6, 3.5, 3.0))):
        if kind == "b":
            x, z = z * 0.95, x
        shapes += ball(Vector((x + shift, y, z)), Vector((wide, high, wide)), k, n=6, levels=((-0.45, 0.88), (0.45, 0.88)))
    return shapes


def far_birch(kind, summer=False):
    top = 1.0 if kind == "b" else 0.0
    shapes = tube([Vector((0, 0, 0)), Vector((top * 1.4, 14, 0)), Vector((top, 28 if not summer else 20, 0))], [0.5, 0.36, 0.01], 3, "birch")
    if summer:
        return shapes + ball(Vector((top, 19.8, 0)), Vector((6.9, 8.2, 6.9)), 1, n=5, levels=((-0.42, 0.90), (0.42, 0.86)))
    for k in range(6):
        foot, a = Vector((top * 1.2, 9.5 + 2.6 * k, 0)), k * 2.4 + top
        reach = 6.9 * math.sqrt(max(0.15, 1 - ((foot.y + 2 - 19.5) / 9) ** 2))
        shapes += tube([foot, foot + around(a, reach, min(6.0, 27.5 - foot.y))], [0.34, 0.0], 3, "twig", k * 1.1)
    return shapes


def build():
    models = {}
    for kind, (seed, much, ragged, rows) in SPRUCES.items():
        tree, snow = spruce(seed, rows, much, ragged)
        models[f"spruce_{kind}"], models[f"spruce_{kind}_snow"] = {"meshes": {"Spruce": tree}}, {"meshes": {"Snow": snow}}
        models[f"spruce_{kind}_far_winter"] = {"meshes": {"Spruce": far_spruce(kind, "spruce_white")}}
        models[f"spruce_{kind}_far_summer"] = {"meshes": {"Spruce": far_spruce(kind, "spruce")}}
    for kind, (seed, path) in BIRCHES.items():
        models[f"birch_{kind}"] = {"meshes": {"Birch": birch(seed, path=path)[0]}}
        models[f"birch_{kind}_leaves"] = {"meshes": {"Leaves": birch_leaves(kind)}}
        models[f"birch_{kind}_far_winter"] = {"meshes": {"Birch": far_birch(kind)}}
        models[f"birch_{kind}_far_summer"] = {"meshes": {"Birch": far_birch(kind, True)}}
    return models
