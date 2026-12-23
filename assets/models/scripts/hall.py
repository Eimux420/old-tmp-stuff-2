"""Walls, roofs and boards for the buildings of a farm, covered with strips that repeat.

A building is far too big for a picture of its own. So its boards and stones come from sheets with strips across
their whole width, and each strip repeats along a wall for ever. `STRIPS` says where each lies and how many studs it
shows. `farm_paint.py` paints them.

A building stands in its zero point, which is on the ground in its middle, and its front looks to minus z, as in
`FarmLayout`. Only faces that somebody can see are made, so these shapes are open. The game keeps the grey blocks,
unseen, for everything that bumps into a wall.
"""

import sys

sys.dont_write_bytecode = True

import math

from mathutils import Matrix, Vector

from shared import Face

SHEET = 1024
# Pixels at the upper and the lower edge of a strip that only keep its neighbours away.
PAD = 4


class Strip:
    """`high` and `long` are the studs that it shows, up and along. `stacks` is true if it fits on top of itself."""

    def __init__(self, sheet, pixels, high, long, stacks=False):
        self.sheet, self.pixels, self.high, self.long, self.stacks = sheet, pixels, high, long, stacks
        self.top = 0


STRIPS = {
    # The barn
    "red_foot": Strip("farm_barn", 200, 5.0, 20.0), "red": Strip("farm_barn", 200, 5.0, 20.0, True),
    "tar": Strip("farm_barn", 130, 5.0, 20.0, True), "raw": Strip("farm_barn", 170, 5.0, 20.0, True),
    "worn": Strip("farm_barn", 150, 5.0, 20.0, True), "stone": Strip("farm_barn", 56, 1.2, 20.0, True),
    "white": Strip("farm_barn", 34, 0.6, 12.0), "beam": Strip("farm_barn", 34, 0.6, 12.0),
    "iron": Strip("farm_barn", 20, 0.3, 8.0), "snow": Strip("farm_barn", 30, 5.0, 20.0, True),
    # The house
    "ochre": Strip("farm_house", 200, 5.0, 20.0, True), "room_foot": Strip("farm_house", 200, 5.0, 20.0),
    "room": Strip("farm_house", 190, 5.0, 20.0), "floor": Strip("farm_house", 160, 5.0, 20.0, True),
    "ceiling": Strip("farm_house", 70, 2.5, 20.0, True), "brick": Strip("farm_house", 60, 2.4, 10.0, True),
    "trim": Strip("farm_house", 34, 0.6, 12.0), "tiles": Strip("farm_house", 96, 5.0, 20.0, True),
    "dark": Strip("farm_house", 12, 2.5, 20.0),
}


def lay_out():
    down = {}
    for strip in STRIPS.values():
        strip.top = down.get(strip.sheet, 0)
        down[strip.sheet] = strip.top + strip.pixels
    assert max(down.values()) <= SHEET, down


lay_out()


class Strips:
    """Stands in for the plan of a part: it finds a corner's place on its strip."""

    def uv(self, chart, spot):
        strip = STRIPS[chart]
        up = min(max(spot[1] / strip.high, 0.0), 1.0)
        y = strip.top + strip.pixels - PAD - up * (strip.pixels - 2 * PAD)
        return spot[0] / strip.long, 1 - y / SHEET


# ---------- faces ----------


def cut(points, up, low, high):
    """The part of a flat outline between two heights."""
    for sign, limit in ((1, low), (-1, -high)):
        kept = []
        for a, b in zip(points, points[1:] + points[:1]):
            ha, hb = sign * up.dot(a) - limit, sign * up.dot(b) - limit
            if ha >= -1e-6:
                kept.append(a)
            if (ha > 1e-6 and hb < -1e-6) or (ha < -1e-6 and hb > 1e-6):
                kept.append(a + (b - a) * (ha / (ha - hb)))
        points = kept
    return points


def cover(points, out, rows, up=(0, 1, 0), base=0.0, shift=0.0):
    """Covers a flat outline with rows of strips, from `base` upward. The last strip goes on to the top.

    `out` is the way the faces look, and `shift` moves the picture along, so that not every wall is the same.
    """
    points, out, up = [Vector(p) for p in points], Vector(out).normalized(), Vector(up).normalized()
    right = up.cross(out)
    if Face(points, [], "", "").normal().dot(out) < 0:
        points.reverse()
    top = max(up.dot(p) for p in points)
    shapes, low, number = [], base, 0
    while low < top - 1e-6:
        strip = rows[min(number, len(rows) - 1)]
        high = low + STRIPS[strip].high
        assert number < len(rows) or STRIPS[strip].stacks, f"{strip} does not stack"
        piece = cut(points, up, low, high)
        if len(piece) > 2 and Face(piece, [], "", "").normal().length > 0.5:
            shapes.append([Face(piece, [(right.dot(p) + shift, up.dot(p) - low) for p in piece], strip, strip)])
        low, number = high, number + 1
    return shapes


def rect(low, high, axis):
    """The four corners of an upright or level rectangle that stands square on `axis` (0, 1, 2)."""
    a, b = [k for k in range(3) if k != axis]
    corners = []
    for i, j in ((0, 0), (1, 0), (1, 1), (0, 1)):
        p = [0.0, 0.0, 0.0]
        p[axis], p[a], p[b] = low[axis], (low[a], high[a])[i], (low[b], high[b])[j]
        corners.append(Vector(p))
    return corners


def bar(start, end, wide, thick, strip, out=(0, 0, -1), hide=(), shift=0.0):
    """A board from `start` to `end`. `out` is the way its broad side looks, `wide` is across that side.

    `hide` leaves out sides that nobody sees: "front", "back", "left", "right", "start", "end".
    """
    start, end, out = Vector(start), Vector(end), Vector(out).normalized()
    along = (end - start).normalized()
    out = (out - along * along.dot(out)).normalized()
    side = along.cross(out)
    high = STRIPS[strip].high
    length = (end - start).length
    corner = {(i, j, k): (end if k else start) + side * (i * wide / 2) + out * (j * thick / 2)
              for i in (-1, 1) for j in (-1, 1) for k in (0, 1)}
    faces = {
        "front": ((-1, 1), (1, 1), out), "back": ((1, -1), (-1, -1), -out),
        "right": ((1, 1), (1, -1), side), "left": ((-1, -1), (-1, 1), -side),
    }
    shapes = []
    for name, (a, b, way) in faces.items():
        if name in hide:
            continue
        points = [corner[(*a, 0)], corner[(*b, 0)], corner[(*b, 1)], corner[(*a, 1)]]
        spots = [(shift, 0), (shift, high), (shift + length, high), (shift + length, 0)]
        shapes.append(facing(points, spots, way, strip))
    for name, k, way in (("start", 0, -along), ("end", 1, along)):
        if name in hide:
            continue
        points = [corner[(-1, -1, k)], corner[(1, -1, k)], corner[(1, 1, k)], corner[(-1, 1, k)]]
        spots = [(shift, 0), (shift + wide, 0), (shift + wide, high * min(thick / wide, 1)), (shift, high * min(thick / wide, 1))]
        shapes.append(facing(points, spots, way, strip))
    return shapes


def facing(points, spots, out, strip):
    face = Face(points, spots, strip, strip)
    if face.normal().dot(Vector(out)) < 0:
        face.points.reverse()
        face.spots.reverse()
    return [face]


def pieces(length, high, holes):
    """What is left of a wall around its doors and windows: `wallPieces.luau` in Python. Holes are (at, width, bottom, top)."""
    done, start = [], -length / 2
    for at, wide, bottom, top in sorted(holes):
        left, right = at - wide / 2, at + wide / 2
        done += [(start, left, 0.0, high), (left, right, 0.0, bottom), (left, right, top, high)]
        start = right
    done.append((start, length / 2, 0.0, high))
    return [p for p in done if p[1] - p[0] > 1e-6 and p[3] - p[2] > 1e-6]


# ---------- a building with one room ----------

WALL, FLOOR, FRAME, OVER = 0.8, 0.2, 0.4, 1.4
ROOF, SNOW = 0.6, 1.1
# The stone foot of a wall reaches this high.
FOOT = 0.6
WAYS = {"Front": Vector((0, 0, -1)), "Back": Vector((0, 0, 1)), "Left": Vector((-1, 0, 0)), "Right": Vector((1, 0, 0))}


class Hall:
    """The numbers of `buildHall.luau`. Openings are (side, kind, at, width, bottom, top), and `at` counts to the right
    for somebody who looks at the wall from outside."""

    WALL, FLOOR, FRAME, FOOT = WALL, FLOOR, FRAME, FOOT

    def __init__(self, size, rise, openings):
        self.wide, self.high, self.deep = size
        self.rise, self.openings = rise, openings
        self.tilt = math.atan2(rise, self.deep / 2)

    def wall(self, side):
        """Its way out, the way to the right as seen from outside, how far away it is, and its length."""
        out = WAYS[side]
        long = side in ("Front", "Back")
        return out, out.cross(Vector((0, 1, 0))) * -1, (self.deep if long else self.wide) / 2, self.wide if long else self.deep

    def holes(self, side):
        return [(at, wide, low, top) for s, _, at, wide, low, top in self.openings if s == side]

    def walls(self, outside, inside):
        """Both skins of the four walls. They are lists of strips, from the ground up."""
        shapes = []
        for number, side in enumerate(WAYS):
            out, right, away, length = self.wall(side)
            for skin, way, at, long, shift in ((outside, out, away, length, 0.0), (inside, -out, away - self.WALL, length - 2 * self.WALL, 3.0)):
                for a, b, low, top in pieces(long, self.high, self.holes(side)):
                    if way == out:
                        low = max(low, self.FOOT if low == 0 else low)
                    points = [out * at + right * x + Vector((0, y, 0)) for x, y in ((a, low), (b, low), (b, top), (a, top))]
                    base = self.FOOT - 0.6 if way == out else self.FLOOR
                    shapes += cover(points, way, skin, base=base, shift=shift + number * 5.0)
        return shapes

    def foot(self, strip="stone"):
        """The stones under the walls. They go on into the ground, and stop at a door."""
        shapes = []
        for number, side in enumerate(WAYS):
            out, right, away, length = self.wall(side)
            doors = [(at, wide + 2 * self.FRAME, -9.0, self.FOOT) for s, kind, at, wide, _, _ in self.openings if s == side and kind == "Door" and self.FLOOR < self.FOOT]
            for a, b, _, _ in pieces(length + 0.6, self.FOOT, [(at, wide, 0.0, self.FOOT) for at, wide, _, _ in doors]):
                spot = lambda x, y, more: out * (away + more) + right * x + Vector((0, y, 0))
                shapes += cover([spot(a, -1.8, 0.3), spot(b, -1.8, 0.3), spot(b, self.FOOT, 0.3), spot(a, self.FOOT, 0.3)], out, [strip], base=-1.8, shift=number * 3.0)
                shapes += cover([spot(a, self.FOOT, 0.3), spot(b, self.FOOT, 0.3), spot(b, self.FOOT, -0.1), spot(a, self.FOOT, -0.1)], (0, 1, 0), [strip], up=out, base=away - 0.5)
            for at, wide, _, _ in doors:
                a, b = at - wide / 2, at + wide / 2
                shapes += cover([spot(a, -1.8, 0.3), spot(b, -1.8, 0.3), spot(b, 0.05, 0.3), spot(a, 0.05, 0.3)], out, [strip], base=-1.8)
                shapes += cover([spot(a, 0.05, 0.3), spot(b, 0.05, 0.3), spot(b, 0.05, 0.0), spot(a, 0.05, 0.0)], (0, 1, 0), [strip], up=out, base=away - 0.5)
                for x, way in ((a, 1), (b, -1)):
                    shapes += cover([spot(x, 0.0, 0.3), spot(x, self.FOOT, 0.3), spot(x, self.FOOT, 0.0), spot(x, 0.0, 0.0)], right * way, [strip], base=-0.6)
        return shapes

    def gables(self, outside):
        shapes = []
        for side in ("Left", "Right"):
            out, _, away, _ = self.wall(side)
            points = [out * away + Vector((0, y, z)) for y, z in ((self.high, -self.deep / 2), (self.high, self.deep / 2), (self.high + self.rise, 0))]
            shapes += cover(points, out, outside, base=self.high, shift=5.0 * list(WAYS).index(side))
        return shapes

    def slab(self, lift, thick, top, under, edge, over=OVER):
        """One slab on each side of the roof. The two meet in the ridge."""
        x = self.wide / 2 + over
        shapes = []
        for side in (-1, 1):
            down = Vector((0, -math.sin(self.tilt), side * math.cos(self.tilt)))
            out = Vector((0, math.cos(self.tilt), side * math.sin(self.tilt)))
            ridge = Vector((0, self.high + self.rise, 0))
            length = self.deep / 2 / math.cos(self.tilt) + over

            def spot(across, along, high):
                # At the ridge both slabs end in the upright plane between them.
                more = high * math.tan(self.tilt) if along == 0 else 0
                return ridge + down * (along - more) + out * high + Vector((across, 0, 0))

            for high, way, strip in ((lift + thick, out, top), (lift, -out, under)):
                if strip:
                    points = [spot(-x, 0, high), spot(x, 0, high), spot(x, length, high), spot(-x, length, high)]
                    low = min((-down).dot(p) for p in points)
                    shapes += cover(points, way, [strip], up=-down, base=low, shift=side * 4.0)
            tall = STRIPS[edge].high
            points = [spot(-x, length, lift), spot(x, length, lift), spot(x, length, lift + thick), spot(-x, length, lift + thick)]
            shapes.append(facing(points, [(0, 0), (2 * x, 0), (2 * x, tall), (0, tall)], down, edge))
            for end in (-1, 1):
                points = [spot(end * x, 0, lift), spot(end * x, length, lift), spot(end * x, length, lift + thick), spot(end * x, 0, lift + thick)]
                shapes.append(facing(points, [(0, 0), (length, 0), (length, tall), (0, tall)], (end, 0, 0), edge))
        return shapes

    def snow(self, over=OVER):
        """Snow on the roof, as thick as the grey one, with a soft lip where it hangs over the edge."""
        x, shapes = self.wide / 2 + over, []
        length = self.deep / 2 / math.cos(self.tilt) + over
        ridge = Vector((0, self.high + self.rise, 0))
        for side in (-1, 1):
            down = Vector((0, -math.sin(self.tilt), side * math.cos(self.tilt)))
            out = Vector((0, math.cos(self.tilt), side * math.sin(self.tilt)))
            line = [(-(ROOF + SNOW) * math.tan(self.tilt), SNOW), (length - 1.7, SNOW), (length - 0.7, SNOW - 0.14), (length - 0.15, SNOW - 0.50), (length + 0.10, 0.22), (length, 0.0)]
            spot = lambda p, across: ridge + down * p[0] + out * (ROOF + p[1]) + Vector((across, 0, 0))
            for a, b in zip(line, line[1:]):
                points = [spot(a, -x), spot(a, x), spot(b, x), spot(b, -x)]
                up = (points[0] - points[3]).normalized()
                way = up.cross(Vector((1, 0, 0)))
                shapes += cover(points, way if way.dot(out + down * 0.5) > 0 else -way, ["snow"], up=up, base=min(up.dot(p) for p in points), shift=side * 7.0)
            for end in (-1, 1):
                points = [spot(p, end * x) for p in (*line, (-ROOF * math.tan(self.tilt), 0.0))]
                shapes += cover(points, (end, 0, 0), ["snow"], base=min(p.y for p in points))
        return shapes

    def level(self, high, strip, way, shift=0.0):
        """The floor or the ceiling of the room."""
        x, z = self.wide / 2 - self.WALL, self.deep / 2 - self.WALL
        return cover([(-x, high, -z), (x, high, -z), (x, high, z), (-x, high, z)], (0, way, 0), [strip], up=(0, 0, 1), base=-z, shift=shift)

    def frames(self, strip):
        """The boards around every opening, just as wide and as deep as in the grey one, and a window's bars."""
        shapes = []
        for side, kind, at, wide, low, top in self.openings:
            out, right, away, _ = self.wall(side)
            spot = lambda x, y: out * (away - self.WALL / 2) + right * (at + x) + Vector((0, y, 0))
            deep = self.WALL + 0.2
            for x in (-1, 1):
                shapes += bar(spot(x * (wide + self.FRAME) / 2, low), spot(x * (wide + self.FRAME) / 2, top), self.FRAME, deep, strip, out, hide=("start", "end") if low else ("end",))
            for y in ((low - self.FRAME / 2, top + self.FRAME / 2) if kind == "Window" else (top + self.FRAME / 2,)):
                shapes += bar(spot(-wide / 2 - self.FRAME, y), spot(wide / 2 + self.FRAME, y), self.FRAME, deep, strip, out)
            if kind == "Window":
                shapes += bar(spot(0, low), spot(0, top), 0.2, 0.2, strip, out, hide=("start", "end"))
                middle = low + (top - low) * 0.62
                shapes += bar(spot(-wide / 2, middle), spot(wide / 2, middle), 0.14, 0.16, strip, out, hide=("start", "end"))
        return shapes

    def panes(self):
        """Clear glass, seen from both sides."""
        shapes = []
        for side, kind, at, wide, low, top in self.openings:
            if kind == "Window":
                out, right, away, _ = self.wall(side)
                for way in (1, -1):
                    points = [out * (away - self.WALL / 2 + 0.02 * way) + right * (at + x * wide / 2) + Vector((0, y, 0)) for x, y in ((-1, low), (1, low), (1, top), (-1, top))]
                    shapes.append(facing(points, [(0, 0)] * 4, out * way, "glass"))
        return shapes

    def corners(self, strip, wide=0.8, top=None):
        """The upright boards on the four corners."""
        shapes = []
        x, z, top = self.wide / 2, self.deep / 2, top or self.high
        for a in (-1, 1):
            for b in (-1, 1):
                shapes += bar((a * (x - wide / 2 + 0.1), self.FOOT, b * (z + 0.05)), (a * (x - wide / 2 + 0.1), top, b * (z + 0.05)), wide, 0.1, strip, (0, 0, b), hide=("back",))
                shapes += bar((a * (x + 0.05), self.FOOT, b * (z - wide / 2)), (a * (x + 0.05), top, b * (z - wide / 2)), wide, 0.1, strip, (a, 0, 0), hide=("back",))
        return shapes
