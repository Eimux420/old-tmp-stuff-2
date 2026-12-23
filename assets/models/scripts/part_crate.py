"""The boxes MOTOR, BODY and SEATS: one crate with a lid that can open, and three pairs of labels.

The size is that of the grey box, 5 x 2.6 x 3.2 studs. The zero point is on the floor in the middle, the front is -z.
The lid turns around `LidHinge`, at its lower edge at the back.
"""

import sys

sys.dont_write_bytecode = True

import numpy as np

import coats
from shared import box
from textures import rgb, smooth, text, text_width

X, Y, Z = 2.5, 2.6, 1.6
LID = 2.36
WORDS = {"Motor": "MOTOR", "Body": "BODY", "Seats": "SEATS"}


def build():
    crate = [
        box("bottom", (-X + 0.13, 0.12, -Z + 0.13), (X - 0.13, 0.24, Z - 0.13), "boards"),
        *(box("skid", (x - 0.2, 0, -Z + 0.12), (x + 0.2, 0.12, Z - 0.12), "boards") for x in (-1.7, 1.7)),
        box("front", (-X + 0.1, 0.10, -Z + 0.08), (X - 0.1, LID, -Z + 0.2), "boards"),
        box("rear", (-X + 0.1, 0.10, Z - 0.2), (X - 0.1, LID, Z - 0.08), "boards"),
    ]
    for s in (-1, 1):
        low, high = sorted((s * (X - 0.1), s * (X - 0.22)))
        crate.append(box("end", (low, 0.10, -Z + 0.2), (high, LID, Z - 0.2), "boards"))
        # Cleats that hold the boards together, and one on each end to lift the crate by.
        for z in (-Z, Z - 0.08):
            low, high = sorted((s * X, s * (X - 0.45)))
            crate.append(box("cleat", (low, 0.02, z), (high, LID, z + 0.08), "cleat"))
        low, high = sorted((s * X, s * (X - 0.1)))
        crate.append(box("grip", (low, 1.5, -0.8), (high, 1.75, 0.8), "cleat"))
        for z in (-Z + 0.08, Z - 0.38):
            crate.append(box("post", (low, 0.02, z), (high, LID, z + 0.30), "cleat"))
    lid = [
        box("lid", (-X, LID + 0.004, -Z), (X, LID + 0.13, Z), "boards"),
        *(box("batten", (x - 0.2, LID + 0.13, -Z + 0.05), (x + 0.2, Y, Z - 0.05), "cleat") for x in (-2.1, 2.1)),
    ]
    meshes = {"Crate": crate, "Lid": lid}
    for name in WORDS:
        meshes[f"Front{name}"] = [box(f"front{name}", (-1.85, 0.62, -Z - 0.0), (1.85, 1.92, -Z + 0.09), f"word{name}")]
        meshes[f"Top{name}"] = [box(f"top{name}", (-1.7, LID + 0.10, -0.75), (1.7, LID + 0.16, 0.75), f"word{name}")]
    hinge = {"LidHinge": ((0.0, LID, Z), (0.0, 0.0, 1.0))}
    return {
        "meshes": meshes,
        "models": {f"box_{name.lower()}": ("Crate", "Lid", f"Front{name}", f"Top{name}") for name in WORDS},
        "points": {f"box_{name.lower()}": hinge for name in WORDS},
        "sizes": {"bottom": 0.35, "skid": 0.3, "rear.front": 0.4, "rear": 0.8, "front.back": 0.4, "end": 0.8, "cleat": 0.8, "post": 0.7, "grip": 0.7,
                  "lid.bottom": 0.45, "frontMotor.front": 1.3, "frontBody.front": 1.3, "frontSeats.front": 1.3, "frontMotor": 0.4, "frontBody": 0.4, "frontSeats": 0.4,
                  "topMotor.top": 1.1, "topBody.top": 1.1, "topSeats.top": 1.1, "topMotor": 0.4, "topBody": 0.4, "topSeats": 0.4},
    }


def boards(some, base="#B08A56", seed=300, wide=0.52):
    """Bare boards that lie along the crate, with nails at their ends."""
    x, y, z = some.place.T
    level = np.abs(some.normal[:, 1]) > 0.7
    side = np.abs(some.normal[:, 0]) > 0.7
    leg = some.on("leg")
    across = np.where(level, z, np.where(leg, y + 0.3 * wide, y))
    along = np.where(leg, 1, np.where(side, 2, 0))
    number = np.where(leg, 0, np.round(across / wide))
    coat = coats.grained(some, base, along, seed, 0.07)
    coat.colour *= (0.86 + 0.28 * ((number * 0.618 + 0.3 * side) % 1))[:, None]
    coat.add(rgb("#2B1C10"), 0.85 * smooth(0.030, 0.012, np.abs(across / wide - number - 0.5) * wide) * (np.abs(across / wide - number) < 0.5))
    coat.add(rgb("#2B1C10"), 0.85 * smooth(0.030, 0.012, np.abs(np.abs(across / wide - number) - 0.5) * wide))
    coat.add(rgb("#E0C08E"), 0.35 * smooth(0.03, 0.0, some.edge))
    coat.add(rgb("#4A3A2A"), 0.35 * smooth(0.55, 0.8, coats.clouds(some.place, 0.8, seed + 3)))
    return coat.shade(0.35 + 0.65 * some.light)


def cleat(some):
    along = np.where(some.on("batten") | some.on("grip"), 2, 1)
    coat = coats.grained(some, "#9A7443", along, 310, 0.06)
    x, y, z = some.place.T
    for high in (0.4, 1.2, 2.0):
        dots = np.hypot(np.where(np.abs(some.normal[:, 2]) > 0.7, np.abs(x) - 2.28, 9.0), y - high)
        coat.add(rgb("#35281E"), 0.85 * smooth(0.045, 0.028, dots))
    coat.add(rgb("#E0C08E"), 0.35 * smooth(0.03, 0.0, some.edge))
    return coat.shade(0.35 + 0.65 * some.light)


def word(name):
    def paint(some):
        """A paler board with big black letters, put on with a stencil."""
        x, y, z = some.place.T
        coat = coats.grained(some, "#CDAE7C", 0, 320, 0.07)
        top = some.normal[:, 1] > 0.7
        words = WORDS[name]
        for face, up, high in ((some.normal[:, 2] < -0.7, y - 1.27, 0.84), (top, z, 0.86)):
            wide = text_width(words) * high
            # Somebody in front of the crate looks to plus z, so the word runs to minus x.
            inside = text(-x + wide / 2, up + high / 2, words, high, 0.17)
            worn = coats.clouds(some.place, 0.12, 322)
            coat.add(rgb("#1D1916"), 0.92 * face * smooth(-0.012, 0.012, inside) * (1 - 0.6 * smooth(0.62, 0.8, worn)))
        coat.add(rgb("#5B4326"), 0.4 * smooth(0.04, 0.0, some.edge))
        return coat.shade(0.4 + 0.6 * some.light)
    return paint


SURFACES = {"boards": boards, "cleat": cleat, **{f"word{name}": word(name) for name in WORDS}}
