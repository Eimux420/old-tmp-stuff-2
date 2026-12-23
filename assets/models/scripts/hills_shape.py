"""The far hills at the horizon: three long ridges as simple sheets, and their two pictures, winter and summer.

python hills_shape.py [another folder than ../upload]   paints `hills_winter.png` and `hills_summer.png`. It needs no Blender.

A ridge is 2000 studs long, because no mesh in Roblox can be longer than 2048. It looks to minus z and has no back. Its
ends are low, so that the next one can stand in front of them. The zero point is in the middle of its foot, at the height
of the lake. Both seasons use the same mesh with another picture.
"""

import sys

sys.dont_write_bytecode = True

import os

import numpy as np

import land_today as t

LONG, FOOT, TOP = 2000, -60, 380
# The sheet of the pictures, and the strip of each ridge on it
WIDE, HIGH, STRIP = 1024, 512, 170
COLUMNS, ROWS = 24, 5
# Ridge: how high it is, how much its line goes up and down, its peaks as (place, how wide, how high), and where the trees end
RIDGES = {
    "hills_1": (120, 34, ((-420, 260, 55), (310, 330, 70)), 999, 1.0),
    "hills_2": (130, 26, ((-300, 250, 195), (40, 300, 92), (520, 240, 45)), 215, 7.0),
    "hills_3": (140, 40, ((60, 360, 105), (-640, 200, 45)), 235, 13.0),
}


def ridge(name, x):
    """The height of the upper line at places along the ridge."""
    base, rough, peaks, _, seed = RIDGES[name]
    x = np.asarray(x, float)
    line = base + rough * 2 * t.noise(x / 330, seed, 0.5) + rough * t.noise(x / 130, seed, 4.5)
    for at, wide, high in peaks:
        line = line + high * np.exp(-(((x - at) / wide) ** 2))
    return line * (0.42 + 0.58 * t.smooth((LONG / 2 - np.abs(x)) / 260))


def sheet(name):
    """The corners as rows (from the foot up) of columns: x, y and z."""
    seed = RIDGES[name][4]
    x = np.linspace(-LONG / 2, LONG / 2, COLUMNS + 1)
    x[1:-1] += 22 * t.noise(np.arange(1, COLUMNS) * 0.77, seed, 9.5)
    top, rows = ridge(name, x), []
    for k in range(ROWS + 1):
        part = k / ROWS
        # Spurs come forward between the valleys, more so in the middle of the slope.
        fold = 150 * t.noise(x / 210, seed + 0.3 * k, 6.5) * np.sin(np.pi * min(part + 0.15, 1))
        y = FOOT + (top - FOOT) * (1 - (1 - part) ** 1.25)
        rows.append(np.stack([x, y, 460 * part**1.15 + fold * (k > 0)], -1))
    return np.array(rows)


def spot(name, x, y):
    """The place on the picture, in parts of it, from its lower left."""
    k = list(RIDGES).index(name)
    down = k * STRIP + 2 + (TOP - y) / (TOP - FOOT) * (STRIP - 4)
    return (x + LONG / 2) / LONG * (1 - 4 / WIDE) + 2 / WIDE, 1 - down / HIGH


# ---------- the pictures ----------

SEASONS = {
    # The bare ground between the trees, the trees from dark to light, the bare tops, rock, and the light side
    "winter": ("#B9C8D8", ("#4B5D66", "#5A6D76", "#6B7F89", "#8EA1AE"), "#E2EAF3", "#8A97A4", "#EEF3F9"),
    "summer": ("#6C8052", ("#34503F", "#40604A", "#4C6E50", "#5E8058"), "#8C946A", "#87908F", "#A3AB80"),
}


def paint(season):
    from PIL import Image, ImageDraw

    def rgb(code):
        return np.array([int(code[i : i + 2], 16) for i in (1, 3, 5)], float)

    fine = 3
    floor, trees, fell, rock, light = SEASONS[season]
    whole = Image.new("RGB", (WIDE * fine, HIGH * fine), floor)
    for k, (name, (_, _, _, line, seed)) in enumerate(RIDGES.items()):
        wide, high = WIDE * fine, STRIP * fine
        x, y = np.meshgrid((np.arange(wide) + 0.5) / wide * LONG - LONG / 2, TOP - (np.arange(high) + 0.5) / high * (TOP - FOOT))
        spots = 0.5 + 0.6 * t.noise(x / 150, y / 90, seed + 0.3) + 0.4 * t.noise(x / 52, y / 40, seed + 1.7)
        ground = rgb(floor) + (rgb(light) - rgb(floor)) * np.clip(spots, 0, 1)[..., None] * 0.6
        # Over the trees it is bare. Dark rock shows in long slanting bands there.
        bare = t.smooth((y - line + 26 * t.noise(x / 60, seed, 2.2)) / 40)[..., None]
        band = np.clip(3.2 * (t.noise((x + 0.7 * y) / 85, (y - 0.3 * x) / 30, seed + 5.1) - 0.16), 0, 1)[..., None]
        top = rgb(fell) + (rgb(rock) - rgb(fell)) * band * 0.75
        ground = ground * (1 - bare) + top * bare
        strip = Image.fromarray(np.clip(ground, 0, 255).astype(np.uint8))
        pen, random = ImageDraw.Draw(strip), np.random.default_rng(int(seed) + 5)
        # The trees, row after row from the top down, so that the near ones stand in front
        for level in np.arange(TOP, FOOT - 20, -7.0):
            many = np.arange(-LONG / 2 - 10, LONG / 2 + 10, 9.0) + random.uniform(-6, 6, int((LONG + 20) / 9.0) + 1)[: len(np.arange(-LONG / 2 - 10, LONG / 2 + 10, 9.0))]
            open_ = t.noise(many / 120, np.full(len(many), level / 60), seed + 8.8)
            thin = np.clip((line - 12 - level) / 60, 0, 1)
            for a, gap in zip(many, open_):
                if random.uniform() > thin * (0.95 if gap < 0.22 else 0.15):
                    continue
                tall = random.uniform(17, 30) * (0.6 + 0.4 * thin)
                px, py, s = (a + LONG / 2) / LONG * wide, (TOP - level) / (TOP - FOOT) * high, wide / LONG
                colour = rgb(trees[min(int(random.exponential(1.1)), 3)]) * random.uniform(0.92, 1.08)
                # Far down it is misty.
                mist = 0.45 * np.clip((40 - level) / 110, 0, 1)
                colour = colour * (1 - mist) + rgb("#B5C4D0") * mist
                pen.polygon([(px - tall * 0.24 * s, py), (px, py - tall * high / (TOP - FOOT)), (px + tall * 0.24 * s, py)], fill=tuple(np.clip(colour, 0, 255).astype(int)))
        whole.paste(strip, (0, k * high))
    return whole.resize((WIDE, HIGH), Image.LANCZOS)


if __name__ == "__main__":
    here = os.path.dirname(os.path.abspath(__file__))
    folder = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(here), "upload")
    for season in SEASONS:
        paint(season).save(os.path.join(folder, f"hills_{season}.png"), optimize=True)
        print(f"hills_{season}.png")
