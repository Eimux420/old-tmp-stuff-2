"""corner_front: one front corner, which is a strut with its spring, the hub with the disc brake, and the lower arm.

Built for the right side. Its zero point is the middle of the wheel. It has two meshes, because the hub
steers and moves up and down with the wheel, while the strut stays on the body.
"""

import sys

sys.dont_write_bytecode = True

import math

import numpy as np
from mathutils import Matrix, Vector

import kettu_shape as k
from coats import enamel, metal, oily, rust_on, soft_rubber
from part_wheel import NUT_RING
from shared import box, loft, moved, post, prism
from textures import clouds, noise, rgb, smooth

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
    upper = post("upper", (STRUT, 2.345, Z), up, 0.205, 0.05, 8, "steel", end=0.13)
    rod = post("rod", (STRUT, 1.70, Z), up, 0.045, 0.94, 5, "chrome")
    tube = post("tube", (STRUT, 0.69, Z), up, 0.092, 1.10, 7, "damper")
    arm = prism("arm", [(1.13, 0.66, Z - 0.48), (1.13, 0.66, Z + 0.42), (1.88, 0.66, Z + 0.07), (1.88, 0.66, Z - 0.07)],
                (0, 0.06, 0), "steel")
    return [plate, ledge, dome, *nuts, spring, seat, upper, rod, tube, arm], bolts


def hub():
    """What moves with the wheel: the flange with four holes, the disc, its caliper, and the knuckle behind."""
    out = (1, 0, 0)
    flange = post("flange", (X - 0.11, Y, Z), out, 0.262, 0.098, 10, "hub", end=0.25)
    disc = post("disc", (X - 0.155, Y, Z), out, 0.46, 0.045, 12, "disc")
    caliper = box("caliper", (X - 0.25, Y - 0.17, Z - 0.55), (X - 0.075, Y + 0.17, Z - 0.29), "caliper")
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
                  "seat.top": 0.5, "upper.top": 0.2, "upper.foot": 0.5, "tube.foot": 0.2, "tube.top": 0.2, "rod": 0.5, "piston.top": 0.1, "disc.foot": 0.6,
                  "caliper": 1.2, "flange": 1.3, "nut": 1.2, "ledge": 0.7},
        "bolts": [home @ Vector(bolt) for bolt in bolts],
    }


def paint_disc(some):
    """A brake disc that stood for years: grey where the pads once ran, with rings, and rust over it."""
    r = np.hypot(some.place[:, 1], some.place[:, 2])
    coat = metal(some, "#A5A7AB", 14, rust=0.3, shine=0.3)
    rings = noise(np.stack([r, 0 * r, 0 * r], 1), 0.012, 15)
    coat.add(rgb("#4E5054"), 0.45 * smooth(0.45, 0.8, rings))
    face = np.abs(some.normal[:, 0]) > 0.7
    spots = clouds(some.place, 0.20, 16)
    # Nothing ever rubs the inner ring, the outermost edge and the rim.
    rust_on(coat, some, 0.85 * np.where(face, np.maximum(smooth(0.275, 0.255, r), smooth(0.425, 0.44, r)), 1.0))
    rust_on(coat, some, 0.75 * smooth(0.40, 0.70, spots))
    return coat.shade(0.45 + 0.55 * some.light)


def paint_hub(some):
    """The flange that the wheel lies on. It has the four holes for the wheel's bolts and a dust cap."""
    y, z = some.place[:, 1], some.place[:, 2]
    r, face = np.hypot(y, z), some.normal[:, 0] > 0.7
    coat = metal(some, "#8A8D92", 17, rust=0.7)
    coat.add(rgb("#2B2723"), 0.8 * face * smooth(0.012, 0.004, np.abs(r - 0.10)))
    coat.add(rgb("#9DA0A4"), 0.7 * face * smooth(0.092, 0.082, r))
    hole = np.minimum.reduce([np.hypot(y - NUT_RING * math.cos(a), z - NUT_RING * math.sin(a))
                              for a in (math.pi * (0.25 + 0.5 * n) for n in range(4))])
    return coat.add(rgb("#0F0D0C"), 0.95 * face * smooth(0.030, 0.022, hole))


def paint_caliper(some):
    """Two cast halves around the disc, held by two bolts, with a window for the pads between them."""
    coat = oily(some, "#74777C", 12)
    y, z, out = some.place[:, 1], some.place[:, 2] + 0.42, some.normal[:, 0] > 0.7
    coat.add(rgb("#14110F"), 0.85 * smooth(0.013, 0.006, np.abs(some.place[:, 0] + 0.1325)) * (np.abs(some.normal[:, 0]) < 0.3))
    window = np.minimum(0.055 - np.abs(y), 0.07 - np.abs(z))
    coat.add(rgb("#14110F"), 0.9 * out * smooth(-0.003, 0.005, window))
    bolt = np.hypot(np.abs(y) - 0.115, z)
    coat.add(rgb("#1A1512"), 0.7 * out * smooth(0.036, 0.029, bolt))
    return coat.add(rgb("#A3A19A"), 0.9 * out * smooth(0.027, 0.021, bolt))


def paint_damper(some):
    """The damper's black tube, with a wet, oily run below its upper end."""
    coat = enamel(some, "#33363B", 18, rust=0.7)
    return coat.add(rgb("#1B1511"), 0.55 * smooth(0.55, 0.75, clouds(some.place * (1, 0.3, 1), 0.10, 19)))


SURFACES = {
    "spring": lambda some: enamel(some, "#A03A28", 13), "damper": paint_damper, "rubber": soft_rubber,
    "disc": paint_disc, "hub": paint_hub, "caliper": paint_caliper, "cast": lambda some: oily(some, "#74777C", 20),
}
