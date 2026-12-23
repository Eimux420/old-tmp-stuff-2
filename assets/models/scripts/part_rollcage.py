"""The roll cage: a hoop behind the front seats, two stays to the wheel arches, and a bar across.

It takes the place of the rear seat, so its zero point is the one of that slot.
"""

import sys

sys.dont_write_bytecode = True

from mathutils import Vector

import coats
from fitting import at_home, nut, pipe
from shared import box

Z, R = 2.0, 0.062


def build():
    right = ((2.0, 0.82, Z), (2.05, 1.8, Z), (2.05, 3.0, Z), (1.90, 4.22, Z), (1.74, 4.54, Z), (1.50, 4.66, Z))
    shapes = [pipe("tube", (*right, *((-x, y, z) for x, y, z in right[::-1])), R, 8, "tube"), pipe("tube", ((-2.045, 2.72, Z), (2.045, 2.72, Z)), 0.050, 8, "tube")]
    nuts = []
    for s in (-1, 1):
        shapes.append(pipe("tube", ((s * 1.88, 4.30, Z + 0.02), (s * 1.93, 3.00, 2.94), (s * 1.93, 2.56, 3.26)), 0.054, 8, "tube"))
        for x, y, z, spots in ((2.0, 0.804, Z, ((-0.13, -0.13), (-0.13, 0.13), (0.10, 0.15))), (1.93, 2.484, 3.32, ((-0.13, 0.13), (0.0, 0.14), (-0.13, -0.10)))):
            shapes.append(box("foot", (s * x - 0.19, y, z - 0.19), (s * x + 0.19, y + 0.03, z + 0.19), "tube"))
            nuts += [nut((s * (x + a), y + 0.03, z + b), (0, 1, 0), 0.042, 0.045) for a, b in spots]
    # Soft foam where a head may touch it
    shapes.append(pipe("foam", ((-1.30, 4.66, Z), (1.30, 4.66, Z)), 0.090, 8, "foam"))
    return at_home("seat_r", {"Cage": shapes}, nuts, {"foot.bottom": 0.2, "tube": 0.7})


SURFACES = {"tube": lambda some: coats.enamel(some, "#C9CCCE", 970, 0.25), "foam": lambda some: coats.soft_rubber(some, "#232427", 971)}
