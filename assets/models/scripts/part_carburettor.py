"""carb_single: one carburettor with its intake manifold and the air filter."""

import sys

sys.dont_write_bytecode = True

import math

import numpy as np
from mathutils import Matrix, Vector

from coats import metal, oily, photo, rust_on
from shared import box, lathe, loft, moved, post, prism
from textures import Coat, clouds, grey, rgb, smooth


PORTS = (-0.54, -0.18, 0.18, 0.54)
# Up between the pipes, where you can see them past the air filter: height and place along the car.
FLANGE_BOLTS = ((0.04, -0.69), (0.10, -0.36), (0.10, 0.36), (0.04, 0.69))
FILTER = Vector((0.69, 0.0, 0.0))


def build():
    """The flat plate looks to the engine, so the part grows to the car's right."""
    h, w, c = 0.16, 0.75, 0.07
    plate = [(0, -h, -w + c), (0, -h, w - c), (0, -h + c, w), (0, h - c, w),
             (0, h, w - c), (0, h, -w + c), (0, h - c, -w), (0, -h + c, -w)]
    flange = prism("flange", plate, (0.09, 0, 0), "cast")
    runners = []
    for z in PORTS[:2]:
        rings = []
        for x, y, zz, a, b in ((0.07, 0.0, z, 0.095, 0.105), (0.30, 0.015, z * 0.80, 0.08, 0.085),
                               (0.60, 0.03, z * 0.34, 0.075, 0.055)):
            rings.append([(x, y - a, zz - b), (x, y - a, zz + b), (x, y + a, zz + b), (x, y + a, zz - b)])
        runner = loft("runner", rings, "cast")
        # The pipes of the other two cylinders are the same ones in a mirror.
        runners += [runner, moved(runner, Matrix.Diagonal((1, 1, -1, 1)))]
    chamber = box("chamber", (0.46, -0.11, -0.30), (0.92, 0.13, 0.30), "cast", top=(0.05, 0.06),
                  bottom=(0.11, 0.06))
    rings = []
    for y, a, b in ((0.11, 0.17, 0.19), (0.20, 0.115, 0.135), (0.33, 0.125, 0.15), (0.44, 0.17, 0.18)):
        rings.append([(FILTER.x + sx * a, y, sz * b) for sx, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1))])
    body = loft("body", rings, "zinc")
    bowl = box("bowl", (0.58, 0.16, -0.37), (0.80, 0.385, -0.13), "zinc", bottom=(0.03, 0.03), front="bowl")
    inlet = post("inlet", (0.69, 0.32, -0.35), (0, 0.25, -1), 0.03, 0.15, 6, "brass")
    lever = prism("lever", [(0.80, 0.12, 0.035), (0.80, 0.17, 0.045), (0.80, 0.31, -0.105), (0.80, 0.28, -0.135)],
                  (0.02, 0, 0), "plated")
    choke = box("choke", (0.64, 0.33, 0.14), (0.70, 0.40, 0.33), "steel", top=(0, 0.02))
    drum = lathe(
        "drum", ((0.43, 0.37), (0.465, 0.435), (0.635, 0.45), (0.68, 0.395)), 14,
        (("under", "disc", "enamel"), ("wall", "strip", "enamel"), ("top", "disc", "enamel_top")),
        at=FILTER, axis=(0, 1, 0), caps=(("under", "enamel"), ("top", "enamel_top")), repeat=2,
    )
    rings = []
    for x, z, a, b in ((0.86, -0.30, 0.095, 0.065), (0.93, -0.58, 0.085, 0.06), (0.945, -0.745, 0.115, 0.08)):
        rings.append([(x - a, 0.55 - b, z), (x + a, 0.55 - b, z), (x + a, 0.55 + b, z), (x - a, 0.55 + b, z)])
    snorkel = loft("snorkel", rings, "enamel", ends=("enamel", "mouth"))
    hub = post("hub", FILTER + Vector((0, 0.67, 0)), (0, 1, 0), 0.05, 0.045, 4, "nut")
    wing = [(0, 0.69, -0.03), (0, 0.69, 0.03), (0, 0.75, 0.115), (0, 0.75, 0.05), (0, 0.72, 0), (0, 0.75, -0.05),
            (0, 0.75, -0.115)]
    wings = moved(prism("wings", wing, (0.03, 0, 0), "nut"),
                  Matrix.Translation(FILTER) @ Matrix.Rotation(math.radians(-55), 4, "Y")
                  @ Matrix.Translation((-0.015, 0, 0)))
    heads = [post("head", (0.085, y, z), (1, 0, 0), 0.048, 0.055, 6, "nut") for y, z in FLANGE_BOLTS]
    return {
        "meshes": {"Carburettor": [flange, *runners, chamber, body, bowl, inlet, lever, choke, drum,
                                   snorkel, hub, wings, *heads]},
        "sizes": {"flange.front": 0.5, "flange.side": 0.5, "runner.start": 0.15, "runner.end": 0.15,
                  "chamber.bottom": 0.5, "body.start": 0.15, "body.end": 0.15, "bowl.back": 0.15,
                  "inlet.foot": 0.2,
                  "drum.under": 0.5, "snorkel.start": 0.15, "hub.foot": 0.2, "head.foot": 0.2,
                  "lever.front": 0.15},
        "bolts": [(0.14, y, z) for y, z in FLANGE_BOLTS],
    }


def screw(coat, across, up, radius, colour="#B9BBBB"):
    """A small round screw head with a slot. `across` and `up` count from its middle."""
    r = np.hypot(across, up)
    coat.add(rgb("#17130E"), 0.75 * smooth(radius + 0.012, radius + 0.004, r))
    coat.add(rgb(colour), smooth(radius, radius - 0.007, r))
    coat.add(rgb("#2B241B"), smooth(0.009, 0.004, np.abs(across + up)) * smooth(radius * 0.8, radius * 0.7, r))


def paint_cast(some):
    """Sand-cast alloy: smooth and dull, oily in the corners, with the seam of its mould and the ports."""
    grain = (grey(some.photo(photo["grain"], 2.2, (0.4, 0.7))) / 0.40) ** 0.22
    spots = clouds(some.place, 0.30, 41)
    coat = Coat(some, rgb("#888C8F") * (np.clip(grain, 0.9, 1.1) * (0.86 + 0.24 * spots))[:, None])
    coat.add((1, 1, 1), 0.30 * smooth(0.018, 0.0, some.edge))
    coat.add(rgb("#2E2419"), 0.75 * smooth(0.95, 0.30, some.light + 0.25 * (spots - 0.5)))
    coat.add(rgb("#3A2C1C"), 0.35 * smooth(0.60, 0.85, spots))
    x, y, z = some.place.T
    # The engine side: four ports, the print of the gasket around them, and the holes for the bolts.
    face = some.on("flange.front")
    for port in PORTS:
        off = np.hypot(np.maximum(np.abs(z - port) - 0.035, 0), np.maximum(np.abs(y) - 0.03, 0)) - 0.06
        coat.add(rgb("#4A3B2B"), 0.65 * face * smooth(0.045, 0.02, off))
        coat.add(rgb("#0B0A09"), 0.97 * face * smooth(0.008, -0.008, off))
    for up, at in FLANGE_BOLTS:
        coat.add(rgb("#14110F"), 0.9 * face * smooth(0.034, 0.022, np.hypot(y - up, z - at)))
    seam = y - np.where(some.on("runner"), np.interp(x, (0.07, 0.30, 0.60), (0.0, 0.015, 0.03)), 0.01)
    casting = (np.abs(some.normal[:, 1]) < 0.5) & (some.on("runner") | some.on("chamber"))
    coat.add(rgb("#B9BDC0"), 0.30 * casting * smooth(0.011, 0.004, np.abs(seam)))
    return coat.shade(0.4 + 0.6 * some.light)


def paint_zinc(some):
    """The carburettor's body: the joints between its three layers, and the screws that hold them."""
    coat = oily(some, "#9C875A", 43)
    x, y, z = some.place.T
    body = some.on("body")
    across = np.where(np.abs(some.normal[:, 0]) > np.abs(some.normal[:, 2]), z, x - FILTER.x)
    for joint in (0.205, 0.365):
        coat.add(rgb("#1A140C"), 0.8 * body * smooth(0.012, 0.005, np.abs(y - joint)))
        coat.add(rgb("#E3D3A6"), 0.4 * body * smooth(0.010, 0.004, np.abs(y - joint - 0.018)))
    marks = Coat(some)
    for side in (-0.085, 0.085):
        screw(marks, across - side, y - 0.325, 0.022)
    coat.add(marks.colour, body * marks.cover)
    return coat


def paint_mouth(some):
    """The snorkel's opening: dark inside, with a thin blue rim."""
    coat = enamel(some, 57)
    coat.add(rgb("#08090A"), smooth(0.014, 0.024, some.edge))
    return coat


def paint_bowl(some):
    """The float bowl's front with a brass plug and four small screws."""
    coat = oily(some, "#A58F5C", 43)
    x, y = some.place[:, 0] - FILTER.x, some.place[:, 1]
    r = np.hypot(x, y - 0.245)
    coat.add(rgb("#1C140A"), 0.8 * smooth(0.048, 0.042, r))
    coat.add(rgb("#C49A45"), smooth(0.040, 0.034, r))
    coat.add(rgb("#5A4218"), smooth(0.009, 0.004, np.abs(x + (y - 0.245))) * smooth(0.032, 0.028, r))
    coat.add(rgb("#1C140A"), 0.7 * smooth(0.008, 0.003, np.abs(y - 0.335)))
    return coat


def enamel(some, seed=51):
    """The filter's old blue paint, chipped to bare metal and rust on the edges."""
    marks = grey(some.photo(photo["paint"], 2.0, (0.6, 0.1))) / 0.255
    spots = clouds(some.place, 0.17, seed)
    coat = Coat(some, rgb("#37647F") * np.clip(marks, 0.6, 1.4)[:, None] * (0.85 + 0.3 * spots)[:, None])
    coat.add(rgb("#A9C1CC"), 0.35 * smooth(0.05, 0.0, some.edge))
    rust_on(coat, some, smooth(0.030, 0.004, some.edge + 0.045 * spots))
    coat.add(rgb("#6E604F"), 0.4 * smooth(0.5, 0.85, spots))
    return coat.shade(0.35 + 0.65 * some.light)


def paint_enamel_top(some):
    """The filter's lid with a pressed ring and a rusty place around the wing nut."""
    coat = enamel(some, 53)
    r = np.hypot(some.place[:, 0] - FILTER.x, some.place[:, 2])
    coat.add(rgb("#0F1E28"), 0.7 * smooth(0.016, 0.0, np.abs(r - 0.27)))
    coat.add(rgb("#9DBAC8"), 0.45 * smooth(0.014, 0.0, np.abs(r - 0.295)))
    rust_on(coat, some, 0.9 * smooth(0.12, 0.05, r + 0.08 * clouds(some.place, 0.06, 55)))
    return coat


SURFACES = {
    "cast": paint_cast,
    "zinc": paint_zinc,
    "bowl": paint_bowl,
    "brass": lambda some: metal(some, "#B98F43", 12, rust=0.1),
    "plated": lambda some: metal(some, "#8C8468", 10, rust=0.2, shine=0.35),
    "enamel": enamel,
    "enamel_top": paint_enamel_top,
    "mouth": paint_mouth,
}
