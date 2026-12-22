"""Paint rules for materials that any part can have: car paint, chrome, metals, leather.

A rule gets some pixels (`Some` in textures.py) and gives back a `Coat`. Numbers like 0.03 are studs.
"""

import sys

sys.dont_write_bytecode = True

import functools
import math
import os

import numpy as np

from shared import MODELS
from textures import Coat, Photo, clouds, grey, noise, rgb, smooth

PHOTOS = {
    "paint": "green_metal_rust_diff_1k.jpg",
    "rust": "rust_coarse_01_diff_1k.jpg",
    "grain": "granular_concrete_diff_1k.jpg",
    "tyre": "old_tyre_diff_1k.jpg",
    "rubber": "rubber_tiles_diff_1k.jpg",
    "leather": "brown_leather_albedo_1k.jpg",
    "sky": "winter_lake_01_1k.hdr",
}


class Photos(dict):
    """Opens a photo when a rule first asks for it."""

    def __missing__(self, name):
        self[name] = Photo(os.path.join(MODELS, "textures", "photos", PHOTOS[name]))
        return self[name]


photo = Photos()


def rust_on(coat, some, cover):
    """Rust with the colours of the photo."""
    colour = np.clip(some.photo(photo["rust"], 2.2) * 1.05, 0, 1)
    return coat.add(colour, cover)


def metal(some, base, seed, rust=0.4, shine=0.25):
    """Bare or dull metal: the photo's fine grain, bright worn edges, some rust."""
    grain = grey(some.photo(photo["grain"], 1.6, (seed * 0.31, seed * 0.17))) / 0.40
    coat = Coat(some, rgb(base) * np.clip(grain, 0.7, 1.3)[:, None])
    coat.add((1, 1, 1), shine * smooth(0.02, 0.0, some.edge))
    rust_on(coat, some, rust * smooth(0.45, 0.75, clouds(some.place, 0.16, seed)))
    return coat.shade(0.35 + 0.65 * some.light)


def oily(some, base, seed):
    """Cast metal that lived beside an engine: grain, oil in the corners, bright edges."""
    grain = (grey(some.photo(photo["grain"], 4.0, (seed * 0.23, seed * 0.41))) / 0.40) ** 0.7
    spots = clouds(some.place, 0.24, seed)
    coat = Coat(some, rgb(base) * (np.clip(grain, 0.7, 1.3) * (0.82 + 0.36 * spots))[:, None])
    coat.add((1, 1, 1), 0.34 * smooth(0.02, 0.0, some.edge))
    coat.add(rgb("#3B2C1C"), 0.6 * smooth(0.95, 0.35, some.light + 0.25 * (spots - 0.5)))
    coat.add(rgb("#4A3723"), 0.3 * smooth(0.55, 0.85, spots))
    return coat.shade(0.4 + 0.6 * some.light)


def car_paint(some, seed=1, rust=1.0, wide=4.2, deep=0.8):
    """The body colour, worn. See-through, so that the part's own colour in Roblox shows.

    Only what the years added is painted: faded places, stains, thin scratches, chips and rust.
    `deep` is how strong the marks of the photo can get, for each pixel or for all.
    """
    source = photo["paint"]
    marks = some.photo(source, wide, (seed * 0.37, seed * 0.59))
    light = grey(marks) / grey(source.mean)
    spots = clouds(some.place, 0.30, seed * 10)
    coat = Coat(some)
    # Sun and frost fade what looks up. The photo gives stains and scratches.
    faded = smooth(0.25, 0.8, clouds(some.place, 1.3, seed)) * (0.06 + 0.10 * (some.normal[:, 1] > 0.6))
    coat.add(rgb("#F4E8DA"), faded)
    coat.add(rgb("#1A1410"), 0.95 * np.clip(1 - light, 0, deep))
    coat.add(rgb("#FBF3E8"), 0.75 * np.clip(light - 1, 0, deep))
    coat.add(np.clip(marks * 1.15, 0, 1), rust * np.minimum(deep / 0.8, 1) * smooth(0.005, 0.09, marks[:, 0] - marks[:, 1]))
    # Dirt in the corners, then edges: a light line where the paint wore thin, and rusty chips.
    coat.add(rgb("#4E3F30"), 0.55 * smooth(0.92, 0.35, some.light + 0.3 * (spots - 0.5)))
    coat.add(rgb("#FBF3E8"), 0.28 * smooth(0.028, 0.004, some.edge))
    rust_on(coat, some, rust * smooth(0.030, 0.006, some.edge + 0.075 * spots))
    return coat.shade(0.5 + 0.5 * some.light)


# What polished chrome shows from below to above: dark ground, snow, a line of trees, the sky.
GLEAM = ((-1.0, "#4B4A49"), (-0.6, "#8B8A87"), (-0.2, "#C2C1BD"), (-0.07, "#B4B5B4"), (0.0, "#2C3034"),
         (0.08, "#363E45"), (0.2, "#71808C"), (0.45, "#AEBCC6"), (0.75, "#D9E1E5"), (1.0, "#B9C6CF"))


def gleam(t):
    places, codes = zip(*GLEAM)
    table = np.array([rgb(code) for code in codes])
    return np.stack([np.interp(t, places, table[:, k]) for k in range(3)], 1)


def chrome(some):
    """Chrome with the line between snow and sky painted into it, because a plain texture can't mirror."""
    y, rise = some.place[:, 1], np.zeros(some.count)
    for chart in np.unique(some.chart):
        rows = some.chart == chart
        low, high = y[rows].min(), y[rows].max()
        rise[rows] = (2 * y[rows] - low - high) / max(high - low, 0.02)
    spots = clouds(some.place, 0.10, 27)
    coat = Coat(some, gleam(0.55 * some.normal[:, 1] + 0.42 * rise + 0.10 * (spots - 0.5)))
    coat.add((1, 1, 1), 0.35 * smooth(0.016, 0.0, some.edge))
    coat.add(rgb("#6A5140"), 0.4 * smooth(0.62, 0.85, spots))
    rust_on(coat, some, 0.6 * smooth(0.024, 0.004, some.edge + 0.06 * spots))
    return coat.shade(0.4 + 0.6 * some.light)


class Sky:
    """The photo of the winter lake as a mirror sees it."""

    def __init__(self):
        a = photo["sky"].levels[3]
        # Bright light turns into screen colours, soft at the top end.
        a = a / (np.percentile(grey(a), 70) * 1.25)
        self.a = np.clip(a / (1 + a * 0.35), 0, 1) ** (1 / 2.2)

    def at(self, ways):
        high, wide = self.a.shape[:2]
        x = (np.arctan2(ways[:, 0], -ways[:, 2]) / math.tau + 0.5) * wide
        y = np.arccos(np.clip(ways[:, 1], -1, 1)) / math.pi * high
        x0, y0 = np.floor(x - 0.5).astype(int), np.clip(np.floor(y - 0.5).astype(int), 0, high - 2)
        fx, fy = (x - 0.5 - x0)[:, None], np.clip(y - 0.5 - y0, 0, 1)[:, None]
        a, b = x0 % wide, (x0 + 1) % wide
        return (self.a[y0, a] * (1 - fx) + self.a[y0, b] * fx) * (1 - fy) + (
            self.a[y0 + 1, a] * (1 - fx) + self.a[y0 + 1, b] * fx
        ) * fy


@functools.cache
def sky():
    return Sky()


def hexagon(a, b, r, turn=0.0):
    """How far each place is inside a six-sided bolt head. Outside it is below 0."""
    ways = [(math.cos(k * math.pi / 3 + turn), math.sin(k * math.pi / 3 + turn)) for k in range(3)]
    return r - np.max([np.abs(a * c + b * s) for c, s in ways], axis=0)


def leather(some, seed=6, base="#7A4B26"):
    """Brown vinyl with the grain of the leather photo, paler where people touched it."""
    source = photo["leather"]
    grain = some.photo(source, 2.6, (seed * 0.27, seed * 0.19)) / source.mean
    spots = clouds(some.place, 0.5, seed)
    coat = Coat(some, rgb(base) * np.clip(grey(grain), 0.55, 1.6)[:, None] * (0.85 + 0.3 * spots)[:, None])
    coat.add(rgb("#C39A6B"), 0.30 * smooth(0.05, 0.0, some.edge))
    coat.add(rgb("#2A1B10"), 0.35 * smooth(0.55, 0.85, clouds(some.place, 0.23, seed + 4)))
    return coat.shade(0.35 + 0.65 * some.light)


def grey_coat(code):
    """One plain colour with soft shadows, for a part that is not painted yet."""
    return lambda some: Coat(some, rgb(code)).shade(0.35 + 0.65 * some.light)


def enamel(some, base, seed, rust=0.6):
    """Thick paint on a part under the car: dull, dusty in places, and chipped to rust along its edges."""
    grain = grey(some.photo(photo["grain"], 3.0, (seed * 0.29, seed * 0.13))) / 0.40
    spots = clouds(some.place, 0.13, seed)
    coat = Coat(some, rgb(base) * (np.clip(grain, 0.8, 1.2) * (0.85 + 0.3 * spots))[:, None])
    coat.add(rgb("#8A7C69"), 0.30 * smooth(0.45, 0.85, clouds(some.place, 0.31, seed + 3)))
    rust_on(coat, some, rust * smooth(0.030, 0.008, some.edge + 0.055 * spots))
    rust_on(coat, some, rust * smooth(0.66, 0.80, spots))
    return coat.shade(0.35 + 0.65 * some.light)


def soft_rubber(some, base="#2A2B2D", seed=31):
    """Black rubber gone grey, with dust on what looks up."""
    grain = grey(some.photo(photo["rubber"], 9.0, (seed * 0.17, 1.4))) / 0.13
    spots = clouds(some.place, 0.14, seed)
    coat = Coat(some, rgb(base) * np.clip(grain, 0.7, 1.4)[:, None])
    coat.add(rgb("#8B8A86"), 0.40 * smooth(0.020, 0.0, some.edge + 0.018 * spots))
    coat.add(rgb("#8A7C69"), 0.35 * smooth(0.4, 0.8, spots) * (0.35 + 0.65 * (some.normal[:, 1] > 0.6)))
    return coat.shade(0.35 + 0.65 * some.light)


def grained(some, base, along, seed, fine=0.05):
    """Wood. `along` says for each pixel along which axis (0, 1, 2) its grain runs."""
    stretch = np.where(np.arange(3)[None, :] == np.broadcast_to(along, some.count)[:, None], 0.07, 1.0)
    p = some.place * stretch
    # The lines of the years wander, so they come from soft spots that are cut into bands.
    bands = 0.5 + 0.5 * np.sin(clouds(p, fine * 4, seed) * 34)
    fibre = noise(p, fine * 0.35, seed + 5)
    return Coat(some, rgb(base) * (0.72 + 0.26 * bands + 0.30 * fibre)[:, None])


def lines(value, wide):
    """1 on thin lines where `value` is a whole number, else 0. `wide` is a part of the distance between two."""
    return smooth(wide, wide * 0.5, np.abs(value - np.round(value)))


COMMON = {
    "paint": car_paint,
    "chrome": chrome,
    "nut": lambda some: metal(some, "#8C8A86", 7, rust=0.75),
    "steel": lambda some: metal(some, "#6E7074", 10, rust=0.7),
}
