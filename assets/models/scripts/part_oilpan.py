"""oilpan: the tin pan under the engine, deep at the back, with its drain plug on the right."""

import sys

sys.dont_write_bytecode = True

import engine_shape as e
from carve import Carved
from paint_engine import PAN
from shared import box, post, prism

TOP, RIM = e.BASE - e.CLOSE, e.BASE - 0.035
SHALLOW, LOW, HALF = -0.27, -0.58, 0.295
# The pan from the side, as (z, y), and the hollow in it. In the car, the steering rack lies in front of the deep end.
SIDE = ((-0.75, TOP - 0.01), (0.75, TOP - 0.01), (0.72, LOW), (0.22, LOW), (0.03, SHALLOW), (-0.71, SHALLOW))
HOLLOW = ((-0.72, 0.2), (0.72, 0.2), (0.69, LOW + 0.03), (0.235, LOW + 0.03), (0.045, SHALLOW + 0.03), (-0.68, SHALLOW + 0.03))
BOLTS = tuple((s * 0.36, z) for s in (-1, 1) for z in (-0.62, 0.0, 0.62))
PLUG = (-0.47, 0.47)


def build():
    pan = Carved(prism("pan", [(-HALF, y, z) for z, y in SIDE], (2 * HALF, 0, 0), "tin"))
    pan.join(box("rim", (-e.LOW_HALF, RIM, -0.785), (e.LOW_HALF, TOP, 0.785), "tin"))
    pan.cut(prism("hollow", [(-0.268, y, z) for z, y in HOLLOW], (0.536, 0, 0), "hollow"))
    down, x = (0, -1, 0), HALF
    y, z = PLUG
    made = [pan.faces(mirror=False), *(post("nut", (a, RIM + 0.005, b), down, 0.036, 0.040, 6, "nut") for a, b in BOLTS),
            post("washer", (x - 0.01, y, z), (1, 0, 0), 0.082, 0.026, 8, "brass"),
            post("plug", (x + 0.008, y, z), (1, 0, 0), 0.062, 0.067, 6, "nut")]
    return {
        "meshes": {"Pan": e.home("oilpan", made)},
        "sizes": {"nut.foot": 0.2, "washer.foot": 0.2, "plug.foot": 0.2, "hollow": 0.45},
        "bolts": [*(e.spot("oilpan", a, RIM - 0.035, b) for a, b in BOLTS), e.spot("oilpan", x + 0.075, y, z)],
    }


# How each surface looks is in paint_engine.py.
SURFACES = PAN
