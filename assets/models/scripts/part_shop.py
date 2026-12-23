"""Mirja's shop: 60 studs wide and 40 deep, with one room. The numbers are those of `SHOP` in `_Village.luau`, `Houses.luau`
and `Rooms.luau`: the walls, the floor, the doorway, the step, the porch and the chimney.

The two windows at the street are wide shop windows. Their middles are where the grey ones have theirs.
"""

import sys

sys.dont_write_bytecode = True

import math

from mathutils import Vector

import hall
import shop_paint
from hall import ROOF, STRIPS, Hall, bar, cover, facing, rect
from part_house import block

# The walls of `Rooms.luau` are thicker than those of the farm, and its floor lies higher.
hall.WALL, hall.FLOOR = 1.0, 0.6
FLOOR, CEILING = 0.6, 14.6
SIZE, RISE = (60.0, 15.0, 40.0), 11.0
DOOR = (5.0, 8.2)
ASIDE = 0.31 * SIZE[0]
SHOW = (9.0, 3.4, 9.6)
HALL = Hall(SIZE, RISE, (
    ("Front", "Door", 0.0, DOOR[0], 0.0, DOOR[1]),
    *(("Front", "Window", x, *SHOW) for x in (-ASIDE, ASIDE)),
    *(("Back", "Window", x, 3.6, 6.0, 9.6) for x in (-ASIDE, ASIDE)),
))
# The little roof over the door: how wide, how far out, and its height at the wall and at its edge
PORCH = (16.0, 7.0, 10.25, 8.95)
CHIMNEY, CHIMNEY_TOP = Vector((13.2, 0, 3.2)), 31.4
WHITE, BLUE = "shop_white", "shop_blue"


def lean_to(lift, thick, top, under, edge):
    """A slab on the little roof over the door."""
    wide, far, high, low = PORCH
    slope = Vector((0, low - high, -far)).normalized()
    out = Vector((0, -slope.z, slope.y))
    a, b = Vector((0, high, -20.0)), Vector((0, low, -20.0 - far))
    spot = lambda side, end, up: (b if end else a) + Vector((side * wide / 2, 0, 0)) + out * up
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


def porch():
    shapes = lean_to(0.0, 0.35, "shop_roof", "shop_ceiling", BLUE)
    for s in (-1, 1):
        x = s * 7.4
        shapes += bar((x, 5.4, -20.14), (x, 10.1, -20.14), 0.5, 0.28, BLUE, (0, 0, -1), hide=("back",))
        shapes += bar((x, 9.85, -20.2), (x, 8.85, -26.6), 0.36, 0.36, BLUE, (s, 0, 0), hide=("start",))
        shapes += bar((x, 5.9, -20.2), (x, 9.0, -25.0), 0.36, 0.28, BLUE, (s, 0, 0), hide=("start", "end"))
    return shapes


def shop_front():
    """The blue boards under the shop windows, and the ledge over them."""
    shapes = []
    for s in (-1, 1):
        a, b, z = s * ASIDE - 5.2, s * ASIDE + 5.2, -20.12
        shapes += cover(rect((a, 0.6, z), (b, 2.94, z), 2), (0, 0, -1), ["shop_front"], base=0.6, shift=s * 3.0)
        shapes += bar((a, 3.06, -20.2), (b, 3.06, -20.2), 0.26, 0.6, BLUE)
        for x in (a, b):
            shapes += bar((x, 0.6, -20.12), (x, 2.94, -20.12), 0.4, 0.3, BLUE, hide=("back", "start", "end"))
    return shapes


def attic():
    """A small window under each ridge. Mirja lives up there, so they shine in the evening."""
    shapes, glow = [], []
    for end in (-1, 1):
        x, z0, z1, y0, y1 = end * 30.0, -1.6, 1.6, 17.2, 20.4
        glow.append(facing([Vector((x + end * 0.04, y, z)) for y, z in ((y0, z0), (y0, z1), (y1, z1), (y1, z0))], [(0, 0)] * 4, (end, 0, 0), "glass"))
        for z in (z0 - 0.15, z1 + 0.15):
            shapes += bar((x + end * 0.08, y0 - 0.3, z), (x + end * 0.08, y1 + 0.3, z), 0.36, 0.2, WHITE, (end, 0, 0), hide=("back",))
        for y in (y0 - 0.15, y1 + 0.15):
            shapes += bar((x + end * 0.09, y, z0 - 0.4), (x + end * 0.09, y, z1 + 0.4), 0.36, 0.22, WHITE, (end, 0, 0), hide=("back",))
        shapes += bar((x + end * 0.07, y0, 0), (x + end * 0.07, y1, 0), 0.18, 0.14, WHITE, (end, 0, 0), hide=("back", "start", "end"))
        shapes += bar((x + end * 0.05, 19.2, z0), (x + end * 0.05, 19.2, z1), 0.14, 0.10, WHITE, (end, 0, 0), hide=("back", "start", "end"))
    return shapes, glow


def outside():
    h, c = HALL, CHIMNEY
    shapes = h.walls(["shop_sand"], ["shop_foot", "shop_wall"]) + h.gables(["shop_sand"]) + h.foot("shop_brick") + h.frames(WHITE) + h.corners(WHITE, 0.9, 14.6)
    shapes += h.slab(0.0, ROOF, "shop_roof", "shop_ceiling", WHITE) + porch() + shop_front()
    # The sill, on the floor of the doorway, and the step before it
    shapes += cover(rect((-2.5, FLOOR, -20.05), (2.5, FLOOR, -19.0), 1), (0, 1, 0), ["shop_floor"], up=(0, 0, 1), base=-20.05)
    shapes += block((-2.5, -0.9, -23.05), (2.5, FLOOR - 0.02, -20.05), "shop_brick", ("left", "right", "front", "top"))
    shapes += block((c.x - 1.1, 20.0, c.z - 1.1), (c.x + 1.1, CHIMNEY_TOP - 0.8, c.z + 1.1), "shop_brick", ("left", "right", "front", "back"))
    shapes += block((c.x - 1.35, CHIMNEY_TOP - 0.8, c.z - 1.35), (c.x + 1.35, CHIMNEY_TOP, c.z + 1.35), "shop_brick", ("left", "right", "front", "back", "top", "bottom"))
    return shapes


def snow():
    shapes, c = HALL.snow(), CHIMNEY
    for shape in shapes:
        for face in shape:
            face.chart = face.surface = "shop_snow"
    shapes += lean_to(0.35, 0.6, "shop_snow", None, "shop_snow")
    shapes += block((c.x - 1.3, CHIMNEY_TOP, c.z - 1.3), (c.x + 1.3, CHIMNEY_TOP + 0.6, c.z + 1.3), "shop_snow", ("left", "right", "front", "back", "top"))
    return shapes


def build():
    room = HALL.level(FLOOR, "shop_floor", 1) + HALL.level(CEILING, "shop_ceiling", -1, 6.0)
    frames, glow = attic()
    return {
        "shop": {"meshes": {"Shop": outside() + frames, "Inside": room, "Glass": HALL.panes(), "GlowAttic": glow},
                 "points": {"Smoke": ((CHIMNEY.x, CHIMNEY_TOP, CHIMNEY.z), (0.0, 1.0, 0.0)),
                            "DoorHinge": ((2.4, 0.7, -19.5), (0.0, 1.0, 0.0))}},
        "shop_snow": {"meshes": {"Snow": snow()}},
    }
