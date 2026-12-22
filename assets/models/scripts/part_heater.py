"""heater: core and fan in one box, on the wall between the engine and the cabin, over the tunnel.

Its flat side lies on that wall and is its zero point.
"""

import sys

sys.dont_write_bytecode = True

from mathutils import Matrix, Vector

import kettu_shape as k
from coats import grey_coat
from shared import box, mirrored, moved, post

X, Y, Z = k.SLOTS["heater"][0]


def build():
    home = Matrix.Translation(-Vector((X, Y, Z)))
    plate = box("plate", (-0.82, 1.725, Z), (0.82, 2.06, Z + 0.035), "steel", back="steel")
    case = box("case", (-0.47, 1.70, Z + 0.02), (0.47, 2.30, -1.56), "case", back="grille")
    # A lower lip, and a duct that blows on the feet on each side.
    lip = box("lip", (-0.40, 1.76, -1.58), (0.40, 1.82, -1.47), "case", top=(0.01, 0.02))
    duct = box("duct", (0.45, 1.72, -1.90), (0.56, 1.90, -1.62), "case", right="mouth", top=(0.03, 0.02))
    fan = post("fan", (0.0, 2.05, -1.60), (0, 0, 1), 0.19, 0.10, 10, "case", end=0.17, top="fan")
    nuts, bolts = [], []
    for y in (1.79, 1.98):
        nuts.append(post("nut", (0.75, y, Z + 0.03), (0, 0, 1), 0.042, 0.045, 6, "nut"))
        bolts.append((0.75, y, Z + 0.075))
    right = [duct, *nuts]
    return {
        "meshes": {"Heater": [moved(shape, home) for shape in (plate, case, lip, fan, *right, *map(mirrored, right))]},
        "sizes": {"nut.foot": 0.2, "plate.front": 0.1, "case.front": 0.1, "duct.left": 0.2, "fan.foot": 0.1,
                  "case.top": 0.6, "case.bottom": 0.4, "lip.front": 0.2},
        "bolts": [home @ Vector((side * x, y, z)) for side in (-1, 1) for x, y, z in bolts],
    }


SURFACES = {"case": grey_coat("#3B3D41"), "grille": grey_coat("#55585D"), "fan": grey_coat("#6E7177"),
            "mouth": grey_coat("#1D1E20")}
