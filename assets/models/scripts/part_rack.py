"""rack: the steering rack behind the engine's beam, its track rods, and the column up to the steering wheel.

Its zero point is the middle of the rack. The rods go through the frame rails and the column goes through
the wall behind the engine, with a rubber boot on each side.
"""

import sys

sys.dont_write_bytecode = True

from mathutils import Matrix, Vector

import kettu_shape as k
from coats import grey_coat
from shared import box, loft, mirrored, moved, post

_, Y, Z = k.SLOTS["rack"][0]
# The frame rail between the engine bay and the wheel arch, and the wall between the bay and the cabin.
RAIL, WALL = (1.02, 1.44), (-2.42, -2.22)
# The column in the cabin: from the wall to the steering wheel, in front of the driver.
FOOT, HEAD = Vector((-1.38, 1.86, WALL[1] + 0.055)), Vector((-1.38, 2.47, -0.85))
# The shaft in the bay: from the rack to the same wall.
PINION, THROUGH = Vector((-0.70, 0.88, Z)), Vector((-1.29, 1.76, WALL[0] - 0.075))


def between(name, a, b, radius, sides, surface, end=None):
    return post(name, a, b - a, radius, (b - a).length, sides, surface, end=end)


def build():
    home = Matrix.Translation(-Vector((0, Y, Z)))
    across = (1, 0, 0)
    tube = post("tube", (-0.72, Y, Z), across, 0.072, 1.44, 6, "rack")
    inner = post("boot", (0.70, Y, Z), across, 0.095, RAIL[0] - 0.705, 6, "boot", end=0.055)
    outer = post("cuff", (RAIL[1] + 0.005, Y, Z), across, 0.055, 0.11, 6, "boot", end=0.035)
    rod = post("rod", (RAIL[0] - 0.05, Y, Z), across, 0.028, 1.84 - RAIL[0], 4, "steel")
    # Two clamps hold the rack on the beam, whose top is at y 0.86 and whose rear edge is at z -4.24.
    clamp = loft("clamp", [[(x, 0.865, -4.40), (x, 0.865, Z - 0.02), (x, 0.91, Z + 0.03), (x, 0.91, -4.40)]
                           for x in (0.40, 0.60)], "steel")
    # The big nut that holds each track rod.
    collar = box("collar", (0.715, Y - 0.02, Z - 0.09), (0.885, Y + 0.115, Z + 0.09), "steel")
    nuts = [post("nut", (0.50, 0.905, -4.32), (0, 1, 0), 0.052, 0.055, 6, "nut"),
            post("nut", (0.80, Y + 0.11, Z), (0, 1, 0), 0.060, 0.05, 6, "nut")]
    bolts = [(0.50, 0.96, -4.32), (0.80, Y + 0.16, Z)]
    right = [inner, outer, rod, clamp, collar, *nuts]
    way = (HEAD - FOOT).normalized()
    column = [
        box("pinion", (PINION.x - 0.09, Y - 0.10, Z - 0.10), (PINION.x + 0.09, PINION.y + 0.04, Z + 0.10), "rack",
            top=(0.03, 0.03)),
        between("shaft", PINION, THROUGH + (PINION - THROUGH) * 0.02, 0.035, 4, "steel"),
        between("collar_low", THROUGH + (PINION - THROUGH) * 0.06, THROUGH, 0.05, 6, "boot", end=0.10),
        between("link", THROUGH, FOOT, 0.03, 4, "steel"),
        between("column", FOOT + way * 0.03, HEAD - way * 0.20, 0.062, 6, "column"),
        between("shroud", HEAD - way * 0.62, HEAD - way * 0.10, 0.10, 6, "shroud", end=0.13),
        between("spindle", HEAD - way * 0.14, HEAD, 0.040, 6, "steel"),
        between("collar_wall", FOOT, FOOT + way * 0.10, 0.12, 6, "boot", end=0.075),
    ]
    return {
        "meshes": {"Rack": [moved(shape, home) for shape in (tube, *right, *map(mirrored, right), *column)]},
        "sizes": {"nut.foot": 0.2, "link": 0.3, "boot.foot": 0.2, "boot.top": 0.2, "cuff.foot": 0.2, "collar_low.top": 0.2,
                  "collar_wall.foot": 0.2, "tube.foot": 0.2, "tube.top": 0.2, "column.top": 0.2, "clamp.start": 0.5},
        "bolts": [home @ Vector((side * x, y, z)) for side in (-1, 1) for x, y, z in bolts],
        # The steering wheel goes here.
        "points": {"Wheel": (home @ HEAD, way)},
    }


SURFACES = {
    "rack": grey_coat("#7D8188"), "boot": grey_coat("#2A2B2D"), "column": grey_coat("#4A4D52"),
    "shroud": grey_coat("#3A3633"),
}
