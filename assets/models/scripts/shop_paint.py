"""The strips for the walls and roofs of Mirja's shop, and what its painted signs need: brush letters and small pictures.

Boards, felt, bricks and snow are those of the farm (`farm_paint.py`), with colours of their own, so that the shop looks
as if the same hands had built it. All strips lie on one sheet, `shop_walls`.
"""

import sys

sys.dont_write_bytecode = True

import numpy as np

import farm_paint
import hall
from farm_paint import chance, grain, lying, shade, split
from hall import Strip
from textures import LETTERS, mix, noise, rgb, smooth

hall.STRIPS.update({
    "shop_sand": Strip("shop_walls", 190, 5.0, 20.0, True), "shop_front": Strip("shop_walls", 100, 2.8, 20.0),
    "shop_foot": Strip("shop_walls", 180, 5.0, 20.0), "shop_wall": Strip("shop_walls", 100, 5.0, 20.0, True),
    "shop_floor": Strip("shop_walls", 130, 5.0, 20.0, True), "shop_ceiling": Strip("shop_walls", 60, 2.5, 20.0, True),
    "shop_roof": Strip("shop_walls", 110, 5.0, 20.0, True), "shop_brick": Strip("shop_walls", 50, 2.4, 10.0, True),
    "shop_white": Strip("shop_walls", 32, 0.6, 12.0), "shop_blue": Strip("shop_walls", 32, 0.6, 12.0),
    "shop_snow": Strip("shop_walls", 28, 5.0, 20.0, True),
})
hall.lay_out()

BLUE, CREAM, RED = "#37566B", "#EFE6CF", "#A33226"


def sand(f):
    """The boards of the yellow house, in the sand colour of the grey shop. Bare wood keeps its grey."""
    colour = farm_paint.ochre(f)
    painted = smooth(0.40, 0.62, 1 - colour[:, 2] / np.maximum(colour[:, 0], 0.01))
    return mix(colour, colour * (rgb("#BE9C66") / rgb("#C6933F")), painted)


def front(f):
    """Upright boards in blue under the shop windows, splashed with old slush."""
    colour, _, _, _ = farm_paint.upright(f, BLUE, "#8C8272", 610, -0.06, wide=0.5, batten=0)
    return mix(colour, rgb("#8E949A"), 0.45 * smooth(1.1, 0.1, f.v + 0.5 * f.clouds(1.0, 0.6, 611)))


def inner(f, foot=False):
    """Painted walls of a shop: cream above, blue-grey boards below, and the dirt of many boots."""
    colour = shade(rgb("#E6DCC0"), 0.93 + 0.10 * f.clouds(4.0, 2.4, 620)) * (0.95 + 0.05 * f.photo("grain", 3))[:, None]
    if not foot:
        return colour
    number, left, right = split(f.u, 0.625)
    board = shade(rgb("#6F8B93"), (0.94 + 0.1 * chance(number % 32, 0, 621)) * grain(f, "v", 622) * (1 - 0.45 * smooth(0.035, 0.01, np.minimum(left, right))))
    board = mix(board, rgb("#4E4A42"), 0.45 * smooth(1.4, 0.4, f.v + 0.6 * f.clouds(1.2, 0.6, 623)))
    colour = mix(colour, board, f.v < 3.2)
    colour = mix(colour, shade(rgb("#EDE6D4"), grain(f, "u", 624)), (f.v < 0.5) | ((f.v > 3.0) & (f.v < 3.25)))
    for high in (0.5, 3.0, 3.25):
        colour = shade(colour, 1 - 0.45 * smooth(0.05, 0.0, np.abs(f.v - high)))
    return colour


def lino(f):
    """Squares of linoleum in two colours, laid long ago."""
    row, low, top = split(f.v, 1.25)
    number, left, right = split(f.u, 1.25)
    row, number = row % 4, number % 16
    colour = np.where(((row + number) % 2 == 0)[:, None], rgb("#CDBF9E"), rgb("#7E5248"))
    colour = shade(colour, (0.90 + 0.18 * chance(row, number, 630)) * (0.90 + 0.10 * f.photo("grain", 4)))
    colour = shade(colour, 1 - 0.4 * smooth(0.035, 0.01, np.minimum(np.minimum(low, top), np.minimum(left, right))))
    colour = mix(colour, rgb("#6B6156"), 0.40 * smooth(0.50, 0.80, f.clouds(2.6, 1.8, 631)))
    return mix(colour, rgb("#E2D9C6"), 0.18 * smooth(0.60, 0.72, f.clouds(0.9, 0.25, 632)))


farm_paint.RULES.update({
    "shop_sand": sand,
    "shop_front": front, "shop_foot": lambda f: inner(f, True), "shop_wall": inner, "shop_floor": lino,
    "shop_ceiling": farm_paint.ceiling, "shop_roof": farm_paint.tar, "shop_brick": farm_paint.brick,
    "shop_white": lambda f: farm_paint.white(f, "#EFEAE0", -0.05, 640), "shop_blue": lambda f: farm_paint.white(f, BLUE, -0.02, 641),
    "shop_snow": farm_paint.snow,
})


# ---------- painted by hand ----------

LETTERS.setdefault("J", (0.46, ".10,1 .46,1 .46,.2 .32,0 .12,0 0,.16"))
LETTERS.setdefault("'", (0.08, ".08,1 0,.74"))
LETTERS.setdefault("W", (0.86, "0,1 .2,0 .43,.7 .66,0 .86,1"))
LETTERS.setdefault("X", (0.6, "0,0 .6,1|0,1 .6,0"))
LETTERS.setdefault("9", (0.54, ".06,0 .34,.2 .54,.6 .54,.84 .38,1 .16,1 0,.84 0,.62 .16,.46 .38,.46 .54,.6"))
LETTERS.setdefault("&", (0.6, ".6,0 .1,.72 .12,.9 .26,1 .4,.88 .38,.7 0,.3 .04,.1 .2,0 .4,.06 .6,.4"))


def brush(x, y, words, high, stroke, gap=0.28, wobble=0.0, seed=1):
    """How far each place is inside words painted with a flat brush: strokes down are wide, strokes across are thin."""
    if wobble:
        places = np.stack([x, y, np.zeros(len(x))], 1)
        x = x + wobble * (noise(places, 0.9 * high, seed) - 0.5)
        y = y + wobble * (noise(places, 0.9 * high, seed + 1) - 0.5)
    best, left = np.full(len(x), -9.0), 0.0
    for letter in words:
        wide, lines = LETTERS[letter]
        for line in filter(None, lines.split("|")):
            points = [tuple(float(n) for n in p.split(",")) for p in line.split()]
            for (ax, ay), (bx, by) in zip(points, points[1:]):
                ax, bx, ay, by = (left + ax) * high, (left + bx) * high, ay * high, by * high
                wx, wy = bx - ax, by - ay
                long = wx * wx + wy * wy
                k = np.clip(((x - ax) * wx + (y - ay) * wy) / long, 0, 1)
                half = stroke / 2 * (0.62 + 0.38 * abs(wy) / long ** 0.5)
                best = np.maximum(best, half - np.hypot(x - ax - k * wx, y - ay - k * wy))
        left += wide + gap
    return best


def long_of(words, gap=0.28):
    return sum(LETTERS[c][0] + gap for c in words) - gap


def written(coat, x, y, words, high, stroke, colour, middle=True, cover=1.0, soft=0.02, **more):
    """Writes words on a coat. `x` and `y` count to the right and up from the words' middle, or from their left foot."""
    if middle:
        x, y = x + long_of(words, more.get("gap", 0.28)) * high / 2, y + high / 2
    return coat.add(rgb(colour), cover * smooth(-soft, soft, brush(x, y, words, high, stroke, **more)))


def cup(coat, x, y, size, colour, dark):
    """A cup of coffee with steam, `size` studs high."""
    x, y = x / size, y / size
    body = np.maximum(np.abs(x) - 0.30 - 0.10 * y, np.abs(y + 0.12) - 0.26)
    ring = np.abs(np.hypot(x - 0.40, y + 0.08) - 0.14) - 0.045
    plate = np.maximum(np.abs(x) - 0.52, np.abs(y + 0.46) - 0.045)
    for side in (-0.16, 0.0, 0.16):
        wave = np.abs(x - side - 0.05 * np.sin(y * 16 + side * 9)) - 0.026
        coat.add(rgb(colour), 0.75 * smooth(0.02, -0.01, np.maximum(wave, np.abs(y - 0.36) - 0.12)))
    coat.add(rgb(colour), smooth(0.015, -0.015, np.minimum(np.minimum(body, ring), plate)))
    return coat.add(rgb(dark), smooth(0.015, -0.015, np.maximum(np.abs(x) - 0.29, np.abs(y - 0.10) - 0.03)))


def bun(coat, x, y, size, colour, dark):
    """A cinnamon bun seen from above."""
    x, y = x / size, y / size
    r, turn = np.hypot(x, y), np.arctan2(y, x) / (2 * np.pi)
    coat.add(rgb(colour), smooth(0.015, -0.015, r - 0.46))
    swirl = np.abs((r / 0.155 - turn) % 1.0 - 0.5)
    return coat.add(rgb(dark), 0.9 * smooth(0.20, 0.12, swirl) * smooth(0.42, 0.40, r))
