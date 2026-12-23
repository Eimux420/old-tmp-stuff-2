"""oilpan: the tin pan under the engine, deep at the back, with its drain plug on the right."""

import sys

sys.dont_write_bytecode = True

import engine_shape as e
from carve import Carved
from coats import grey_coat
from shared import box, post, prism

TOP, RIM = e.BASE - e.CLOSE, e.BASE - 0.035
SHALLOW, LOW, HALF = -0.27, -0.58, 0.295
# The deep end from the side, as (z, y). In the car, the steering rack lies in front of it.
DEEP = ((0.03, SHALLOW + 0.03), (0.75, SHALLOW + 0.03), (0.72, LOW), (0.22, LOW))
BOLTS = tuple((s * 0.36, z) for s in (-1, 1) for z in (-0.62, 0.0, 0.62))
PLUG = (-0.47, 0.47)


def build():
    pan = Carved(box("pan", (-HALF, SHALLOW, -0.75), (HALF, TOP - 0.01, 0.75), "tin", bottom=(0.03, 0.04)))
    pan.join(prism("deep", [(-HALF + 0.03, y, z) for z, y in DEEP], (2 * HALF - 0.06, 0, 0), "tin"),
             box("rim", (-e.LOW_HALF, RIM, -0.785), (e.LOW_HALF, TOP, 0.785), "tin"))
    pan.cut(box("hollow", (-0.268, SHALLOW + 0.03, -0.72), (0.268, 0.2, 0.72), "hollow", bottom=(0.03, 0.04)),
            prism("hollow", [(-0.235, y, z) for z, y in ((0.10, SHALLOW + 0.06), (0.66, SHALLOW + 0.06), (0.64, LOW + 0.03), (0.25, LOW + 0.03))],
                  (0.47, 0, 0), "hollow"))
    down, x = (0, -1, 0), HALF - 0.03
    y, z = PLUG
    made = [pan.faces(mirror=False), *(post("nut", (a, RIM + 0.005, b), down, 0.036, 0.040, 6, "nut") for a, b in BOLTS),
            post("washer", (x - 0.01, y, z), (1, 0, 0), 0.082, 0.026, 8, "brass"),
            post("plug", (x + 0.008, y, z), (1, 0, 0), 0.062, 0.067, 6, "nut")]
    return {
        "meshes": {"Pan": e.home("oilpan", made)},
        "sizes": {"nut.foot": 0.2, "washer.foot": 0.2, "plug.foot": 0.2, "hollow": 0.45},
        "bolts": [*(e.spot("oilpan", a, RIM - 0.035, b) for a, b in BOLTS), e.spot("oilpan", x + 0.075, y, z)],
    }


GREYS = {"tin": "#6E7379", "hollow": "#A7ABB0", "nut": "#C9A24A", "brass": "#B98F45"}
SURFACES = {name: grey_coat(code) for name, code in GREYS.items()}
