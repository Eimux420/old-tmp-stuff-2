"""The distributor on the right side of the engine, the coil on the wall behind it, and the wires to the spark plugs.

`Wires` is a mesh of its own.
"""

import sys

sys.dont_write_bytecode = True

from mathutils import Vector

import coats
from fitting import at_home, nut, pipe
from part_plugs import OUT, PLACES, SIDE, Y
from shared import box, post
from textures import clouds, rgb, smooth

FOOT, WAY = Vector((0.465, 1.50, -3.42)), Vector((0.66, 0.75, 0.0)).normalized()
COIL = Vector((0.98, 2.24, -2.535))


def build():
    spot = lambda d: FOOT + WAY * d
    body = [post("foot", spot(-0.03), WAY, 0.060, 0.15, 6, "alloy"), post("body", spot(0.10), WAY, 0.085, 0.17, 8, "alloy", end=0.105), post("cap", spot(0.265), WAY, 0.108, 0.10, 8, "cap", end=0.090),
            box("ear", (0.422, 1.545, -3.615), (0.452, 1.665, -3.485), "alloy")]
    side = Vector((WAY.y, -WAY.x, 0))
    towers = [spot(0.36) + side * (a * 0.055) + Vector((0, 0, b * 0.055)) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1), (0, 0))]
    body += [post("tower", at, WAY, 0.022, 0.045, 5, "cap") for at in towers]
    body += [post("coil", COIL + Vector((0, -0.20, 0)), (0, 1, 0), 0.078, 0.32, 8, "coil"), post("top", COIL + Vector((0, 0.115, 0)), (0, 1, 0), 0.062, 0.055, 8, "cap", end=0.03),
             box("plate", (COIL.x - 0.19, COIL.y - 0.10, -2.462), (COIL.x + 0.19, COIL.y + 0.03, -2.426), "steel")]
    nuts = [nut((0.452, 1.610, -3.566), (1, 0, 0), 0.032, 0.05), *(nut((COIL.x + s * 0.145, COIL.y - 0.035, -2.462), (0, 0, -1), 0.028, 0.03) for s in (-1, 1))]
    # The wires go up behind the head, along the valve cover and down to the plugs.
    wires = []
    for k, z in enumerate(PLACES):
        x, back = 0.160 - 0.035 * k, -3.16 + 0.012 * k
        a = towers[k] + WAY * 0.04
        end = Vector((SIDE, Y, z)) + OUT * 0.118
        wires.append(pipe("wire", (a, a + WAY * 0.10 + Vector((0, 0.03, 0.05)), (0.52 - 0.03 * k, 2.36, back + 0.04), (x + 0.05, 2.690, back - 0.03), (x, 2.695, back - 0.16), (x - 0.02, 2.690, z + 0.06),
                                   (-0.20, 2.670, z), (end.x - 0.06, 2.42, z), end + OUT * 0.05), 0.014, 4, "wire"))
        wires.append(post("boot", end + OUT * 0.065, -OUT, 0.028, 0.075, 6, "wire"))
    a, b = towers[4] + WAY * 0.04, COIL + Vector((0, 0.165, 0))
    wires.append(pipe("wire", (a, a + WAY * 0.12, (0.98, 2.38, -2.95), (0.98, 2.47, -2.62), b), 0.014, 4, "wire"))
    return at_home("dist", {"Distributor": body, "Wires": wires}, nuts, {"plate.back": 0.2, "tower.foot": 0.2, "wire": 0.6})


SURFACES = {
    "alloy": lambda some: coats.oily(some, "#9A9A96", 910), "cap": lambda some: coats.soft_rubber(some, "#7A2F1E", 911), "wire": lambda some: coats.soft_rubber(some, "#26262A", 912),
    "coil": lambda some: coats.metal(some, "#9DA1A5", 913, rust=0.3).add(rgb("#1E3F66"), 0.8 * smooth(-0.13, -0.12, some.place[:, 1] - some.place[:, 1].max() + 0.06) * (clouds(some.place, 0.05, 914) < 0.8)),
}
