"""oilpump: the pump under two caps of the crankshaft, with the sieve that hangs down into the oil pan."""

import sys

sys.dont_write_bytecode = True

import engine_shape as e
from coats import grey_coat
from shared import post, prism

TOP, LOW = e.CAP_LOW - e.CLOSE, e.CAP_LOW - 0.042
PLATE = ((-0.075, -0.055), (0.075, -0.055), (0.155, 0.29), (0.155, 0.43), (0.10, 0.60), (-0.10, 0.60), (-0.155, 0.43), (-0.155, 0.29))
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
        "sizes": {"nut.foot": 0.2, "pump.foot": 0.2, "tube.foot": 0.2, "tube.top": 0.2, "sieve.foot": 0.3},
        "bolts": [e.spot("oilpump", x, LOW - 0.04, z) for x, z in BOLTS],
    }


GREYS = {"cast": "#A7ABB0", "steel": "#74797E", "sieve": "#4A4E53", "nut": "#C9A24A"}
SURFACES = {name: grey_coat(code) for name, code in GREYS.items()}
