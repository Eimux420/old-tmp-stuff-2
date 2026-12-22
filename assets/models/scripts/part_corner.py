"""corner_front: one front corner, which is a strut with its spring, the hub with the disc brake, and the lower arm.

Built for the right side. Its zero point is the middle of the wheel. It has two meshes, because the hub
steers and moves up and down with the wheel, while the strut stays on the body.
"""

import sys

sys.dont_write_bytecode = True

import math

from mathutils import Matrix, Vector

import kettu_shape as k
from coats import grey_coat
from shared import box, loft, moved, post, prism

X, Y, Z = k.SLOTS["corner_fr"][0]
# The strut's line. At full lock the wheel leaves 0.22 studs free around it.
STRUT = 1.68
# The strut tower's top (part_shell.py) and the ledge on the frame rail inside the engine bay.
TOWER, LEDGE = (1.86, 2.62), (1.21, 1.15)
AIR = 0.004


def coil(name, x, z, low, high, r, wire, turns, per, surface):
    """A coil spring. Its wire has three sides."""
    rings = []
    for i in range(turns * per + 1):
        a = math.tau * i / per
        out = Vector((math.cos(a), 0, math.sin(a)))
        middle = Vector((x, low + (high - low) * i / (turns * per), z)) + out * r
        rings.append([middle + out * wire * math.cos(b) + Vector((0, 1, 0)) * wire * math.sin(b)
                      for b in (0, math.tau / 3, 2 * math.tau / 3)])
    return loft(name, rings, surface)


def strut():
    """What stays on the body: three nuts on the tower, spring and damper below it, the lower arm. The rod goes
    on through the tower, and the arm and its two bolts through the frame rail, so that no piece is loose."""
    (tx, ty), (lx, ly) = TOWER, LEDGE
    up, top = (0, 1, 0), ty + AIR
    plate = post("plate", (tx, top, Z), up, 0.265, 0.045, 8, "steel", end=0.25)
    dome = post("dome", (tx, top + 0.03, Z), up, 0.105, 0.12, 6, "rubber", end=0.07)
    bolts, nuts = [], []
    for n in range(3):
        a = math.tau * (n + 0.5) / 3
        x, z = tx + 0.178 * math.sin(a), Z + 0.178 * math.cos(a)
        nuts.append(post("nut", (x, top + 0.04, z), up, 0.045, 0.05, 6, "nut"))
        bolts.append((x, top + 0.09, z))
    ledge = box("ledge", (lx - 0.15, ly + AIR, Z - 0.56), (lx + 0.15, ly + 0.045, Z + 0.10), "steel", top=(0.02, 0.02))
    for z in (Z - 0.42, Z - 0.02):
        nuts.append(post("nut", (lx, ly + 0.04, z), up, 0.052, 0.055, 6, "nut"))
        nuts.append(post("stud", (lx, 0.69, z), up, 0.04, ly - 0.67, 4, "steel"))
        bolts.append((lx, ly + 0.095, z))
    spring = coil("spring", STRUT, Z, 1.54, 2.36, 0.155, 0.036, 4, 5, "spring")
    seat = post("seat", (STRUT, 1.46, Z), up, 0.13, 0.05, 8, "steel", end=0.205)
    rod = post("rod", (STRUT, 1.70, Z), up, 0.045, 0.94, 5, "chrome")
    tube = post("tube", (STRUT, 0.69, Z), up, 0.092, 1.10, 7, "damper")
    arm = prism("arm", [(1.13, 0.66, Z - 0.48), (1.13, 0.66, Z + 0.42), (1.88, 0.66, Z + 0.07), (1.88, 0.66, Z - 0.07)],
                (0, 0.06, 0), "steel")
    return [plate, ledge, dome, *nuts, spring, seat, rod, tube, arm], bolts


def hub():
    """What moves with the wheel: the flange with four holes, the disc, its caliper, and the knuckle behind."""
    out = (1, 0, 0)
    flange = post("flange", (X - 0.11, Y, Z), out, 0.23, 0.098, 10, "hub", end=0.215)
    disc = post("disc", (X - 0.155, Y, Z), out, 0.46, 0.045, 12, "disc")
    caliper = box("caliper", (X - 0.25, Y - 0.17, Z - 0.55), (X - 0.075, Y + 0.17, Z - 0.29), "cast")
    piston = post("piston", (X - 0.31, Y, Z - 0.41), out, 0.085, 0.07, 6, "cast")
    knuckle = loft("knuckle", [[(X - far, Y + a * high, Z + b * wide) for a, b in ((-1, -1), (-1, 1), (1, 1), (1, -1))]
                               for far, high, wide in ((0.15, 0.15, 0.14), (0.34, 0.13, 0.09), (0.555, 0.16, 0.085))], "cast")
    foot = post("foot", (X - 0.47, Y - 0.302, Z), (0, 1, 0), 0.055, 0.20, 5, "cast", end=0.08)
    lever = box("lever", (X - 0.52, Y - 0.27, Z), (X - 0.42, Y - 0.19, Z + 0.22), "cast")
    return [flange, disc, caliper, piston, knuckle, foot, lever]


def build():
    home = Matrix.Translation(-Vector((X, Y, Z)))
    fixed, bolts = strut()
    return {
        "meshes": {"Strut": [moved(shape, home) for shape in fixed], "Hub": [moved(shape, home) for shape in hub()]},
        "sizes": {"nut.foot": 0.2, "plate.foot": 0.1, "stud": 0.3, "ledge.bottom": 0.1, "dome.foot": 0.1, "flange.foot": 0.1,
                  "seat.top": 0.5, "tube.foot": 0.2, "tube.top": 0.2, "rod": 0.5, "piston.top": 0.1, "disc.foot": 0.6,
                  "caliper": 1.2, "flange": 1.3, "nut": 1.2, "ledge": 0.7},
        "bolts": [home @ Vector(bolt) for bolt in bolts],
    }


SURFACES = {
    "spring": grey_coat("#8E3B2E"), "damper": grey_coat("#3E4146"), "rubber": grey_coat("#2A2B2D"),
    "disc": grey_coat("#A9ACB0"), "hub": grey_coat("#8A8D92"), "cast": grey_coat("#6E7177"),
}
