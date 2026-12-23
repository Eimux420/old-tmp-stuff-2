"""Mirja's counter with the board for her samples, and the desk with the till at its end.

`counter` is the grey `CounterBlock`, 16 x 3.2 x 3 studs, and stands on the floor. `counter_shelf` is the grey `Shelf` with the
`FoodBoard` and its two posts (`_MirjasCounterSetup.luau`). Its zero point is the middle of the counter's top, like the attachment
`Counter`. The things on sale and their prices come from the game. `till_desk` is new, and stands at the counter's end.
"""

import sys

sys.dont_write_bytecode = True

import numpy as np

import coats
from shared import box, lathe, mirrored, post, prism
from shop_paint import CREAM, written
from textures import Coat, rgb, smooth


def twice(shapes):
    """Long things as two halves that share their pixels. `shapes` are the left halves. One that ends at x 0 grows together there."""
    done = []
    for shape in shapes:
        left = [f for f in shape if any(p.x < -1e-6 for p in f.points)]
        done += [left + mirrored(left)] if len(left) < len(shape) else [left, mirrored(left)]
    return done


def half(name, low, high, surface):
    return box(name, low, (0.0, *high[1:]), surface)


def body(name, x, high, z, top):
    """A counter: a foot, painted boards, and a wooden top. It fills its block and nothing more."""
    return twice([half(f"{name}foot", (-x + 0.12, 0, -z + 0.22), (0, 0.3, z - 0.12), "dark"),
                  half(f"{name}body", (-x + 0.1, 0.3, -z + 0.12), (0, high - top, z - 0.1), "panel"),
                  half(f"{name}top", (-x, high - top, -z), (0, high, z), "top")])


def till():
    """An old cash till. Its keys look to Mirja, on plus z."""
    side = [(0, 3.0, -0.65), (0, 3.0, 0.70), (0, 3.28, 0.70), (0, 3.42, 0.60), (0, 3.86, -0.05), (0, 4.10, -0.12), (0, 4.10, -0.55), (0, 3.95, -0.65)]
    # The desk is 3 studs high, and the drawer sticks out a little under the keys.
    return [prism("till", [(1.75, y, z) for _, y, z in side], (-1.35, 0, 0), "till"),
            box("shown", (0.72, 4.10, -0.45), (1.43, 4.42, -0.25), "shown"), box("drawer", (0.48, 3.04, 0.70), (1.67, 3.24, 0.76), "chrome")]


def build():
    shelf = twice([half("shelf", (-7.5, 0, 0.25), (0, 0.8, 1.45), "shelf"), half("food", (-7.5, 2.2, 0.25), (0, 2.4, 1.45), "shelf"),
                   box("post", (-7.5, 0.8, 0.70), (-7.2, 2.2, 1.0), "shelf")])
    jar = [lathe("jar", ((3.0, 0.17), (3.06, 0.21), (3.32, 0.21), (3.40, 0.15)), 10, (("jar", "strip", "sweets"),) * 3, at=(0.05, 0, -0.80), axis=(0, 1, 0), caps=(("foot", "sweets"), ("mouth", "sweets"))),
           post("lid", (0.05, 3.40, -0.80), (0, 1, 0), 0.18, 0.09, 10, "lid")]
    book = [box("book", (-0.75, 3.0, 0.20), (0.10, 3.09, 0.80), "book")]
    return {"meshes": {"Counter": body("c", 8.0, 3.2, 1.5, 0.2), "CounterShelf": shelf, "TillDesk": body("d", 2.0, 3.0, 1.2, 0.16) + till() + jar + book},
            "models": {"counter": ("Counter",), "counter_shelf": ("CounterShelf",), "till_desk": ("TillDesk",)},
            "points": {"counter": {"Counter": ((0.0, 3.2, 0.0), (0.0, 0.0, -1.0))}},
            "sizes": {"cbody.front": 0.8, "cbody.back": 0.25, "cbody.bottom": 0.02, "cbody.top": 0.02, "ctop.top": 0.6, "ctop.bottom": 0.02, "cfoot": 0.05, "ctop": 0.4,
                      "dbody.back": 0.3, "dbody.bottom": 0.02, "dbody.top": 0.02, "dtop.bottom": 0.02, "dfoot": 0.05, "dbody": 0.8, "dtop": 0.7,
                      "shelf.bottom": 0.02, "shelf.back": 0.3, "food.back": 0.3, "shelf": 0.6, "food": 0.6, "post": 0.5, "till.side": 1.6, "till": 1.2, "shown": 2.0, "jar": 1.7, "book": 1.3, "lid": 0.8}}


def panel(some):
    """The blue-grey boards of the walls once more, in frames, scuffed by many shoes."""
    x, y, z = some.place.T
    along = np.where(np.abs(some.normal[:, 0]) > 0.7, z, x)
    coat = coats.grained(some, "#5E7F8C", 1, 680, 0.08)
    far = np.maximum(np.abs((along + 1.0) % 2.0 - 1.0) - 0.78, np.abs(y - 1.65) - 1.05)
    coat.add(rgb("#13212A"), 0.55 * smooth(0.06, 0.0, np.abs(far)))
    coat.add(rgb("#C3D5DC"), 0.35 * smooth(0.04, 0.0, np.abs(far + 0.07)))
    worn = coats.clouds(some.place, 0.25, 681)
    coat.add(rgb("#8D7A60"), 0.7 * smooth(0.60, 0.72, worn + 0.30 * smooth(0.9, 0.3, y) - 0.08))
    return coat.shade(0.45 + 0.55 * some.light)


def top(some, base="#9A6A3E", seed=682):
    coat = coats.grained(some, base, 0, seed, 0.09)
    worn = coats.clouds(some.place * (0.6, 1, 1), 0.7, seed + 1)
    coat.add(rgb("#D3AE7C"), 0.45 * smooth(0.52, 0.75, worn))
    coat.add(rgb("#E3C497"), 0.55 * smooth(0.05, 0.0, some.edge))
    return coat.shade(0.5 + 0.5 * some.light)


def till_paint(some):
    """Green-grey enamel. The keys are painted on its slope."""
    x, y, z = some.place.T
    coat = coats.enamel(some, "#7C8C80", 684, 0.25)
    slope = (some.normal[:, 2] > 0.4) & (some.normal[:, 1] > 0.3)
    across, along = (x - 0.40) / 1.35, (y - 3.42) / 0.44
    a, b = across * 6 % 1, along * 4 % 1
    key = slope & (across > 0.02) & (across < 0.98) & (along > 0.03) & (along < 0.97)
    row = np.floor(across * 6)
    colour = np.where((row == 5)[:, None], rgb("#A33226"), np.where((row == 4)[:, None], rgb("#D8A24A"), rgb(CREAM)))
    coat.add(rgb("#1D2220"), 0.8 * key)
    return coat.add(colour, key * smooth(0.46, 0.36, np.maximum(np.abs(a - 0.5), np.abs(b - 0.5))))


def shown(some):
    x, y = some.place[:, 0], some.place[:, 1]
    coat = Coat(some, rgb("#23282A") * np.ones((some.count, 1)))
    for way in (-1, 1):
        face = some.normal[:, 2] * way > 0.7
        written(coat, np.where(face, (x - 1.075) * way, 99.0), y - 4.26, "0-00", 0.17, 0.035, "#F0B65A", soft=0.01)
    return coat


def sweets(some):
    spots = coats.noise(some.place, 0.075, 686)
    codes = np.stack([rgb(c) for c in ("#B23A32", "#E3B34B", "#EFE6CF", "#6F9A5C", "#D77A3A")])
    coat = Coat(some, codes[np.clip((spots * 7).astype(int) - 1, 0, 4)])
    coat.add(rgb("#C9DCE4"), 0.25 + 0.7 * smooth(3.27, 3.32, some.place[:, 1]))
    return coat.shade(0.6 + 0.4 * some.light)


def book(some):
    coat = Coat(some, rgb("#EDE7D3") * np.ones((some.count, 1)))
    lines = coats.lines(some.place[:, 2] / 0.09, 0.2) * (some.normal[:, 1] > 0.7) * (np.abs(some.place[:, 0] + 0.325) > 0.05)
    return coat.add(rgb("#5B6E8C"), 0.55 * lines).shade(0.6 + 0.4 * some.light)


SURFACES = {"panel": panel, "top": top, "shelf": lambda some: top(some, "#A97C4E", 688), "dark": lambda some: coats.enamel(some, "#3A3632", 690, 0.0),
            "till": till_paint, "shown": shown, "sweets": sweets, "book": book, "lid": lambda some: coats.enamel(some, "#A33226", 692, 0.1)}
