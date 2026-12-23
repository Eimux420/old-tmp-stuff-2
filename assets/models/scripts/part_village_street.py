"""The street lamp and the fences (set 10).

The lamp is the grey one of `_Village.luau`: a post 15 high and an arm that reaches over the street, to -z. A fence starts in
its zero point and goes to plus x. `fence_garden` is 10 studs long and has a post at its start only, so a row of them ends with
one `fence_garden_post`. `fence_yard` is one step of the farm's fence in `_Yards.luau`, 20 studs long.
"""

import sys

sys.dont_write_bytecode = True

from mathutils import Vector

from hall import bar, facing
from village_shape import SNOWY, block, mound, tube

PICKETS, STEP = 12, 10.0


def lamp():
    p = lambda y, z=0.0: Vector((0, y, z))
    shapes = tube([p(0), p(1.6), p(1.75), p(14.6), p(15.0)], [0.36, 0.36, 0.24, 0.17, 0.0], 8, "vi_iron")
    shapes += tube([p(13.2), p(14.35, -0.7), p(14.8, -2.0), p(14.75, -3.8)], [0.10, 0.11, 0.11, 0.10], 5, "vi_iron")
    ring = lambda x, y, z0, z1: [Vector((-x, y, z0)), Vector((x, y, z0)), Vector((x, y, z1)), Vector((-x, y, z1))]
    top, low = ring(0.36, 14.95, -5.4, -3.75), ring(0.72, 14.25, -5.8, -3.4)
    for k in range(4):
        q = [low[k], low[(k + 1) % 4], top[(k + 1) % 4], top[k]]
        long = (q[1] - q[0]).length
        shapes.append(facing(q, [(0, 0), (long, 0), (long, 0.6), (0, 0.6)], sum(q, Vector()) / 4 - p(14.6, -4.6), "vi_iron"))
    shapes.append(facing(top, [(0, 0), (0.7, 0), (0.7, 0.6), (0, 0.6)], (0, 1, 0), "vi_iron"))
    shapes.append(facing(low, [(0, 0), (1.4, 0), (1.4, 0.6), (0, 0.6)], (0, -1, 0), "vi_iron"))
    glow = tube([p(14.22, -4.6), p(14.0, -4.6), p(13.84, -4.6)], [0.55, 0.45, 0.0], 8, SNOWY)
    snow = mound((-0.44, 14.93, -5.5), (0.44, 15.42, -3.65), 0.14) + mound((-0.13, 14.87, -3.6), (0.13, 15.05, -1.9), 0.05)
    return shapes, glow, snow


def garden_post(x=0.0):
    return block((x - 0.28, -0.6, -0.28), (x + 0.28, 3.9, 0.28), "vi_trim", hide=("start",))


def garden():
    """Pickets with pointed ends on two rails, white once."""
    shapes = garden_post()
    for y in (1.15, 2.75):
        shapes += bar((0.28, y, 0.09), (STEP - 0.28, y, 0.09), 0.34, 0.18, "vi_trim", hide=("start", "end"))
    gap = (STEP - 0.56) / PICKETS
    for k in range(PICKETS):
        x, w = 0.28 + gap * (k + 0.5), 0.23
        top = 3.45 + 0.05 * ((k * 7) % 3 - 1)
        for z, way in ((-0.07, -1), (-0.02, 1)):
            points = [Vector((x + a, y, z)) for a, y in ((-w, 0.3), (w, 0.3), (w, top - 0.3), (0, top), (-w, top - 0.3))]
            shapes.append(facing(points, [(p.y + k, 0.3 + (p.x - x)) for p in points], (0, 0, way), "vi_trim"))
    snow = mound((-0.31, 3.9, -0.31), (0.31, 4.28, 0.31), 0.10) + mound((0.3, 2.92, 0.0), (STEP - 0.3, 3.12, 0.24), 0.05)
    return shapes, snow


def yard():
    """Grey poles: one post and two rails, with the sizes of the grey fence."""
    shapes = tube([(0, -0.8, 0), (0, 4.3, 0), (0, 4.5, 0)], [0.35, 0.33, 0.0], 6, "vi_fence")
    snow = mound((-0.3, 4.36, -0.3), (0.3, 4.75, 0.3), 0.10)
    for y in (2.0, 3.6):
        shapes += bar((0.0, y, 0.0), (20.0, y, 0.0), 0.7, 0.3, "vi_fence", hide=("start", "end"), shift=y)
    return shapes, snow + mound((0.3, 3.94, -0.17), (19.7, 4.16, 0.17), 0.06)


def build():
    shapes, glow, snow = lamp()
    fence, fence_snow = garden()
    poles, poles_snow = yard()
    return {
        "street_lamp": {"meshes": {"Lamp": shapes, "GlowLamp": glow}, "points": {"Light": ((0.0, 13.8, -4.6), (0.0, -1.0, 0.0))}},
        "street_lamp_snow": {"meshes": {"Snow": snow}},
        "fence_garden": {"meshes": {"Fence": fence}, "points": {"Next": ((STEP, 0.0, 0.0), (1.0, 0.0, 0.0))}},
        "fence_garden_snow": {"meshes": {"Snow": fence_snow}},
        "fence_garden_post": {"meshes": {"Post": garden_post()}},
        "fence_garden_post_snow": {"meshes": {"Snow": mound((-0.31, 3.9, -0.31), (0.31, 4.28, 0.31), 0.10)}},
        "fence_yard": {"meshes": {"Fence": poles}, "points": {"Next": ((20.0, 0.0, 0.0), (1.0, 0.0, 0.0))}},
        "fence_yard_snow": {"meshes": {"Snow": poles_snow}},
    }
