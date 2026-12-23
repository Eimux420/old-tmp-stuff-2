"""engine_stand: the frame on small wheels in Halvor's barn, in which the engine is built.

It holds the engine only by its two feet and by the lower edge of its rear plate. So the front, the back and the
whole underside stay free for every part that goes on.
"""

import sys

sys.dont_write_bytecode = True

import engine_shape as e
from coats import grey_coat
from shared import box, mirrored, post, prism

_, UP, _ = e.ON_STAND
WHEEL, LOW, HIGH = 0.13, 0.22, 0.35
REAR = 0.835


def build():
    x, z, top = e.FOOT, e.FOOT_Z, UP + e.FOOT_LOW - e.CLOSE
    hold = UP + e.BASE + 0.02 - e.CLOSE
    right = [
        box("runner", (x - 0.075, LOW, -0.98), (x + 0.075, HIGH, 1.10), "paint_"),
        box("post", (x - 0.05, HIGH - 0.01, z - 0.05), (x + 0.05, top - 0.03, z + 0.05), "paint_"),
        box("seat", (x - 0.12, top - 0.04, z - 0.12), (x + 0.12, top, z + 0.12), "plate"),
        box("rear", (0.555, HIGH - 0.03, REAR - 0.045), (0.645, hold + 0.02, REAR + 0.045), "paint_"),
        # The tongue on which the engine's rear plate stands. The plate is only 0.07 thick.
        box("tongue", (0.38, hold - 0.075, 0.812), (0.60, hold, 0.862), "plate"),
        prism("brace", [(x - 0.03, 1.35, z + 0.04), (x - 0.03, 1.22, z + 0.04), (x - 0.03, HIGH - 0.01, z + 0.86), (x - 0.03, HIGH - 0.01, z + 0.96)],
              (0.06, 0, 0), "paint_"),
        *(post("wheel", (x - 0.035, WHEEL, at), (1, 0, 0), WHEEL, 0.07, 8, "rubber", top="hub") for at in (-0.84, 0.96)),
        *(box("fork", (x - 0.055, WHEEL - 0.03, at - 0.045), (x + 0.055, LOW + 0.01, at + 0.045), "plate") for at in (-0.84, 0.96)),
    ]
    return {
        "meshes": {"Stand": [
            *right, *map(mirrored, right),
            *(box("beam", (-x, LOW + 0.02, at - 0.05), (x, HIGH - 0.02, at + 0.05), "paint_") for at in (z, REAR)),
            box("tray", (-0.60, HIGH - 0.03, -0.46), (0.60, HIGH + 0.05, 0.84), "tray", bottom=(0.06, 0.06)),
        ]},
        "sizes": {"beam": 0.6, "runner.bottom": 0.3, "tray.bottom": 0.2, "post.top": 0.1, "post.bottom": 0.1, "rear.bottom": 0.1,
                  "seat.bottom": 0.3, "fork": 0.5, "wheel.foot": 0.5},
        "bolts": [],
        # The engine's zero point goes here.
        "points": {"Engine": (e.ON_STAND, (0, 0, -1))},
    }


GREYS = {"paint_": "#5F7466", "plate": "#6E7379", "rubber": "#2C2E31", "hub": "#8E9398", "tray": "#8E9398"}
SURFACES = {name: grey_coat(code) for name, code in GREYS.items()}
