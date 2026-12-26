"""wrench: the adjustable wrench that turns every bolt in Phase 1, with worn steel jaws and a red grip.

It is drawn the way the game holds it on a bolt. The zero point is the middle of the bolt's face. Minus z looks out of
the bolt at the player, the handle goes up along y, and the jaws open downward. The game leans it by 8 degrees itself,
so it is straight here.
"""

import sys

sys.dont_write_bytecode = True

import math

import numpy as np

from coats import photo, rust_on
from shared import loft, prism
from textures import Coat, clouds, grey, noise, rgb, smooth

# The head from the front to the back. It covers the hub cap beside a wheel nut, and ends just over the rim.
FRONT, BACK = -0.040, 0.060
# The moving jaw is a little thinner, so that its edge shows.
THINNER = 0.015
EDGE = 0.012
# Half the gap between the jaws. A wheel nut is 0.100 wide.
GAP = 0.054
# Behind its head the handle comes towards the player, or it would lie in the tyre.
HAND = -0.027

# What the player sees, as (to the right on the screen, up), around the head: its fixed jaw is on the left. A wrench
# is turned towards its moving jaw, and a bolt gets tight to the right.
HEAD = ((-GAP, 0.062), (-GAP, -0.066), (-0.084, -0.084), (-0.118, -0.058), (-0.156, 0.026), (-0.163, 0.118), (-0.134, 0.208),
        (-0.066, 0.282), (-0.054, 0.352), (0.054, 0.352), (0.066, 0.288), (0.132, 0.228), (0.158, 0.166), (0.158, 0.062))
JAW = ((GAP, 0.084), (GAP, -0.064), (0.082, -0.080), (0.110, -0.056), (0.141, 0.022), (0.141, 0.084))
# The window in the head and the screw in it that moves the jaw: from and to, across and up.
WINDOW, SCREW, SCREW_ROUND = (0.004, 0.134, 0.084, 0.164), (0.013, 0.125, 0.124), 0.034
END = ((-0.046, 1.03), (-0.046, 1.094), (-0.024, 1.122), (0.024, 1.122), (0.046, 1.094), (0.046, 1.03))
# The hole to hang it up: its height and its radius.
HOLE = (1.088, 0.017)
# Rings of the grip: height, half its width, half its thickness.
GRIP = ((0.436, 0.058, 0.036), (0.460, 0.081, 0.049), (0.620, 0.069, 0.042), (0.860, 0.084, 0.048), (1.036, 0.079, 0.045), (1.066, 0.054, 0.031))
SHANK = ((0.300, 0.052, 0.030, 0.008), (0.470, 0.050, 0.027, HAND))


def inner(outline, by):
    """The same outline, smaller by this much on every side."""
    n, smaller = len(outline), []
    area = sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(outline, outline[1:] + outline[:1]))
    turn = math.copysign(1, area)
    for k in range(n):
        (ax, ay), (bx, by_), (cx, cy) = outline[k - 1], outline[k], outline[(k + 1) % n]
        one, two = math.hypot(bx - ax, by_ - ay), math.hypot(cx - bx, cy - by_)
        n1, n2 = (-(by_ - ay) / one * turn, (bx - ax) / one * turn), (-(cy - by_) / two * turn, (cx - bx) / two * turn)
        wide = 1 + n1[0] * n2[0] + n1[1] * n2[1]
        smaller.append((bx + (n1[0] + n2[0]) / wide * by, by_ + (n1[1] + n2[1]) / wide * by))
    return tuple(smaller)


def plate(name, outline, front, back, surface):
    """A flat piece with a broken edge at its front. Front and back share their pixels, because nobody sees the back
    while the wrench is on a bolt."""
    at = lambda ring, z: [(-s, y, z) for s, y in ring]
    shape = loft(name, (at(inner(outline, EDGE), front), at(outline, front + EDGE), at(outline, back)), surface)
    for face in shape:
        if face.chart in (f"{name}.start", f"{name}.end"):
            face.chart = f"{name}.face"
            for spot, p in zip(face.spots, face.points):
                spot.x, spot.y = -p.x, -p.y
    return shape


def oval(y, wide, thick, z, cut):
    """Eight corners around the handle."""
    return [(s, y, z + t) for s, t in (
        (wide, cut - thick), (wide, thick - cut), (wide - cut, thick), (cut - wide, thick),
        (-wide, thick - cut), (-wide, cut - thick), (cut - wide, -thick), (wide - cut, -thick))]


def build():
    head = plate("head", HEAD, FRONT, BACK, "head")
    jaw = plate("jaw", JAW, FRONT + THINNER, BACK - THINNER, "jaw")
    left, right, high = SCREW
    # Only the front half of the screw is there. Its flat side is inside the head.
    round_ = [(math.pi * k / 4) for k in range(5)]
    middle = FRONT + 0.022
    screw = prism("screw", [(-left, high + SCREW_ROUND * math.cos(a), middle - SCREW_ROUND * math.sin(a)) for a in round_], (left - right, 0, 0), "screw")
    shank = loft("shank", [oval(y, wide, thick, z, 0.014) for y, wide, thick, z in SHANK], "shank")
    grip = loft("grip", [oval(y, wide, thick, HAND, min(0.026, thick * 0.6)) for y, wide, thick in GRIP], "grip")
    end = prism("end", [(-s, y, HAND - 0.017) for s, y in END], (0, 0, 0.034), "end")
    return {
        "meshes": {"Wrench": [head, jaw, screw, shank, grip, end]},
        "models": {"wrench": ("Wrench",)},
        # The way out of the bolt, as for every bolt point.
        "points": {"wrench": {"Mount": ((0, 0, 0), (0, 0, -1))}},
        "sizes": {"shank.start": 0.1, "shank.end": 0.1, "grip.start": 0.4, "grip.end": 0.7, "end.back": 0.4,
                  "screw.side": 1.3, "head.side": 0.75, "jaw.side": 0.9},
    }


def steel(some, base, seed, rust=0.3):
    """Forged steel that was polished once. A plain picture can't mirror, so a soft gleam is painted across it at a slant.
    It is dark in the corners and bright along the edges."""
    s, y, z = -some.place[:, 0], some.place[:, 1], some.place[:, 2]
    # The grain of the photo is weak here, or the steel looks like concrete.
    grain = np.clip(grey(some.photo(photo["grain"], 1.6, (seed * 0.31, seed * 0.17))) / 0.40, 0.7, 1.3)
    coat = Coat(some, rgb(base) * (0.72 + 0.28 * grain)[:, None])
    slant = noise(np.stack([s + 0.5 * y + 0.4 * z, 0 * s, 0 * s], 1), 0.075, seed)
    coat.add(rgb("#E1E6EA"), 0.50 * smooth(0.50, 0.95, slant))
    coat.add(rgb("#26282C"), 0.45 * smooth(0.45, 0.05, slant))
    lines = noise(np.stack([s * 1.5, y * 45, z * 1.5], 1), 0.30, seed + 2)
    coat.add(rgb("#C9CDD1"), 0.16 * smooth(0.5, 0.9, lines))
    coat.add(rgb("#EEF1F3"), 0.60 * smooth(0.011, 0.001, some.edge))
    spots = clouds(some.place, 0.10, seed + 4)
    coat.add(rgb("#241B15"), 0.60 * smooth(0.95, 0.50, some.light + 0.25 * (spots - 0.5)))
    rust_on(coat, some, rust * smooth(0.60, 0.78, spots))
    return coat.shade(0.45 + 0.55 * some.light)


def grooves(some, across, along):
    """1 in the crossed grooves of the screw. They give the thumb a hold."""
    dark = np.zeros(some.count)
    for way in (-1, 1):
        groove = (across + way * along) / 0.021
        dark = np.maximum(dark, smooth(0.30, 0.12, np.abs(groove - np.round(groove))))
    return dark


def paint_head(some):
    """The head: the window of the screw, and a scale of short lines that shows how far the jaws are open."""
    coat = steel(some, "#74787D", 21)
    s, y = -some.place[:, 0], some.place[:, 1]
    flat = np.abs(some.normal[:, 2]) > 0.9
    a, b, low, high = WINDOW
    out = np.hypot(np.maximum(np.maximum(a + 0.012 - s, s - b + 0.012), 0), np.maximum(np.maximum(low + 0.012 - y, y - high + 0.012), 0)) - 0.012
    coat.add(rgb("#E3E5E7"), 0.45 * flat * smooth(0.007, 0.003, np.abs(out - 0.005)))
    coat.add(rgb("#0E0C0B"), flat * smooth(0.003, -0.003, out))
    # On the back there is only a picture of the screw. In front the real one covers it.
    left, right, middle = SCREW
    screw = flat * smooth(0.002, -0.002, np.maximum(np.maximum(left - s, s - right), np.abs(y - middle) - SCREW_ROUND * 0.8))
    coat.add(rgb("#7D8084") * (0.55 + 0.6 * np.sqrt(np.clip(1 - ((y - middle) / SCREW_ROUND) ** 2, 0, 1)))[:, None], screw)
    coat.add(rgb("#1B1714"), 0.8 * screw * grooves(some, s, y))
    for k in range(5):
        x, long = -0.036 - 0.021 * k, 0.034 if k % 4 == 0 else 0.022
        mark = np.maximum(np.abs(s - x) - 0.0030, np.abs(y - 0.086 - long / 2) - long / 2)
        coat.add(rgb("#17130F"), 0.75 * flat * smooth(0.0025, -0.001, mark))
    # The mouth is bright from all the nuts.
    mouth = (np.abs(s) < GAP + 0.004) * (np.abs(some.normal[:, 2]) < 0.5)
    return coat.add(rgb("#C9CCCF"), 0.40 * mouth)


def paint_jaw(some):
    coat = steel(some, "#666A6F", 27, 0.25)
    s = -some.place[:, 0]
    return coat.add(rgb("#C9CCCF"), 0.40 * (s < GAP + 0.004) * (np.abs(some.normal[:, 2]) < 0.5))


def paint_screw(some):
    coat = Coat(some, rgb("#8E9195") * (0.8 + 0.4 * noise(some.place, 0.03, 5))[:, None])
    coat.add(rgb("#1B1714"), 0.8 * some.on("screw.side") * grooves(some, some.place[:, 0], some.spot[:, 1]))
    coat.add(rgb("#2B211A"), 0.45 * some.on("screw.front") + 0.45 * some.on("screw.back"))
    return coat.shade(0.55 + 0.45 * some.light)


def paint_shank(some):
    """The neck between the head and the grip, with a hollow along its middle."""
    coat = steel(some, "#6C7075", 33, 0.35)
    s, flat = np.abs(some.place[:, 0]), np.abs(some.normal[:, 2]) > 0.9
    coat.add(rgb("#2E3034"), 0.55 * flat * smooth(0.030, 0.022, s))
    return coat.add(rgb("#D6D9DC"), 0.40 * flat * smooth(0.006, 0.001, np.abs(s - 0.029)))


def paint_grip(some):
    """Red plastic that many hands held: brown grease, pale scuffs and corners, and dirt in the ribs."""
    y = some.place[:, 1]
    grain = grey(some.photo(photo["rubber"], 5.0, (0.7, 1.9))) / 0.13
    spots, big = clouds(some.place, 0.11, 41), clouds(some.place, 0.24, 47)
    coat = Coat(some, rgb("#A3271F") * (np.clip(grain, 0.8, 1.2) * (0.80 + 0.36 * spots))[:, None])
    marks = grey(some.photo(photo["paint"], 1.5, (0.55, 0.15))) / 0.255
    coat.add(rgb("#D98373"), 0.55 * np.clip(marks - 1.02, 0, 0.6))
    # The corners are rubbed pale, more in some places than in others.
    coat.add(rgb("#DB8373"), 0.60 * smooth(0.020, 0.0, some.edge + 0.030 * spots))
    rib = (y - 0.655) / 0.043
    ribs, here = (np.round(rib) >= 0) * (np.round(rib) <= 6), np.abs(rib - np.round(rib)) * 0.043
    coat.add(rgb("#2C0B09"), 0.70 * ribs * smooth(0.007, 0.002, here))
    coat.add(rgb("#D77564"), 0.22 * ribs * smooth(0.005, 0.001, np.abs(here - 0.011)))
    coat.add(rgb("#231310"), 0.62 * smooth(0.45, 0.80, big))
    coat.add(rgb("#1D0F0C"), 0.60 * (smooth(0.490, 0.458, y) + smooth(1.022, 1.050, y)))
    # Where it splits at its lower end, the steel shows.
    chip = smooth(0.62, 0.70, clouds(some.place, 0.055, 53)) * smooth(0.055, 0.010, np.abs(y - 0.462))
    coat.add(rgb("#8B8F94"), 0.9 * chip)
    return coat.shade(0.45 + 0.55 * some.light)


def paint_end(some):
    """The end of the steel, with the hole to hang it on a nail."""
    coat = steel(some, "#6C7075", 37, 0.5)
    s, y = some.place[:, 0], some.place[:, 1]
    away, flat = np.hypot(s, y - HOLE[0]), np.abs(some.normal[:, 2]) > 0.9
    rust_on(coat, some, 0.5 * flat * smooth(0.034, 0.018, away))
    return coat.add(rgb("#0E0C0B"), flat * smooth(HOLE[1] + 0.002, HOLE[1] - 0.002, away))


SURFACES = {
    "head": paint_head,
    "jaw": paint_jaw,
    "screw": paint_screw,
    "shank": paint_shank,
    "grip": paint_grip,
    "end": paint_end,
}
