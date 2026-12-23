"""oilpump: the pump under two caps of the crankshaft, with the sieve that hangs down into the oil pan."""

import sys

sys.dont_write_bytecode = True

import engine_shape as e
from paint_engine import PUMP
from shared import post, prism

TOP, LOW = e.CAP_LOW - e.CLOSE, e.CAP_LOW - 0.042
# Half of the plate: a narrow arm to the first bolt, and a round end over the pump.
HALF = ((0.035, -0.065), (0.066, -0.030), (0.066, 0.23), (0.140, 0.29), (0.166, 0.40), (0.140, 0.53), (0.055, 0.60))
PLATE = (*HALF, *((-x, z) for x, z in reversed(HALF)))
BOLTS = ((0.0, 0.0), (-0.095, 0.35), (0.095, 0.35))
MIDDLE = 0.49


def build():
    down = (0, -1, 0)
    made = [
        prism("plate", [(x, TOP, z) for x, z in PLATE], (0, LOW - TOP, 0), "cast"),
        post("pump", (0, LOW + 0.005, MIDDLE), down, 0.105, 0.175, 8, "cast", end=0.092),
        post("tube", (0, LOW - 0.165, MIDDLE), down, 0.034, 0.10, 6, "steel"),
        post("sieve", (0, LOW - 0.255, MIDDLE), down, 0.055, 0.06, 8, "steel", end=0.125, top="sieve"),
        *(post("nut", (x, LOW + 0.005, z), down, 0.045, 0.045, 6, "nut") for x, z in BOLTS),
    ]
    return {
        "meshes": {"Pump": e.home("oilpump", made)},
        "soft": {"steel"},
        "sizes": {"nut.foot": 0.2, "pump.foot": 0.2, "tube.foot": 0.2, "tube.top": 0.2, "sieve.foot": 0.3, "sieve.top": 1.4},
        "bolts": [e.spot("oilpump", x, LOW - 0.04, z) for x, z in BOLTS],
    }


# How each surface looks is in paint_engine.py.
SURFACES = PUMP
