"""The new shape of the land: hills, hollows, two frozen streams and the banks of the lake, on top of `land_today.py`.

The land is today's land plus a `lift`. The lift is a sheet of points, 32 studs apart, that a soft curve runs through
(a cubic B-spline). Where the points around a place are 0, the land there is today's to the last digit. So roads, farms
and the village can't move.
"""

import sys

sys.dont_write_bytecode = True

import functools

import numpy as np

import land_today as t
from land_today import at, noise, smooth

STEP = 32
# The first point of the sheet, and how many there are to the east and to the south. One row more on each side.
X0, Z0, COLUMNS, ROWS = -16 * 256 - STEP, -27 * 256 - STEP, 163, 147
# Up to here from a road, a yard or the village nothing changes.
KEEP = 40
# Hills with a place of their own: middle, how wide, how much higher
HILLS = ((at(3690, 390), 270, 62), (at(4330, 420), 210, 34), (at(2620, 380), 230, 40), (at(1700, 640), 240, 46), (at(1560, 1420), 200, 34),
         (at(560, 1330), 250, 58), (at(1230, 2060), 190, 36), (at(330, 2690), 210, 44), (at(400, 3400), 230, 66), (at(1130, 3420), 170, 38),
         (at(820, 4560), 230, 48), (at(1560, 4470), 210, 44), (at(3080, 1270), 200, 30))
# Low open places between them: middle, how wide, how much of the hill goes
HOLLOWS = ((at(2230, 560), 170, 0.8), (at(3330, 690), 130, 0.7), (at(700, 1700), 90, 0.5), (at(1010, 3660), 110, 0.8), (at(430, 3080), 100, 0.8),
           (at(1120, 2480), 130, 0.7), (at(2450, 1130), 150, 0.7),
           # From the village street and from the first farm you see the lake.
           (at(3860, 1330), 330, 1.0), (at(1420, 2760), 190, 1.0))
# Frozen streams, from the hills down to the lake. No road lies in their way.
STREAMS = {
    "Koivupuro": [at(*p) for p in ((985, 2290), (1010, 2370), (1075, 2425), (1130, 2500), (1225, 2520), (1300, 2575), (1390, 2560), (1480, 2590), (1580, 2580), (1700, 2600))],
    "Myllypuro": [at(*p) for p in ((3020, 1130), (3110, 1200), (3215, 1195), (3300, 1260), (3410, 1265), (3490, 1335), (3580, 1350), (3650, 1430), (3700, 1520), (3730, 1620))],
}
HALF, BANK, DEEP = 8, 30, 3.0
# How high the water of a stream freezes where it meets the lake: like the beach
MOUTH = t.ICE + 0.4


def spline(sheet, x, z):
    """The soft sheet at some places."""
    a, b = (np.asarray(x, float) - X0) / STEP, (np.asarray(z, float) - Z0) / STEP
    i, j = np.floor(a).astype(int), np.floor(b).astype(int)

    def parts(f):
        return ((1 - f) ** 3 / 6, (3 * f**3 - 6 * f**2 + 4) / 6, (-3 * f**3 + 3 * f**2 + 3 * f + 1) / 6, f**3 / 6)

    total = 0.0
    for m, p in enumerate(parts(a - i)):
        for n, q in enumerate(parts(b - j)):
            total = total + p * q * sheet[np.clip(i + m - 1, 0, COLUMNS - 1), np.clip(j + n - 1, 0, ROWS - 1)]
    return total


@functools.cache
def brooks():
    """Each stream as places 24 studs apart, without their heights."""
    return {name: np.array([step[0] for step in t.walk(points, 24)]) for name, points in STREAMS.items()}


def from_line(x, z, line):
    """Studs to a line of places, and where on it that is, counted in places."""
    x, z = np.asarray(x, float), np.asarray(z, float)
    best, where = np.full(x.shape, np.inf), np.zeros(x.shape)
    for k, (a, b) in enumerate(zip(line, line[1:])):
        way = b - a
        part = np.clip(((x - a[0]) * way[0] + (z - a[1]) * way[1]) / (way @ way), 0, 1)
        far = np.hypot(x - a[0] - part * way[0], z - a[1] - part * way[1])
        where = np.where(far < best, k + part, where)
        best = np.minimum(best, far)
    return best, where


@functools.cache
def lift():
    """The sheet of points."""
    x, z = np.meshgrid(X0 + STEP * np.arange(COLUMNS), Z0 + STEP * np.arange(ROWS), indexing="ij")
    d, inland = t.get_distance(x, z), t.get_inland(x, z)
    wide = 0.5 + noise(x / 330, z / 330, 21.7)
    begins = 62 + 34 * np.clip(0.5 + 1.2 * noise(x / 240, z / 240, 3.1), 0, 1)
    rise = smooth((d - begins) / (120 + 170 * np.clip(wide, 0, 1)))
    # Long ridges, hills on them, and knolls on those
    ridge = 1 - np.abs(np.clip(2.1 * noise(x / 520 + 0.35 * noise(x / 300, z / 300, 8.8), z / 430, 12.4), -1, 1))
    hills = 7 + 26 * ridge**1.6 + 21 * np.clip(0.45 + noise(x / 200, z / 200, 7.3), 0, 1) + 9 * noise(x / 95, z / 95, 2.6)
    for (mx, mz), far, high in HILLS:
        hills = hills + high * np.exp(-((np.hypot(x - mx, z - mz) / far * 1.55) ** 2))
    for (mx, mz), far, part in HOLLOWS:
        hills = hills * (1 - part * np.exp(-((np.hypot(x - mx, z - mz) / far * 1.4) ** 2)))
    # Where the land ends it is high, so nobody looks over its edge.
    hills = hills + 16 * smooth((d - 330) / 130)
    # The lake lies open. Its banks are steep in some places and flat in others.
    steep = np.clip(0.5 + 1.7 * noise(x / 260, z / 260, 31.3), 0, 1)
    hills = hills * smooth((inland - 30) / (110 + 190 * (1 - steep)))
    for line in brooks().values():
        far, where = from_line(x, z, line)
        down = where / (len(line) - 1)
        hills = hills * (1 - (0.45 + 0.4 * down) * np.exp(-((far / (75 + 45 * down)) ** 2)))
    values = rise * np.maximum(hills, 0)
    # A point counts only when no place near a road feels it.
    near = np.full(x.shape, np.inf)
    for east in range(-64, 65, 16):
        for south in range(-64, 65, 16):
            near = np.minimum(near, t.get_distance(x + east, z + south))
    values[near < KEEP] = 0
    # The file keeps steps of a twentieth of a stud.
    return np.round(np.clip(values, 0, 200) * 20) / 20


def hill_height(x, z):
    """The land without its streams."""
    inland = t.get_inland(x, z)
    return t.base_height(x, z) + spline(lift(), x, z) * smooth(inland / 24)


@functools.cache
def streams():
    """Each stream as rows of x, z and the height of its ice. It only ever goes down."""
    made = {}
    for name, line in brooks().items():
        ground = hill_height(line[:, 0], line[:, 1])
        level = np.minimum.accumulate(np.maximum(ground - DEEP, MOUTH))
        # Softer than the ground above it, but still downward
        for _ in range(6):
            level[1:-1] = (level[:-2] + 2 * level[1:-1] + level[2:]) / 4
        level = np.minimum.accumulate(np.minimum(level, np.maximum(ground - 1.0, MOUTH)))
        made[name] = np.round(np.column_stack([line, level]), 2)
    return made


def on_stream(x, z):
    """Studs to the middle of the nearest stream, and how high its ice lies there."""
    best, level = np.full(np.shape(x), np.inf), np.zeros(np.shape(x))
    for rows in streams().values():
        far, where = from_line(x, z, rows[:, :2])
        high = np.interp(where, np.arange(len(rows)), rows[:, 2])
        level, best = np.where(far < best, high, level), np.minimum(best, far)
    return best, level


def height(x, z):
    """The new land."""
    x, z = np.asarray(x, float), np.asarray(z, float)
    land = hill_height(x, z)
    far, level = on_stream(x, z)
    cut = level + (land - level) * smooth((far - HALF) / BANK)
    return np.where((far < HALF + BANK) & (t.get_inland(x, z) > 0), np.minimum(land, cut), land)


# ---------- the kinds of ground that are not roads, by file 06, section 12.3 ----------

# How many studs of ground each picture of `ground_paint.py` covers
STUDS = {"snow_fresh": 24, "snow_trodden": 12, "snow_packed": 20, "ice": 28, "asphalt": 14, "gravel": 10, "grass": 12, "forest_floor": 14,
         "peat": 14, "sand": 14}
KINDS = {"F": "ForestFloor", "G": "Field", "B": "Bog", "S": "Shore", "L": "Shore"}


@functools.cache
def kinds():
    """One letter for each point of the sheet."""
    x, z = np.meshgrid(X0 + STEP * np.arange(COLUMNS), Z0 + STEP * np.arange(ROWS), indexing="ij")
    d, inland = t.get_distance(x, z), t.get_inland(x, z)
    made = np.full(x.shape, "F")
    made[d < 46 + 24 * noise(x / 60, z / 60, 5.1)] = "G"
    for area in t.FIELDS:
        made[t.inside(x, z, area, 70) > 0] = "G"
    # Meadows in the hollows and along the streams, where no forest grows
    for (mx, mz), far, part in HOLLOWS:
        made[np.hypot(x - mx, z - mz) + 60 * noise(x / 80, z / 80, 6.2) < (0.62 if part < 1 else 0.95) * far] = "G"
    made[on_stream(x, z)[0] < 34] = "G"
    made[t.inside(x, z, t.BOG, 60) > 0] = "B"
    made[inland < 34] = "S"
    made[inland < 0] = "L"
    return made


if __name__ == "__main__":
    # A quick look from above: python land_shape.py <picture>
    from PIL import Image

    s = 8
    x, z = np.meshgrid(np.arange(X0, X0 + STEP * COLUMNS, s) + s / 2, np.arange(Z0, Z0 + STEP * ROWS, s) + s / 2)
    h, d = height(x, z), t.get_distance(x, z)
    gz, gx = np.gradient(h, s)
    light = np.clip(0.62 + (-gx * 0.6 - gz * 0.6) * 0.9, 0, 1.15) / np.sqrt(1 + gx**2 + gz**2)
    tint = np.stack([0.55 + h / 300, 0.62 + h / 330, 0.72 + h / 420], -1)
    colour = tint * light[..., None] * 1.25
    colour[t.get_inland(x, z) < 0] = (0.55, 0.72, 0.85)
    colour[on_stream(x, z)[0] < HALF] = (0.45, 0.7, 0.9)
    for width, steps in t.road_steps().values():
        colour[t.nearest(x, z, [p[0] for p in steps]) < width / 2 + 1] = (0.95, 0.5, 0.2)
    land = {c for c in t.tiles()}
    off = np.array([[(int(a // 256), int(b // 256)) not in land for a, b in zip(*r)] for r in zip(x[::32, ::32], z[::32, ::32])]) if False else None
    outside = np.ones(x.shape, bool)
    for c, r in land:
        outside[(x // 256 == c) & (z // 256 == r)] = False
    colour[outside] *= 0.45
    Image.fromarray((np.clip(colour, 0, 1) * 255).astype(np.uint8)).save(sys.argv[1])
    inside_land = ~outside & (t.get_inland(x, z) > 0)
    slope = np.degrees(np.arctan(np.hypot(gx, gz)))
    print("height", h[inside_land].min().round(1), h[inside_land].max().round(1), "slope 50/90/99/max", np.percentile(slope[inside_land], [50, 90, 99, 100]).round(0))
    print("on roads the same:", np.abs(h - t.base_height(x, z))[(d < KEEP) & (t.get_inland(x, z) > 0)].max())
    for name, rows in streams().items():
        print(name, len(rows), "from", rows[0, 2], "to", rows[-1, 2], "nearest road", t.get_distance(rows[:, 0], rows[:, 1]).min().round(0))
