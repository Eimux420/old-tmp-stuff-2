"""dash: the dashboard, with three round gauges in front of the driver, who sits on the left.

Its flat side lies on the wall behind the engine and is its zero point. `Gauges` is a mesh of its own, so
that the game can light it.
"""

import sys

sys.dont_write_bytecode = True

from mathutils import Matrix, Vector

import kettu_shape as k
from coats import grey_coat
from shared import box, loft, moved, post, prism

X, Y, Z = k.SLOTS["dash"][0]
HALF = 2.285
# The whole dashboard from the side, as (z, y).
SIDE = ((-2.09, 2.60), (-2.09, 2.84), (-1.93, 2.95), (-1.88, 3.05), (-1.62, 3.06), (-1.37, 2.99), (-1.28, 2.87), (-1.42, 2.47),
        (-1.55, 2.41), (-2.09, 2.41))
# The housing of the gauges: from and to across the car, and the sides of its face as (y, z).
HOUSE, FACE = (-2.05, -0.71), ((2.62, -1.225), (3.08, -1.265))
# Each gauge: across the car, how far up on the face, its radius.
GAUGES = {"Speed": (-1.72, 0.52, 0.185), "Revs": (-1.04, 0.52, 0.185), "Temperature": (-1.38, 0.70, 0.095)}


def on_face(y):
    """The place on the sloped front of the dashboard at a height, as z."""
    (z0, y0), (z1, y1) = SIDE[6], SIDE[7]
    return z0 + (z1 - z0) * (y0 - y) / (y0 - y1)


def on_gauges(up):
    (y0, z0), (y1, z1) = FACE
    return y0 + (y1 - y0) * up, z0 + (z1 - z0) * up


def plate(name, x0, x1, y0, y1, thick, surface, deep=0.01):
    """A flat piece on the sloped front of the dashboard. It starts this deep in it."""
    out = Vector((0, on_face(y1) - on_face(y0), y0 - y1)).normalized()
    out = Vector((0, -abs(out.y), abs(out.z)))
    points = [(x, y, on_face(y) - deep) for x, y in ((x0, y0), (x1, y0), (x1, y1), (x0, y1))]
    return prism(name, points, out * (thick + deep), surface)


def knob(name, x, y, radius, long, surface):
    out = Vector((0, -0.30, 0.95)).normalized()
    return post(name, (x, y, on_face(y) - 0.045), out, radius, long + 0.035, 6, surface, end=radius * 0.85)


def build():
    home = Matrix.Translation(-Vector((X, Y, Z)))
    body = prism("body", [(-HALF, y, z) for z, y in SIDE], (2 * HALF, 0, 0), "vinyl")
    (y0, z0), (y1, z1) = FACE
    a, b = HOUSE
    # The hood reaches over the gauges, so that no light falls on them.
    house = loft("house", [[(x, y0 - 0.02, z0 + 0.02), (x, y1, z1 + 0.02), (x, 3.15, -1.34), (x, 3.13, -1.70), (x, 2.90, -1.80)]
                           for x in (a, b)], "vinyl", ends=("vinyl", "vinyl"))
    hood = prism("hood", [(a - 0.02, y1 + 0.005, z1 - 0.05), (a - 0.02, 3.185, -1.50), (a - 0.02, 3.165, -1.13), (a - 0.02, y1 + 0.03, -1.13)],
                 (b - a + 0.04, 0, 0), "vinyl")
    lay = 0.045
    gauges = prism("gauges", [(a + 0.05, y0 + 0.02, z0 + lay - 0.03), (b - 0.05, y0 + 0.02, z0 + lay - 0.03),
                              (b - 0.05, y1 - 0.02, z1 + lay - 0.03), (a + 0.05, y1 - 0.02, z1 + lay - 0.03)],
                   (0, 0, 0.03), "gauges")
    wood = plate("wood", -0.66, 2.20, 2.71, 2.84, 0.018, "wood")
    radio = plate("radio", -0.44, 0.44, 2.475, 2.665, 0.022, "radio")
    box_ = plate("lid", 0.72, 2.02, 2.475, 2.665, 0.022, "lid")
    vents = [plate("vent", x, x + 0.30, 2.735, 2.80, 0.036, "vent", 0.03) for x in (-0.44, 0.14)]
    # The choke with its small lamp, the lever of the heater, the knob of the glove box.
    choke = knob("choke", -0.575, 2.57, 0.042, 0.13, "knob")
    lamp = plate("lamp", -0.60, -0.55, 2.655, 2.690, 0.020, "lamp")
    latch = knob("latch", 1.37, 2.635, 0.030, 0.050, "chrome")
    nuts, bolts = [], []
    out = Vector((0, -0.30, 0.95)).normalized()
    for x in (-2.19, 2.12):
        spot = Vector((x, 2.56, on_face(2.56) - 0.005))
        nuts.append(post("nut", spot, out, 0.042, 0.045, 6, "nut"))
        bolts.append(spot + out * 0.045)
    fronts = {}
    for name, (x, up, _) in GAUGES.items():
        y, z = on_gauges(up)
        fronts[name] = (home @ Vector((x, y, z + lay)), Vector((0, z0 - z1, y1 - y0)).normalized())
    return {
        "meshes": {"Dash": [moved(shape, home) for shape in (body, house, hood, wood, radio, box_, *vents, choke, lamp, latch, *nuts)],
                   "Gauges": [moved(gauges, home)]},
        "sizes": {"nut.foot": 0.2, "gauges.front": 0.2, "gauges.back": 2.2, "gauges.side": 0.5, "wood.front": 0.1,
                  "radio.front": 0.1, "lid.front": 0.1, "vent.front": 0.1, "lamp.front": 0.2, "choke.foot": 0.2,
                  "latch.foot": 0.2, "radio.back": 1.4, "vent.back": 1.4, "lamp": 2.0, "body": 0.8, "house.side": 0.8},
        "bolts": [home @ bolt for bolt in bolts],
        "points": fronts,
    }


SURFACES = {
    "vinyl": grey_coat("#6B5A4B"), "gauges": grey_coat("#1D1E20"), "wood": grey_coat("#8A6A48"),
    "radio": grey_coat("#26282B"), "lid": grey_coat("#77654F"), "vent": grey_coat("#26282B"),
    "knob": grey_coat("#1D1E20"), "lamp": grey_coat("#D98A2B"),
}
