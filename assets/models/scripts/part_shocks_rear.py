"""Both rear shock absorbers. `Upper` stays on the body and `Lower` goes up and down with the axle."""

import sys

sys.dont_write_bytecode = True

from mathutils import Vector

import coats
from fitting import at_home, nut
from shared import box, post

X = 1.05
LOW, HIGH = Vector((X, 1.03, 4.545)), Vector((X, 1.66, 4.76))


def build():
    upper, lower, nuts, under = [], [], [], []
    way = (HIGH - LOW).normalized()
    for s in (-1, 1):
        low, high = Vector((s * LOW.x, LOW.y, LOW.z)), Vector((s * HIGH.x, HIGH.y, HIGH.z))
        upper += [box("plate", (s * X - 0.09, 1.678, 4.66), (s * X + 0.09, 1.710, 4.97), "steel"), post("eye", high + Vector((-0.06, 0, 0)), (1, 0, 0), 0.055, 0.12, 8, "rubber"),
                  post("sleeve", low + way * 0.27, way, 0.088, 0.36, 10, "sleeve")]
        lower += [box("bracket", (s * X - 0.075, 0.94, 4.394), (s * X + 0.075, 1.12, 4.425), "steel"), post("pin", (s * X, LOW.y, 4.42), (0, 0, 1), 0.030, 0.165, 6, "nut"),
                  post("eye", low + Vector((0, 0, -0.055)), (0, 0, 1), 0.066, 0.11, 8, "rubber"), post("body", low + way * 0.05, way, 0.060, 0.33, 10, "body")]
        nuts.append(nut((s * X, 1.678, 4.900), (0, -1, 0), 0.040, 0.04))
        under.append(nut((s * X, LOW.y, 4.605), (0, 0, 1), 0.044, 0.045))
    return at_home("shocks_r", {"Upper": upper, "Lower": lower}, {"Upper": nuts, "Lower": under}, {"plate.top": 0.1, "bracket.front": 0.1, "sleeve": 0.8})


SURFACES = {"sleeve": lambda some: coats.enamel(some, "#C9962B", 820, 0.6), "body": lambda some: coats.enamel(some, "#2E3135", 821, 0.8), "rubber": lambda some: coats.soft_rubber(some, "#232426", 822)}
