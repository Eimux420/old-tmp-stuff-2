"""headgasket: the thin sheet between the block and the cylinder head, with a hole over each cylinder."""

import sys

sys.dont_write_bytecode = True

import engine_shape as e
from carve import Carved
from coats import grey_coat
from shared import box, post

HALF, LONG, HOLE = 0.32, 0.785, e.BORE + 0.008


def build():
    low = e.DECK + e.CLOSE
    sheet = Carved(box("sheet", (-HALF, low, -LONG), (HALF, low + e.THIN, LONG), "sheet"))
    sheet.cut(*(post("hole", (0, 0.4, z), (0, 1, 0), HOLE, 0.5, 10, "ring") for z in e.CYLINDERS))
    return {"meshes": {"Gasket": e.home("gasket", [sheet.faces(mirror=False)])}, "sizes": {"ring": 0.3}, "bolts": []}


GREYS = {"sheet": "#7C6A55", "ring": "#B4B9BE"}
SURFACES = {name: grey_coat(code) for name, code in GREYS.items()}
