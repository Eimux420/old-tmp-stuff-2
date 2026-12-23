"""The land of the grey map as numbers: the same sums as `_Ground.luau`, `Roads.luau`, `RoadCurve.luau` and
`MapCatalog.luau`, for whole arrays of places at once. `check_land.py` compares them with the game's own code.

A place is x (east) and z (south) in studs of the world. Heights are studs too.
"""

import sys

sys.dont_write_bytecode = True

import functools

import numpy as np

TILE, REACH, LATTICE = 256, 520, 32
VILLAGE_HEIGHT, WATER, ICE = 6, 0, 1


def at(east, north):
    """The numbers of file 03 as a place."""
    return (east - 4000, -north - 2000)


VILLAGE = (at(4000, 900), (760, 330))
ROADS = {
    "Loop": (30, [at(*p) for p in (
        (4350, 905), (4000, 900), (3650, 905), (3300, 935), (2950, 900), (2600, 865), (2200, 905), (1800, 960), (1450, 1080),
        (1180, 1300), (960, 1560), (810, 1880), (735, 2230), (710, 2600), (725, 2950), (760, 3300), (850, 3640), (965, 3930),
        (1090, 4180), (1230, 4400))]),
    "F1": (18, [at(*p) for p in ((717, 2841), (800, 2830), (920, 2802), (1040, 2790), (1110, 2790))]),
    "F2": (18, [at(*p) for p in ((1042, 4090), (960, 4096), (840, 4130), (740, 4144), (650, 4140), (580, 4140))]),
}
# Middle, size and height of a farm's plot, and the size of its yard
PLOTS = ((at(1190, 2790), (300, 260), 7, (170, 130)), (at(500, 4140), (300, 260), 9, (170, 130)))
LAKE = (at(4000, 3200), (2600, 1700))
BOG = (at(1650, 1750), (350, 300))
FIELDS = ((at(4000, 900), (520, 300)), (at(2350, 800), (330, 190)), (at(1190, 2790), (290, 260)),
          (at(500, 4140), (220, 200)), (at(560, 2300), (170, 260)))

HASH = np.array([
    151, 160, 137, 91, 90, 15, 131, 13, 201, 95, 96, 53, 194, 233, 7, 225, 140, 36, 103, 30, 69, 142, 8, 99, 37, 240, 21, 10, 23,
    190, 6, 148, 247, 120, 234, 75, 0, 26, 197, 62, 94, 252, 219, 203, 117, 35, 11, 32, 57, 177, 33, 88, 237, 149, 56, 87, 174, 20,
    125, 136, 171, 168, 68, 175, 74, 165, 71, 134, 139, 48, 27, 166, 77, 146, 158, 231, 83, 111, 229, 122, 60, 211, 133, 230, 220,
    105, 92, 41, 55, 46, 245, 40, 244, 102, 143, 54, 65, 25, 63, 161, 1, 216, 80, 73, 209, 76, 132, 187, 208, 89, 18, 169, 200, 196,
    135, 130, 116, 188, 159, 86, 164, 100, 109, 198, 173, 186, 3, 64, 52, 217, 226, 250, 124, 123, 5, 202, 38, 147, 118, 126, 255,
    82, 85, 212, 207, 206, 59, 227, 47, 16, 58, 17, 182, 189, 28, 42, 223, 183, 170, 213, 119, 248, 152, 2, 44, 154, 163, 70, 221,
    153, 101, 155, 167, 43, 172, 9, 129, 22, 39, 253, 19, 98, 108, 110, 79, 113, 224, 232, 178, 185, 112, 104, 218, 246, 97, 228,
    251, 34, 242, 193, 238, 210, 144, 12, 191, 179, 162, 241, 81, 51, 145, 235, 249, 14, 239, 107, 49, 192, 214, 31, 181, 199, 106,
    157, 184, 84, 204, 176, 115, 121, 50, 45, 127, 4, 150, 254, 138, 236, 205, 93, 222, 114, 67, 29, 24, 72, 243, 141, 128, 195, 78,
    66, 215, 61, 156, 180, 151])
WAYS = np.array([(1, 1, 0), (-1, 1, 0), (1, -1, 0), (-1, -1, 0), (1, 0, 1), (-1, 0, 1), (1, 0, -1), (-1, 0, -1), (0, 1, 1), (0, -1, 1),
                 (0, 1, -1), (0, -1, -1), (1, 1, 0), (0, -1, 1), (-1, 1, 0), (0, -1, -1)])


def noise(x, y, z):
    """Luau's `math.noise`, from about -1 to 1."""
    x, y = np.broadcast_arrays(np.asarray(x, float), np.asarray(y, float))
    z = np.full(x.shape, float(z))
    cells = [np.floor(v).astype(np.int64) for v in (x, y, z)]
    fx, fy, fz = (v - c for v, c in zip((x, y, z), cells))
    xi, yi, zi = (c & 255 for c in cells)
    u, v, w = (f * f * f * (f * (f * 6 - 15) + 10) for f in (fx, fy, fz))
    a, b = (HASH[xi] + yi) & 255, (HASH[xi + 1] + yi) & 255
    corners = [(HASH[a] + zi) & 255, (HASH[b] + zi) & 255, (HASH[a + 1] + zi) & 255, (HASH[b + 1] + zi) & 255]

    def way(h, dx, dy, dz):
        g = WAYS[HASH[h] & 15]
        return g[..., 0] * (fx - dx) + g[..., 1] * (fy - dy) + g[..., 2] * (fz - dz)

    def blend(k, p, q):
        return p + k * (q - p)

    layers = []
    for dz in (0, 1):
        n = [way(c + dz, dx, dy, dz) for c, (dx, dy) in zip(corners, ((0, 0), (1, 0), (0, 1), (1, 1)))]
        layers.append(blend(v, blend(u, n[0], n[1]), blend(u, n[2], n[3])))
    return blend(w, *layers)


def smooth(t):
    t = np.clip(t, 0, 1)
    return t * t * (3 - 2 * t)


def walk(points, gap):
    """`RoadCurve.walk`: places, ways and studs along."""
    points = [np.array(p, float) for p in points]
    steps, along, last, way = [[points[0], None, 0.0]], 0.0, points[0], None

    def bend(before, start, end, after, t):
        first, second = end - before, 2 * before - 5 * start + 4 * end - after
        third = 3 * start - before - 3 * end + after
        ahead = first + 2 * second * t + 3 * third * t * t
        return 0.5 * (2 * start + first * t + second * t * t + third * t**3), ahead / np.hypot(*ahead)

    for i in range(len(points) - 1):
        start, end = points[i], points[i + 1]
        before, after = points[i - 1] if i else start, points[i + 2] if i + 2 < len(points) else end
        count = max(int(np.ceil(np.hypot(*(end - start)) / 2)), 1)
        if i == 0:
            steps[0][1] = bend(before, start, end, after, 0)[1]
        for number in range(1, count + 1):
            place, new = bend(before, start, end, after, number / count)
            length = np.hypot(*(place - last))
            while len(steps) * gap <= along + length:
                wanted = len(steps) * gap
                steps.append([last + (place - last) * ((wanted - along) / length), new, float(wanted)])
            along += length
            last, way = place, new
    if along - steps[-1][2] > 0.01:
        steps.append([last, way, along])
    return steps


@functools.cache
def road_steps():
    return {name: (width, walk(points, 8)) for name, (width, points) in ROADS.items()}


def from_box(x, z, middle, size):
    return np.hypot(np.maximum(np.abs(x - middle[0]) - size[0] / 2, 0), np.maximum(np.abs(z - middle[1]) - size[1] / 2, 0))


def nearest(x, z, places):
    """Studs to the nearest of some places."""
    x, z = np.asarray(x, float), np.asarray(z, float)
    best = np.full(x.size, np.inf)
    fx, fz = x.ravel(), z.ravel()
    for part in np.array_split(np.asarray(places, float), max(len(places) // 64, 1)):
        best = np.minimum(best, np.hypot(fx[:, None] - part[None, :, 0], fz[:, None] - part[None, :, 1]).min(1))
    return best.reshape(x.shape)


@functools.cache
def lattice():
    """The rough distance to roads, plots and village, every 32 studs."""
    columns, rows = np.arange(-200, 60), np.arange(-260, -40)
    x, z = np.meshgrid(columns * LATTICE, rows * LATTICE, indexing="ij")
    every = [step[0] for _, steps in road_steps().values() for step in steps]
    distance = nearest(x, z, every[::4])
    for middle, size in (VILLAGE, *((p[0], p[1]) for p in PLOTS)):
        distance = np.minimum(distance, from_box(x, z, middle, size))
    return distance


def get_distance(x, z):
    a, b = np.asarray(x) / LATTICE, np.asarray(z) / LATTICE
    i, j = np.floor(a).astype(int), np.floor(b).astype(int)
    p, q, grid = a - i, b - j, lattice()
    # Further out than the sheet goes nothing is built.
    i, j = np.clip(i + 200, 0, 258), np.clip(j + 260, 0, 218)
    return (grid[i, j] * (1 - p) + grid[i + 1, j] * p) * (1 - q) + (grid[i, j + 1] * (1 - p) + grid[i + 1, j + 1] * p) * q


def inside(x, z, area, uneven):
    (mx, mz), (rx, rz) = area
    part = np.maximum(np.hypot((x - mx) / rx, (z - mz) / rz), 0.01)
    return np.hypot(x - mx, z - mz) * (1 / part - 1) + uneven * noise(x / 90, z / 90, 1.9)


def get_inland(x, z):
    """Studs from the shore, over land. On the lake it is below 0."""
    return -inside(x, z, LAKE, 40)


def base_height(x, z, hills=False):
    """The height today. Without `hills` it leaves out the grey hills, and `land.json` puts the new ones there."""
    distance, inland = get_distance(x, z), get_inland(x, z)
    height = VILLAGE_HEIGHT + 3.5 * np.clip(1.6 * noise(x / 420, z / 420, 1.3), -1, 1)
    height = height + (VILLAGE_HEIGHT - height) * (1 - smooth(from_box(x, z, *VILLAGE) / 220))
    for middle, size, level, _ in PLOTS:
        height = height + (level - height) * (1 - smooth(from_box(x, z, middle, size) / 90))
    if hills:
        rise = smooth((distance - 80) / 260) * smooth((inland - 60) / 260)
        height = height + rise * (16 + 34 * (0.5 + noise(x / 190, z / 190, 7.3)))
    beach = height + (ICE + 0.4 - height) * (1 - smooth(inland / 80))
    return np.where(inland < 0, WATER + (-18 - WATER) * smooth(-inland / 90), beach)


@functools.cache
def tiles():
    """The pieces of land that the game builds, as (column, row)."""
    points = np.array([p for _, road in ROADS.values() for p in road])
    low, high = points.min(0) - REACH, points.max(0) + REACH
    found = []
    for column in range(int(low[0] // TILE), int(high[0] // TILE) + 1):
        for row in range(int(low[1] // TILE), int(high[1] // TILE) + 1):
            if get_distance((column + 0.5) * TILE, (row + 0.5) * TILE) < REACH:
                found.append((column, row))
    return found
