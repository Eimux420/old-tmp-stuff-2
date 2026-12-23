"""The light bar on the roof: four big lamps on a tube. `Lens` is a mesh of its own, so that the game can light it."""

import sys

sys.dont_write_bytecode = True

from mathutils import Vector

import coats
from fitting import at_home, nut, pipe
from part_headlights import paint_lens
from shared import box, lathe, post
from textures import rgb, smooth

ROOF, Z = 4.934, -0.40
LAMPS = (-1.26, -0.42, 0.42, 1.26)


def build():
    bar = [pipe("tube", ((-1.70, ROOF + 0.13, Z), (1.70, ROOF + 0.13, Z)), 0.045, 8, "black")]
    lens, nuts = [], []
    for x in LAMPS:
        y = ROOF + 0.335
        bar += [lathe("pot", ((0.0, 0.10), (0.06, 0.185), (0.17, 0.215), (0.20, 0.205)), 10,
                      (("back", "disc", "black"), ("side", "strip", "black"), ("rim", "strip", "chrome")), at=(x, y, Z + 0.08), axis=(0, 0, -1), caps=(("foot", "black"), ("deep", "chrome"))),
                box("holder", (x - 0.04, ROOF + 0.09, Z - 0.03), (x + 0.04, ROOF + 0.17, Z + 0.03), "black")]
        lens.append(lathe("lens", ((0.0, 0.176), (0.025, 0.155), (0.045, 0.080), (0.050, 0.01)), 10, (("a", "disc", "lens"),) * 3, at=(x, y, Z - 0.112), axis=(0, 0, -1), caps=(("back", "lens"), ("a", "lens"))))
    for x in (-1.52, 1.52):
        bar += [box("foot", (x - 0.09, ROOF, Z - 0.19), (x + 0.09, ROOF + 0.025, Z + 0.19), "black"), box("leg", (x - 0.03, ROOF + 0.02, Z - 0.05), (x + 0.03, ROOF + 0.13, Z + 0.05), "black")]
        nuts += [nut((x, ROOF + 0.025, Z + s * 0.13), (0, 1, 0), 0.036, 0.035) for s in (-1, 1)]
    points = {f"Lamp{k}": ((x, ROOF + 0.335, Z - 0.175), (0.0, 0.0, -1.0)) for k, x in enumerate(LAMPS, 1)}
    return at_home("lightbar", {"Bar": bar, "Lens": lens}, nuts, {"foot.bottom": 0.2, "lens": 1.2, "lens.back": 0.1, "pot.deep": 0.1}, points)


def paint_lamp(some):
    """The lens of the headlights, a little yellow."""
    return paint_lens(some).add(rgb("#F0C95A"), 0.22 * smooth(0.0, 0.01, some.edge + 1))


SURFACES = {"lens": paint_lamp, "black": lambda some: coats.enamel(some, "#26282B", 980, 0.25)}
