"""What the models of the village share (set 10): blocks, pipes, soft snow, and the shell of a house.

Everything big is covered with strips that repeat (`hall.py`). `strips_village.py` has the strips of the village.
Parts stand in their zero point and look to -z, like the grey ones of `_Village.luau` and `Houses.luau`.
"""

import sys

sys.dont_write_bytecode = True

import math
import random

from mathutils import Matrix, Vector

import strips_village  # noqa: F401
from hall import ROOF, SNOW, STRIPS, WAYS, Hall, bar, cover, facing, rect
from shared import Face

UP = Vector((0, 1, 0))
SNOWY = "vi_snow"


def block(low, high, strip, hide=()):
    """A block out of a strip that need not stack, with its long side along the strip."""
    a, b = Vector(low), Vector(high)
    size, middle = b - a, (a + b) / 2
    k = max(range(3), key=lambda n: size[n])
    others = [n for n in range(3) if n != k]
    way = Vector([size[n] / 2 if n == k else 0 for n in range(3)])
    out = Vector([1 if n == others[1] else 0 for n in range(3)])
    return bar(middle - way, middle + way, size[others[0]], size[others[1]], strip, out, hide)


def stack(low, high, strip, sides=("left", "right", "front", "back", "top")):
    """Some sides of an upright block, covered with a strip that stacks."""
    ways = {"left": (0, 0, (-1, 0, 0)), "right": (0, 1, (1, 0, 0)), "front": (2, 0, (0, 0, -1)), "back": (2, 1, (0, 0, 1)), "bottom": (1, 0, (0, -1, 0)), "top": (1, 1, (0, 1, 0))}
    shapes = []
    for side in sides:
        axis, far, out = ways[side]
        a, b = list(low), list(high)
        a[axis] = b[axis] = (low, high)[far][axis]
        level = axis == 1
        shapes += cover(rect(a, b, axis), out, [strip], up=(0, 0, 1) if level else UP, base=low[2] if level else low[1])
    return shapes


def tube(path, radii, sides, strip, start=0.0):
    """A bent pipe without ends. A radius of 0 makes a point. Its picture runs along it."""
    path = [Vector(p) for p in path]
    shapes, along, high, rings = [], start, STRIPS[strip].high, []
    for k, (p, r) in enumerate(zip(path, radii)):
        way = (path[min(k + 1, len(path) - 1)] - path[max(k - 1, 0)]).normalized()
        one = way.cross(Vector((0.3, 0.1, 1.0))).normalized()
        two = way.cross(one)
        rings.append([p + (one * math.cos(t) + two * math.sin(t)) * r for t in (math.tau * n / sides for n in range(sides))])
    shape = []
    for k in range(len(path) - 1):
        long = (path[k + 1] - path[k]).length
        for n in range(sides):
            m = (n + 1) % sides
            low, top = high * n / sides, high * (n + 1) / sides
            corners = [(rings[k][n], (along, low)), (rings[k][m], (along, top)), (rings[k + 1][m], (along + long, top)), (rings[k + 1][n], (along + long, low))]
            if radii[k + 1] < 1e-3:
                corners = [*corners[:2], (path[k + 1], (along + long, (low + top) / 2))]
            if radii[k] < 1e-3:
                corners = [(path[k], (along, (low + top) / 2)), *corners[2:]]
            points = [c[0] for c in corners]
            shape += facing(points, [c[1] for c in corners], sum(points, Vector()) / len(points) - (path[k] + path[k + 1]) / 2, strip)
        along += long
    return [shape]


def grid(rows, strip, out, shift=0.0):
    """A soft skin over rows of corners, the lowest row first. `out` is about the way it looks."""
    high, shape, v = STRIPS[strip].high, [], [0.0]
    for one, two in zip(rows, rows[1:]):
        v.append(min(v[-1] + sum((b - a).length for a, b in zip(one, two)) / len(one), high))
    u = [shift]
    for a, b in zip(rows[0], rows[0][1:]):
        u.append(u[-1] + (b - a).length)
    for i in range(len(rows) - 1):
        for k in range(len(u) - 1):
            c = [(rows[i][k], (u[k], v[i])), (rows[i][k + 1], (u[k + 1], v[i])), (rows[i + 1][k + 1], (u[k + 1], v[i + 1])), (rows[i + 1][k], (u[k], v[i + 1]))]
            for three in ((c[0], c[1], c[2]), (c[0], c[2], c[3])):
                points = [p for p, _ in three]
                if (points[1] - points[0]).cross(points[2] - points[0]).length > 1e-5:
                    shape.append((Face(points, [s for _, s in three], strip, strip)))
    # The whole skin is wound one way, so one look at its sum is enough.
    total = sum((f.normal() for f in shape), Vector())
    if total.dot(Vector(out)) < 0:
        for face in shape:
            face.points.reverse()
            face.spots.reverse()
    return [shape]


def mound(low, high, inset=0.18, strip=SNOWY):
    """Snow on a small level thing: `low` and `high` are the corners of the block that it fills."""
    (x0, y0, z0), (x1, y1, z1) = low, high
    ring = lambda more, y: [Vector(p) for p in ((x0 + more, y, z0 + more), (x1 - more, y, z0 + more), (x1 - more, y, z1 - more), (x0 + more, y, z1 - more), (x0 + more, y, z0 + more))]
    shape = grid([ring(0, y0), ring(0.02, y0 + 0.6 * (y1 - y0)), ring(inset, y1)], strip, (0, 0, 0))[0]
    for face in shape:
        middle = sum(face.points, Vector()) / 3 - Vector(((x0 + x1) / 2, y0 - 1, (z0 + z1) / 2))
        if face.normal().dot(Vector((middle.x, 0.01, middle.z))) < 0:
            face.points.reverse()
            face.spots.reverse()
    top = ring(inset, y1)[:4]
    return [shape + facing(top, [(p.x - x0, min(p.z - z0, STRIPS[strip].high)) for p in top], UP, strip)]


def turned(shapes, matrix):
    """Open shapes somewhere else, with the same picture on them."""
    return [[Face([matrix @ p for p in f.points], f.spots, f.chart, f.surface) for f in shape] for shape in shapes]


def drift(wide, deep, gap, seed, high=0.8, far=1.7):
    """Snow that the wind left along the walls of a building. It stays away from the door, which is `gap` wide."""
    dice = random.Random(seed)
    x, z = wide / 2, deep / 2
    path = [(gap / 2, -z, 0, -1), ((gap / 2 + x) / 2, -z, 0, -1), (x, -z, 1, -1), (x, -z / 3, 1, 0), (x, z / 3, 1, 0), (x, z, 1, 1), (x / 3, z, 0, 1), (-x / 3, z, 0, 1),
            (-x, z, -1, 1), (-x, z / 3, -1, 0), (-x, -z / 3, -1, 0), (-x, -z, -1, -1), (-(gap / 2 + x) / 2, -z, 0, -1), (-gap / 2, -z, 0, -1)]
    rows = [[], [], []]
    for k, (a, b, p, q) in enumerate(path):
        end = k in (0, len(path) - 1)
        h, d = (0.12 if end else high * dice.uniform(0.6, 1.4)), (0.7 if end else far * dice.uniform(0.75, 1.35))
        rows[0].append(Vector((a + p * d, -0.15, b + q * d)))
        rows[1].append(Vector((a + p * d * 0.5, h * 0.62, b + q * d * 0.5)))
        rows[2].append(Vector((a + p * 0.2, h, b + q * 0.2)))
    return grid(rows, SNOWY, UP)


class Home(Hall):
    """A house as big as a grey one. `has_room` says whether players go in. Its zero point is on the ground in its middle."""

    WALL, FLOOR, FRAME, FOOT = 1.0, 0.6, 0.4, 0.3
    # How far behind the wall's outside a window's pane lies
    PANE = 0.40

    def __init__(self, size, rise, door, windows, has_room):
        self.has_room = has_room
        super().__init__(size, rise, [("Front", "Door", 0.0, *door), *((side, "Window", at, wide, low, top) for side, at, wide, low, top in windows)])

    def outer(self, *strips):
        return [s for s in self.walls(list(strips), ["vi_room_foot", "vi_room"]) if s[0].chart in strips]

    def room(self):
        """The inner side of the walls, the floor and the ceiling, with a moulding between them."""
        inside = [s for s in self.walls(["vi_lap"], ["vi_room_foot", "vi_room"]) if s[0].chart != "vi_lap"]
        x, z, y = self.wide / 2 - self.WALL, self.deep / 2 - self.WALL, self.high - 0.4
        cut_off = [s for s in inside if min(p.y for p in s[0].points) < y]
        for s in (-1, 1):
            cut_off += bar((-x, y - 0.2, s * (z - 0.06)), (x, y - 0.2, s * (z - 0.06)), 0.4, 0.12, "vi_ceiling", (0, 0, -s), hide=("back", "start", "end"))
            cut_off += bar((s * (x - 0.06), y - 0.2, -z), (s * (x - 0.06), y - 0.2, z), 0.4, 0.12, "vi_ceiling", (-s, 0, 0), hide=("back", "start", "end"))
        door = self.openings[0]
        sill = cover(rect((-door[3] / 2, self.FLOOR, -z - self.WALL), (door[3] / 2, self.FLOOR, -z), 1), UP, ["vi_floor"], up=(0, 0, 1), base=-z - self.WALL)
        return cut_off + self.level(self.FLOOR, "vi_floor", 1) + self.level(y, "vi_ceiling", -1) + sill

    def foot(self, strip):
        """The stones under the walls, with a narrow ledge on top. Its corners are cut slanting, so no two lie on each other."""
        shapes = []
        for number, side in enumerate(WAYS):
            _, _, spot = self.spots(side, 0.0)
            out, _, _, length = self.wall(side)
            a, b, y = length / 2 + 0.3, length / 2 - 0.1, self.FOOT
            shapes += cover([spot(-a, -1.8, 0.3), spot(a, -1.8, 0.3), spot(a, y, 0.3), spot(-a, y, 0.3)], out, [strip], base=-1.8, shift=number * 3.0)
            shapes.append(facing([spot(-a, y, 0.3), spot(a, y, 0.3), spot(b, y, -0.1), spot(-b, y, -0.1)], [(0, 0), (2 * a, 0), (a + b, 0.4), (a - b, 0.4)], UP, strip))
        return shapes

    def spots(self, side, at):
        out, right, away, _ = self.wall(side)
        return out, right, lambda x, y, d: out * (away + d) + right * (at + x) + UP * y

    def frames(self, strip, bars="cross", head=0.0, curtains=True):
        """Boards around door and windows, sills, bars and curtains. `head` lets the board over a window stand out."""
        shapes = []
        back = -self.WALL - 0.08 if self.has_room else -self.PANE
        for side, kind, at, wide, low, top in self.openings:
            out, right, spot = self.spots(side, at)
            x, f = wide / 2, self.FRAME
            front = 0.14
            mid, deep = (front + back) / 2, front - back
            hide = () if self.has_room else ("back",)
            for s in (-1, 1):
                shapes += bar(spot(s * (x + f / 2), low, mid), spot(s * (x + f / 2), top, mid), f, deep, strip, out, hide=("start", "end", *hide) if low > 1 else ("end", *hide))
            shapes += bar(spot(-x - f - head, top + f / 2, mid + head / 2), spot(x + f + head, top + f / 2, mid + head / 2), f, deep + head, strip, out, hide=hide)
            if kind == "Door":
                continue
            shapes += bar(spot(-x - f - 0.12, low - f / 2, mid + 0.09), spot(x + f + 0.12, low - f / 2, mid + 0.09), f, deep + 0.18, strip, out, hide=hide)
            thin = ("start", "end", *hide)
            d = -self.PANE + 0.10
            shapes += bar(spot(0, low, d), spot(0, top, d), 0.2, 0.2, strip, out, hide=thin)
            tall = top - low
            for y in {"cross": (0.64,), "six": (0.34, 0.67), "many": (0.2, 0.4, 0.6, 0.8), "none": ()}[bars]:
                shapes += bar(spot(-x, low + tall * y, d), spot(x, low + tall * y, d), 0.14, 0.17, strip, out, hide=thin)
            if curtains:
                d = -self.PANE + 0.03
                for s in (-1, 1):
                    q = [spot(s * x, low, d), spot(s * (x - 0.62), low, d), spot(s * (x - 0.95), top, d), spot(s * x, top, d)]
                    shapes.append(facing(q, [(0, 0), (0.62, 0), (0.95, 4), (0, 4)], out, "vi_cloth"))
                q = [spot(-x, top - 0.55, d + 0.02), spot(x, top - 0.55, d + 0.02), spot(x, top, d + 0.02), spot(-x, top, d + 0.02)]
                shapes.append(facing(q, [(0, 0), (wide, 0), (wide, 0.6), (0, 0.6)], out, "vi_cloth"))
        return shapes

    def panes(self):
        """What shines out of the windows. From a room it is seen from behind too."""
        shapes = []
        for side, kind, at, wide, low, top in self.openings:
            if kind == "Window":
                out, _, spot = self.spots(side, at)
                for way in (1, -1) if self.has_room else (1,):
                    d = -self.PANE - (0.04 if way < 0 else 0)
                    shapes.append(facing([spot(x * wide / 2, y, d) for x, y in ((-1, low), (1, low), (1, top), (-1, top))], [(0, 0)] * 4, out * way, "vi_snow"))
        return shapes

    def sill_snow(self):
        shapes = []
        for side, kind, at, wide, low, top in self.openings:
            if kind == "Window":
                _, _, spot = self.spots(side, at)
                a, b = spot(-wide / 2 - 0.4, low, -0.05), spot(wide / 2 + 0.4, low, 0.30)
                shapes += mound([min(a[k], b[k]) for k in range(3)], [max(a[k], b[k]) + (0.26 if k == 1 else 0) for k in range(3)], 0.12)
        return shapes

    def snow(self, seed, columns=7, over=1.4):
        """Snow on the roof, as thick as the grey one, with a lip that hangs over the edge, here more and there less."""
        dice = random.Random(seed)
        x, shapes = self.wide / 2 + over + 0.05, []
        length = self.deep / 2 / math.cos(self.tilt) + over
        ridge = Vector((0, self.high + self.rise, 0))
        for side in (-1, 1):
            down = Vector((0, -math.sin(self.tilt), side * math.cos(self.tilt)))
            out = Vector((0, math.cos(self.tilt), side * math.sin(self.tilt)))
            spot = lambda along, up, across: ridge + down * along + out * (ROOF + up) + Vector((across, 0, 0))
            flat = length - 2.0
            quad = [spot(-(ROOF + SNOW) * math.tan(self.tilt), SNOW, s * x) for s in (-1, 1)] + [spot(flat, SNOW, s * x) for s in (1, -1)]
            shapes += cover(quad, out, [SNOWY], up=-down, base=min((-down).dot(p) for p in quad), shift=side * 7.0)
            rows = [[], [], [], [], []]
            for k in range(columns + 1):
                across = -x + 2 * x * k / columns + (0 if k in (0, columns) else dice.uniform(-0.8, 0.8))
                j = dice.uniform(-0.20, 0.30)
                for row, (along, up) in zip(rows, ((length - 0.4, 0.02), (length + j, 0.02), (length + 0.12 + j, 0.42), (length - 0.55 + j * 0.8, SNOW - 0.10), (flat, SNOW))):
                    row.append(spot(along, up, across))
            shapes += grid(rows, SNOWY, out + down, side * 7.0)
            for s, k in ((-1, 0), (1, -1)):
                points = [spot(-ROOF * math.tan(self.tilt), 0.0, s * x), quad[0 if s < 0 else 1], *(row[k] for row in rows[:0:-1])]
                shapes += cover(points, (s, 0, 0), [SNOWY], base=min(p.y for p in points))
        return shapes
