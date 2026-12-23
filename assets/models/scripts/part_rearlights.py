"""The two rear lights in their recesses: amber outside, red in the middle, white inside.

Every colour is a mesh of its own, and the amber ones are apart, so that the game can light them. The points look back.
"""

import sys

sys.dont_write_bytecode = True

import coats
from fitting import at_home, nut
from part_headlights import paint_glass
from shared import box

BACK = 7.302


def build():
    shapes, red, white, amber, nuts, points = [], [], [], {}, [], {}
    for name, s in (("Left", -1), ("Right", 1)):
        def lamp(label, near, far, out=7.425):
            low, high = sorted((s * near, s * far))
            piece = box(label, (low, 2.00, 7.352), (high, 2.40, out), label)
            # Its edges lean in a little, so that the light catches them.
            for face in piece:
                for p in face.points:
                    if p.z > 7.40:
                        p.x += 0.018 * (1 if p.x < (low + high) / 2 else -1)
                        p.y += 0.018 * (1 if p.y < 2.2 else -1)
            return piece

        low, high = sorted((s * 1.475, s * 2.385))
        shapes.append(box("case", (low, 1.965, BACK), (high, 2.535, 7.362), "case"))
        amber[f"Amber{name}"] = [lamp("amber", 2.09, 2.36)]
        red.append(lamp("red", 1.71, 2.07))
        white.append(lamp("white", 1.50, 1.69))
        nuts += [nut((s * x, 2.468, 7.362), (0, 0, 1), 0.032, 0.025) for x in (1.60, 2.26)]
        points[name] = ((s * 1.89, 2.2, 7.43), (0.0, 0.0, 1.0))
    return at_home("rearlights", {"Lamps": shapes, "Red": red, "White": white, **amber}, nuts,
                   {"case.back": 0.3, "case.front": 0.1, "case": 0.7, **{f"{n}.{side}": 0.15 for n in ("amber", "red", "white") for side in ("front",)}}, points)


SURFACES = {
    "case": lambda some: coats.metal(some, "#A9ADB1", 720, rust=0.3), "red": paint_glass("#B3201C", 721), "amber": paint_glass("#E08A1E", 722),
    "white": paint_glass("#E6E8E6", 723),
}
