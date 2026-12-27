"""The low cupboard under the back window, 5 x 2.7 x 1.5 studs, and the radio that stands on it, 1.7 x 1.2 x 0.8.

The cupboard stands on the floor in its middle, and its back is at z 0.75. The radio has its zero point in the middle of its foot.
`GlowDial`, the light over the radio's numbers, is for the material Neon.
"""

import sys

sys.dont_write_bytecode = True

import numpy as np

import coats
from home_paint import INK, pine
from shared import box, lathe, loft, prism
from shop_paint import written
from textures import Coat, clouds, rgb, smooth

WALNUT = "#7A4A28"
DRAWERS = ((0.62, 1.16), (1.22, 1.76), (1.82, 2.36))


def sideboard():
    legs = [loft("sleg", [[(x + s * 0.10 - a, 0, z + t * 0.06 - a), (x + s * 0.10 + a, 0, z + t * 0.06 - a), (x + s * 0.10, 0, z + t * 0.06 + a)],
                          [(x - 0.11, 0.52, z - 0.11), (x + 0.11, 0.52, z - 0.11), (x, 0.52, z + 0.11)]], "leg")
            for a in (0.055,) for s, x in ((-1, -2.05), (1, 2.05)) for t, z in ((-1, -0.46), (1, 0.52))]
    pulls = [prism("spull", [(-0.24, y - 0.04, -0.70), (-0.24, y + 0.04, -0.70), (-0.24, y, -0.75)], (0.48, 0, 0), "brass") for y in (0.95, 1.55, 2.15)]
    return [box("board", (-2.42, 0.50, -0.64), (2.42, 2.58, 0.72), "board"), box("cover", (-2.5, 2.58, -0.75), (2.5, 2.7, 0.75), "cover"),
            box("fronts", (-2.34, 0.58, -0.70), (2.34, 2.50, -0.64), "fronts"), *legs, *pulls]


def radio():
    """A wooden table radio, twenty years older than the year of the game. The village's station is at 98."""
    line = ((0.85, 0.05), (0.85, 0.98), (0.72, 1.16), (0.60, 1.2), (-0.60, 1.2), (-0.72, 1.16), (-0.85, 0.98), (-0.85, 0.05))
    case = loft("radio", [[(x, y, z) for x, y in line] for z in (-0.32, 0.4)], "walnut", ends=("face", "walnut"))
    knobs = [lathe("knob", ((0, 0.115), (0.075, 0.095)), 6, (("side", "strip", "knob"),), at=(x, 0.29, -0.32), axis=(0, 0, -1),
                   caps=(("foot", "knob"), ("top", "knob"))) for x in (0.62, -0.62)]
    return {"Home": [case, *knobs, box("rfoot", (-0.74, 0, -0.26), (0.74, 0.06, 0.34), "leg")],
            "GlowDial": [box("glow", (-0.70, 1.045, -0.34), (0.70, 1.075, -0.30), "glow")]}


def build():
    tuner = radio()
    return {"meshes": {"board/Home": sideboard(), "radio/Home": tuner["Home"], "GlowDial": tuner["GlowDial"]},
            "models": {"sideboard": ("board/Home",), "house_radio": ("radio/Home", "GlowDial")},
            "sizes": {"board.front": 0.12, "board.back": 0.02, "board.top": 0.02, "board.bottom": 0.03, "board.right": 0.02, "board": 0.8,
                      "cover.bottom": 0.02, "cover.back": 0.03, "cover": 0.85, "fronts.back": 0.02, "fronts.front": 1.0, "fronts": 0.4,
                      "sleg.start": 0.05, "sleg.end": 0.05, "sleg": 0.7, "spull": 0.7, "radio.start": 2.0, "radio.end": 0.05, "radio.side": 0.9,
                      "knob.foot": 0.05, "knob": 1.6, "rfoot.front": 0.4, "rfoot": 0.03, "glow": 0.3}}


def fronts(some):
    """Two doors, and three drawers between them, out of dark veneer with one long grain."""
    x, y, _ = some.place.T
    coat = pine(some, WALNUT, 1080, fine=0.06, worn=0.35, along=0)
    look = some.normal[:, 2] < -0.7
    gap = np.abs(np.abs(x) - 0.80)
    for low, high in DRAWERS[1:]:
        gap = np.where(np.abs(x) < 0.80, np.minimum(gap, np.abs(y - low + 0.03)), gap)
    coat.add(rgb("#160C06"), 0.9 * look * smooth(0.032, 0.012, gap)).add(rgb("#E3B27A"), 0.30 * look * smooth(0.020, 0.0, np.abs(gap - 0.040)))
    # Doors of the sixties: a round grip is cut into each.
    far = np.hypot(np.abs(x) - 1.02, y - 1.55)
    return coat.add(rgb("#160C06"), 0.9 * look * smooth(0.105, 0.085, far)).add(rgb("#E3B27A"),
                                                                                0.6 * look * smooth(0.03, 0.0, np.abs(far - 0.115)) * (y < 1.55))


def cover(some):
    """A long white cloth with a blue seam lies on it, and there are rings of flower pots beside it."""
    x, y, z = some.place.T
    coat = pine(some, WALNUT, 1082, fine=0.06, along=0)
    up = some.normal[:, 1] > 0.7
    far = np.maximum(np.abs(x) - 1.86, np.abs(z) - 0.44 - 0.022 * np.abs(np.sin(x * 14)))
    coat.add(rgb("#1E120A"), 0.35 * up * smooth(0.05, 0.0, far))
    linen = rgb("#E9E2CF") * (0.90 + 0.10 * clouds(some.place, 0.4, 1084) + 0.05 * coats.noise(some.place, 0.04, 1085))[:, None]
    coat.add(linen, up * smooth(0.010, -0.010, far))
    coat.add(rgb("#4E7590"), 0.75 * up * smooth(0.018, 0.009, np.abs(far + 0.09)))
    flower = np.hypot((x / 0.42 % 1.0 - 0.5) * 0.42, np.abs(z) - 0.27)
    coat.add(rgb("#93402F"), 0.8 * up * smooth(0.050, 0.036, flower) * (far < -0.1) * (np.abs(x) < 1.68))
    return coat.add(rgb("#4A2A14"), 0.4 * up * smooth(0.03, 0.012, np.abs(np.hypot(x - 2.15, z - 0.2) - 0.17)))


def face(some):
    """The front: cloth with gold threads before the speaker, a long dial with numbers, and four cream buttons."""
    x, y = -some.place[:, 0], some.place[:, 1]
    coat = pine(some, WALNUT, 1086, fine=0.05, worn=0.5, along=0)
    look = some.on("radio.start")
    x = np.where(look, x, 99.0)
    far = np.maximum(np.abs(x) - 0.74, np.abs(y - 0.665) - 0.185)
    thread = 0.5 + 0.5 * np.sin(x * 150) * np.sin(y * 150)
    coat.add(rgb("#C4A264") * (0.62 + 0.34 * thread + 0.12 * clouds(some.place, 0.3, 1087))[:, None], look * smooth(0.006, -0.006, far))
    for k in range(-3, 4):
        coat.add(rgb("#6E4420"), 0.7 * look * smooth(0.012, 0.004, np.abs(x - k * 0.19)) * (far < 0))
    coat.add(rgb("#E2BE74"), 0.95 * look * smooth(0.016, 0.008, np.abs(far)))
    # The dial, lit from above
    dial = np.maximum(np.abs(x) - 0.72, np.abs(y - 0.965) - 0.075)
    coat.add(mixed(rgb("#F3DFA8"), rgb("#E8B95E"), smooth(1.05, 0.88, y)), look * smooth(0.006, -0.006, dial))
    for k in range(29):
        coat.add(rgb(INK), 0.85 * look * smooth(0.0055, 0.002, np.abs(x + 0.65 - k * 0.0465)) * (y > (0.985 if k % 4 else 0.965)) * (y < 1.02))
    for k, number in enumerate(("88", "92", "96", "100", "104", "108")):
        written(coat, x + 0.59 - k * 0.236, y - 0.928, number, 0.050, 0.011, INK, soft=0.004)
    coat.add(rgb("#B3261E"), look * smooth(0.013, 0.007, np.abs(x + 0.02)) * (dial < 0))
    # The buttons between the knobs
    for k in range(4):
        far = np.maximum(np.abs(x + 0.315 - 0.21 * k) - 0.085, np.abs(y - 0.29) - 0.055)
        coat.add(rgb("#1E120A"), 0.7 * look * smooth(0.022, 0.0, far)).add(rgb("#E9DDBC"), look * smooth(0.006, -0.006, far)).add((1, 1, 1),
            0.5 * look * (far < 0) * smooth(0.015, 0.0, np.abs(y - 0.33)))
    written(coat, x, y - 0.135, "FROSTVIK 98", 0.050, 0.010, "#E2BE74", soft=0.004)
    return coat


def mixed(a, b, k):
    return a + (b - a) * k[:, None]


def knob(some):
    r = np.hypot(some.spot[:, 0], some.spot[:, 1])
    coat = Coat(some, rgb("#E4D3A6") * (0.86 + 0.14 * clouds(some.place, 0.1, 1088))[:, None])
    top = some.on("knob.top")
    coat.add(rgb("#8A6A34"), 0.8 * top * smooth(0.010, 0.004, np.abs(r - 0.062))).add(rgb("#C9A251"), top * smooth(0.058, 0.052, r))
    return coat.shade(0.5 + 0.5 * some.light)


SURFACES = {"board": lambda some: pine(some, WALNUT, 1090, fine=0.06, worn=0.4), "fronts": fronts, "cover": cover,
            "leg": lambda some: pine(some, "#4A2E1A", 1092), "walnut": lambda some: pine(some, WALNUT, 1094, fine=0.05, worn=0.7, along=2),
            "face": face, "knob": knob}
