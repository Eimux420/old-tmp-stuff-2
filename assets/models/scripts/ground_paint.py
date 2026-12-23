"""Paints the ten pictures of the ground, 512 x 512 pixels each. Every one meets itself on all sides without a seam.

python ground_paint.py [another folder than ../textures/ground] [snow_fresh,ice]

It needs no Blender. `STUDS` in `land_shape.py` says how many studs of ground one picture covers.
"""

import sys

sys.dont_write_bytecode = True

import os

import numpy as np
from PIL import Image, ImageDraw

from land_shape import STUDS

HERE = os.path.dirname(os.path.abspath(__file__))
PHOTOS = os.path.join(os.path.dirname(HERE), "textures", "photos")
SIZE, FINE = 512, 2
N = SIZE * FINE
V, U = np.mgrid[0:N, 0:N] / N + 0.5 / N


def rgb(code):
    return np.array([int(code[i : i + 2], 16) / 255 for i in (1, 3, 5)])


def smooth(low, high, x):
    s = np.clip((x - low) / (high - low), 0, 1)
    return s * s * (3 - 2 * s)


def chance(a, b, seed):
    a, b = np.asarray(a).astype(np.int64), np.asarray(b).astype(np.int64)
    h = (a * 374761393 + b * 668265263 + seed * 1440662683) & 0xFFFFFFFF
    h = ((h ^ (h >> 13)) * 1274126177) & 0xFFFFFFFF
    return ((h ^ (h >> 16)) & 0xFFFF) / 65535


def spots(across, down, seed, u=U, v=V):
    """Soft spots from 0 to 1, so many across and down the picture."""
    a, b = u * across, v * down
    a0, b0 = np.floor(a), np.floor(b)
    fa, fb = a - a0, b - b0
    fa, fb = fa * fa * (3 - 2 * fa), fb * fb * (3 - 2 * fb)
    p = [chance((a0 + i) % across, (b0 + j) % down, seed) for j in (0, 1) for i in (0, 1)]
    return (p[0] * (1 - fa) + p[1] * fa) * (1 - fb) + (p[2] * (1 - fa) + p[3] * fa) * fb


def clouds(count, seed, u=U, v=V):
    return 0.52 * spots(count, count, seed, u, v) + 0.28 * spots(count * 2, count * 2, seed + 1, u, v) + 0.20 * spots(count * 5, count * 5, seed + 2, u, v)


def stones(count, seed, loose=0.9, u=U, v=V):
    """A floor of stones: how far to the middle of the nearest one and to the one after it, its number, and the way to it."""
    a, b = u * count, v * count
    a0, b0 = np.floor(a), np.floor(b)
    first, second = np.full(a.shape, 9.0), np.full(a.shape, 9.0)
    number, east, south = np.zeros(a.shape), np.zeros(a.shape), np.zeros(a.shape)
    for i in range(-2, 3):
        for j in range(-2, 3):
            ca, cb = a0 + i, b0 + j
            x = ca + 0.5 + loose * (chance(ca % count, cb % count, seed) - 0.5) - a
            y = cb + 0.5 + loose * (chance(ca % count, cb % count, seed + 1) - 0.5) - b
            far = np.hypot(x, y)
            near = far < first
            second = np.where(near, first, np.minimum(second, far))
            number = np.where(near, chance(ca % count, cb % count, seed + 2), number)
            east, south, first = np.where(near, x, east), np.where(near, y, south), np.where(near, far, first)
    return first, second, number, east, south


def photo(name, times=1, shift=(0.0, 0.0)):
    """The light and dark of a photo, about 1. Two copies fade into each other, so that it has no seam."""
    a = np.asarray(Image.open(os.path.join(PHOTOS, name)).convert("RGB"), float) / 255 @ np.array([0.30, 0.59, 0.11])
    a = a / a.mean()
    high, wide = a.shape

    def at(u, v):
        return a[np.floor((v % 1) * high).astype(int) % high, np.floor((u % 1) * wide).astype(int) % wide]

    # The photo goes over the picture's edge in the second copy, where the first one has its own edge.
    one, two = at((U * times + shift[0]), (V * times + shift[1])), at(U * times + shift[0] + 0.5, V * times + shift[1] + 0.5)
    fx, fy = np.abs((U * times + shift[0]) % 1 - 0.5) * 2, np.abs((V * times + shift[1]) % 1 - 0.5) * 2
    k = smooth(0.55, 0.92, np.maximum(fx, fy))
    return one * (1 - k) + two * k


GRAIN = "granular_concrete_diff_1k.jpg"


def base(code, light=1.0):
    return rgb(code) * np.broadcast_to(light, U.shape)[..., None]


def over(picture, code, cover):
    k = np.clip(np.broadcast_to(cover, U.shape), 0, 1)[..., None]
    return picture * (1 - k) + (rgb(code) if isinstance(code, str) else code) * k


def relief(high, strength):
    """The light on a rough floor, with the sun in the north-west."""
    east = np.roll(high, -1, 1) - np.roll(high, 1, 1)
    south = np.roll(high, -1, 0) - np.roll(high, 1, 0)
    return 1 + strength * (east + south)


def strokes(count, seed, long, wide, turn=None, bend=0.0):
    """Many short lines, such as needles or grass, as one mask that goes on over the edges."""
    random = np.random.default_rng(seed)
    sheet = Image.new("L", (N, N), 0)
    pen = ImageDraw.Draw(sheet)
    for _ in range(count):
        x, y = random.uniform(0, N, 2)
        way = random.uniform(0, 2 * np.pi) if turn is None else random.normal(*turn)
        length, tone = long * random.uniform(0.6, 1.3) * N, int(random.uniform(120, 255))
        points = [(x, y)]
        for part in (1, 2, 3):
            way += random.normal(0, bend)
            points.append((points[-1][0] + np.cos(way) * length / 3, points[-1][1] + np.sin(way) * length / 3))
        for i in (-N, 0, N):
            for j in (-N, 0, N):
                moved = [(a + i, b + j) for a, b in points]
                if any(-9 < a < N + 9 and -9 < b < N + 9 for a, b in moved):
                    pen.line(moved, fill=tone, width=max(round(wide * N), 1))
    return np.asarray(sheet, float) / 255


# ---------- the pictures ----------


def snow_fresh():
    high = 1.2 * clouds(3, 5) + 0.35 * spots(7, 18, 9) + 0.10 * spots(64, 64, 11)
    done = base("#EDF2F8", np.clip(relief(high, 2.2), 0.94, 1.05))
    done = over(done, "#CBD9E9", 0.50 * smooth(0.55, 0.30, clouds(4, 5)))
    return over(done, "#FFFFFF", 0.7 * (chance(np.floor(U * 512), np.floor(V * 512), 3) > 0.996))


def snow_trodden():
    """Many boots went here: soles that lie over each other, and crumbs of snow between them."""
    random = np.random.default_rng(17)
    high = 0.5 * clouds(6, 21) + 0.12 * spots(70, 70, 22)
    for _ in range(64):
        x, y, way = random.uniform(0, 1), random.uniform(0, 1), random.uniform(0, 2 * np.pi)
        du, dv = (U - x + 0.5) % 1 - 0.5, (V - y + 0.5) % 1 - 0.5
        a, b = (du * np.cos(way) + dv * np.sin(way)) / 0.050, (-du * np.sin(way) + dv * np.cos(way)) / 0.021
        sole = np.maximum(np.hypot(a, b * (1.0 + 0.25 * (a < 0))), 0)
        ribs = 0.06 * np.sin(a * 26) * (sole < 0.85)
        dent = smooth(1.12, 0.80, sole)
        high = high * (1 - dent) + dent * (0.06 + ribs) + 0.10 * smooth(0.22, 0.0, np.abs(sole - 1.18))
    done = base("#DCE5EF", np.clip(relief(high, 1.0), 0.80, 1.10))
    done = over(done, "#A9BCD1", 0.55 * smooth(0.34, 0.05, high))
    return over(done, "#8F8A80", 0.22 * smooth(0.62, 0.80, clouds(5, 31)))


def snow_packed():
    """Snow that cars drove hard: polished icy places, sand from the plough, a few small lumps."""
    grain = photo(GRAIN, 2)
    done = base("#B9C6D4", 0.88 + 0.12 * grain)
    done = over(done, "#D9E2EB", 0.55 * smooth(0.45, 0.72, clouds(5, 41)))
    icy = smooth(0.50, 0.78, clouds(5, 47) + 0.08 * (spots(40, 40, 48) - 0.5))
    done = over(done, "#9DB2C6", 0.45 * icy)
    done = done * np.clip(relief(0.35 * clouds(9, 51) + 0.10 * spots(90, 90, 53), 1.6), 0.88, 1.08)[..., None]
    first, second, number, *_ = stones(74, 55)
    grit = (number > 0.72) * smooth(0.30, 0.18, first) * smooth(0.42, 0.60, clouds(5, 57))
    return over(done, "#6F6253", 0.75 * grit)


def ice():
    """Black lake ice with white cracks, bubbles, and snow that the wind left."""
    done = base("#7FA3B8", 0.93 + 0.14 * clouds(5, 61))
    done = over(done, "#5C879F", 0.40 * smooth(0.45, 0.80, clouds(5, 63)))
    bend_u, bend_v = U + 0.030 * (clouds(5, 65) - 0.5), V + 0.030 * (clouds(5, 66) - 0.5)
    for count, seed, wide, cover in ((3, 71, 0.020, 0.75), (7, 75, 0.016, 0.38)):
        first, second, *_ = stones(count, seed, 0.9, bend_u, bend_v)
        gap = second - first
        done = over(done, "#E4F0F6", cover * smooth(wide * 2.2, wide * 0.3, gap))
        done = over(done, "#BFD8E4", 0.30 * cover * smooth(wide * 9, 0, gap))
    first, _, number, *_ = stones(46, 81)
    done = over(done, "#D5E6EE", 0.55 * (number > 0.86) * smooth(0.34, 0.20, first) * smooth(0.45, 0.65, clouds(4, 83)))
    drift = smooth(0.50, 0.80, clouds(6, 85) + 0.16 * (spots(9, 34, 87) - 0.5))
    return over(done, "#DDE8F1", 0.50 * drift)


def asphalt():
    """Asphalt of 1978: worn grey, stones in it, cracks filled with tar, and dust."""
    grain = photo(GRAIN, 3)
    first, _, number, *_ = stones(120, 91)
    done = base("#53565B", (0.62 + 0.38 * grain) * (0.90 + 0.22 * clouds(4, 93)))
    done = over(done, "#8B8D8F", 0.55 * (number > 0.62) * smooth(0.42, 0.22, first))
    done = over(done, "#2C2E32", 0.45 * (number < 0.25) * smooth(0.45, 0.25, first))
    bend_u, bend_v = U + 0.05 * (clouds(7, 95) - 0.5), V + 0.05 * (clouds(7, 96) - 0.5)
    first, second, number, *_ = stones(3, 99, 0.9, bend_u, bend_v)
    gap = second - first
    done = over(done, "#1F2023", 0.75 * smooth(0.024, 0.008, gap) * smooth(0.42, 0.55, clouds(3, 97)))
    return over(done, "#8A8172", 0.22 * smooth(0.55, 0.80, clouds(6, 98)))


def pebbles(count, seed, code, colours, deep):
    first, second, number, east, south = stones(count, seed)
    gap = second - first
    dome = smooth(0.0, 0.38, gap)
    light = 0.62 + 0.46 * dome + 0.34 * (east + south) * dome
    tone = np.stack([np.interp(number, np.linspace(0, 1, len(colours)), [rgb(c)[k] for c in colours]) for k in range(3)], -1)
    return over(tone * light[..., None], code, deep * smooth(0.10, 0.0, gap)), gap, number


def gravel():
    big, gap, number = pebbles(24, 101, "#3E382F", ("#8E867A", "#A79C8A", "#77736E", "#B4A892", "#8A7B68"), 0.85)
    small, *_ = pebbles(62, 111, "#4A4238", ("#8D8272", "#9F9582", "#746C60", "#A3967F"), 0.6)
    k = (number > 0.45) * smooth(0.02, 0.07, gap)
    done = small * (1 - k[..., None]) + big * k[..., None]
    done = done * (0.86 + 0.28 * photo(GRAIN, 2))[..., None]
    return over(done, "#7A6A52", 0.30 * smooth(0.45, 0.75, clouds(4, 117)))


def grass():
    done = base("#4C6030", 0.75 + 0.5 * clouds(7, 121))
    for number, (code, cover) in enumerate((("#3A4A24", 0.8), ("#5F7A38", 0.8), ("#7B9446", 0.75), ("#93A458", 0.6))):
        done = over(done, code, cover * strokes(3600, 123 + number, 0.045, 0.0022, bend=0.25))
    done = over(done, "#A89A5C", 0.55 * strokes(1100, 131, 0.05, 0.002, bend=0.3) * smooth(0.40, 0.62, clouds(4, 133)))
    first, _, number, *_ = stones(26, 135)
    done = over(done, "#E9E3C8", 0.8 * (number > 0.965) * smooth(0.16, 0.10, first))
    return done * (0.88 + 0.24 * clouds(4, 137))[..., None]


def forest_floor():
    """Moss in cushions, with brown needles, a few twigs and dry leaves between them."""
    first, second, number, east, south = stones(13, 141, 1.0, U + 0.10 * (clouds(9, 142) - 0.5), V + 0.10 * (clouds(9, 143) - 0.5))
    dome = 0.55 + 0.45 * smooth(-0.1, 0.55, second - first)
    number, east, south = 0.35 * number + 0.65 * clouds(6, 144), 0.5 * east * dome, 0.5 * south * dome
    fuzz = 0.72 + 0.34 * spots(150, 150, 145) + 0.22 * spots(60, 60, 146)
    moss = (rgb("#465426") + (rgb("#71803A") - rgb("#465426")) * number[..., None]) * ((0.62 + 0.45 * dome + 0.22 * (east + south)) * fuzz)[..., None]
    done = over(moss, "#4B3826", 0.92 * smooth(0.60, 0.46, clouds(5, 147) + 0.12 * dome) * (0.75 + 0.25 * fuzz))
    done = over(done, "#8A6238", 0.75 * strokes(2600, 151, 0.020, 0.0018) * smooth(0.60, 0.42, clouds(5, 147)))
    done = over(done, "#5B4128", 0.7 * strokes(900, 153, 0.022, 0.0018))
    done = over(done, "#3A2A1C", 0.9 * strokes(26, 155, 0.13, 0.0055, bend=0.18))
    first, _, number, *_ = stones(18, 157)
    return over(done, "#9A7A3E", 0.75 * (number > 0.90) * smooth(0.26, 0.20, first))


def peat():
    done = base("#3B2B1E", 0.70 + 0.6 * clouds(6, 161)) * (0.72 + 0.28 * photo(GRAIN, 2))[..., None]
    done = over(done, "#5E452E", 0.55 * strokes(1700, 163, 0.05, 0.002, bend=0.4))
    done = over(done, "#1D1510", 0.70 * strokes(900, 165, 0.06, 0.0025, bend=0.4))
    done = done * np.clip(relief(0.8 * clouds(8, 169), 3.0), 0.72, 1.25)[..., None]
    wet = smooth(0.60, 0.68, clouds(4, 167))
    done = over(done, "#1B1A1A", 0.70 * wet)
    done = over(done, "#59666E", 0.30 * wet * smooth(0.45, 0.70, clouds(7, 168)))
    return over(done, "#6B7438", 0.65 * strokes(700, 171, 0.025, 0.002) * smooth(0.50, 0.38, clouds(4, 167)))


def sand():
    wave = V * 19 + 1.8 * clouds(3, 181) + 0.9 * clouds(7, 183)
    high = 0.5 + 0.5 * np.sin(2 * np.pi * wave) * smooth(0.36, 0.66, clouds(4, 184))
    done = base("#C6B08A", 0.92 + 0.10 * high + 0.10 * (photo(GRAIN, 4) - 1))
    done = over(done, "#A48C67", 0.35 * smooth(0.35, 0.0, high))
    done = over(done, "#E0CEA9", 0.35 * smooth(0.70, 1.0, high))
    first, _, number, *_ = stones(40, 187, 1.0, U + 0.012 * clouds(30, 185), V + 0.012 * clouds(30, 186))
    pebble = (number > 0.93) * smooth(0.0, 0.07, (number - 0.89) * 3 - first)
    done = over(done, "#77706A", 0.85 * pebble * (0.8 + 0.4 * number))
    return over(done, "#9C8660", 0.35 * smooth(0.52, 0.76, clouds(4, 189)))


def main():
    after = sys.argv[1:]
    folder = after[0] if after else os.path.join(os.path.dirname(HERE), "textures", "ground")
    os.makedirs(folder, exist_ok=True)
    for name in after[1].split(",") if len(after) > 1 else STUDS:
        pixels = np.clip(globals()[name](), 0, 1).reshape(SIZE, FINE, SIZE, FINE, 3).mean((1, 3))
        Image.fromarray(np.round(pixels * 255).astype(np.uint8)).save(os.path.join(folder, name + ".png"), optimize=True)
        print(name, "of", STUDS[name], "studs, middle colour", np.round(pixels.mean((0, 1)) * 255).astype(int).tolist())


if __name__ == "__main__":
    main()
