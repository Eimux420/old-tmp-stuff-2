"""The house: 40 studs wide and 30 deep, with one room. The numbers are those of `buildHouse.luau`."""

import sys

sys.dont_write_bytecode = True

import math

from mathutils import Vector

from hall import FLOOR, ROOF, STRIPS, WALL, Hall, bar, cover, facing, rect

DOOR_WIDE, DOOR_TOP = 4.4, 7.6
WINDOW = (4.0, 3.4, 7.0)
HALL = Hall((40.0, 10.0, 30.0), 9.0, (
    ("Front", "Door", 0.0, DOOR_WIDE, 0.0, DOOR_TOP),
    *((side, "Window", at, *WINDOW) for side, at in (("Front", -12.0), ("Front", 12.0), ("Back", 0.0), ("Left", 0.0), ("Right", 0.0))),
))
STOVE = Vector((-15.0, 0.0, 11.0))
# The little roof over the door: how wide, how far out, and its height at the wall and at its edge
PORCH = (8.4, 3.4, 9.35, 8.25)


def block(low, high, strip, sides, up_shift=0.0):
    """Some sides of an upright block, covered with a strip that stacks."""
    shapes = []
    ways = {"left": (0, 0, (-1, 0, 0)), "right": (0, 1, (1, 0, 0)), "front": (2, 0, (0, 0, -1)), "back": (2, 1, (0, 0, 1)), "bottom": (1, 0, (0, -1, 0)), "top": (1, 1, (0, 1, 0))}
    for side in sides:
        axis, far, out = ways[side]
        at = list(low)
        at[axis] = (low, high)[far][axis]
        up = (0, 1, 0) if axis != 1 else (0, 0, 1)
        shapes += cover(rect(at, high, axis), out, [strip], up=up, base=low[1] if axis != 1 else low[2], shift=(side == "left") * 0.5)
    return shapes


def porch_top(lift, thick, top, under, edge):
    """A slab on the little roof over the door."""
    wide, far, high, low = PORCH
    x, z = wide / 2, -HALL.deep / 2
    slope = Vector((0, low - high, -far)).normalized()
    out = Vector((0, -slope.z, slope.y))
    a, b = Vector((0, high, z)), Vector((0, low, z - far))
    spot = lambda side, end, up: (b if end else a) + Vector((side * x, 0, 0)) + out * up
    shapes = []
    for up, way, strip in ((lift + thick, out, top), (lift, -out, under)):
        if strip:
            points = [spot(-1, 0, up), spot(1, 0, up), spot(1, 1, up), spot(-1, 1, up)]
            shapes += cover(points, way, [strip], up=-slope, base=min((-slope).dot(p) for p in points))
    tall, length = STRIPS[edge].high, math.hypot(far, high - low)
    shapes.append(facing([spot(-1, 1, lift), spot(1, 1, lift), spot(1, 1, lift + thick), spot(-1, 1, lift + thick)],
                         [(0, 0), (wide, 0), (wide, tall), (0, tall)], slope, edge))
    for s in (-1, 1):
        shapes.append(facing([spot(s, 0, lift), spot(s, 1, lift), spot(s, 1, lift + thick), spot(s, 0, lift + thick)],
                             [(0, 0), (length, 0), (length, tall), (0, tall)], (s, 0, 0), edge))
    return shapes


def outside():
    h = HALL
    shapes = h.walls(["ochre"], ["room_foot", "room"]) + h.gables(["ochre"]) + h.foot("brick") + h.frames("trim") + h.corners("trim", 0.7, 9.6)
    shapes += h.slab(0.0, ROOF, "tiles", "ceiling", "trim")
    shapes += cover(rect((-2.2, FLOOR, -15.0), (2.2, FLOOR, -14.2), 1), (0, 1, 0), ["floor"], up=(0, 0, 1), base=-15.0)
    shapes += block((-2.6, -0.6, -17.4), (2.6, 0.12, -15.3), "brick", ("left", "right", "front", "top"))
    # The little roof, on two slanting struts
    shapes += porch_top(0.0, 0.3, "tiles", "ceiling", "trim")
    for s in (-1, 1):
        x = s * 3.4
        shapes += bar((x, 5.6, -15.12), (x, 9.2, -15.12), 0.4, 0.26, "trim", (0, 0, -1), hide=("back",))
        shapes += bar((x, 6.0, -15.2), (x, 8.35, -17.7), 0.3, 0.24, "trim", (s, 0, 0), hide=("start", "end"))
        shapes += bar((x, 8.95, -15.1), (x, 8.15, -18.1), 0.3, 0.3, "trim", (s, 0, 0), hide=("start",))
    # The chimney stands where the pipe of the stove goes up. It is higher than the grey one, so that it and its smoke
    # can be seen over the snow on the ridge from the yard.
    c = STOVE + Vector((0, 0, 0.8))
    shapes += block((c.x - 1.1, 11.0, c.z - 1.1), (c.x + 1.1, 25.2, c.z + 1.1), "brick", ("left", "right", "front", "back"))
    shapes += block((c.x - 1.35, 25.2, c.z - 1.35), (c.x + 1.35, 26.0, c.z + 1.35), "brick", ("left", "right", "front", "back", "top", "bottom"))
    # A small window under the ridge. It is dark, because there is no room behind it.
    for end in (-1, 1):
        x = end * 20.0
        shapes += cover(rect((x + end * 0.05, 12.2, -1.1), (x + end * 0.05, 14.4, 1.1), 0), (end, 0, 0), ["dark"], base=12.2)
        for z in (-1.25, 1.25):
            shapes += bar((x + end * 0.08, 12.0, z), (x + end * 0.08, 14.6, z), 0.36, 0.16, "trim", (end, 0, 0), hide=("back",))
        for y in (12.1, 14.5):
            shapes += bar((x + end * 0.09, y, -1.5), (x + end * 0.09, y, 1.5), 0.36, 0.18, "trim", (end, 0, 0), hide=("back",))
        shapes += bar((x + end * 0.07, 12.2, 0), (x + end * 0.07, 14.4, 0), 0.16, 0.10, "trim", (end, 0, 0), hide=("back", "start", "end"))
    return shapes


def build():
    room = HALL.level(FLOOR, "floor", 1) + HALL.level(HALL.high, "ceiling", -1, 6.0)
    return {
        "house": {"meshes": {"House": outside(), "Inside": room, "Glass": HALL.panes()},
                  "points": {"Smoke": ((STOVE.x, 26.0, STOVE.z + 0.8), (0.0, 1.0, 0.0))}},
        "house_snow": {"meshes": {"Snow": HALL.snow() + porch_top(0.3, 0.6, "snow", None, "snow")}},
    }
