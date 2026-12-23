"""block_1300: the engine block with its crankshaft, its two feet and the steady bar to the wall behind it.

`Crank` is a mesh of its own, so the game can hide it once the oil pan and the cylinder head are on.
"""

import sys

sys.dont_write_bytecode = True

import math

from mathutils import Vector

import engine_shape as e
from carve import Carved
from paint_engine import BLOCK
from shared import box, mirrored, post, prism

# The room for the crankshaft: half its width and its upper end. The walls between the cylinders hold it.
ROOM, ROOM_TOP, WALL = 0.29, 0.20, 0.035
# The rear plate, to which the gearbox goes: from here to there.
PLATE = (e.REAR, 0.87)
# The steady bar holds the engine against the wall of the car. Its bolt is up there, in front of that wall.
STEADY, STEADY_BOLT = Vector((-0.62, 0.47, 1.545)), (-0.62, 0.555, 1.50)


def casting():
    a, b = e.LOW_HALF, e.HIGH_HALF
    outline = [(a, e.BASE), (a, 0.24), (b, 0.36), (b, e.DECK), (-b, e.DECK), (-b, 0.36), (-a, 0.24), (-a, e.BASE)]
    block = Carved(prism("block", [(x, y, e.FRONT) for x, y in outline], (0, 0, e.REAR - e.FRONT), "cast"))
    # A lug carries the corner of the chain cover that reaches past the side.
    x, y = e.CAM
    block.join(prism("lug", [(x + a, y + b, e.FRONT) for a, b in ((-0.06, -0.20), (-0.155, -0.155), (-0.222, 0.0), (-0.155, 0.155), (-0.06, 0.20))],
                     (0, 0, 0.11), "cast"))
    ends = [e.FRONT + 0.07, *(z + s * WALL for z in e.CAPS for s in (-1, 1)), e.REAR - 0.07]
    block.cut(*(box("room", (-ROOM, -0.4, z0), (ROOM, ROOM_TOP, z1), "inside") for z0, z1 in zip(ends[::2], ends[1::2])))
    block.cut(*(post("bore", (0, 0.1, z), (0, 1, 0), e.BORE, 0.8, 10, "bore") for z in e.CYLINDERS))
    block.cut(post("tunnel", (*e.CAM, -1.0), (0, 0, 1), e.CAM_HOLE, 1.68, 8, "inside"))
    return block.faces(mirror=False)


def crank():
    """The shaft with its four pins, and a round plate at the back for the clutch."""
    # Between two webs there is only a pin, so that the rod of a piston has room.
    ends = [e.FRONT - 0.015, *(z + s * 0.07 for z in e.CYLINDERS for s in (-1, 1)), 0.89]
    made = [*(post("shaft", (0, 0, a), (0, 0, 1), 0.055, b - a, 6 if n else 10, "crank")
              for n, (a, b) in enumerate(zip(ends[::2], ends[1::2]))),
            post("flange", (0, 0, 0.85), (0, 0, 1), 0.15, 0.07, 10, "crank", top="hub")]
    for z, s in zip(e.CYLINDERS, e.PINS):
        made.append(post("pin", (s * e.THROW, 0, z - 0.07), (0, 0, 1), 0.050, 0.14, 6, "crank"))
        for way in (-1, 1):
            a, b = sorted((-s * 0.13, s * 0.20))
            c, d = sorted((z + way * 0.050, z + way * 0.098))
            made.append(box("web", (a, -0.075, c), (b, 0.075, d), "crank"))
    return made


def foot():
    """The right foot. It stands on the beam of the car and on the engine stand."""
    z0, z1 = e.FOOT_Z - 0.09, e.FOOT_Z + 0.09
    x = e.FOOT
    arm = prism("arm", [(0.39, 0.21, z0), (0.39, 0.05, z0), (0.66, -0.30, z0), (x + 0.11, -0.30, z0), (x + 0.11, -0.245, z0),
                        (x - 0.11, -0.245, z0)], (0, 0, z1 - z0), "bracket")
    pad = box("pad", (x - 0.09, e.FOOT_LOW, z0 + 0.02), (x + 0.09, -0.29, z1 - 0.02), "rubber")
    return [arm, pad, post("nut", (x + 0.02, -0.25, e.FOOT_Z), (0, 1, 0), 0.066, 0.055, 6, "nut")]


def steady():
    start = Vector((-0.40, 0.36, 0.84))
    x, y, z = STEADY
    return [post("steady", start, STEADY - start, 0.032, (STEADY - start).length, 5, "bracket"),
            box("hold", (x - 0.085, y - 0.06, z), (x + 0.085, y + 0.16, z + 0.027), "bracket"),
            post("nut", (x, STEADY_BOLT[1], z + 0.005), (0, 0, -1), 0.060, 0.05, 6, "nut")]


def build():
    plate = prism("plate", [(x, y, PLATE[0] - 0.02) for x, y in (
        (0.50, e.BASE + 0.02), (0.52, 0.30), (0.38, 0.54), (0.17, 0.625), (-0.17, 0.625), (-0.38, 0.54), (-0.52, 0.30),
        (-0.50, e.BASE + 0.02))], (0, 0, PLATE[1] - PLATE[0] + 0.02), "cast")
    caps = [box("cap", (-0.125, e.CAP_LOW, z - 0.052), (0.125, 0.02, z + 0.052), "cap") for z in e.CAPS]
    # The plate over the rods of the valves, on the left.
    side = box("cover", (-e.HIGH_HALF - 0.035, 0.40, -0.60), (-e.HIGH_HALF + 0.02, 0.60, 0.60), "tin")
    right = foot()
    top = -0.25 + 0.055
    return {
        "meshes": {"Block": [casting(), plate, *caps, side, *right, *map(mirrored, right), *steady()], "Crank": crank()},
        "soft": {"bore", "crank"},
        "sizes": {"inside": 0.35, "bore": 0.5, "nut.foot": 0.2, "web": 0.6, "pin": 0.5, "shaft": 0.5, "steady.foot": 0.2, "steady.top": 0.2,
                  "pad": 0.5, "hold.back": 0.2, "cover.right": 0.2},
        "bolts": [(-e.FOOT - 0.02, top, e.FOOT_Z), (e.FOOT + 0.02, top, e.FOOT_Z), (*STEADY_BOLT[:2], STEADY.z + 0.005 - 0.05)],
    }


# How each surface looks is in paint_engine.py.
SURFACES = BLOCK
