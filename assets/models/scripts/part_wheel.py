"""wheel_steel: a 155/80 R13 summer tyre from the barn on a white steel rim."""

import sys

sys.dont_write_bytecode = True

import math

import numpy as np
from mathutils import Vector

from coats import metal, photo, rust_on
from shared import lathe, post
from textures import Coat, clouds, grey, mix, noise, rgb, smooth


WHEEL_SIDES = 16
TYRE_WIDE, TYRE_HIGH = 0.29, 1.036
NUT_RING = 0.20


def build():
    """The outside looks to the right. A left wheel is the same one, turned half around."""
    tyre = lathe(
        "tyre",
        ((0.215, 0.625), (TYRE_WIDE, 0.83), (0.24, TYRE_HIGH), (-0.24, TYRE_HIGH), (-TYRE_WIDE, 0.62)),
        WHEEL_SIDES,
        (("side", "strip", "tyre_side"), ("side", "strip", "tyre_side"), ("tread", "strip", "tread"),
         ("back", "strip", "tyre_side"), ("bore", "strip", "rim_back")),
        closed=True, repeat=4,
    )
    # The back of the tyre shows the same picture as its front.
    front, back = (max(s.y for f in tyre if f.chart == c for s in f.spots) for c in ("tyre.side", "tyre.back"))
    for face in tyre:
        if face.chart == "tyre.back":
            face.chart = "tyre.side"
            face.spots = [Vector((s.x, front * (1 - s.y / back))) for s in face.spots]
    rim = lathe(
        "rim",
        ((0.0, 0.60), (0.255, 0.66), (0.25, 0.60), (0.02, 0.55), (0.15, 0.32)),
        WHEEL_SIDES,
        (("barrel", "strip", "rim_back"), ("face", "disc", "rim"), ("wall", "strip", "rim"),
         ("face", "disc", "rim")),
        caps=(("behind", "rim_back"), ("face", "rim")), repeat=4,
    )
    hub = post("hub", (0.14, 0, 0), (1, 0, 0), 0.115, 0.10, 8, "cap", end=0.09)
    nuts, bolts = [], []
    for k in range(4):
        a = math.tau * (k + 0.5) / 4
        y, z = NUT_RING * math.cos(a), NUT_RING * math.sin(a)
        nuts.append(post("nut", (0.14, y, z), (1, 0, 0), 0.058, 0.085, 6, "nut"))
        bolts.append((0.225, y, z))
    return {
        "meshes": {"Rim": [rim, hub, *nuts], "Tyre": [tyre]},
        "sizes": {"rim.face": 1.25, "rim.barrel": 0.18, "rim.behind": 0.7,
                  "tyre.bore": 0.2, "nut.foot": 0.2, "nut": 1.2, "hub.foot": 0.2, "rim.wall": 0.8},
        "bolts": bolts,
    }


def around(some, name, row, high, wide, tall, start):
    """A strip of a photo laid along a round chart, so that its two ends meet without a seam."""
    source = photo[name]
    u, v = some.spot[:, 0] / tall[0], some.spot[:, 1] / tall[1]
    shrink = wide / tall[0] / some.density
    x, y = start + u * wide, row + v * high
    here, before = source.at(x, y, shrink), source.at(x - wide, y, shrink)
    return mix(here, before, smooth(0.86, 1.0, u))


def rubber(some, strip, base, dust, power):
    """Old rubber: the light and dark of the photo on black, with road dust."""
    light = grey(strip) / grey(strip).mean()
    coat = Coat(some, rgb(base) * np.clip(light, 0.25, 2.4)[:, None] ** power)
    turn = np.arctan2(some.place[:, 2], some.place[:, 1]) * 4
    spots = clouds(np.stack([np.cos(turn), np.sin(turn), some.place[:, 0] * 2], 1), 0.7, 3)
    coat.add(rgb("#7A6E60"), dust * smooth(0.45, 0.8, spots))
    return coat.shade(0.45 + 0.55 * some.light)


QUARTER = math.tau * TYRE_HIGH / 4


def paint_tread(some):
    tall = (QUARTER, some.spot[:, 1].max())
    return rubber(some, around(some, "tyre", 692, 158, 521, tall, 230), "#3E3B38", 0.30, 0.75)


def paint_tyre_side(some):
    tall = (QUARTER, some.spot[:, 1].max())
    coat = rubber(some, around(some, "tyre", 575, 106, 401, tall, 80), "#383532", 0.22, 0.42)
    # Rings pressed into the rubber, each with a light and a dark side.
    r = np.hypot(some.place[:, 1], some.place[:, 2])
    for ring, wide in ((0.705, 0.012), (0.735, 0.007), (0.925, 0.012), (0.955, 0.007)):
        coat.add(rgb("#0E0D0C"), 0.75 * smooth(wide, 0.0, np.abs(r - ring)))
        coat.add(rgb("#8B857C"), 0.35 * smooth(wide, 0.0, np.abs(r - ring - wide * 1.6)))
    return coat


def slots(r, turn):
    """How far a pixel is from the eight slots that let air through to the brakes."""
    step = math.tau / 8
    off = (turn + step / 2) % step - step / 2
    return np.hypot(np.maximum(np.abs(off * r) - 0.055, 0), (r - 0.435)) - 0.032


def nuts(y, z):
    """How far a pixel is from the middle of the nearest nut."""
    turns = (math.tau * (k + 0.5) / 4 for k in range(4))
    return np.min([np.hypot(y - NUT_RING * math.cos(a), z - NUT_RING * math.sin(a)) for a in turns], axis=0)


def paint_rim(some):
    y, z = some.place[:, 1], some.place[:, 2]
    r, turn = np.hypot(y, z), np.arctan2(z, y)
    marks = grey(some.photo(photo["paint"], 2.4, (0.3, 0.2)))
    coat = Coat(some, rgb("#DDD8CB") * np.clip(marks / 0.255, 0.6, 1.25)[:, None])
    spots = clouds(some.place, 0.22, 11)
    slot = np.where(some.on("rim.face"), slots(r, turn), 9.0)
    coat.add(rgb("#6B4128"), 0.75 * smooth(0.055, 0.0, slot) * smooth(0.2, 0.6, spots))
    coat.add(rgb("#14110F"), smooth(0.006, -0.004, slot))
    # Brake dust and mud sit in the well, rust on the lip and around the nuts.
    coat.add(rgb("#6A5B4A"), 0.62 * smooth(0.92, 0.45, some.light) * (0.55 + 0.45 * spots))
    coat.add(rgb("#6A5B4A"), 0.30 * smooth(0.55, 0.85, spots))
    rust_on(coat, some, 0.85 * smooth(0.10, 0.05, nuts(y, z) + 0.05 * spots) * (some.place[:, 0] > 0.1))
    rust_on(coat, some, smooth(0.042, 0.004, some.edge + 0.045 * spots) * (r > 0.5))
    # The tyre's valve, halfway between two slots.
    way, face = math.radians(202.5), some.on("rim.face")
    valve = np.hypot(y - 0.495 * math.cos(way), z - 0.495 * math.sin(way))
    coat.add(rgb("#14110F"), 0.95 * face * smooth(0.034, 0.026, valve))
    coat.add(rgb("#8E8C88"), 0.9 * face * smooth(0.014, 0.008, valve))
    return coat.shade(0.35 + 0.65 * some.light)


def paint_rim_back(some):
    """Bare steel from behind: rust, the slots, the holes for the nuts and the big one for the hub."""
    y, z = some.place[:, 1], some.place[:, 2]
    r, turn = np.hypot(y, z), np.arctan2(z, y)
    behind = some.on("rim.behind")
    # A strip shows one quarter of the ring four times, so its spots run in a circle and meet at its ends.
    ring = np.stack([some.place[:, 0], 0.155 * np.cos(turn * 4), 0.155 * np.sin(turn * 4)], 1)
    where = np.where(behind[:, None], some.place, ring)
    grain = np.where(behind, grey(some.photo(photo["grain"], 2.0)) / 0.40, 1.0)
    coat = Coat(some, rgb("#77726A") * (grain * (0.75 + 0.5 * noise(where, 0.2, 5)))[:, None])
    rust_on(coat, some, 0.8 * smooth(0.35, 0.7, clouds(where, 0.3, 6)))
    coat.add(rgb("#1A1613"), 0.6 * behind * smooth(0.05, 0.0, np.abs(r - 0.33)))
    holes = np.minimum(np.minimum(slots(r, turn), nuts(y, z) - 0.035), r - 0.12)
    coat.add(rgb("#4A2A18"), 0.6 * behind * smooth(0.04, 0.0, holes))
    coat.add(rgb("#0B0A09"), behind * smooth(0.006, -0.006, holes))
    return coat.shade(0.3 + 0.7 * some.light)


SURFACES = {
    "tread": paint_tread,
    "tyre_side": paint_tyre_side,
    "rim": paint_rim,
    "rim_back": paint_rim_back,
    "cap": lambda some: metal(some, "#3A3A3C", 8, rust=0.35, shine=0.35),
}
