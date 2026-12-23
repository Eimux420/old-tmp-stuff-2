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

import strips_map  # noqa: F401  It adds the strips of the road.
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
    """One row of branches around the trunk: from `top` down to the tips at `low`."""

    def __init__(self, chance, n, radius, low, top, inner):
        self.n, self.top, self.inner, turn = n, top, inner, chance.random() * math.tau
        step = math.tau / n
        self.angles = [turn + step * k for k in range(n)]
        self.tips = [around(a + step * (0.5 + chance.uniform(-0.10, 0.10)), radius * chance.uniform(0.86, 1.0), low + chance.uniform(-0.3, 0.5)) for a in self.angles]
        self.notches = [around(a, radius * chance.uniform(0.66, 0.76), low + radius * 0.16 + chance.uniform(0, 0.4)) for a in self.angles]

    def ring(self, k):
        return around(self.angles[k % self.n], self.inner, self.top)

    def skin(self, strip, first=0):
        shapes, high = [], STRIPS[strip].high
        for k in range(self.n):
            a, b, tip = self.notches[k], self.notches[(k + 1) % self.n], self.tips[k]
            c, d, u = self.ring(k), self.ring(k + 1), first + k
            out = Vector((tip.x, 3.0, tip.z))
            shapes.append(facing([a, tip, c], [(u, 0.2 * high), (u + 0.5, 0), (u + 0.25, high)], out, strip))
            shapes.append(facing([tip, b, d], [(u + 0.5, 0), (u + 1, 0.2 * high), (u + 0.75, high)], out, strip))
            shapes.append(facing([tip, d, c], [(u + 0.5, 0), (u + 0.75, high), (u + 0.25, high)], out, strip))
        return shapes

    def below(self):
        """The dark side that somebody sees who stands under the tree."""
        middle, shapes = UP * (self.notches[0].y + (self.top - self.notches[0].y) * 0.30), []
        for k in range(self.n):
            for one, two, u in ((self.notches[k], self.tips[k], k), (self.tips[k], self.notches[(k + 1) % self.n], k + 0.5)):
                shapes.append(facing([one, two, middle], [(u, 0), (u + 0.5, 0), (u + 0.25, 2)], -UP, "under"))
        return shapes

    def snow(self, chance):
        """A soft cushion on the branches. Its edge goes down between the needles."""
        shapes, inner, middle, outer = [], [], [], []
        for k in range(self.n):
            top = self.ring(k)
            for line, end, reach in ((middle, self.notches[k], 0.45), (middle, self.tips[k], 0.52)):
                p = top.lerp(end, reach * chance.uniform(0.9, 1.1))
                line.append(p + Vector((p.x, 0, p.z)).normalized() * 0.25 + UP * 0.42)
            outer += [top.lerp(self.notches[k], chance.uniform(0.66, 0.84)) - UP * 0.2, top.lerp(self.tips[k], chance.uniform(0.70, 0.86)) - UP * 0.2]
            inner.append(top * 1.0 + UP * 0.1)
        n = 2 * self.n
        for k in range(self.n):
            a, b, c, d = middle[2 * k], middle[2 * k + 1], middle[(2 * k + 2) % n], inner[k]
            out = Vector((b.x, 4.0, b.z))
            e = inner[(k + 1) % self.n]
            shapes += [facing(p, [(q.x, q.z % 4) for q in p], out, "drift") for p in ([a, b, d], [b, c, e], [b, e, d])]
        for k in range(n):
            p = [middle[k], middle[(k + 1) % n], outer[(k + 1) % n], outer[k]]
            shapes.append(facing(p, [(k * 1.2, 3), (k * 1.2 + 1.2, 3), (k * 1.2 + 1.2, 1), (k * 1.2, 1)], Vector((p[0].x, 2.0, p[0].z)), "drift"))
        return shapes


def spruce(seed, rows):
    chance = random.Random(seed)
    tiers = []
    for n, radius, low, top in rows:
        tiers.append(Tier(chance, n, radius, low, top, max(0.12, 0.10 * radius) if top < 38.9 else 0.03))
    tree = tube([Vector((0, 0, 0)), Vector((0, 9, 0))], [0.65, 0.5], 6, "bark")
    snow = []
    for number, tier in enumerate(tiers):
        tree += tier.skin("spruce", number * 3) + tier.below()
        snow += tier.snow(chance)
    return tree, snow


SPRUCE_A = ((9, 7.5, 4.3, 14.5), (8, 6.4, 9.8, 20.0), (8, 5.3, 15.4, 25.5), (7, 4.2, 21.0, 31.0), (6, 3.0, 26.6, 35.5), (5, 1.8, 32.0, 39.0))
SPRUCE_B = ((8, 7.5, 4.6, 15.5), (8, 6.0, 11.4, 22.5), (7, 4.7, 18.2, 29.5), (6, 3.3, 25.2, 35.0), (5, 1.9, 31.4, 39.0))
SPRUCE_FAR = ((6, 7.5, 4.0, 20.0), (5, 5.2, 14.5, 30.0), (4, 3.0, 25.0, 39.0))


def far_spruce(strip):
    chance, shapes, high = random.Random(3), [], STRIPS[strip].high
    for number, (n, radius, low, top) in enumerate(SPRUCE_FAR):
        tier = Tier(chance, n, radius, low, top, 0.05)
        for k in range(n):
            # Only the tips make the edge, so one branch is one triangle and a half.
            a, b, c = tier.tips[k], tier.tips[(k + 1) % n], Vector((0, top, 0))
            u = number * 3 + k
            shapes.append(facing([a, b, c], [(u + 0.5, 0), (u + 1.5, 0), (u + 1, high)], Vector((a.x + b.x, 3, a.z + b.z)), strip))
    return shapes + tube([Vector((0, 0, 0)), Vector((0, 6, 0))], [0.65, 0.6], 3, "bark")


def birch(seed=8, branches=15, twigs=6):
    chance = random.Random(seed)
    path = [Vector((0.0, 0, 0)), Vector((0.10, 5, 0.05)), Vector((-0.15, 11, 0.15)), Vector((0.2, 17, -0.1)), Vector((0.0, 22.5, 0.1)), Vector((0.25, 28, 0))]
    radii = [0.52, 0.42, 0.36, 0.27, 0.16, 0.015]
    shapes, ends = tube(path, radii, 6, "birch"), []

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


def ball(middle, size, seed, strip="leaves"):
    """A rough ball of leaves: 8 around, 3 high."""
    chance, n = random.Random(seed), 7
    rings = [[middle + Vector((size.x * r * math.sin(math.tau * (k + 0.5 * i) / n), size.y * y, size.z * r * math.cos(math.tau * (k + 0.5 * i) / n))) * chance.uniform(0.98, 1.02) for k in range(n)]
             for i, (y, r) in enumerate(((-0.55, 0.78), (0.15, 1.0), (0.72, 0.66)))]
    shapes = []
    for i in range(2):
        for k in range(n):
            a, b, c, d = rings[i][k], rings[i][(k + 1) % n], rings[i + 1][(k + 1) % n], rings[i + 1][k]
            spots = [(k * 2, i * 1.6), (k * 2 + 2, i * 1.6), (k * 2 + 3, i * 1.6 + 1.6), (k * 2 + 1, i * 1.6 + 1.6)]
            shapes.append(facing([a, b, c, d], spots, a + c - middle * 2, strip))
    for ring, tip, y in ((rings[0], -0.95, 0.4), (rings[2], 1.0, 2.8)):
        end = middle + UP * size.y * tip
        for k in range(n):
            shapes.append(facing([ring[k], ring[(k + 1) % n], end], [(k * 2, y), (k * 2 + 2, y), (k * 2 + 1, y + 1.2)], ring[k] + end - middle * 2, strip))
    return shapes


def birch_leaves(far=False):
    if far:
        return ball(Vector((0, 20.4, 0)), Vector((7.1, 7.5, 7.1)), 1)
    shapes = []
    for k, (x, y, z, wide, high) in enumerate(((0.3, 23.6, 0, 4.6, 4.4), (3.0, 18.6, 1.2, 4.1, 4.2), (-2.8, 19.4, 1.8, 4.2, 4.2), (-0.6, 17.6, -3.0, 4.1, 4.4), (0.2, 15.6, 2.6, 3.5, 3.0))):
        shapes += ball(Vector((x, y, z)), Vector((wide, high, wide)), k)
    return shapes


def far_birch():
    chance = random.Random(4)
    shapes = tube([Vector((0, 0, 0)), Vector((0, 14, 0)), Vector((0, 28, 0))], [0.5, 0.32, 0.01], 3, "birch")
    for k in range(11):
        foot, a = Vector((0, 8.5 + 1.5 * k, 0)), k * 2.4
        reach = 6.9 * math.sqrt(max(0.15, 1 - ((foot.y + 2 - 19.5) / 9) ** 2))
        shapes += tube([foot, foot + around(a, reach, min(6.0, 27.5 - foot.y))], [0.20, 0.0], 3, "twig", chance.random() * 6)
    return shapes


def build():
    models = {}
    for name, seed, rows in (("spruce_a", 1, SPRUCE_A), ("spruce_b", 2, SPRUCE_B)):
        tree, snow = spruce(seed, rows)
        models[name], models[name + "_snow"] = {"meshes": {"Tree": tree}}, {"meshes": {"Snow": snow}}
    models["spruce_far"] = {"meshes": {"Tree": far_spruce("spruce")}}
    models["spruce_far_winter"] = {"meshes": {"Tree": far_spruce("spruce_white")}}
    models["birch"] = {"meshes": {"Tree": birch()[0]}}
    models["birch_leaves"] = {"meshes": {"Leaves": birch_leaves()}}
    models["birch_far"] = {"meshes": {"Tree": far_birch()}}
    models["birch_far_leaves"] = {"meshes": {"Leaves": birch_leaves(True)}}
    return models
