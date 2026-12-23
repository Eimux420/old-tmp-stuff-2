"""The front anti-roll bar: a bent bar under both frame rails, in two rubber blocks."""

import sys

sys.dont_write_bytecode = True

import coats
from fitting import at_home, nut, pipe
from shared import box

RAIL, Z = 0.614, -5.33


def build():
    right = ((1.46, 0.555, Z), (1.53, 0.565, Z + 0.06), (1.54, 0.60, Z + 0.30))
    shapes = [pipe("bar", (*((-x, y, z) for x, y, z in right[::-1]), *right), 0.038, 8, "bar")]
    nuts = []
    for s in (-1, 1):
        x = s * 1.23
        shapes += [box("rubber", (x - 0.090, 0.500, Z - 0.055), (x + 0.090, RAIL - 0.002, Z + 0.055), "rubber"), box("strap", (x - 0.056, 0.484, Z - 0.092), (x + 0.056, 0.510, Z + 0.092), "steel"),
                   *(box("leg", (x - 0.036, 0.502, min(Z + a * 0.056, Z + a * 0.072)), (x + 0.036, RAIL - 0.030, max(Z + a * 0.056, Z + a * 0.072)), "steel") for a in (-1, 1)),
                   box("plate", (x - 0.076, RAIL - 0.036, Z - 0.165), (x + 0.076, RAIL - 0.001, Z - 0.037), "steel"), box("plate", (x - 0.076, RAIL - 0.036, Z + 0.037), (x + 0.076, RAIL - 0.001, Z + 0.165), "steel")]
        nuts += [nut((x, RAIL - 0.036, Z + a * 0.118), (0, -1, 0), 0.036, 0.03) for a in (-1, 1)]
    return at_home("arb", {"Bar": shapes}, nuts, {"bar": 0.8, "plate.top": 0.1})


SURFACES = {"bar": lambda some: coats.enamel(some, "#B23A2A", 995, 0.35), "rubber": lambda some: coats.soft_rubber(some, "#232426", 996)}
