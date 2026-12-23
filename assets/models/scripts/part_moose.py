"""The moose. It stands in its zero point, looks to -z, and is 7.3 studs high at the shoulder, like a real one.

Its body, its head, its antlers and the eight halves of its legs are meshes of their own. The named points say around what
the game turns each of them. Old Gunnar's left antler is crooked. Lilla is the same model without the antlers.
"""

import sys

sys.dont_write_bytecode = True

import math

import numpy as np
from mathutils import Matrix, Vector

import coats
from shared import box, loft, mirrored, moved, prism
from textures import rgb, smooth

NECK = (0.0, 7.0, -3.3)
LEGS = {"Front": (0.72, 5.0, -2.0, 2.55), "Back": (0.72, 5.1, 2.9, 2.75)}


def oval(y, z, wide, high, tilt=0.0, n=8, flat=0.0):
    """A ring of corners around a place on the spine. `tilt` leans it forward, in degrees."""
    ring = []
    for k in range(n):
        a = math.tau * (k + 0.5) / n
        up = math.cos(a) * high
        ring.append(Vector((math.sin(a) * wide * (1 - flat * (up > 0)), y + up * math.cos(math.radians(tilt)), z - up * math.sin(math.radians(tilt)))))
    return ring


def body():
    trunk = loft("trunk", [oval(5.9, 4.35, 0.42, 0.55), oval(5.75, 3.9, 0.98, 1.10), oval(5.65, 2.6, 1.22, 1.42), oval(5.55, 0.6, 1.30, 1.45),
                           oval(5.85, -1.4, 1.28, 1.62, flat=0.25), oval(6.25, -2.7, 0.98, 1.45, 10, flat=0.2), oval(6.75, -3.6, 0.66, 1.00, 25)], "coat")
    tail = box("tail", (-0.14, 5.5, 4.3), (0.14, 6.2, 4.65), "coat", top=(0.02, 0.1))
    # Muscles where the legs begin
    hips = []
    for front, (x, y, z, _) in LEGS.items():
        size = 0.95 if front == "Back" else 0.82
        ring = lambda yy, k: [Vector((x + 0.50 * k * math.sin(a), yy, z + size * k * math.cos(a) - (0.1 if front == "Front" else 0))) for a in (math.tau * n / 7 for n in range(7))]
        hips.append(loft(f"hip{front}", [ring(6.3, 0.45), ring(5.6, 1.0), ring(4.5, 0.82), ring(4.15, 0.45)], "coat"))
    return [trunk, tail, *hips, *(mirrored(h) for h in hips)]


def head():
    skull = loft("skull", [oval(6.95, -3.15, 0.56, 0.88, 30), oval(7.55, -4.25, 0.50, 0.70, 25), oval(7.85, -5.0, 0.46, 0.58, 40, flat=0.1), oval(7.50, -5.9, 0.36, 0.44, 60),
                           oval(7.02, -6.75, 0.34, 0.42, 60), oval(6.66, -7.35, 0.42, 0.52, 65), oval(6.42, -7.72, 0.28, 0.36, 70)], "face")
    ear = loft("ear", [[Vector(p) for p in ring] for ring in (((0.34, 8.15, -4.55), (0.52, 8.02, -4.60), (0.46, 8.05, -4.35)), ((0.72, 8.55, -4.50), (0.95, 8.35, -4.55), (0.85, 8.40, -4.25)),
                                                               ((1.12, 8.80, -4.25), (1.16, 8.77, -4.25), (1.14, 8.78, -4.20)))], "coat")
    bell = loft("bell", [oval(6.75, -4.45, 0.10, 0.10, 90, 5), oval(6.20, -4.40, 0.14, 0.22, 90, 5), oval(5.65, -4.35, 0.03, 0.05, 90, 5)], "coat")
    eye = box("eye", (0.37, 7.88, -5.36), (0.45, 8.06, -5.16), "eye")
    return [skull, ear, mirrored(ear), bell, eye, mirrored(eye)]


def antler(crooked=False):
    """The right one: a stem and a flat palm with points along its upper edge. +x is out."""
    stem = loft("stem", [[Vector((x + r * math.sin(a), y + r * math.cos(a), z + r * 0.4 * math.sin(a * 2))) for a in (math.tau * k / 5 for k in range(5))]
                         for x, y, z, r in ((0.22, 8.25, -4.75, 0.13), (0.85, 8.55, -4.75, 0.12), (1.45, 8.75, -4.65, 0.15))], "horn")
    edge = ((1.30, 0.62), (1.75, 0.45), (2.35, 0.62), (2.95, 1.05), (3.55, 1.30), (3.02, 1.42), (3.45, 1.95), (2.80, 1.80), (2.95, 2.50), (2.42, 2.02), (2.30, 2.62), (1.98, 1.90), (1.62, 2.20), (1.55, 1.42), (1.15, 1.02))
    palm = prism("palm", [(x, 8.05 + y, -4.72 + 0.28 * (y - 0.6) - 0.10 * (x - 1.3)) for x, y in edge], (0.03, -0.04, 0.15), "horn")
    brow = prism("brow", [(1.05, 8.70, -4.80), (1.30, 8.55, -4.80), (1.62, 8.98, -5.75), (1.18, 9.02, -5.15)], (0.02, -0.12, 0.05), "horn")
    parts = [stem, palm, brow]
    if crooked:
        foot = Matrix.Translation((0.85, 8.55, -4.75))
        turn = foot @ Matrix.Rotation(math.radians(-48), 4, "Z") @ Matrix.Rotation(math.radians(22), 4, "X") @ Matrix.Diagonal((0.86, 0.86, 1, 1)) @ foot.inverted()
        parts = [stem, *(moved(p, turn) for p in parts[1:])]
        parts[0] = loft("stem", [[Vector((x + r * math.sin(a), y + r * math.cos(a), z)) for a in (math.tau * k / 5 for k in range(5))]
                                 for x, y, z, r in ((0.22, 8.25, -4.75, 0.13), (0.85, 8.55, -4.75, 0.13), (1.32, 8.25, -4.62, 0.15))], "horn")
    return parts


def leg(kind):
    x, top, z, knee = LEGS[kind]
    back = kind == "Back"
    ring = lambda y, zz, wide, deep: [Vector((x + wide * math.sin(a), y, zz + deep * math.cos(a))) for a in (math.tau * (k + 0.5) / 6 for k in range(6))]
    bend = 0.42 if back else 0.0
    upper = loft(f"thigh{kind}", [ring(top - 0.1, z, 0.40, 0.62), ring((top + knee) / 2, z + bend * 0.3, 0.29, 0.40), ring(knee - 0.12, z + bend, 0.20, 0.25)], "leg")
    lower = loft(f"shin{kind}", [ring(knee + 0.16, z + bend, 0.19, 0.24), ring(knee - 0.5, z + bend * 0.8, 0.15, 0.17), ring(0.75, z + bend * 0.3, 0.14, 0.15), ring(0.42, z + bend * 0.2, 0.19, 0.20)], "leg")
    hoof = loft(f"hoof{kind}", [ring(0.46, z + bend * 0.2 - 0.02, 0.19, 0.20), ring(0.0, z + bend * 0.2 - 0.14, 0.25, 0.36)], "hoof")
    return upper, [lower, hoof], (x, top - 0.1, z), (x, knee, z + bend)


def build():
    meshes = {"Body": body(), "Head": head(), "AntlerRight": antler(), "AntlerLeft": [mirrored(p) for p in antler(True)]}
    points = {"Neck": (NECK, (0.0, 0.0, -1.0))}
    for kind in LEGS:
        upper, lower, hip, knee = leg(kind)
        for side, s in (("Right", 1), ("Left", -1)):
            one = lambda shape: shape if s == 1 else mirrored(shape)
            meshes[f"Leg{kind}{side}"], meshes[f"Shin{kind}{side}"] = [one(upper)], [one(p) for p in lower]
            points[f"Hip{kind}{side}"] = ((s * hip[0], *hip[1:]), (1.0, 0.0, 0.0))
            points[f"Knee{kind}{side}"] = ((s * knee[0], *knee[1:]), (1.0, 0.0, 0.0))
    return {"meshes": meshes, "models": {"moose": tuple(meshes)}, "points": {"moose": points},
            "sizes": {"trunk.side": 1.0, "skull.side": 1.3, "eye": 1.5, "palm.side": 0.4, "palm": 0.9, "trunk": 0.5, "hoof": 0.7}}


def fur(some, base, seed):
    coat = coats.enamel(some, base, seed, 0.0)
    y, z = some.place[:, 1], some.place[:, 2]
    # Hair in short strokes that hang down
    hair = coats.clouds(some.place * (1.0, 0.28, 1.0), 0.13, seed + 1)
    coat.colour = coat.colour * (0.72 + 0.56 * hair)[:, None]
    return coat, y, z


def coat_of(some):
    coat, y, z = fur(some, "#54402F", 620)
    coat.add(rgb("#7E6A55"), 0.55 * smooth(6.2, 7.6, y + 0.8 * coats.clouds(some.place, 0.8, 623)) * (z > -4))
    coat.add(rgb("#2E241C"), 0.6 * smooth(5.0, 4.1, y))
    return coat.add(rgb("#E8EEF4"), 0.75 * smooth(0.62, 0.72, coats.clouds(some.place, 0.35, 625)) * smooth(0.55, 0.85, some.normal[:, 1]))


def face(some):
    coat, y, z = fur(some, "#4D3B2C", 630)
    coat.add(rgb("#8A7661"), 0.65 * smooth(-6.5, -7.3, z))
    x = np.abs(some.place[:, 0])
    coat.add(rgb("#1E1916"), 0.95 * smooth(0.11, 0.07, np.hypot(np.hypot((z + 7.52) * 0.8, y - 6.72), 0.6 * (x - 0.26))))
    return coat.add(rgb("#241C17"), 0.8 * smooth(0.035, 0.015, np.abs(y - 6.36 - 0.22 * (z + 7.6))) * smooth(-6.5, -6.8, z))


def leg_of(some):
    coat, y, _ = fur(some, "#9C8D7A", 640)
    return coat.add(rgb("#54402F"), 0.9 * smooth(3.1, 4.2, y + 0.5 * coats.clouds(some.place, 0.4, 642)))


def horn(some):
    coat = coats.enamel(some, "#B79F7C", 650, 0.0)
    coat.add(rgb("#7A6348"), 0.6 * smooth(0.45, 0.75, coats.clouds(some.place * (0.5, 1, 1), 0.25, 651)))
    return coat.add(rgb("#E4D6BC"), 0.6 * smooth(0.10, 0.0, some.edge))


SURFACES = {"coat": coat_of, "face": face, "leg": leg_of, "horn": horn, "hoof": lambda some: coats.enamel(some, "#2B2521", 660, 0.0), "eye": lambda some: coats.enamel(some, "#120F0D", 661, 0.0)}
