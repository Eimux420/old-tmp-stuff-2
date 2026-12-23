"""The small things of the village on a sheet of their own: a mailbox, its six numbers, and the board JOBS with its notes.

All of them stand in their zero point and look to -z, and are as big as the grey ones of `_Village.luau`. A number lies on the
front of the mailbox, and has the zero point of the mailbox.
"""

import sys

sys.dont_write_bytecode = True

import numpy as np

import coats
from mathutils import Matrix
from shared import box, moved, prism
from textures import LETTERS, rgb, smooth, text, text_width

# The shared alphabet had no J yet.
LETTERS.setdefault("J", (0.50, ".5,1 .5,.18 .34,0 .16,0 0,.18"))

NUMBERS = range(1, 7)
# The middle of a note on the board, and how far it is turned, as in `buildJobBoard`
NOTES = [(n % 4 * 2.3 - 3.45, 5.9 - 2.2 * (n // 4), 0.08 * (n % 3 - 1)) for n in range(8)]
PINS = ("#B03A2E", "#2F5C86", "#C9962F", "#3F6B45")


def mailbox():
    x, z = 0.9, 1.3
    side = [(-x, 3.4), (x, 3.4), (x, 4.65), (0.62, 4.92), (0, 5.0), (-0.62, 4.92), (-x, 4.65)]
    return [
        box("post", (-0.25, -0.6, -0.25), (0.25, 3.3, 0.25), "wood"), box("shelf", (-0.6, 3.28, -1.0), (0.6, 3.4, 1.0), "wood"),
        prism("case", [(a, b, -z) for a, b in side], (0, 0, 2 * z), "red"),
        # The lid at the front, with a lip, a slot and a lock
        prism("lid", [(a * 1.04, 3.42 + (b - 3.4) * 1.01, -z - 0.10) for a, b in side], (0, 0, 0.085), "red"),
        box("slot", (-0.62, 4.62, -z - 0.17), (0.62, 4.78, -z - 0.09), "dull"),
        box("lock", (-0.14, 3.50, -z - 0.17), (0.14, 3.62, -z - 0.09), "dull"),
    ]


def number(n):
    return [box(f"plate{n}", (-0.52, 3.66, -1.46), (0.52, 4.58, -1.41), f"plate{n}")]


def board():
    # Twins are made once and moved, so that they share their piece of the sheet.
    leg = box("leg", (-0.35, -0.6, -0.05), (0.35, 9.0, 0.65), "wood")
    shapes = [moved(leg, Matrix.Translation((s * 5, 0, 0))) for s in (-1, 1)]
    shapes += [box("cork", (-4.75, 2.7, -0.18), (4.75, 7.3, 0.14), "cork", back="wood", left="wood", right="wood", top_side="wood", bottom_side="wood")]
    rail, stile = box("rail", (-5.0, -0.2, -0.28), (5.0, 0.2, 0.22), "trim"), box("stile", (-0.2, 2.8, -0.27), (0.2, 7.2, 0.21), "trim")
    shapes += [moved(rail, Matrix.Translation((0, y, 0))) for y in (2.6, 7.4)] + [moved(stile, Matrix.Translation((x, 0, 0))) for x in (-4.8, 4.8)]
    shapes.append(box("jobs", (-5.0, 7.6, -0.25), (5.0, 9.6, 0.0), "jobs", back="wood"))
    shapes.append(prism("roof", [(-5.7, 9.75, -1.1), (-5.7, 10.35, 0.3), (-5.7, 9.75, 1.7), (-5.7, 9.58, 1.7), (-5.7, 10.12, 0.3), (-5.7, 9.58, -1.1)], (11.4, 0, 0), "wood"))
    return shapes


def notes():
    shapes = []
    for n, (x, y, turn) in enumerate(NOTES):
        # Its lower edge stands out a little. Two notes each share one text.
        q = [(-0.75, -0.9, -0.27), (0.75, -0.9, -0.27), (0.75, 0.9, -0.215), (-0.75, 0.9, -0.215)]
        shapes.append(moved(prism(f"note{n % 4}", q, (0, 0, 0.012), f"note{n % 4}"), Matrix.Translation((x, y, 0)) @ Matrix.Rotation(turn, 4, "Z")))
    return shapes


def build():
    meshes = {"Mailbox": mailbox(), **{f"Number{n}": number(n) for n in NUMBERS}, "JobBoard": board(), "Notes": notes()}
    models = {"mailbox": ("Mailbox",), **{f"mailbox_number_{n}": (f"Number{n}",) for n in NUMBERS}, "job_board": ("JobBoard", "Notes")}
    small = {f"plate{n}.{side}": 0.2 for n in NUMBERS for side in ("left", "right", "top", "bottom", "back")}
    small |= {f"note{k}.{side}": 0.1 for k in range(4) for side in ("back", "side")}
    sizes = {**small, "plate": 2.0, "note": 1.5, "leg": 0.5, "roof": 0.45, "cork.front": 0.6, "cork": 0.3, "rail": 0.6, "stile": 0.6, "jobs.front": 1.1, "jobs": 0.4, "post": 0.8, "shelf": 0.6, "case.back": 0.5, "case.front": 0.3, "case": 1.0, "lid.back": 0.2}
    return {"meshes": meshes, "models": models, "sizes": sizes, "points": {"mailbox": {"Number": ((0.0, 4.12, -1.46), (0.0, 0.0, -1.0))}}}


def red(some):
    """Red paint of the post, faded on top and rusty along its edges."""
    coat = coats.enamel(some, "#A93228", 730, 0.75)
    coat.add(rgb("#E9B7A6"), 0.22 * smooth(0.4, 0.9, some.normal[:, 1]))
    return coat


def plate(n):
    def paint(some):
        coat = coats.enamel(some, "#EFE9DA", 740 + n, 0.35)
        x, y = some.spot.T
        front = np.abs(some.normal[:, 2]) > 0.7
        middle, high = 4.12, 0.62
        inside = text(x + text_width(str(n)) * high / 2, -y - middle + high / 2, str(n), high, 0.13)
        coat.add(rgb("#23303A"), 0.95 * front * smooth(-0.012, 0.012, inside))
        line = np.maximum(np.abs(x) - 0.52, np.abs(y + middle) - 0.46)
        return coat.add(rgb("#23303A"), 0.9 * front * smooth(0.02, 0.01, np.abs(line + 0.07)))
    return paint


def wood(some):
    span = np.where(some.place[:, 1] > 9.5, 0, 1)
    coat = coats.grained(some, "#84654A", span, 750, 0.12)
    coat.add(rgb("#A79D90"), 0.35 * smooth(0.4, 0.8, coats.clouds(some.place, 0.9, 752)))
    return coat.shade(0.4 + 0.6 * some.light)


def trim(some):
    coat = coats.grained(some, "#DAD3C4", np.where(np.abs(some.place[:, 0]) < 0.21, 1, 0), 755, 0.1)
    coat.add(rgb("#8B7C6C"), 0.7 * smooth(0.62, 0.78, coats.clouds(some.place, 0.35, 757)))
    return coat.shade(0.4 + 0.6 * some.light)


def cork(some):
    x, y = some.spot.T
    coat = coats.grained(some, "#B58A58", 0, 760, 0.03)
    coat.add(rgb("#6E4B2B"), 0.55 * smooth(0.60, 0.72, coats.clouds(some.place, 0.10, 762)))
    coat.add(rgb("#D8B382"), 0.35 * smooth(0.60, 0.75, coats.clouds(some.place, 0.13, 764)))
    return coat.shade(0.35 + 0.65 * some.light)


def jobs(some):
    coat = coats.enamel(some, "#2F4F63", 770, 0.2)
    x, y = some.spot.T
    front, middle, high = np.abs(some.normal[:, 2]) > 0.7, 8.6, 1.15
    inside = text(x + text_width("JOBS") * high / 2, -y - middle + high / 2, "JOBS", high, 0.24)
    worn = coats.clouds(some.place, 0.3, 771)
    coat.add(rgb("#F0E7D0"), 0.96 * front * smooth(-0.02, 0.02, inside))
    line = np.maximum(np.abs(x) - 5.0, np.abs(y + middle) - 1.0)
    coat.add(rgb("#F0E7D0"), 0.9 * front * smooth(0.05, 0.03, np.abs(line + 0.17)))
    coat.add(rgb("#8E7C66"), 0.7 * smooth(0.68, 0.78, worn))
    return coat


def note(k):
    """Paper with lines of handwriting that nobody can read, and a pin."""
    def paint(some):
        coat = coats.enamel(some, ("#F1EAD2", "#EDEBE2", "#F0DFA8", "#E6E9E4")[k], 780 + k, 0.0)
        x, y = some.spot.T
        front = np.abs(some.normal[:, 2]) > 0.7
        ink = rgb(("#2B3550", "#3A3330", "#2B3550", "#5A2A26")[k])
        for row in range(7):
            at = -0.34 + row * 0.165
            wave = 0.028 * np.sin(x * (31 + 5 * k) + row * 2.1) + 0.016 * np.sin(x * 67 + row)
            gap = np.sin(x * (9 + row % 3) + row * 1.7 + k) > -0.75
            long = 0.55 - 0.13 * ((row * 3 + k) % 4)
            coat.add(ink, 0.8 * front * gap * smooth(0.030, 0.014, np.abs(y - at - wave)) * (x > -0.58) * (x < long))
        coat.add(ink, 0.9 * front * smooth(0.045, 0.03, np.abs(y + 0.58)) * (np.abs(x) < 0.34))
        coat.add(rgb(PINS[k]), front * smooth(0.075, 0.055, np.hypot(x, y + 0.77)))
        return coat
    return paint


SURFACES = {
    "red": red, "dull": lambda some: coats.metal(some, "#7A766E", 745, 0.5), "wood": wood, "trim": trim, "cork": cork, "jobs": jobs,
    **{f"plate{n}": plate(n) for n in NUMBERS}, **{f"note{k}": note(k) for k in range(4)},
}
