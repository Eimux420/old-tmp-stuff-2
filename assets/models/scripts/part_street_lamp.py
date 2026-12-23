"""A street lamp, as in `_Village.luau`: a post 15 high and an arm that reaches 4.8 over the street, to -z.

It stands in its zero point. The light comes from the point `Light` under its head, and `GlowLamp` is for the material Neon.
"""

import sys

sys.dont_write_bytecode = True

from mathutils import Vector

import strips_map  # noqa: F401
from hall import bar, facing
from part_trees import tube


def block(low, high, strip, hide=()):
    """A block out of a strip, with its long side along the strip."""
    a, b = Vector(low), Vector(high)
    size, middle = b - a, (a + b) / 2
    k = max(range(3), key=lambda n: size[n])
    others = [n for n in range(3) if n != k]
    way = Vector([size[n] / 2 if n == k else 0 for n in range(3)])
    out = Vector([1 if n == others[1] else 0 for n in range(3)])
    return bar(middle - way, middle + way, size[others[0]], size[others[1]], strip, out, hide)


def lamp():
    p = lambda y, z=0.0: Vector((0, y, z))
    shapes = tube([p(0), p(1.6), p(1.75), p(14.6), p(15.0)], [0.36, 0.36, 0.24, 0.17, 0.0], 8, "v_iron")
    shapes += tube([p(13.2), p(14.35, -0.7), p(14.8, -2.0), p(14.75, -3.7)], [0.10, 0.11, 0.11, 0.10], 6, "v_iron")
    # The head: a flat shade that gets wider to its lower edge
    ring = lambda x, y, z0, z1: [Vector((-x, y, z0)), Vector((x, y, z0)), Vector((x, y, z1)), Vector((-x, y, z1))]
    top, low = ring(0.36, 14.95, -5.4, -3.75), ring(0.70, 14.25, -5.8, -3.4)
    for k in range(4):
        q = [low[k], low[(k + 1) % 4], top[(k + 1) % 4], top[k]]
        long = (q[1] - q[0]).length
        shapes.append(facing(q, [(0, 0), (long, 0), (long, 0.6), (0, 0.6)], sum(q, Vector()) / 4 - p(14.6, -4.6), "v_iron"))
    shapes.append(facing(top, [(0, 0), (0.7, 0), (0.7, 0.6), (0, 0.6)], (0, 1, 0), "v_iron"))
    shapes.append(facing(low, [(0, 0), (1.4, 0), (1.4, 0.6), (0, 0.6)], (0, -1, 0), "v_iron"))
    glow = tube([p(14.26, -4.6), p(14.02, -4.6), p(13.94, -4.6)], [0.52, 0.42, 0.0], 8, "v_trim")
    snow = block((-0.42, 14.9, -5.5), (0.42, 15.3, -3.7), "v_snow", hide=()) + block((-0.17, 14.88, -3.7), (0.17, 15.08, -0.9), "v_snow")
    return shapes, glow, snow


def build():
    shapes, glow, snow = lamp()
    return {"street_lamp": {"meshes": {"Lamp": shapes, "GlowLamp": glow}, "points": {"Light": ((0.0, 13.9, -4.6), (0.0, -1.0, 0.0))}},
            "street_lamp_snow": {"meshes": {"Snow": snow}}}
