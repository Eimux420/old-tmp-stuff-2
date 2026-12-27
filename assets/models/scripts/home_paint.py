"""Paint for the furniture of the house (set 13): old pine, painted wood with chips, cloth, china and enamel.

The house is warm and lived in, so nothing here is new: paint is worn through where hands and feet go, and pine is pale there.
"""

import sys

sys.dont_write_bytecode = True

import numpy as np

import coats
from textures import Coat, clouds, noise, rgb, smooth

# The colours that several things share, so that they look like one home
CREAM, BLUE, RED = "#E6D9B4", "#54788A", "#93402F"
PINE, BROWN, INK = "#B88850", "#8A5A32", "#2E2620"
# The four beds of the crew. Whatever comes in fours has these colours, so everybody finds what is theirs.
CREW = ("#8E342C", "#34547C", "#566E46", "#B0843E")


def longest(some):
    """For each pixel the axis along which its board is longest. The grain runs there."""
    along = np.zeros(some.count, int)
    for chart in np.unique(some.chart):
        rows = some.chart == chart
        along[rows] = np.argmax(np.ptp(some.place[rows], axis=0))
    return along


def stretched(some, along, k=0.08):
    """The places, pressed together along the grain, so that spots become streaks."""
    return some.place * np.where(np.arange(3)[None, :] == along[:, None], k, 1.0)


def pine(some, base=PINE, seed=900, fine=0.08, worn=1.0, along=None):
    """Old wood: the lines of the years, a few knots, pale where it is rubbed, dark in the corners."""
    along = longest(some) if along is None else np.broadcast_to(along, some.count)
    coat = coats.grained(some, base, along, seed, fine)
    knots = noise(some.place * np.where(np.arange(3)[None, :] == along[:, None], 0.45, 1.0), 0.17, seed + 11)
    coat.add(rgb("#57351B"), 0.55 * smooth(0.90, 0.97, knots))
    coat.add(rgb("#F0D09A"), 0.32 * worn * smooth(0.50, 0.78, clouds(some.place, 0.55, seed + 1)))
    coat.add(rgb("#4A2E18"), 0.30 * smooth(0.56, 0.84, clouds(some.place, 0.36, seed + 2)))
    coat.add(rgb("#F3D6A6"), 0.55 * worn * smooth(0.035, 0.0, some.edge + 0.02 * knots))
    return coat.shade(0.42 + 0.58 * some.light)


def painted(some, base, seed, bare="#A47A4A", worn=1.0, dirt=1.0):
    """Wood that was painted long ago: soft streaks of the brush, chips on the edges, and hand marks."""
    along = longest(some)
    streaks = noise(stretched(some, along), 0.05, seed)
    spots = clouds(some.place, 0.60, seed + 1)
    coat = Coat(some, rgb(base) * (0.88 + 0.12 * streaks + 0.08 * spots)[:, None])
    wood = coats.grained(some, bare, along, seed + 2, 0.07).colour
    small = clouds(some.place, 0.15, seed + 3)
    near = some.edge + 0.11 * small
    # Around a bare place the paint is thin and pale.
    coat.add(np.clip(rgb(base) * 1.25, 0, 1), 0.45 * worn * smooth(0.105, 0.075, near))
    coat.add(wood, 0.92 * worn * smooth(0.070, 0.050, near))
    coat.add(wood, 0.80 * worn * smooth(0.77, 0.83, clouds(some.place, 0.24, seed + 5)))
    coat.add(rgb("#5A4830"), 0.20 * dirt * smooth(0.50, 0.85, clouds(some.place, 0.42, seed + 7)))
    coat.add(rgb("#4E3E2A"), 0.40 * dirt * smooth(0.85, 0.35, some.light + 0.25 * (spots - 0.5)))
    return coat.shade(0.45 + 0.55 * some.light)


def field(coat, far, deep=1.0, wide=0.035):
    """A sunk panel. `far` is below 0 inside of it, in studs. Its upper and its lower edge catch the light in another way."""
    coat.add(rgb("#1C140C"), 0.55 * deep * smooth(wide, wide * 0.2, np.abs(far)))
    return coat.add(rgb("#FFF6E0"), 0.35 * deep * smooth(wide, wide * 0.3, np.abs(far + 1.8 * wide)))


def cloth(some, base, seed, soft=0.45, fine=0.05):
    """Woven cloth with folds. The threads are only a hint, so that they do not flicker from far away."""
    fold = clouds(some.place, soft, seed)
    x, y, z = some.place.T
    thread = 0.5 + 0.25 * np.sin(x * 6.283 / fine) * np.sin(y * 6.283 / fine) + 0.25 * np.sin(z * 6.283 / fine)
    coat = Coat(some, np.broadcast_to(rgb(base) if isinstance(base, str) else base, (some.count, 3)) * (0.84 + 0.22 * fold + 0.10 * thread)[:, None])
    coat.add(rgb("#FFF3DC"), 0.12 * smooth(0.05, 0.0, some.edge))
    return coat.shade(0.40 + 0.60 * some.light)


def china(some, base="#EDE8DA", seed=940):
    """Glazed plates, jars and enamel: smooth, a little yellow, with small chips on the edge."""
    coat = Coat(some, rgb(base) * (0.93 + 0.09 * clouds(some.place, 0.4, seed))[:, None])
    coat.add((1, 1, 1), 0.40 * smooth(0.020, 0.0, some.edge))
    coat.add(rgb("#3A3A40"), 0.75 * smooth(0.028, 0.018, some.edge + 0.06 * clouds(some.place, 0.10, seed + 2)))
    return coat.shade(0.45 + 0.55 * some.light)


def glaze(some, base="#EFEBDD", seed=945, chips=0.0, black="#2B2C30"):
    """Thick white enamel on iron, as on a sink, a fridge or a pot: smooth and a little yellow. `chips` of it are off at the edges."""
    coat = Coat(some, rgb(base) * (0.95 + 0.06 * clouds(some.place, 0.9, seed))[:, None])
    coat.add((1, 1, 1), 0.35 * smooth(0.035, 0.0, some.edge))
    coat.add(rgb("#8C7A55"), 0.20 * smooth(0.12, 0.0, some.corner + 0.08 * clouds(some.place, 0.25, seed + 1)))
    near = some.edge + 0.16 * clouds(some.place, 0.24, seed + 2)
    coat.add(rgb("#8A5636"), 0.55 * chips * smooth(0.082, 0.066, near))
    coat.add(rgb(black), 0.92 * chips * smooth(0.066, 0.056, near))
    return coat.shade(0.45 + 0.55 * some.light)


def black_iron(some, seed=960):
    return coats.enamel(some, "#35353A", seed, 0.3)


def brass(some, seed=965):
    return coats.metal(some, "#B9954A", seed, rust=0.1)


SURFACES = {
    "cream": lambda some: painted(some, CREAM, 904), "blue": lambda some: painted(some, BLUE, 906),
    "dark": lambda some: painted(some, "#3A332B", 912, worn=0.4), "iron": black_iron, "brass": brass,
}
