"""The gate of a farm: two posts and a beam, as in `_Yards.luau`, for the lane of 18 studs.

Its zero point is on the ground in the middle of the opening, and its front looks at somebody who comes in. Between the
posts 22.8 studs are free, and below the name board 11.5. The struts are higher than that. The name is a model of its own.
"""

import sys

sys.dont_write_bytecode = True

from hall import bar, cover, rect
from mathutils import Vector

HALF, HIGH, POST = 12.0, 15.0, 1.2


def upright(x, wide, low, high, rows, base):
    shapes = []
    a, b = (x - wide / 2, low, -wide / 2), (x + wide / 2, high, wide / 2)
    for axis, k, out in ((0, 0, (-1, 0, 0)), (0, 1, (1, 0, 0)), (2, 0, (0, 0, -1)), (2, 1, (0, 0, 1))):
        at = list(a)
        at[axis] = (a, b)[k][axis]
        shapes += cover(rect(at, b, axis), out, rows, base=base, shift=x + 2.0 * axis + k * 3)
    return shapes


def build():
    shapes = []
    for s in (-1, 1):
        x = s * HALF
        shapes += upright(x, POST, 0.9, HIGH - 0.5, ["red_foot", "red"], 0.0)
        # A foot of stones, which stays outside the opening
        out = x + s * 0.32
        shapes += upright(out, 1.8, -1.2, 1.1, ["stone"], -1.2)
        shapes += cover(rect((out - 0.9, 1.1, -0.9), (out + 0.9, 1.1, 0.9), 1), (0, 1, 0), ["stone"], up=(0, 0, 1), base=-0.9)
        for a, b in (((x, 11.9), (x - s * 2.6, 14.6)), ((x + s * 0.3, 12.9), (x + s * 1.8, 14.6))):
            shapes += bar((*a, 0), (*b, 0), 0.45, 0.5, "white", (0, 0, -1), hide=("start", "end"))
    shapes += bar((-14, HIGH, 0), (14, HIGH, 0), 1.0, 1.0, "beam", (0, 0, -1))
    # Two boards over the beam keep the rain off.
    for z in (-1, 1):
        shapes += bar((-14.4 - 0.02 * z, HIGH + 0.62, z * 0.42), (14.4 + 0.02 * z, HIGH + 0.62, z * 0.42), 0.98, 0.14, "white", Vector((0, 1, z * 0.42)))
    return {"gate": {"meshes": {"Gate": shapes}, "points": {"Name": ((0.0, HIGH - 2.0, 0.0), (0.0, 0.0, -1.0))}},
            "gate_snow": {"meshes": {"Snow": [s for z in (-1, 1) for s in bar((-14.4 - 0.02 * z, HIGH + 0.90, z * 0.40), (14.4 + 0.02 * z, HIGH + 0.90, z * 0.40), 0.95, 0.44, "snow", Vector((0, 1, z * 0.42)), hide=("back",))]}}}
