"""heater: core and fan in one box, on the wall between the engine and the cabin, over the tunnel.

Its flat side lies on that wall and is its zero point.
"""

import sys

sys.dont_write_bytecode = True

import math

import numpy as np
from mathutils import Matrix, Vector

import kettu_shape as k
from coats import enamel, soft_rubber
from shared import box, mirrored, moved, post
from textures import rgb, smooth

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


def paint_case(some):
    """Dark crackle paint, dusty, with the seam where the two halves of the box meet."""
    coat = enamel(some, "#3E4146", 51, rust=0.35)
    seam = np.abs(some.place[:, 1]) * (np.abs(some.normal[:, 2]) < 0.5) + 9 * (np.abs(some.normal[:, 2]) >= 0.5)
    return coat.add(rgb("#0E0E0F"), 0.7 * smooth(0.012, 0.005, seam))


def paint_grille(some):
    """The front: slots for the warm air on both sides of the fan."""
    coat = paint_case(some)
    x, y = np.abs(some.place[:, 0]), some.place[:, 1]
    side = np.minimum(np.minimum(x - 0.25, 0.42 - x), np.minimum(y + 0.10, 0.24 - y))
    slot = smooth(-0.004, 0.004, side) * smooth(0.36, 0.28, np.abs((y / 0.048) % 1 - 0.5))
    coat.add(rgb("#08080A"), 0.95 * slot)
    # The lower lip of each slot catches the light.
    lip = smooth(-0.004, 0.004, side) * smooth(0.10, 0.04, np.abs((y / 0.048) % 1 - 0.10))
    return coat.add(rgb("#8E9195"), 0.45 * lip)


def paint_fan(some):
    """The fan behind its guard: five blades, three rings of wire and a cap."""
    x, y = some.place[:, 0], some.place[:, 1] - 0.05
    r, front = np.hypot(x, y), some.normal[:, 2] > 0.7
    coat = enamel(some, "#3E4146", 52, rust=0.3)
    turn = (np.arctan2(y, x) / math.tau * 5 + 2.2 * r) % 1
    coat.add(rgb("#0B0B0D"), 0.95 * front * smooth(0.146, 0.140, r))
    coat.add(rgb("#5B5E63") * (0.7 + 0.5 * turn)[:, None], front * smooth(0.140, 0.134, r) * smooth(0.30, 0.34, turn) * smooth(0.98, 0.94, turn))
    for ring in (0.062, 0.100, 0.138):
        coat.add(rgb("#A6A8AA"), 0.85 * front * smooth(0.008, 0.004, np.abs(r - ring)))
    # Five spokes, because four would make a cross in a ring.
    fifth = math.tau / 5
    spoke = r * np.abs((np.arctan2(x, y) + fifth / 2) % fifth - fifth / 2)
    coat.add(rgb("#A6A8AA"), 0.85 * front * smooth(0.007, 0.003, spoke) * smooth(0.142, 0.138, r))
    return coat.add(rgb("#26282B"), front * smooth(0.036, 0.030, r))


def paint_mouth(some):
    """The end of a duct: black, with two flaps across it."""
    coat = soft_rubber(some, "#26282B", 53)
    coat.add(rgb("#060607"), 0.92 * smooth(0.018, 0.026, some.edge))
    y = some.place[:, 1] - (1.81 - Y)
    return coat.add(rgb("#5B5E63"), 0.8 * smooth(0.018, 0.026, some.edge) * smooth(0.012, 0.006, np.abs(np.abs(y) - 0.028)))


SURFACES = {"case": paint_case, "grille": paint_grille, "fan": paint_fan, "mouth": paint_mouth}
