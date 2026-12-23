"""The exhaust manifold: four short pipes from the cylinder head into one, and down to the exhaust."""

import sys

sys.dont_write_bytecode = True

from mathutils import Vector

import coats
from fitting import at_home, nut, pipe
from shared import box, loft
from textures import clouds, rgb, smooth

SIDE, Y, X = -0.336, 2.030, -0.60


def build():
    shapes = [box("flange", (SIDE - 0.035, Y - 0.088, -4.785), (SIDE, Y + 0.088, -3.215), "iron")]
    for z in (-4.54, -4.18, -3.82, -3.46):
        shapes.append(pipe("runner", ((SIDE - 0.025, Y, z), (X + 0.12, Y - 0.015, z + 0.01), (X, Y - 0.09, z + 0.06)), 0.068, 6, "iron"))
    shapes += [pipe("log", ((X, Y - 0.10, -4.60), (X, Y - 0.11, -4.55), (X, Y - 0.12, -3.60), (X, Y - 0.20, -3.38), (X, 1.60, -3.33), (X - 0.01, 1.25, -3.27), (-0.62, 1.00, -3.05), (-0.62, 0.90, -3.02)), 0, 8, "iron",
                    radii=(0.06, 0.082, 0.090, 0.090, 0.085, 0.080, 0.078, 0.078)),
               loft("foot", [[Vector((-0.62 + x * 0.17, y, -3.02 + z * 0.085)) for x, z in ((-1, -0.5), (-0.5, -1), (0.5, -1), (1, -0.5), (1, 0.5), (0.5, 1), (-0.5, 1), (-1, 0.5))] for y in (0.870, 0.900)], "iron")]
    nuts = [nut((SIDE - 0.035, Y, z), (-1, 0, 0), 0.038, 0.04) for z in (-4.72, -4.36, -3.64, -3.28)]
    return at_home("exmani", {"Manifold": shapes}, nuts, {"flange.right": 0.2, "foot.end": 0.3, "foot.start": 0.3})


def paint_iron(some):
    """Cast iron, brown and grey from the heat."""
    coat = coats.oily(some, "#7A655A", 890)
    coats.rust_on(coat, some, 0.75 * smooth(0.35, 0.70, clouds(some.place, 0.20, 891)))
    return coat.add(rgb("#B9A99A"), 0.25 * smooth(0.55, 0.85, clouds(some.place, 0.13, 892)))


SURFACES = {"iron": paint_iron}
