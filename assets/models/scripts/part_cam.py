"""cam_stock: the camshaft with its chain, the tin cover in front of them, and the pulley of the crankshaft.

`Camshaft` is a mesh of its own, so the game can hide it once the part is on the engine.
"""

import sys

sys.dont_write_bytecode = True

import math

import engine_shape as e
from carve import Carved
from coats import grey_coat
from shared import lathe, loft, post, prism

BACK, FACE = e.FRONT - e.CLOSE, -0.95
# The cover goes around the crankshaft and the camshaft, this far from the middle of each.
LOW, HIGH = 0.27, 0.17
# The three bolts of the cover.
BOLTS = ((0.195, -0.125), (-0.205, -0.105), (e.CAM[0] - 0.01, e.CAM[1] + 0.105))


def around(less, z):
    """The line around both shafts, `less` further in."""
    (x, y), turn = e.CAM, math.atan2(e.CAM[1], e.CAM[0])
    # Where the straight sides touch both circles.
    lean = math.asin((LOW - HIGH) / math.hypot(x, y))
    a, b = turn - math.pi / 2 + lean, turn + math.pi / 2 - lean
    points = [(math.cos(t) * (LOW - less), math.sin(t) * (LOW - less)) for t in (b + (a + math.tau - b) * n / 6 for n in range(7))]
    points += [(x + math.cos(t) * (HIGH - less), y + math.sin(t) * (HIGH - less)) for t in (a + (b - a) * n / 4 for n in range(5))]
    return [(px, py, z) for px, py in points]


def lobe(z, turn):
    """An egg on the shaft that lifts a valve."""
    points = [(math.cos(turn + a) * r, math.sin(turn + a) * r) for a, r in ((0, 0.073), (1.9, 0.062), (math.pi, 0.062), (-1.9, 0.062))]
    return prism("lobe", [(e.CAM[0] + x, e.CAM[1] + y, z - 0.024) for x, y in points], (0, 0, 0.048), "shaft")


def build():
    cover = Carved(loft("cover", [around(0.0, BACK), around(0.0, FACE + 0.03), around(0.03, FACE)], "tin"))
    cover.cut(prism("hollow", around(0.045, BACK + 0.1), (0, 0, FACE + 0.045 - BACK - 0.1), "hollow"))
    pulley = lathe("pulley", ((-0.012, 0.075), (-0.012, 0.162), (-0.060, 0.120), (-0.108, 0.162), (-0.108, 0.10)), 12,
                   (("back", "disc", "pulley"), ("groove", "strip", "pulley"), ("groove", "strip", "pulley"), ("face", "disc", "pulley")),
                   at=(0, 0, FACE), axis=(0, 0, 1), caps=(("foot", "pulley"), ("top", "pulley")))
    big = post("nut", (0, 0, FACE - 0.10), (0, 0, -1), 0.058, 0.055, 6, "nut")
    small = [post("bolt", (x, y, FACE + 0.005), (0, 0, -1), 0.036, 0.040, 6, "nut") for x, y in BOLTS]
    chain = prism("chain", around(0.075, BACK - 0.012), (0, 0, -0.042), "chain")
    shaft = [post("shaft", (*e.CAM, BACK - 0.03), (0, 0, 1), 0.027, 1.38, 6, "shaft")]
    shaft += [lobe(z + s * 0.065, 1.3 + n * math.pi / 2 + s * 0.9) for n, z in enumerate(e.CYLINDERS) for s in (-1, 1)]
    made = {"Cover": [cover.faces(mirror=False), pulley, big, *small], "Camshaft": [chain, *shaft]}
    return {
        "meshes": {name: e.home("cam", shapes) for name, shapes in made.items()},
        "soft": {"shaft"},
        "sizes": {"nut.foot": 0.2, "bolt.foot": 0.2, "hollow": 0.4, "pulley.back": 0.4, "pulley.foot": 0.2, "chain.front": 1.2, "chain.back": 0.2},
        "bolts": [*(e.spot("cam", x, y, FACE - 0.035) for x, y in BOLTS), e.spot("cam", 0, 0, FACE - 0.155)],
    }


GREYS = {"tin": "#8E9398", "hollow": "#5A5E63", "pulley": "#4A4E53", "nut": "#C9A24A", "chain": "#6B6F74", "shaft": "#A7ABB0"}
SURFACES = {name: grey_coat(code) for name, code in GREYS.items()}
