"""head_1300: the cylinder head with its valves, and the rocker shaft on top that pushes them down."""

import sys

sys.dont_write_bytecode = True

import engine_shape as e
from coats import grey_coat
from shared import box, post, prism

HALF, LONG, HIGH = 0.33, 0.79, 0.40
# The eight big bolts: across and along.
BOLTS = tuple((s * 0.252, z) for s in (-1, 1) for z in (-0.69, -0.23, 0.23, 0.69))
# The rocker shaft: across and up. The valves are on the right of it, and the rods from the camshaft on the left.
SHAFT, VALVE = (-0.02, 0.535), 0.105


def rocker(z):
    """A small lever: the rod lifts its left end, and its right end pushes the valve down."""
    x, y = SHAFT
    return prism("rocker", [(x - 0.135, y - 0.03, z - 0.022), (x + 0.005, y - 0.045, z - 0.022), (VALVE + 0.035, y - 0.035, z - 0.022),
                            (VALVE + 0.02, y + 0.005, z - 0.022), (x, y + 0.05, z - 0.022), (x - 0.135, y + 0.015, z - 0.022)],
                 (0, 0, 0.044), "rocker")


def build():
    up = (0, 1, 0)
    x, y = SHAFT
    places = [z + s * 0.07 for z in e.CYLINDERS for s in (-1, 1)]
    made = [
        box("head", (-HALF, 0.0, -LONG), (HALF, HIGH, LONG), "cast", left="exhaust", right="intake", bottom_side="chambers", top_side="deck"),
        post("shaft", (x, y, -0.68), (0, 0, 1), 0.028, 1.36, 6, "steel"),
        *(box("stand", (x - 0.045, HIGH - 0.01, z - 0.035), (x + 0.045, y + 0.045, z + 0.035), "cast", top=(0.012, 0.0)) for z in e.CAPS),
        *map(rocker, places),
        *(post("spring", (VALVE, HIGH - 0.005, z), up, 0.044, y - 0.035 - HIGH, 6, "spring", top="steel") for z in places),
        *(post("nut", (a, HIGH - 0.005, b), up, 0.064, 0.070, 6, "nut") for a, b in BOLTS),
    ]
    return {
        # Its zero point is the middle of its lower face.
        "meshes": {"Head": made},
        "soft": {"spring"},
        "sizes": {"nut.foot": 0.15, "spring.foot": 0.15, "shaft.foot": 0.2, "shaft.top": 0.2, "stand.bottom": 0.15, "head.bottom": 0.7},
        "bolts": [(a, HIGH + 0.065, b) for a, b in BOLTS],
    }


GREYS = {"cast": "#A7ABB0", "exhaust": "#A7ABB0", "intake": "#A7ABB0", "chambers": "#8E9398", "deck": "#A7ABB0", "steel": "#7C8187",
         "rocker": "#5E6368", "spring": "#8E9398", "nut": "#C9A24A"}
SURFACES = {name: grey_coat(code) for name, code in GREYS.items()}
