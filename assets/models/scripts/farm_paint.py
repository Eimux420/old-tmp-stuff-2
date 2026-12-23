"""Paints the strips of `hall.py`: boards, stones, tarred felt, wallpaper and snow. Every strip meets itself at its ends.

A rule gets `u` and `v`, the studs along and up for every pixel, and gives back colours from 0 to 1.
"""

import sys

sys.dont_write_bytecode = True

import numpy as np

from coats import photo
from hall import PAD, SHEET, STRIPS
from textures import grey, mix, rgb, smooth

FINE = 2


class Field:
    """The pixels of one strip, and noise that fits on itself at its ends."""

    def __init__(self, strip):
        self.strip = strip
        x, y = np.meshgrid((np.arange(SHEET * FINE) + 0.5) / FINE, (np.arange(strip.pixels * FINE) + 0.5) / FINE)
        self.shape = x.shape
        self.u = x.ravel() / SHEET * strip.long
        self.v = (strip.pixels - PAD - y.ravel()) / (strip.pixels - 2 * PAD) * strip.high

    def spots(self, wide, high, seed):
        """Soft spots of about that many studs, from 0 to 1."""
        nu, nv = max(round(self.strip.long / wide), 1), max(round(self.strip.high / high), 1)
        a, b = self.u / self.strip.long * nu, self.v / self.strip.high * nv
        a0, b0 = np.floor(a), np.floor(b)
        fa, fb = a - a0, b - b0
        fa, fb = fa * fa * (3 - 2 * fa), fb * fb * (3 - 2 * fb)
        total = 0.0
        for i in (0, 1):
            for j in (0, 1):
                value = chance((a0 + i) % nu, (b0 + j) % nv, seed)
                total = total + value * (fa if i else 1 - fa) * (fb if j else 1 - fb)
        return total

    def clouds(self, wide, high, seed):
        return 0.55 * self.spots(wide, high, seed) + 0.29 * self.spots(wide / 2.3, high / 2.3, seed + 1) + 0.16 * self.spots(wide / 5, high / 5, seed + 2)

    def photo(self, name, times):
        """The light and dark of a photo, about 1. It fits `times` along the strip."""
        source = photo[name]
        k = source.wide * times / self.strip.long
        return grey(source.at(self.u * k, -self.v * k, k / (SHEET * FINE / self.strip.long))) / grey(source.mean)


def chance(a, b, seed):
    """A number from 0 to 1 for every pair of whole numbers."""
    a, b = np.asarray(a).astype(np.int64), np.asarray(b).astype(np.int64)
    h = (a * 374761393 + b * 668265263 + seed * 1440662683) & 0xFFFFFFFF
    h = ((h ^ (h >> 13)) * 1274126177) & 0xFFFFFFFF
    return ((h ^ (h >> 16)) & 0xFFFF) / 65535


def shade(colour, k):
    return colour * np.asarray(k)[:, None]


def split(value, wide):
    """Which board a place is on, and how far it is from the board's two edges, in studs."""
    number = np.floor(value / wide)
    near = value - number * wide
    return number, near, wide - near


# ---------- wood ----------


def grain(f, along, seed):
    """Lines of the years, along u or up v, from about 0.8 to 1.2."""
    fine = f.spots(3.0, 0.05, seed) if along == "u" else f.spots(0.05, 2.5, seed)
    wide = f.spots(5.0, 0.16, seed + 1) if along == "u" else f.spots(0.16, 5.0, seed + 1)
    return 0.80 + 0.22 * fine + 0.18 * wide


def upright(f, base, bare, seed, wear, wide=20 / 24, batten=0.24):
    """Upright boards with a narrow board over every joint. Where the paint wore off, the `bare` wood shows."""
    number, left, right = split(f.u, wide)
    number = number % 24
    tone = 0.88 + 0.24 * chance(number, 0, seed)
    gone = f.clouds(0.5, 1.6, seed + 3) + 0.10 * f.spots(0.05, 1.2, seed + 6)
    wood = shade(rgb(bare), grain(f, "v", seed + 9) * tone)
    paint = shade(rgb(base), (0.90 + 0.10 * f.photo("grain", 4)) * tone * (0.93 + 0.14 * f.clouds(4.0, 2.5, seed + 5)) * (0.86 + 0.14 * grain(f, "v", seed)))
    # Around a bare place the paint is thin and pale.
    paint = mix(paint, wood, 0.30 * smooth(0.48 - wear, 0.70 - wear, gone))
    colour = mix(paint, wood, 0.85 * smooth(0.66 - wear, 0.80 - wear, gone))
    if batten:
        near = np.minimum(left, right)
        # The narrow board lies on top: a light edge on it, and its shadow beside it.
        colour = shade(colour, np.where(near < batten / 2, 1.07, 1.0) * (1 - 0.55 * smooth(batten / 2 + 0.10, batten / 2, near) * (near >= batten / 2)))
        colour = shade(colour, 1 + 0.18 * smooth(0.04, 0.0, np.abs(near - batten / 2 + 0.03)) * (near < batten / 2))
    else:
        colour = shade(colour, 1 - 0.7 * smooth(0.035, 0.01, np.minimum(left, right)))
    return colour, left, right, number


def nails(f, colour, left, right, heights, side=0.24):
    """Rusty nails, with a thin run of rust under each."""
    for high in heights:
        for x in (left - side, right - side):
            colour = mix(colour, rgb("#3A231A"), 0.85 * smooth(0.040, 0.022, np.hypot(x, f.v - high)))
            colour = mix(colour, rgb("#4A2A1C"), 0.30 * smooth(0.03, 0.0, np.abs(x)) * smooth(high - 0.55, high, f.v) * (f.v < high))
    return colour


def red(f, foot=False):
    colour, left, right, _ = upright(f, "#85342A", "#80695C", 3, -0.05)
    colour = nails(f, colour, left, right, (3.4,), 0.26)
    if foot:
        # Rain throws earth against the lower boards, and there the paint goes first.
        colour = mix(colour, shade(rgb("#7D7064"), grain(f, "v", 40)), 0.75 * smooth(2.2, 0.5, f.v + 1.5 * f.clouds(0.7, 0.9, 21)))
        colour = mix(colour, rgb("#4B4038"), 0.65 * smooth(1.4, 0.3, f.v + 0.9 * f.clouds(1.4, 0.5, 23)))
        colour = shade(colour, 0.72 + 0.28 * smooth(0.55, 0.95, f.v))
    return colour


def raw(f):
    """Bare boards that went brown and grey, with knots."""
    colour, left, right, number = upright(f, "#8F7252", "#806C56", 50, 0.10, batten=0)
    colour = shade(colour, grain(f, "v", 57) * 1.0)
    for k in range(1):
        high = 5.0 * chance(number, k, 61)
        side = 0.2 + 0.43 * chance(number, k, 62)
        d = np.hypot((left - side) / 0.07, (f.v - high) / 0.11)
        colour = mix(colour, rgb("#46301F"), 0.8 * smooth(1.25, 0.6, d))
    return mix(nails(f, colour, left, right, (1.2, 3.7), 0.15), colour, np.full(len(f.u), 0.45))


def lying(f, base, seed, rows, gap=0.7, spread=0.22, joint=6.7):
    """Boards that run along the strip, with a joint here and there."""
    high = f.strip.high / rows
    row, low, top = split(f.v, high)
    row = row % rows
    shift = f.u + chance(row, 1, seed) * joint
    count = round(f.strip.long / joint)
    piece, left, right = split(shift % f.strip.long, f.strip.long / count)
    tone = 1 - spread / 2 + spread * chance(row, piece, seed + 2)
    colour = shade(rgb(base), tone * grain(f, "u", seed + 4))
    line = smooth(0.045, 0.012, np.minimum(np.minimum(low, top), np.minimum(left, right)))
    return shade(colour, 1 - gap * line), row, low, top, np.minimum(left, right)


def worn(f):
    colour, _, low, top, end = lying(f, "#8C7860", 70, 5, spread=0.3)
    for y in (low, top):
        colour = mix(colour, rgb("#2E2722"), 0.8 * smooth(0.035, 0.02, np.hypot(end - 0.14, y - 0.18)))
    # Dust, and old oil from many years of tractors.
    colour = mix(colour, rgb("#A79A86"), 0.35 * smooth(0.45, 0.75, f.clouds(3.0, 2.5, 76)))
    colour = mix(colour, rgb("#2C241D"), 0.28 * smooth(0.55, 0.80, f.clouds(2.2, 1.7, 80)))
    return shade(colour, 0.92 + 0.08 * f.photo("grain", 3))


def beam(f, base="#6B5038", seed=90):
    colour = shade(rgb(base), grain(f, "u", seed) * (0.85 + 0.3 * f.clouds(2.4, 0.6, seed + 2)))
    edge = np.minimum(f.v, f.strip.high - f.v)
    colour = shade(colour, 1 + 0.25 * smooth(0.05, 0.01, edge))
    return mix(colour, rgb("#33261B"), 0.6 * smooth(0.02, 0.0, np.abs(f.v - 0.30 - 0.10 * (f.spots(2.0, 0.6, seed + 6) - 0.5))) * smooth(0.45, 0.6, f.spots(1.7, 0.6, seed + 4)))


def white(f, base="#E4E0D6", wear=0.0, seed=100):
    colour = shade(rgb(base), 0.90 + 0.12 * grain(f, "u", seed))
    edge = np.minimum(f.v, f.strip.high - f.v)
    gone = f.clouds(0.7, 0.14, seed + 3) + 0.25 * smooth(0.09, 0.0, edge)
    colour = mix(colour, shade(rgb("#8B7C6C"), grain(f, "u", seed + 5)), smooth(0.80 - wear, 0.90 - wear, gone))
    colour = mix(colour, rgb("#8D8475"), 0.35 * smooth(0.5, 0.85, f.clouds(1.6, 0.5, seed + 8)))
    return shade(colour, 0.80 + 0.20 * smooth(0.0, 0.05, edge))


# ---------- stone, felt, snow, iron ----------


def cells(f, wide, high, seed):
    """Stones of all shapes: which stone a place is on, and how far it is from the next one."""
    nu, nv = round(f.strip.long / wide), round(f.strip.high / high)
    a, b = f.u / f.strip.long * nu, f.v / f.strip.high * nv
    first, second, name = np.full(len(a), 9.0), np.full(len(a), 9.0), np.zeros(len(a))
    for i in (-1, 0, 1):
        for j in (-1, 0, 1):
            ca, cb = np.floor(a) + i, np.floor(b) + j
            ka, kb = ca % nu, cb % nv
            d = np.maximum(np.abs(a - ca - 0.25 - 0.5 * chance(ka, kb, seed)), np.abs(b - cb - 0.3 - 0.4 * chance(ka, kb, seed + 1))) * 0.6 + 0.4 * np.hypot(a - ca - 0.25 - 0.5 * chance(ka, kb, seed), b - cb - 0.3 - 0.4 * chance(ka, kb, seed + 1))
            near = d < first
            second = np.where(near, first, np.minimum(second, d))
            name = np.where(near, ka + 100 * kb, name)
            first = np.where(near, d, first)
    return name, second - first


def stone(f):
    name, gap = cells(f, 1.1, 0.6, 120)
    colour = shade(mix(rgb("#8A8680"), rgb("#74716F"), chance(name, 0, 124)), (0.85 + 0.3 * chance(name, 1, 125)) * (0.6 + 0.4 * f.photo("grain", 5)))
    colour = mix(colour, rgb("#6E7258"), 0.45 * smooth(0.55, 0.8, f.clouds(1.0, 0.4, 127)))
    return mix(colour, rgb("#3B3733"), 0.85 * smooth(0.16, 0.05, gap))


def tar(f):
    """Sheets of tarred felt, one over the other, with small stones in them, patches and some moss."""
    colour = shade(rgb("#4A484A"), 0.55 + 0.45 * f.photo("grain", 5))
    row, low, _ = split(f.v, 2.5)
    shift = (f.u + 3.1 * (row % 2)) % 20.0
    _, left, _ = split(shift, 20.0 / 3)
    colour = shade(colour, (0.94 + 0.12 * chance(row % 2, np.floor(shift / (20.0 / 3)), 141)) * (0.88 + 0.24 * f.clouds(2.5, 1.6, 142)))
    colour = shade(colour, 1 - 0.55 * smooth(0.10, 0.0, low) - 0.35 * smooth(0.08, 0.0, left))
    colour = shade(colour, 1 + 0.35 * smooth(0.04, 0.0, np.abs(low - 0.14)))
    return mix(colour, rgb("#5C5E4C"), 0.35 * smooth(0.58, 0.85, f.clouds(1.4, 0.9, 146) + 0.10 * smooth(0.5, 0.0, low)))


def snow(f):
    return mix(rgb("#F1F5F9"), rgb("#E3EBF2"), smooth(0.35, 0.85, f.clouds(1.2, 1.0, 150))) * (0.985 + 0.03 * f.spots(0.1, 0.4, 153))[:, None]


def iron(f):
    colour = shade(rgb("#3C3B3D"), 0.6 + 0.4 * f.photo("grain", 3))
    return mix(colour, rgb("#6B3F28"), 0.7 * smooth(0.52, 0.75, f.clouds(0.5, 0.2, 160)))


# ---------- the house ----------


def ochre(f):
    """Lying boards, each over the upper edge of the one below it, painted yellow long ago."""
    colour, row, low, top, end = lying(f, "#C6933F", 170, 8, gap=0.0, spread=0.12, joint=10.0)
    colour = shade(colour, 0.90 + 0.10 * f.photo("grain", 4))
    gone = f.clouds(1.6, 0.3, 175) + 0.14 * smooth(0.16, 0.0, low)
    colour = mix(colour, shade(rgb("#96866F"), grain(f, "u", 176)), 0.65 * smooth(0.68, 0.84, gone))
    colour = shade(colour, (1 - 0.55 * smooth(0.11, 0.0, top)) * (1 + 0.16 * smooth(0.06, 0.0, low)))
    return shade(colour, 1 - 0.5 * smooth(0.03, 0.01, end))


def paper(f):
    """Wallpaper from the seventies: soft stripes with leaves between them."""
    colour = np.broadcast_to(rgb("#DCCB9F"), (len(f.u), 3)).copy()
    number, left, right = split(f.u, 20 / 20)
    colour = mix(colour, rgb("#C9AE74"), 0.7 * smooth(0.10, 0.07, np.minimum(left, right)))
    side = left - 0.5
    for k, (turn, code) in enumerate(((1, "#B5743A"), (-1, "#8C8B4E"))):
        high = (f.v + 0.4 * k) % (5 / 6) - 0.42
        a = side - turn * 0.10
        along, across = 0.8 * high + 0.6 * turn * a, 0.8 * a - 0.6 * turn * high
        colour = mix(colour, rgb(code), 0.75 * smooth(1.05, 0.90, np.hypot(along / 0.17, across / 0.065)))
    colour = mix(colour, rgb("#8C8B4E"), 0.5 * smooth(0.022, 0.012, np.abs(side)))
    return shade(colour, 0.92 + 0.12 * f.clouds(3.0, 2.0, 182))


def room(f, foot=False):
    colour = paper(f)
    if not foot:
        # A moulding under the ceiling, which is 4.8 studs above the lower edge of this strip.
        wood = white(f, "#E9E3D2", -0.4, 185)
        colour = mix(shade(colour, 1 - 0.3 * smooth(0.25, 0.0, 4.35 - f.v) * (f.v < 4.35)), wood, f.v >= 4.35)
        return shade(colour, 1 - 0.35 * smooth(0.05, 0.0, np.abs(f.v - 4.62)))
    # Below the windows: painted boards between a skirting board and a rail.
    number, left, right = split(f.u, 0.5)
    board = shade(rgb("#7E9480"), (0.94 + 0.1 * chance(number % 40, 0, 186)) * grain(f, "v", 187) * (1 - 0.45 * smooth(0.035, 0.01, np.minimum(left, right))))
    board = mix(board, rgb("#5A5140"), 0.4 * smooth(1.3, 0.5, f.v + 0.5 * f.clouds(1.2, 0.6, 188)))
    colour = mix(colour, board, f.v < 3.0)
    wood = shade(rgb("#E4DCC8"), grain(f, "u", 189))
    colour = mix(colour, wood, (f.v < 0.55) | ((f.v > 2.85) & (f.v < 3.1)))
    for high in (0.55, 2.85, 3.1):
        colour = shade(colour, 1 - 0.45 * smooth(0.05, 0.0, np.abs(f.v - high)))
    return colour


def floor(f):
    colour, _, low, top, _ = lying(f, "#A97B49", 200, 6, gap=0.75, spread=0.2)
    colour = shade(colour, 0.94 + 0.12 * f.clouds(2.0, 1.4, 206))
    return mix(colour, rgb("#6A4A2C"), 0.35 * smooth(0.55, 0.8, f.clouds(2.6, 1.8, 208)))


def ceiling(f):
    colour, *_ = lying(f, "#D9D2C0", 210, 5, gap=0.45, spread=0.06, joint=10.0)
    return mix(colour, rgb("#B09A74"), 0.35 * smooth(0.6, 0.85, f.clouds(3.0, 1.2, 214)))


def tiles(f):
    """Old roof tiles, each a soft wave, in rows that lie over one another."""
    row, low, top = split(f.v, 1.25)
    number, left, right = split(f.u, 20.0 / 24)
    wave = np.sin(left / (20.0 / 24) * np.pi)
    tone = 0.80 + 0.36 * chance(number % 24, row % 4, 240)
    colour = shade(rgb("#7A4436"), tone * (0.66 + 0.42 * wave) * (0.7 + 0.3 * f.photo("grain", 5)))
    colour = shade(colour, (1 - 0.55 * smooth(0.22, 0.0, top)) * (1 + 0.20 * smooth(0.14, 0.03, low)))
    return mix(colour, rgb("#6A6B4C"), 0.5 * smooth(0.62, 0.8, f.clouds(1.6, 1.0, 243)))


def brick(f):
    row, low, top = split(f.v, 0.4)
    number, left, right = split((f.u + 0.5 * (row % 2)) % 10.0, 1.0)
    colour = mix(rgb("#8A4A38"), rgb("#6E3A2E"), chance(row % 6, number, 220))
    colour = shade(colour, 0.6 + 0.4 * f.photo("grain", 3))
    colour = mix(colour, rgb("#A39A8E"), smooth(0.055, 0.03, np.minimum(np.minimum(low, top), np.minimum(left, right))))
    return mix(colour, rgb("#2B2624"), 0.4 * smooth(0.5, 0.8, f.clouds(1.4, 0.8, 223)))


RULES = {
    "red_foot": lambda f: red(f, True), "red": red, "tar": tar, "raw": raw, "worn": worn, "stone": stone, "white": white,
    "beam": beam, "iron": iron, "snow": snow, "ochre": ochre, "room_foot": lambda f: room(f, True), "room": room,
    "tiles": tiles, "dark": lambda f: shade(rgb("#2B343A"), 0.8 + 0.4 * f.spots(3.0, 1.0, 250)),
    "floor": floor, "ceiling": ceiling, "brick": brick, "trim": lambda f: white(f, "#EFEAE0", -0.05, 230),
}


def sheet(name, rules=RULES):
    """The finished pixels of a sheet. A rule may add a fourth column: how much it covers the colour of the part."""
    pixels = np.ones((SHEET, SHEET, 4))
    for label, strip in STRIPS.items():
        if strip.sheet == name:
            field = Field(strip)
            colour = np.clip(rules[label](field), 0, 1)
            colour = colour.reshape(strip.pixels, FINE, SHEET, FINE, -1).mean((1, 3))
            pixels[strip.top : strip.top + strip.pixels, :, : colour.shape[-1]] = colour
    return pixels if pixels[..., 3].min() < 1 else pixels[..., :3]
