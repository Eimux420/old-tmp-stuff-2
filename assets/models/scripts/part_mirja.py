"""Mirja, about 50, who runs the shop: round glasses, a red apron, a pencil in her bun, a warm jumper and felt slippers.

She is 15 meshes with the names of a Roblox R15 figure. She stands in her zero point, which is on the floor between her feet, and
looks to minus z, with her arms down. So her left is minus x. `JOINTS` says around which place each mesh turns, and on what it
hangs. Every mesh reaches a little into the next one, so that no gap opens when she bends. She looks like no real person.
"""

import sys

sys.dont_write_bytecode = True

import math

import numpy as np

import coats
from shared import Face, box, lathe, loft, mirrored, post, prism
from textures import Coat, clouds, rgb, smooth

# Mesh: what it hangs on, Roblox's name for the joint, and its place on her left side
JOINTS = {
    "LowerTorso": (None, "Root", (0, 2.25, 0)), "UpperTorso": ("LowerTorso", "Waist", (0, 2.66, 0)), "Head": ("UpperTorso", "Neck", (0, 4.06, 0.02)),
    "LeftUpperArm": ("UpperTorso", "LeftShoulder", (-0.68, 3.80, 0)), "LeftLowerArm": ("LeftUpperArm", "LeftElbow", (-0.85, 3.02, 0)),
    "LeftHand": ("LeftLowerArm", "LeftWrist", (-0.91, 2.30, -0.02)), "LeftUpperLeg": ("LowerTorso", "LeftHip", (-0.29, 2.20, 0)),
    "LeftLowerLeg": ("LeftUpperLeg", "LeftKnee", (-0.30, 1.26, 0)), "LeftFoot": ("LeftLowerLeg", "LeftAnkle", (-0.30, 0.32, 0.02)),
}
for name, (parent, joint, (x, y, z)) in list(JOINTS.items()):
    if name.startswith("Left"):
        JOINTS[name.replace("Left", "Right")] = (parent.replace("Left", "Right"), joint.replace("Left", "Right"), (-x, y, z))

# Her head from the neck up: height, half its width, half its depth, and how far its middle lies back
HEAD = ((3.92, 0.22, 0.21, 0.06), (4.16, 0.20, 0.20, 0.05), (4.22, 0.22, 0.27, -0.05), (4.31, 0.33, 0.37, -0.03), (4.47, 0.405, 0.435, 0.0), (4.66, 0.435, 0.465, 0.01),
        (4.86, 0.43, 0.465, 0.02), (5.00, 0.36, 0.40, 0.03), (5.10, 0.20, 0.23, 0.04))
TORSO = ((2.60, 0.49, 0.33, 0.0), (2.80, 0.52, 0.36, 0.0), (3.10, 0.55, 0.41, -0.03), (3.38, 0.60, 0.44, -0.05), (3.66, 0.63, 0.38, -0.01), (3.86, 0.62, 0.31, 0.01), (3.95, 0.47, 0.27, 0.02), (4.02, 0.27, 0.24, 0.04), (4.16, 0.255, 0.23, 0.04))
HIPS = ((2.02, 0.44, 0.34, 0.02), (2.14, 0.55, 0.42, 0.02), (2.40, 0.56, 0.41, 0.01), (2.78, 0.42, 0.26, 0.0))
SKIN, HAIR, WOOL, APRON = "#DDA98B", "#75563F", "#5F7788", "#A8302A"


def flat_pieces(shape):
    """The same shape, with every bent face cut into triangles."""
    done = []
    for face in shape:
        p, s = face.points, face.spots
        way = face.normal()
        if len(p) == 3 or max(abs(way.dot(q - p[0])) for q in p) < 0.0005:
            done.append(face)
        else:
            done += [Face((p[0], p[k], p[k + 1]), (s[0], s[k], s[k + 1]), face.chart, face.surface) for k in range(1, len(p) - 1)
                     if (p[k] - p[0]).cross(p[k + 1] - p[0]).length > 1e-7]
    return done


def oval(y, w, d, z=0.0, n=12, x=0.0, square=0.85):
    """A ring of corners. It starts in front, and `square` below 1 makes it a little less round."""
    points = []
    for k in range(n):
        a = math.tau * (k + 0.5) / n if n % 4 else math.tau * k / n
        s, c = math.sin(a), math.cos(a)
        points.append((x + w * math.copysign(abs(s) ** square, s), y, z - d * math.copysign(abs(c) ** square, c)))
    return points


def between(line, y):
    """The width, the depth and the middle of a body at a height."""
    ys = [p[0] for p in line]
    return [float(np.interp(y, ys, [p[k] for p in line])) for k in (1, 2, 3)]


def body(name, line, surface, n=12):
    return loft(name, [oval(y, w, d, z, n) for y, w, d, z in line], surface)


def hair():
    """The hair lies on the head like a cap. Its lower edge is high over the face and low in the neck."""
    n, rings = 14, []
    for step, more in ((0.0, -0.03), (0.0, 0.040), (0.18, 0.060), (0.42, 0.064), (0.80, 0.060), (1.0, 0.045)):
        ring = []
        for k in range(n):
            a = math.tau * k / n
            c = math.cos(a)
            # 1 in front, 0 behind
            front = 0.5 + 0.5 * c
            edge = np.interp(front, [0.0, 0.30, 0.52, 0.70, 0.86, 1.0], [4.22, 4.36, 4.72, 4.86, 4.94, 4.97])
            y = edge + (5.115 - edge) * step
            w, d, z = between(HEAD, y)
            s = math.sin(a)
            ring.append(((w + more) * math.copysign(abs(s) ** 0.85, s), y + more * 0.9 * step, z - (d + more) * math.copysign(abs(c) ** 0.85, c)))
        rings.append(ring)
    bun = lathe("bun", ((-0.20, 0.10), (-0.13, 0.21), (0.02, 0.26), (0.15, 0.20), (0.22, 0.08)), 8, tuple((f"b{k}", "strip", "hair") for k in range(4)), at=(0, 5.10, 0.32), axis=(0, 0.75, 0.66))
    pencil = [post("pencil", (-0.40, 5.02, 0.30), (0.93, 0.34, 0.08), 0.022, 0.80, 6, "pencil"), post("tip", (-0.40, 5.02, 0.30), (-0.93, -0.34, -0.08), 0.022, 0.08, 6, "wood", end=0.004)]
    return [loft("hair", rings, "hair"), bun, *pencil]


def glasses():
    shapes = []
    for s in (-1, 1):
        shapes.append(lathe("ring", ((-0.012, 0.128), (0.014, 0.142), (-0.012, 0.156)), 12, tuple((f"r{k}", "strip", "frame") for k in range(3)), at=(s * 0.172, 4.665, -0.475), axis=(0, 0, 1), closed=True))
        # The arm goes around the temple to the ear in two straight pieces
        line = ((0.338, -0.458), (0.432, -0.25), (0.462, 0.03))
        for (x0, z0), (x1, z1) in zip(line, line[1:]):
            shapes.append(prism("temple", [(s * x0, 4.69, z0), (s * x1, 4.69, z1), (s * (x1 - 0.022), 4.69, z1), (s * (x0 - 0.022), 4.69, z0)], (0, 0.026, 0), "frame"))
    return [*shapes, box("bridge", (-0.045, 4.68, -0.512), (0.045, 4.715, -0.445), "frame")]


def head():
    nose = loft("nose", [[(-0.030, 4.72, -0.44), (0.030, 4.72, -0.44), (0.030, 4.72, -0.38), (-0.030, 4.72, -0.38)],
                         [(-0.040, 4.60, -0.505), (0.040, 4.60, -0.505), (0.060, 4.60, -0.38), (-0.060, 4.60, -0.38)],
                         [(-0.052, 4.53, -0.530), (0.052, 4.53, -0.530), (0.080, 4.53, -0.38), (-0.080, 4.53, -0.38)],
                         [(-0.040, 4.49, -0.500), (0.040, 4.49, -0.500), (0.060, 4.49, -0.38), (-0.060, 4.49, -0.38)]], "face")
    ear = loft("ear", [[(-0.405, y, z - r) , (-0.455 - r * 0.2, y, z - r), (-0.465 - r * 0.2, y, z + r), (-0.405, y, z + r)] for y, r, z in ((4.53, 0.03, 0.0), (4.60, 0.06, 0.02), (4.70, 0.07, 0.03), (4.75, 0.04, 0.02))], "face")
    return [body("head", HEAD, "face", 14), nose, ear, mirrored(ear), *hair(), *glasses()]


def sheet_of(name, line, reach, rows, surface, away, columns=6):
    """A piece of cloth that lies on the front of the body. `rows` are heights with how much wider and deeper it hangs there."""
    inner, outer = [], []
    for y, more, wide in rows:
        w, d, z = between(line, y)
        turns = [math.radians(reach * wide * (2 * k / columns - 1)) for k in range(columns + 1)]
        ring = lambda r: [((w + more + r) * math.copysign(abs(math.sin(a)) ** 0.85, math.sin(a)), y, z - (d + more + r) * abs(math.cos(a)) ** 0.85) for a in turns]
        inner.append(ring(away))
        outer.append(ring(away + 0.022))
    return loft(name, [o + i[::-1] for o, i in zip(outer, inner)], surface)


def arm():
    """The upper arm, the lower arm and the hand of her left side."""
    tube = lambda name, rows, surface, n=8: loft(name, [oval(y, r, r * 1.05, z, n, x) for y, r, x, z in rows], surface)
    upper = [tube("upperarm", ((3.93, 0.06, -0.60, 0.0), (3.89, 0.14, -0.625, 0.0), (3.74, 0.195, -0.695, 0.0), (3.40, 0.185, -0.775, 0.0), (3.06, 0.150, -0.845, 0.0), (2.93, 0.09, -0.86, 0.0)), "wool")]
    lower = [tube("lowerarm", ((3.16, 0.08, -0.835, 0.0), (3.05, 0.176, -0.85, 0.0), (2.72, 0.156, -0.875, -0.01), (2.42, 0.132, -0.90, -0.02), (2.41, 0.145, -0.90, -0.02), (2.28, 0.140, -0.91, -0.02)), "wool")]
    slab = lambda y, w, d, z: [(-0.91 - w, y, z - d), (-0.91 + w, y, z - d), (-0.91 + w, y, z + d), (-0.91 - w, y, z + d)]
    hand = [loft("hand", [slab(2.36, 0.055, 0.075, -0.02), slab(2.24, 0.060, 0.095, -0.02), slab(2.08, 0.062, 0.115, -0.03), slab(1.92, 0.050, 0.105, -0.03), slab(1.80, 0.034, 0.075, -0.03)], "skin"),
            loft("thumb", [[(-0.945, y, z - r), (-0.875, y, z - r), (-0.875, y, z + r), (-0.945, y, z + r)] for y, z, r in ((2.24, -0.10, 0.035), (2.10, -0.165, 0.035), (1.99, -0.185, 0.022))], "skin")]
    return upper, lower, hand


def leg():
    tube = lambda name, rows, surface: loft(name, [oval(y, r, d, z, 8, x) for y, r, d, x, z in rows], surface)
    upper = [tube("thigh", ((2.36, 0.16, 0.18, -0.27, 0.02), (2.20, 0.230, 0.25, -0.285, 0.02), (1.75, 0.225, 0.24, -0.295, 0.01), (1.26, 0.185, 0.19, -0.30, 0.0), (1.16, 0.13, 0.14, -0.30, 0.0)), "cord")]
    lower = [tube("shin", ((1.38, 0.13, 0.14, -0.30, 0.0), (1.27, 0.182, 0.187, -0.30, 0.0), (0.90, 0.175, 0.185, -0.30, 0.02), (0.42, 0.165, 0.17, -0.30, 0.02)), "cord"),
             tube("sock", ((0.44, 0.115, 0.12, -0.30, 0.02), (0.24, 0.115, 0.13, -0.30, 0.02)), "sock")]
    step = lambda z, w, top: [(-0.30 - w, 0.0, z), (-0.30 + w, 0.0, z), (-0.30 + w * 0.92, top * 0.62, z), (-0.30 + w * 0.5, top, z), (-0.30 - w * 0.5, top, z), (-0.30 - w * 0.92, top * 0.62, z)]
    foot = [loft("slipper", [step(0.25, 0.09, 0.20), step(0.19, 0.145, 0.31), step(0.0, 0.155, 0.34), step(-0.22, 0.175, 0.25), step(-0.42, 0.165, 0.19), step(-0.53, 0.09, 0.12)], "felt")]
    return upper, lower, foot


def build():
    meshes = {"Head": head(),
              "UpperTorso": [body("torso", TORSO, "wool", 12), sheet_of("bib", TORSO, 47, ((2.66, 0.0, 1.0), (3.00, 0.0, 0.95), (3.38, 0.0, 0.85), (3.62, 0.0, 0.80)), "apron", 0.012)],
              "LowerTorso": [body("hips", HIPS, "cord", 10), sheet_of("lap", HIPS, 78, ((1.42, 0.13, 1.0), (1.85, 0.10, 1.0), (2.20, 0.055, 1.0), (2.66, 0.060, 1.0)), "apron", 0.012, 8),
                             # The band of the apron runs around her, with a bow behind
                             loft("band", [oval(2.53, 0.590, 0.435, 0, 12), oval(2.735, 0.575, 0.420, 0, 12)], "apron"),
                             box("bow", (-0.20, 2.55, 0.40), (-0.02, 2.77, 0.48), "apron"), box("bow", (0.02, 2.55, 0.40), (0.20, 2.77, 0.48), "apron"),
                             *(box("tail", (x - 0.045, 2.10, 0.435), (x + 0.045, 2.60, 0.462), "apron") for x in (-0.08, 0.08))]}
    for side, parts in (("Arm", arm()), ("Leg", leg())):
        for name, shapes in zip((f"Upper{side}", f"Lower{side}", "Hand" if side == "Arm" else "Foot"), parts):
            meshes["Left" + name] = shapes
            meshes["Right" + name] = [mirrored(s) for s in shapes]
    meshes = {name: [flat_pieces(shape) for shape in shapes] for name, shapes in meshes.items()}
    points = {f"{joint}RigAttachment": (at, (0.0, 0.0, -1.0)) for _, joint, at in JOINTS.values()}
    return {"meshes": meshes, "models": {"mirja": tuple(meshes)}, "points": {"mirja": points},
            "sizes": {"head.start": 0.1, "head.end": 0.1, "head": 2.3, "nose": 2.3, "ear": 1.2, "hair.start": 0.1, "hair": 1.0, "bun": 1.0, "ring": 1.4, "temple": 0.8, "bridge": 0.8, "pencil": 1.4,
                      "tip": 1.4, "torso.start": 0.1, "torso.end": 0.2, "torso": 1.15, "bib": 1.0, "lap": 0.9, "band": 0.7, "hips.start": 0.2, "hips.end": 0.05, "hips": 0.6, "tail": 0.5, "bow": 0.7, "hand": 1.5, "thumb": 1.3}}


def face(some):
    """Her face: grey-blue eyes, a small smile, red cheeks from the cold, and the lines of 50 winters."""
    x, y, z = some.place.T
    front = z < -0.18
    side = np.abs(x)
    coat = Coat(some, rgb(SKIN) * (0.95 + 0.09 * clouds(some.place, 0.16, 740))[:, None])
    coat.add(rgb("#C9604E"), 0.45 * front * smooth(0.15, 0.02, np.hypot(side - 0.245, (y - 4.50) * 1.1)))
    coat.add(rgb("#C76A55"), 0.35 * smooth(0.10, 0.02, np.hypot(x, y - 4.53)) * (z < -0.45))
    # The eyes, with a lid over each. The lower part of the white stays in its shadow.
    a, b = side - 0.168, y - 4.662
    lid = 0.044 * (1 - (a / 0.082) ** 2)
    open_ = smooth(-0.004, 0.004, np.minimum(lid - b, b + 0.62 * lid)) * (np.abs(a) < 0.082) * front
    coat.add(rgb("#8A5A48"), 0.45 * front * smooth(0.125, 0.06, np.hypot(a, b * 1.5)))
    coat.add(rgb("#EFE9E0"), open_)
    r = np.hypot(a + 0.004 * np.sign(x), b - 0.006)
    coat.add(rgb("#4E6F86"), open_ * smooth(0.036, 0.031, r))
    coat.add(rgb("#14181C"), open_ * smooth(0.019, 0.014, r))
    coat.add((1, 1, 1), open_ * smooth(0.010, 0.006, np.hypot(a - 0.012, b - 0.018)))
    coat.add(rgb("#3A2219"), 0.95 * front * smooth(0.012, 0.004, np.abs(b - lid - 0.002)) * (np.abs(a) < 0.090))
    coat.add(rgb("#8A5442"), 0.55 * front * smooth(0.009, 0.002, np.abs(b - lid * 0.8 - 0.030)) * (np.abs(a) < 0.080))
    brow = 4.795 - 1.6 * (side - 0.150) ** 2 - 0.10 * np.maximum(side - 0.20, 0)
    coat.add(rgb("#6A4A36"), 0.85 * front * smooth(0.020, 0.008, np.abs(y - brow)) * smooth(0.065, 0.085, side) * smooth(0.275, 0.235, side))
    # The mouth turns up at its ends
    bow = 4.370 + 1.7 * x * x
    coat.add(rgb("#B4564A"), 0.75 * front * smooth(0.028, 0.014, np.abs(y - bow + 0.004)) * smooth(0.120, 0.095, side))
    coat.add(rgb("#6B2A24"), 0.9 * front * smooth(0.009, 0.003, np.abs(y - bow)) * smooth(0.140, 0.120, side))
    line = 0.118 + 0.35 * (4.53 - y)
    coat.add(rgb("#8E5340"), 0.42 * front * smooth(0.012, 0.003, np.abs(side - line)) * smooth(4.36, 4.40, y) * smooth(4.54, 4.50, y))
    for k in (-1, 0, 1):
        coat.add(rgb("#8E5340"), 0.40 * front * smooth(0.007, 0.002, np.abs(y - 4.66 - k * 0.30 * (side - 0.27) - k * 0.006)) * smooth(0.272, 0.285, side) * smooth(0.345, 0.32, side))
    coat.add(rgb("#8E5340"), 0.25 * front * smooth(0.008, 0.002, np.abs(y - 4.875 - 0.006 * np.sin(x * 30))) * (side < 0.19))
    return coat.shade(0.52 + 0.48 * some.light)


def hair_paint(some):
    x, y, z = some.place.T
    turn = np.arctan2(x, 0.05 - z)
    ball = some.on("bun")
    along = np.where(ball, np.arctan2(y - 5.10, x) * 0.24 + np.hypot(x, z - 0.32), turn * 0.45)
    strand = coats.noise(np.stack([along * 1.0, y * 0.10, z * 0.05], 1), 0.030, 745)
    wide = coats.noise(np.stack([along, y * 0.12, z * 0.05], 1), 0.11, 746)
    coat = Coat(some, rgb(HAIR) * (0.62 + 0.40 * strand + 0.32 * wide)[:, None])
    coat.add(rgb("#B9AFA4"), 0.55 * smooth(0.62, 0.80, strand) * smooth(0.35, 0.7, wide + 0.25 * (np.abs(turn) > 1.0)))
    return coat.shade(0.45 + 0.55 * some.light)


def wool(some):
    """A thick jumper in grey-blue, with a pattern of stars around the shoulders and at the cuffs."""
    x, y, z = some.place.T
    side = np.abs(x)
    around = np.where(some.on("torso"), np.arctan2(x, -z) * 0.55, some.spot[:, 0])
    row = (y / 0.042) % 1.0
    stitch = np.abs(((around / 0.045) + np.abs(row - 0.5) * 0.9) % 1.0 - 0.5)
    coat = Coat(some, rgb(WOOL) * (0.78 + 0.20 * smooth(0.5, 0.15, stitch) + 0.14 * clouds(some.place, 0.22, 750))[:, None])
    trunk = some.on("torso") | some.on("upperarm")
    cream, dark = rgb("#E9E1CC"), rgb("#2E4252")

    def band(low, high, colour, more=1.0):
        coat.add(colour, 0.9 * more * smooth(-0.006, 0.006, np.minimum(y - low, high - y)))

    band(3.44, 3.475, cream, trunk)
    band(3.83, 3.865, cream, trunk)
    a, b = np.abs((around / 0.21) % 1.0 - 0.5) * 0.21, np.abs(y - 3.65)
    star = np.minimum(np.maximum(a, b) - 0.028, np.minimum(np.abs(a - b) + 0.35 * np.maximum(a, b) - 0.038, 9))
    coat.add(cream, 0.9 * trunk * smooth(0.010, -0.004, star) * (b < 0.10))
    tooth = np.abs((around / 0.075) % 1.0 - 0.5) * 0.075
    for middle, way in ((3.525, 1), (3.785, -1)):
        coat.add(dark, 0.85 * trunk * smooth(0.006, -0.004, tooth - 0.5 * np.maximum(0.028 - way * (y - middle), 0)) * (np.abs(y - middle) < 0.032))
    ribs = np.abs((around / 0.05) % 1.0 - 0.5)
    edge = (some.on("lowerarm") & (y < 2.44)) | (some.on("torso") & ((y > 4.0) | (y < 2.68)))
    coat.add(rgb("#1D2C38"), 0.38 * edge * smooth(0.25, 0.45, ribs))
    coat.add(cream, 0.9 * some.on("lowerarm") * smooth(0.02, 0.012, np.abs(y - 2.50)))
    # The straps of the apron go over her shoulders and cross behind
    strap = np.where(z < 0, side - 0.30 - 0.05 * (y - 3.6), np.minimum(np.abs(x - 0.55 * (y - 3.15)), np.abs(x + 0.55 * (y - 3.15))) + 0.0)
    inside = np.where(z < 0, np.abs(strap), strap)
    coat.add(rgb("#1B1512"), 0.35 * some.on("torso") * smooth(0.070, 0.045, inside) * np.where(z < 0, y > 3.55, True))
    coat.add(rgb(APRON) * 0.95, some.on("torso") * smooth(0.050, 0.040, inside) * np.where(z < 0, y > 3.55, True))
    # An arm that bends shows what lay inside the other half, so its ends may not be dark.
    light = np.where(some.on("torso"), some.light, np.maximum(some.light, 0.78))
    return coat.shade(0.42 + 0.58 * light)


def apron(some):
    """Red cotton, washed often, with a cream hem, a pocket and some flour."""
    x, y, z = some.place.T
    thread = 0.95 + 0.07 * coats.noise(some.place, 0.025, 755)
    coat = Coat(some, rgb(APRON) * (thread * (0.90 + 0.16 * clouds(some.place, 0.35, 756)))[:, None])
    coat.add(rgb("#5A120F"), 0.30 * smooth(0.55, 0.8, clouds(some.place * (1, 0.25, 1), 0.16, 757)) * some.on("lap"))
    front = z < -0.1
    pocket = np.maximum(np.abs(x) - 0.26, np.abs(y - 2.12) - 0.17)
    lap = some.on("lap") & front
    coat.add(rgb("#4A0F0C"), 0.55 * lap * smooth(0.014, 0.0, np.abs(pocket)))
    coat.add(rgb("#EADFC6"), 0.85 * lap * smooth(0.012, 0.006, np.abs(y - 2.255)) * (np.abs(x) < 0.26))
    coat.add(rgb("#EADFC6"), 0.85 * (some.on("lap") * smooth(0.016, 0.008, np.abs(y - 1.50)) + some.on("bib") * front * smooth(0.014, 0.007, np.abs(y - 3.575))))
    coat.add(rgb("#F3EDE0"), 0.28 * smooth(0.62, 0.80, clouds(some.place, 0.20, 758)))
    return coat.shade(0.48 + 0.52 * some.light)


def cord(some):
    """Brown corduroy, paler on the knees."""
    ribs = np.abs((some.spot[:, 0] / 0.045) % 1.0 - 0.5)
    coat = Coat(some, rgb("#5B4636") * (0.80 + 0.28 * smooth(0.45, 0.1, ribs) + 0.12 * clouds(some.place, 0.3, 760))[:, None])
    coat.add(rgb("#9C8670"), 0.30 * smooth(0.28, 0.05, np.abs(some.place[:, 1] - 1.3)) * (some.normal[:, 2] < -0.3))
    return coat.shade(0.42 + 0.58 * np.maximum(some.light, 0.6))


def felt(some):
    x, y, z = some.place.T
    coat = Coat(some, rgb("#767470") * (0.84 + 0.26 * coats.noise(some.place, 0.05, 764))[:, None])
    coat.add(rgb("#2C2826"), 0.9 * (y < 0.05))
    coat.add(rgb(APRON), 0.85 * smooth(0.03, 0.02, np.abs(z + 0.05)) * (y > 0.05))
    return coat.shade(0.42 + 0.58 * some.light)


def skin(some):
    """Her hands, with lines between the fingers and paler nails."""
    x, y, z = some.place.T
    coat = Coat(some, rgb(SKIN) * (0.93 + 0.10 * clouds(some.place, 0.10, 768))[:, None])
    finger = np.abs(((z + 0.03) / 0.052) % 1.0 - 0.5)
    coat.add(rgb("#7A4634"), 0.75 * some.on("hand") * smooth(0.36, 0.48, finger) * smooth(2.10, 2.04, y))
    coat.add(rgb("#C9705C"), 0.30 * smooth(0.05, 0.0, np.abs(y - 2.09)))
    return coat.shade(0.5 + 0.5 * some.light)


plain = lambda code, low=0.5: lambda some: Coat(some, rgb(code) * np.ones((some.count, 1))).shade(low + (1 - low) * some.light)
SURFACES = {"face": face, "hair": hair_paint, "wool": wool, "apron": apron, "cord": cord, "felt": felt, "skin": skin, "sock": plain("#B9B3A6"), "frame": plain("#5A3A22", 0.7),
            "pencil": plain("#E0A92E", 0.7), "wood": plain("#D9B58A", 0.7)}
