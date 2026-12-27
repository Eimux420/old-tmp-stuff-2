"""The kitchen table with four chairs, 5 x 3.4 x 6.4 studs, and the writing desk with one more of these chairs, 4.4 x 3.4 x 3.2.

Both stand on the floor in their middle. The table's top is at 2.6. There is a chair for each of the crew, and its cushion has the
colour of that player's bed. On the table lies the newspaper with the words that brought them here: FREE FARM, MUST TAKE THE CAR.
The desk's back is at z 1.6 and its top at 2.7. Its chair stands before it, at minus z.
"""

import sys

sys.dont_write_bytecode = True

import math

import numpy as np
from mathutils import Matrix, Vector

import coats
from home_paint import BLUE, BROWN, CREW, INK, RED, china, cloth, field, painted, pine
from shared import box, lathe, loft, moved, post, prism
from shop_paint import written
from textures import Coat, clouds, rgb, smooth

TOP = 2.6
# Where the four chairs stand: x, z, and how far each is turned. One was pushed back when somebody got up.
CHAIRS = ((1.16, 1.98, 3), (-1.10, 2.20, -11), (1.08, -2.02, 176), (-1.18, -1.96, 184))


def square(x, y, z, r, s=None):
    s = r if s is None else s
    return [(x - r, y, z - s), (x + r, y, z - s), (x + r, y, z + s), (x - r, y, z + s)]


def chair(number):
    """A chair with sticks in its back, as every farm kitchen had them. Whoever sits on it looks to minus z."""
    def stick(name, a, b, r, end=None):
        a, b = Vector(a), Vector(b)
        return post(name, a, b - a, r, (b - a).length, 3, "paintwood", end)
    legs = [stick("leg", (s * 0.66, 0.014, z0), (s * 0.50, 1.56, z1), 0.065, 0.095) for s in (-1, 1) for z0, z1 in ((-0.66, -0.48), (0.70, 0.44))]
    lean = lambda x, y: (x * (1 + 0.10 * (y - 1.6)), y, 0.54 + 0.15 * (y - 1.6))
    back = [stick("stick", lean(x, 1.62), lean(x, 3.05), r) for x, r in ((-0.58, 0.075), (-0.20, 0.055), (0.20, 0.055), (0.58, 0.075))]
    # The upper board bends a little around whoever sits there.
    ring = lambda x, z: [(x, 2.94, z + 0.14), (x, 3.38, z + 0.20), (x, 3.38, z + 0.29), (x, 2.94, z + 0.23)]
    rail = loft("rail", [ring(-0.80, 0.52), ring(0, 0.61), ring(0.80, 0.52)], "paintwood")
    return [box(f"seat{number}", (-0.75, 1.54, -0.74), (0.75, 1.68, 0.68), f"seat{number}", bottom=(0.09, 0.09)), *legs, *back, rail]


def table():
    leg = loft("tleg", [square(2.14, 0, 1.16, 0.10), square(2.10, 2.44, 1.12, 0.155)], "blue")
    legs = [moved(leg, Matrix.Diagonal((s, 1, t, 1))) for s in (1, -1) for t in (1, -1)]
    # A woven runner across the table. It hangs down on both sides.
    line = ((1.98, -1.545), (2.625, -1.535), (2.625, 1.535), (1.98, 1.545), (1.98, 1.525), (2.60, 1.515), (2.60, -1.515), (1.98, -1.525))
    mug = [lathe("mug", ((0, 0.13), (0.30, 0.155)), 6, (("side", "strip", "mug"),), at=(1.05, TOP + 0.004, 0.62), axis=(0, 1, 0), caps=(("foot", "mug"), ("in", "coffee"))),
           prism("ear", [(1.18, TOP + 0.05, 0.60), (1.18, TOP + 0.27, 0.60), (1.34, TOP + 0.18, 0.60)], (0, 0, 0.05), "mug")]
    paper = moved(box("paper", (-0.62, 0, -0.44), (0.62, 0.03, 0.44), "paper"), Matrix.Translation((-1.42, TOP + 0.002, 0.30)) @ Matrix.Rotation(math.radians(17), 4, "Y"))
    return [box("top", (-2.5, 2.46, -1.5), (2.5, TOP, 1.5), "top", bottom=(0.05, 0.05)), box("frame", (-2.16, 2.06, -1.18), (2.16, 2.47, 1.18), "blue"), *legs, prism("runner", [(-0.58, y, z) for y, z in line], (1.16, 0, 0), "runner"), *mug, paper]


def desk():
    """An old desk with three drawers. Somebody drew the car on it."""
    def sheet(name, x, z, turn, wide, high, thick=0.018):
        return moved(box(name, (-wide / 2, 0, -high / 2), (wide / 2, thick, high / 2), name), Matrix.Translation((x, 2.702, z)) @ Matrix.Rotation(math.radians(turn), 4, "Y"))
    pencil = moved(post("pencil", (-0.26, 0.03, 0), (1, 0, 0), 0.03, 0.52, 3, "pencil", 0.012), Matrix.Translation((-0.62, 2.722, 0.50)) @ Matrix.Rotation(math.radians(38), 4, "Y"))
    return [box("desktop", (-2.2, 2.56, -0.2), (2.2, 2.7, 1.6), "desktop", bottom=(0.04, 0.04)), box("chest", (0.86, 0.0, -0.06), (2.10, 2.57, 1.5), "desk"), box("drawers", (0.93, 0.26, -0.13), (2.03, 2.50, -0.06), "drawers"),
            box("panel", (-2.10, 0, 0.0), (-1.94, 2.57, 1.5), "desk"), box("wide", (-1.94, 2.18, -0.06), (0.86, 2.57, 1.4), "wide"), sheet("plan", -0.02, 0.62, -7, 1.30, 0.86), sheet("letter", -1.32, 0.60, 14, 0.62, 0.86), pencil]


def build():
    chairs = [[moved(s, Matrix.Translation((x, 0, z)) @ Matrix.Rotation(math.radians(turn), 4, "Y")) for s in chair(k)] for k, (x, z, turn) in enumerate(CHAIRS)]
    before = [moved(s, Matrix.Translation((-0.45, 0, -0.68)) @ Matrix.Rotation(math.radians(172), 4, "Y")) for s in chair(0)]
    return {"meshes": {"table/Home": table() + sum(chairs, []), "desk/Home": desk() + before}, "models": {"kitchen_table": ("table/Home",), "writing_desk": ("desk/Home",)},
            "sizes": {"top.bottom": 0.04, "top.top": 0.85, "frame.top": 0.02, "frame.bottom": 0.04, "tleg.start": 0.2, "tleg.end": 0.04, "paper.top": 2.2, "paper": 0.2, "mug": 1.2, "ear": 0.8,
                      "runner.front": 0.1, "runner.back": 0.1, "runner": 0.62, **{f"seat{k}.bottom": 0.05 for k in range(4)}, "seat": 0.85, "leg.foot": 0.1, "leg.top": 0.1, "stick.foot": 0.1, "stick.top": 0.1, "leg": 0.9, "stick": 0.8,
                      "desktop.top": 0.9, "desktop.bottom": 0.03, "desktop.back": 0.03, "chest.front": 0.2, "chest.back": 0.03, "chest.top": 0.02, "chest.bottom": 0.02, "chest.left": 0.5, "chest": 0.8, "drawers.back": 0.02,
                      "panel.top": 0.02, "panel.bottom": 0.02, "panel.back": 0.02, "panel": 0.7, "wide.back": 0.02, "wide.top": 0.02, "wide.bottom": 0.03, "wide.left": 0.02, "wide.right": 0.02, "plan.top": 1.5, "plan": 0.2, "letter.top": 1.5, "letter": 0.2}}


def top(some):
    """Boards with seams between them, washed pale, with rings of many cups."""
    x, y, z = some.place.T
    coat = pine(some, "#B88C58", 970, worn=1.2)
    up = some.normal[:, 1] > 0.7
    board = np.abs((z + 1.5) / 0.6 % 1.0 - 0.5)
    coat.add(rgb("#3B2614"), 0.65 * up * smooth(0.475, 0.492, board))
    for k, (a, b) in enumerate(((1.72, -0.62), (1.15, 0.86), (-1.05, -0.72), (-1.95, -0.30))):
        coat.add(rgb("#5B3A20"), 0.40 * up * smooth(0.026, 0.010, np.abs(np.hypot(x - a, z - b) - 0.15)) * smooth(0.35, 0.55, clouds(some.place, 0.2, 972 + k)))
    return coat


def runner(some):
    """Woven in stripes: red, cream and blue."""
    x, _, z = some.place.T
    along = np.abs(x) / 0.58
    colour = np.where((along > 0.80)[:, None], rgb("#EDE4CC"), np.where((along > 0.62)[:, None], rgb(RED), np.where((along > 0.54)[:, None], rgb("#EDE4CC"), np.where((along > 0.40)[:, None], rgb(BLUE), rgb("#EDE4CC")))))
    # In the middle a row of little squares, as they are woven in
    a, b = np.abs(x) / 0.13, np.abs(some.spot[:, 1] / 0.32 % 1.0 - 0.5) / 0.36
    colour = np.where(((a + b < 1.0) & (along < 0.4))[:, None], rgb(RED), colour)
    return cloth(some, colour, 974, 0.4)


def page(some, base="#DDD6C4"):
    """A sheet of paper: its paint, and x to the right and y up from its middle for whoever reads it. Beside its upper face x is far away."""
    x, y = some.spot[:, 0], -some.spot[:, 1]
    x, y = x - (x.min() + x.max()) / 2, y - (y.min() + y.max()) / 2
    up = some.normal[:, 1] > 0.7
    return Coat(some, rgb(base) * (0.93 + 0.08 * clouds(some.place, 0.3, 976))[:, None]), np.where(up, x, 99.0), y, up


def paper(some):
    """The front page of the village's newspaper, with the advertisement that gives the farm away."""
    coat, x, y, up = page(some)
    written(coat, x, y - 0.355, "FROSTVIK NEWS", 0.092, 0.020, INK, soft=0.005)
    for high in (0.285, 0.415):
        coat.add(rgb(INK), 0.8 * up * smooth(0.008, 0.004, np.abs(y - high)))
    # The advertisement in its frame
    far = np.maximum(np.abs(x + 0.16) - 0.41, np.abs(y - 0.015) - 0.225)
    coat.add(rgb("#F0EAD8"), up * smooth(0.004, -0.004, far)).add(rgb(INK), up * smooth(0.011, 0.006, np.abs(far)))
    written(coat, x + 0.16, y - 0.115, "FREE FARM", 0.125, 0.030, INK, soft=0.005)
    written(coat, x + 0.16, y + 0.055, "MUST TAKE", 0.078, 0.017, RED, soft=0.005)
    written(coat, x + 0.16, y + 0.155, "THE CAR", 0.078, 0.017, RED, soft=0.005)
    # Around it only lines, as small print looks
    small = (np.abs(y / 0.035 % 1.0 - 0.5) < 0.22) * (coats.noise(np.stack([x * 14, np.floor(y / 0.035), y * 0], 1), 1.0, 978) > 0.28)
    column = up * (((x > 0.30) & (x < 0.57) & (y < 0.25)) | ((x < 0.25) & (y < -0.235))) * (y > -0.40) * (np.abs(x) < 0.57)
    coat.add(rgb("#5B564C"), 0.75 * column * small)
    return coat.shade(0.65 + 0.35 * some.light)


def plan(some):
    """The Kettu from its side, drawn with a pencil, with its sizes and an arrow to the engine."""
    coat, x, y, up = page(some, "#D9DEDC")
    line = lambda far, wide=0.010: coat.add(rgb("#3C4E66"), 0.85 * up * smooth(wide, wide * 0.4, np.abs(far)))
    for k in range(-6, 7):
        coat.add(rgb("#9DB2BE"), 0.45 * up * smooth(0.006, 0.002, np.abs(x - k * 0.1))).add(rgb("#9DB2BE"), 0.45 * up * smooth(0.006, 0.002, np.abs(y - k * 0.1)))
    outline = ((-0.50, -0.14), (-0.50, 0.02), (-0.22, 0.06), (-0.12, 0.22), (0.20, 0.22), (0.32, 0.05), (0.49, 0.03), (0.50, -0.14), (-0.50, -0.14))
    far = np.full(some.count, 9.0)
    for (a, b), (c, d) in zip(outline, outline[1:]):
        k = np.clip(((x - a) * (c - a) + (y - b) * (d - b)) / ((c - a) ** 2 + (d - b) ** 2), 0, 1)
        far = np.minimum(far, np.hypot(x - a - k * (c - a), y - b - k * (d - b)))
    line(far)
    for middle in (-0.29, 0.30):
        coat.add(rgb("#D9DEDC"), up * smooth(0.105, 0.10, np.hypot(x - middle, y + 0.14)))
        line(np.hypot(x - middle, y + 0.14) - 0.10)
        line(np.hypot(x - middle, y + 0.14) - 0.045)
    line(np.where((np.abs(x) < 0.5), y + 0.32, 9.0), 0.007)
    line(np.where((np.abs(y + 0.32) < 0.03), np.abs(x) - 0.5, 9.0), 0.007)
    return coat.shade(0.65 + 0.35 * some.light)


def letter(some):
    coat, x, y, up = page(some, "#E9E2CC")
    row = np.floor((y + 0.4) / 0.075)
    wave = 0.012 * np.sin(x * 95 + row * 2.1) * np.sin(x * 31 + row)
    ink = smooth(0.012, 0.005, np.abs((y + 0.4) % 0.075 - 0.037 + wave)) * (np.abs(x + 0.02) < 0.23 - 0.09 * (row % 3 == 1)) * (np.abs(y) < 0.34)
    return coat.add(rgb("#2E3A5C"), 0.8 * up * ink).shade(0.65 + 0.35 * some.light)


def seat(number):
    def paint(some):
        """Blue paint, and on it a flat cushion, crocheted in rings, in the colour of one of the four beds."""
        x, z = some.spot[:, 0], some.spot[:, 1]
        up = some.on(f"seat{number}.top")
        coat = painted(some, BLUE, 980)
        if up.any():
            x, z = x - (x[up].min() + x[up].max()) / 2, z - (z[up].min() + z[up].max()) / 2
        r = np.hypot(x, z)
        base = rgb(CREW[number])
        ring = np.abs(r / 0.085 % 1.0 - 0.5)
        pad = np.where((np.abs(r - 0.42) < 0.05)[:, None], rgb("#E4D8BC"), base) * (0.80 + 0.35 * smooth(0.05, 0.40, ring) + 0.12 * clouds(some.place, 0.2, 984 + number))[:, None]
        edge = 0.60 + 0.02 * np.cos(np.arctan2(z, x) * 20)
        coat.add(rgb("#1D2A33"), 0.5 * up * smooth(edge + 0.07, edge, r))
        return coat.add(pad, up * smooth(edge, edge - 0.02, r))
    return paint


def drawers(some):
    """Three drawers with a brass keyhole and a round knob each."""
    x, y, _ = some.place.T
    coat = pine(some, BROWN, 990, worn=0.8)
    look = some.normal[:, 2] < -0.7
    k = (y - 0.26) / 0.7467
    here = (k % 1.0 - 0.5) * 0.7467
    far = np.maximum(np.abs(x - 1.48) - 0.55, np.abs(here) - 0.373)
    coat.add(rgb("#1E120A"), 0.85 * look * smooth(-0.030, -0.012, far))
    field(coat, np.where(look, far + 0.10, 9.0), 0.7, 0.025)
    knob = np.hypot(x - 1.48, here - 0.02)
    coat.add(rgb("#20140A"), 0.6 * look * smooth(0.125, 0.07, np.hypot(x - 1.48, here + 0.03)))
    coat.add(rgb("#C6A052"), look * smooth(0.082, 0.070, knob))
    return coat.add(rgb("#F6E3A8"), 0.9 * look * smooth(0.035, 0.01, np.hypot(x - 1.50, here - 0.045)))


def wide(some):
    x, y, _ = some.place.T
    coat = pine(some, BROWN, 992, worn=0.8)
    look = some.normal[:, 2] < -0.7
    far = np.maximum(np.abs(x + 0.54) - 1.30, np.abs(y - 2.37) - 0.15)
    coat.add(rgb("#1E120A"), 0.8 * look * smooth(0.026, 0.010, np.abs(far)))
    return coat.add(rgb("#C6A052"), look * smooth(0.012, -0.004, np.maximum(np.abs(np.abs(x + 0.54) - 0.0) - 0.16, np.abs(y - 2.37) - 0.03)))


def desktop(some):
    """Brown wood around a green writing cloth, with spots of ink."""
    x, _, z = some.place.T
    coat = pine(some, BROWN, 994)
    up = some.normal[:, 1] > 0.7
    far = np.maximum(np.abs(x) - 1.92, np.abs(z - 0.70) - 0.66)
    green = rgb("#3E5A48") * (0.85 + 0.25 * clouds(some.place, 0.5, 995) + 0.08 * coats.noise(some.place, 0.05, 996))[:, None]
    coat.add(green, up * smooth(0.012, -0.012, far)).add(rgb("#B79A52"), 0.7 * up * smooth(0.022, 0.010, np.abs(far + 0.08)))
    return coat.add(rgb("#1D2430"), 0.8 * up * smooth(0.80, 0.86, clouds(some.place, 0.16, 997)) * (far < 0))


SURFACES = {
    "top": top, "runner": runner, "paper": paper, **{f"seat{k}": seat(k) for k in range(4)}, "paintwood": lambda some: painted(some, BLUE, 986, worn=1.1),
    "mug": lambda some: china(some, CREW[3], 988), "coffee": lambda some: Coat(some, rgb("#3A2216") * np.ones((some.count, 1))), "desk": lambda some: pine(some, BROWN, 998), "drawers": drawers, "wide": wide, "desktop": desktop,
    "plan": plan, "letter": letter, "pencil": lambda some: Coat(some, np.where((some.spot[:, 1:] > 0.44), rgb("#E8CFA0"), rgb("#D9A02E"))),
}
