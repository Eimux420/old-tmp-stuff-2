"""dash: the dashboard, with three round gauges in front of the driver, who sits on the left.

Its flat side lies on the wall behind the engine and is its zero point. `Gauges` is a mesh of its own, so
that the game can light it.
"""

import sys

sys.dont_write_bytecode = True

import math

import numpy as np
from mathutils import Matrix, Vector

import kettu_shape as k
from coats import grained, leather, soft_rubber
from shared import box, loft, moved, post, prism
from textures import Coat, clouds, noise, rgb, smooth, text, text_width

X, Y, Z = k.SLOTS["dash"][0]
HALF = 2.285
# The whole dashboard from the side, as (z, y).
SIDE = ((-2.09, 2.60), (-2.09, 2.84), (-1.93, 2.95), (-1.88, 3.05), (-1.62, 3.06), (-1.37, 2.99), (-1.28, 2.87), (-1.42, 2.47),
        (-1.55, 2.41), (-2.09, 2.41))
# The housing of the gauges: from and to across the car, and the sides of its face as (y, z).
HOUSE, FACE = (-2.05, -0.71), ((2.62, -1.225), (3.08, -1.265))
# Each gauge (the small one shows the fuel too): across the car, how far up on the face, its radius.
GAUGES = {"Speed": (-1.72, 0.52, 0.185), "Revs": (-1.04, 0.52, 0.185), "Temperature": (-1.38, 0.64, 0.125)}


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
        "points": {**fronts, "Fuel": fronts["Temperature"]},
    }


def paint_vinyl(some):
    """Brown vinyl, darker than the seats. The sun bleached its top and tore a crack into it."""
    coat = leather(some, seed=61, base="#5E3E26")
    top = some.normal[:, 1] > 0.6
    spots = clouds(some.place, 0.7, 62)
    coat.add(rgb("#A58A6A"), top * (0.16 + 0.24 * smooth(0.3, 0.8, spots)))
    x, z = some.place[:, 0], some.place[:, 2]
    # Each crack starts at the glass and gets thinner towards the driver.
    for start, long, seed in ((0.55, 0.30, 63), (1.62, 0.22, 64)):
        line = x - start - 0.10 * (noise(np.stack([z, 0 * z, 0 * z], 1), 0.09, seed) - 0.5)
        left = np.clip((z - 0.10) / long, 0, 1)
        coat.add(rgb("#1B110A"), 0.85 * top * (z < 0.10 + long) * smooth(0.012, 0.004, np.abs(line) + 0.010 * left))
    return coat


def paint_lid(some):
    """The lid of the glove box: the same vinyl, with a stitched line around it."""
    coat = leather(some, seed=65, base="#694629")
    line = smooth(0.006, 0.002, np.abs(some.edge - 0.028)) * (some.normal[:, 2] > 0.5)
    along = some.place[:, 0] + some.place[:, 1]
    return coat.add(rgb("#C9A878"), 0.75 * line * (np.sin(along * math.tau / 0.045) > -0.3))


def paint_strip(some):
    """The strip of foil that looks like wood, with a thin silver line above and below."""
    coat = grained(some, "#80512A", 0, 66, fine=0.035)
    coat.add(rgb("#FFE9C8"), 0.12 * smooth(0.45, 0.8, clouds(some.place, 0.5, 67)))
    front = some.normal[:, 2] > 0.5
    coat.add(rgb("#C9C8C2"), 0.8 * front * smooth(0.013, 0.009, some.edge))
    return coat.shade(0.5 + 0.5 * some.light)


def paint_radio(some):
    """Where the cassette radio belongs there is only a frame with a hole, and the ends of three wires in it."""
    coat = soft_rubber(some, "#26282B", 68)
    x, y, front = some.place[:, 0], some.place[:, 1] + 0.11, some.normal[:, 2] > 0.5
    inside = np.minimum(0.36 - np.abs(x), 0.062 - np.abs(y))
    coat.add(rgb("#7D7F82"), 0.7 * front * smooth(0.010, 0.004, np.abs(inside + 0.010)))
    coat.add(rgb("#050506"), front * smooth(-0.002, 0.004, inside))
    for start, code, bend in ((-0.10, "#A8322A", 0.05), (-0.04, "#C9A23A", -0.03), (0.05, "#3F5F8F", 0.07)):
        wire = np.abs(x - start - bend * np.sin((y + 0.06) * 22))
        coat.add(rgb(code) * 0.8, front * smooth(0.0, 0.004, inside) * smooth(0.009, 0.005, wire) * (y < 0.028 + bend * 0.2))
    return coat


def paint_vent(some):
    """Four black slats."""
    coat = soft_rubber(some, "#2B2D30", 69)
    y, front = some.place[:, 1] - (2.7675 - Y), some.normal[:, 2] > 0.5
    return coat.add(rgb("#060607"), 0.9 * front * smooth(0.008, 0.014, some.edge) * smooth(0.36, 0.24, np.abs((y / 0.017) % 1 - 0.5)))


def paint_lamp(some):
    """The orange lamp of the choke. It is off."""
    coat = Coat(some, rgb("#B4661C"))
    coat.add(rgb("#FFD79A"), 0.5 * smooth(0.02, 0.0, np.abs(some.place[:, 1] + 0.004)))
    return coat.shade(0.5 + 0.5 * some.light)


# Each scale: its gauge, 1 when it goes over the top or -1 through the bottom, how many degrees a needle
# turns to each side of the middle, its words, the small lines between two of them, and its red part.
SCALES = {
    "Speed": ("Speed", 1, 130, ("0", "40", "80", "120", "160"), 4, None),
    "Revs": ("Revs", 1, 130, ("0", "2", "4", "6"), 4, (0.88, 1.0)),
    "Temperature": ("Temperature", 1, 60, ("C", "H"), 4, (0.80, 1.0)),
    "Fuel": ("Temperature", -1, 60, ("E", "F"), 4, (0.0, 0.14)),
}
# The lights below the small gauge: battery, oil, brakes and fuel. All are off.
LIGHTS = ((-0.105, "#6E1D18"), (-0.035, "#6E1D18"), (0.035, "#6E1D18"), (0.105, "#7A4A14"))


def paint_gauges(some):
    """Three round gauges without their needles, because those move in the game."""
    coat = soft_rubber(some, "#1B1C1E", 70)
    front = (some.normal[:, 2] > 0.5) * 1.0
    pale = rgb("#E9E4D2")

    def on_gauge(name):
        gx, up, radius = GAUGES[name]
        return some.place[:, 0] - gx, some.place[:, 1] - (on_gauges(up)[0] - Y), radius

    for name in GAUGES:
        x, y, radius = on_gauge(name)
        r = np.hypot(x, y) / radius
        coat.add(rgb("#B9BBBD"), front * smooth(1.06, 1.02, r))
        coat.add(rgb("#5C5E61"), front * smooth(1.06, 1.02, r) * smooth(-0.1, -0.7, y / radius))
        coat.add(rgb("#0C0D0F"), front * smooth(0.97, 0.93, r))
        coat.add(rgb("#2B2D30"), front * smooth(0.13, 0.10, r))
    for name, over, half, words, small, red in SCALES.values():
        x, y, radius = on_gauge(name)
        r, far = np.hypot(x, y) / radius, (np.degrees(np.arctan2(x, y * over)) + half) / (2 * half)
        if red:
            coat.add(rgb("#C23A24"), front * (far > red[0]) * (far < red[1]) * smooth(0.90, 0.88, r) * smooth(0.78, 0.80, r))
        # Lines around the edge, a long one at each word.
        steps = (len(words) - 1) * small
        near = np.abs(far * steps - np.round(far * steps)) / steps * math.radians(2 * half) * r * radius
        big = np.round(far * steps) % small == 0
        coat.add(pale, front * (far > -0.02) * (far < 1.02) * smooth(0.90, 0.88, r)
                 * np.where(big, smooth(0.68, 0.70, r), smooth(0.80, 0.82, r))
                 * smooth(np.where(big, 0.0060, 0.0040), np.where(big, 0.0030, 0.0018), near))
        few = len(words) == 2
        high, reach = (0.34 if few else 0.23) * radius, (0.50 if few else 0.44) * radius
        for n, word in enumerate(words):
            a = math.radians(half * (2 * n / (len(words) - 1) - 1))
            left, low = reach * math.sin(a) - text_width(word) * high / 2, over * reach * math.cos(a) - high / 2
            coat.add(pale, front * smooth(-0.002, 0.002, text(x - left, y - low, word, high, high * 0.17)))
    x, y = some.place[:, 0] + 1.38, some.place[:, 1] - (on_gauges(0.24)[0] - Y)
    for left, code in LIGHTS:
        r = np.hypot(x - left, y)
        coat.add(rgb("#8D8F92"), front * smooth(0.031, 0.027, r))
        coat.add(rgb(code), front * smooth(0.025, 0.021, r))
    return coat


SURFACES = {
    "vinyl": paint_vinyl, "gauges": paint_gauges, "wood": paint_strip, "radio": paint_radio, "lid": paint_lid,
    "vent": paint_vent, "knob": lambda some: soft_rubber(some, "#1D1E20", 71), "lamp": paint_lamp,
}
