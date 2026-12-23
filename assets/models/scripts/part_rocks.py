"""Rocks for the land: four boulders and two pieces of rock face, each with its snow as a mesh of its own.

A stone is what is left of a block after some flat cuts, like the flat broken sides of real granite. The snow on it is the
same stone once more, a little bigger, thicker on top, and cut off at its lower edge.

The zero point is on the ground, in the middle. Every rock goes on under the ground, for land that is not flat. A rock face
looks to minus z. Its back is plainer, but it is there, so it can stand free too. Only the feet are open, in the ground.
"""

import sys

sys.dont_write_bytecode = True

import numpy as np
from mathutils import Vector

from coats import photo
from shared import Face, flat, outward
from textures import Coat, clouds, grey, noise, rgb, smooth


def cut(polygons, normal, far):
    """The part of a closed convex body on this side of a plane, or None when nothing is cut off."""
    kept, rim = [], []
    for polygon in polygons:
        side = [p @ normal - far for p in polygon]
        new = []
        for k, p in enumerate(polygon):
            j = (k + 1) % len(polygon)
            if side[k] <= 1e-9:
                new.append(p)
            if (side[k] < -1e-9 and side[j] > 1e-9) or (side[k] > 1e-9 and side[j] < -1e-9):
                q = p + (polygon[j] - p) * (side[k] / (side[k] - side[j]))
                new.append(q)
                rim.append(q)
        if len(new) >= 3:
            kept.append(new)
    if len(rim) < 6:
        return None
    middle = sum(rim) / len(rim)
    one = np.cross(normal, (0.31, 0.83, 0.47))
    one /= np.linalg.norm(one)
    two = np.cross(normal, one)
    ring = []
    for q in sorted(rim, key=lambda q: np.arctan2((q - middle) @ two, (q - middle) @ one)):
        if not ring or np.linalg.norm(q - ring[-1]) > 1e-6:
            ring.append(q)
    if np.linalg.norm(ring[0] - ring[-1]) < 1e-6:
        ring.pop()
    return [*kept, ring]


def block(low, high):
    (a, b, c), (d, e, f) = low, high
    p = [np.array(v, float) for v in ((a, b, c), (d, b, c), (d, e, c), (a, e, c), (a, b, f), (d, b, f), (d, e, f), (a, e, f))]
    return [[p[k] for k in side] for side in ((0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (3, 7, 6, 2), (0, 4, 7, 3), (1, 2, 6, 5))]


def shortest(polygons):
    return min(np.linalg.norm(a - b) for q in polygons for a, b in zip(q, q[1:] + q[:1]))


def unit(v):
    return np.asarray(v, float) / np.linalg.norm(v)


def stone(middle, half, planes, seed, least, up=(0.80, 1.0)):
    """A stone and the planes that made it. A cut that would leave a splinter is left out."""
    random = np.random.default_rng(seed)
    middle, half = np.array(middle, float), np.array(half, float)
    body, used = block(middle - half * 1.02, middle + half * 1.02), []
    for normal, far in ((unit(s), 1.02) for s in np.vstack([np.eye(3), -np.eye(3)])):
        used.append((normal, normal @ middle + far * np.abs(normal) @ half))
    tries = 0
    while planes and tries < 600:
        tries += 1
        normal = unit(random.normal(size=3) / half**0.5)
        far = np.linalg.norm(normal * half) * random.uniform(*up)
        if any(normal @ n > 0.93 for n, _ in used[6:]):
            continue
        new = cut(body, normal, normal @ middle + far)
        if new and shortest(new) > least:
            body, planes = new, planes - 1
            used.append((normal, normal @ middle + far))
    return body, used


def snow_on(body, used, thick, share, seed, lean=0.42):
    """The snow on a stone. It reaches down to `share` of the stone's height."""
    random = np.random.default_rng(seed)
    corners = np.array([p for q in body for p in q])
    low, high = corners.min(0) - 2, corners.max(0) + 2
    made = block(low, high)
    for normal, far in used:
        rise = max(normal[1], 0.0)
        new = cut(made, normal, far + 0.10 + (thick - 0.10) * rise**1.5)
        made = new or made
    # Soft shoulders between the top and the sides
    for turn in np.arange(5) * 2 * np.pi / 5 + random.uniform(0, 1):
        normal = unit((np.cos(turn), 1.0, np.sin(turn)))
        reach = max(p @ normal for q in made for p in q)
        # Never into the stone, or its corner would look out of the snow
        new = cut(made, normal, max(reach - random.uniform(0.5, 0.9) * thick, (corners @ normal).max() + 0.08))
        if new and shortest(new) > 0.08:
            made = new
    base = corners[:, 1].min() + share * np.ptp(corners[:, 1])
    down = unit((random.uniform(-lean, lean), -1, random.uniform(-lean, lean)))
    middle = corners.mean(0)
    new = cut(made, down, down @ np.array([middle[0], base, middle[2]]))
    return new or made


def faces(name, polygons, surface, hidden=lambda normal, top: False):
    """The body as a shape. What nobody can see is called `hide`, gets few pixels and no triangles."""
    shape = []
    for k, polygon in enumerate(polygons):
        points = [Vector(p) for p in polygon]
        middle = np.mean([np.mean(q, 0) for q in polygons], 0)
        normal = Face(points, [], "", "").normal()
        if normal.dot(points[0] - Vector(middle)) < 0:
            points.reverse()
            normal = -normal
        chart = f"{'hide.' if hidden(normal, max(p.y for p in points)) else 'back.' if normal.z > 0.6 else ''}{name}.{k}"
        shape.append(Face(points, flat(points, normal), chart, surface))
    return outward(shape)


# Boulder: half its size, how deep it lies in the ground, its cuts, seed, the shortest edge, and smaller stones beside it
BOULDERS = {
    "boulder_1": ((2.0, 1.45, 1.6), 0.9, 11, 5, 0.45, ()),
    "boulder_2": ((3.6, 2.5, 2.9), 1.5, 12, 23, 0.8, (((2.9, 0.1, -1.9), (1.5, 1.1, 1.3), 6, 31),)),
    "boulder_3": ((5.6, 3.9, 4.6), 2.2, 14, 42, 1.1, (((-4.9, 0.2, -2.6), (2.4, 1.8, 2.1), 7, 51),)),
    "boulder_4": ((8.4, 5.4, 6.4), 2.8, 15, 68, 1.5, (((6.6, 0.6, -4.2), (3.4, 2.7, 3.0), 8, 71), ((-7.6, 0.0, -2.0), (2.6, 1.7, 2.4), 6, 73))),
}
# Rock face: its stones as middle, half size, cuts and seed. The high ones stand behind the low ones.
CLIFFS = {
    "rock_face_1": (((-7.6, 3.6, 4.2), (5.0, 6.6, 4.2), 7, 101), ((1.0, 5.0, 4.8), (5.2, 8.4, 4.8), 8, 103), ((8.6, 2.8, 4.4), (4.6, 5.6, 4.2), 7, 107),
                    ((-3.6, 0.8, 1.2), (3.6, 3.0, 2.6), 6, 109), ((5.0, 0.2, 0.8), (3.0, 2.2, 2.2), 6, 113)),
    "rock_face_2": (((-14.6, 4.6, 6.0), (6.4, 8.0, 5.6), 7, 201), ((-4.6, 7.6, 7.0), (7.0, 11.6, 6.6), 8, 203), ((6.8, 6.0, 6.6), (6.6, 9.8, 6.2), 8, 211),
                    ((16.0, 3.6, 5.6), (5.6, 7.0, 5.2), 7, 223), ((-9.6, 1.4, 1.6), (4.6, 4.4, 3.4), 6, 227), ((1.8, 2.2, 1.4), (4.4, 5.0, 3.2), 6, 229),
                    ((11.0, 0.8, 1.6), (4.2, 3.4, 3.0), 6, 233)),
}
SNOW_SMALL = 0.45


def build():
    models = {}
    for name, (half, deep, cuts, seed, least, more) in BOULDERS.items():
        stones = [((0, half[1] - deep, 0), half, cuts, seed, least), *((m, h, c, s, least * 0.6) for m, h, c, s in more)]
        models[name] = made(stones, 0.10 * half[1] + 0.22, under)
    for name, stones in CLIFFS.items():
        models[name] = made([(m, h, c, s, 0.9) for m, h, c, s in stones], 0.75, under, 0.80)
    return models


def under(normal, top):
    """Looks down and lies in the ground."""
    return normal.y < -0.7 and top < 0.05


def made(stones, thick, hidden, share=0.66):
    rock, snow = [], []
    for k, (middle, half, cuts, seed, least) in enumerate(stones):
        body, used = stone(middle, half, cuts, seed, least)
        rock.append(faces(f"rock{k}", body, "rock", hidden))
        cap = snow_on(body, used, thick * (1 if k == 0 or half[1] > 3 else 0.7), share, seed + 1, 0.42 if share < 0.7 else 0.25)
        snow.append(faces(f"snow{k}", cap, "snow", lambda normal, top: normal.y < -0.7))
    return {"meshes": {"Rock": rock, "Snow": snow}, "sizes": {"hide": 0.08, "back.snow": SNOW_SMALL, "back": 0.5 if len(stones) > 4 else 1.0, "snow": SNOW_SMALL}}


def paint_rock(some):
    """Grey granite of the north: a cold grain, rusty and dark weather stains, pale lichen, light broken edges, dark joints."""
    p = some.place
    grain = grey(some.photo(photo["grain"], 7.0, (0.31, 0.17))) / 0.40
    fine = grey(some.photo(photo["grain"], 2.6, (0.71, 0.43))) / 0.40
    wide = clouds(p, 3.2, 61)
    coat = Coat(some, rgb("#7F868D") * (np.clip(0.62 * grain + 0.38 * fine, 0.62, 1.35) * (0.80 + 0.36 * wide))[:, None])
    coat.add(rgb("#8E7B6E"), 0.42 * smooth(0.52, 0.78, clouds(p, 4.6, 67)))
    # Water ran down here for a long time: long dark streaks on steep sides
    steep = 1 - np.abs(some.normal[:, 1])
    streak = noise(p * (1, 0.13, 1), 0.55, 71) * noise(p * (1, 0.3, 1), 2.4, 73)
    coat.add(rgb("#2F3338"), 0.62 * steep * smooth(0.30, 0.52, streak))
    # Thin cracks where two soft clouds have the same value
    crack = np.abs(clouds(p, 2.7, 79) - 0.5)
    coat.add(rgb("#24272B"), 0.70 * smooth(0.016, 0.004, crack) * smooth(0.40, 0.62, noise(p, 3.5, 83)))
    lichen = clouds(p, 0.62, 89) + 0.25 * noise(p, 4.0, 91)
    coat.add(rgb("#A9AE96"), 0.50 * smooth(0.72, 0.84, lichen))
    coat.add(rgb("#4C5440"), 0.45 * smooth(0.35, 0.9, some.normal[:, 1]) * smooth(0.45, 0.70, clouds(p, 1.4, 97)))
    spots = clouds(p, 0.5, 99)
    size = float(np.clip(np.ptp(p[:, 0]) / 90, 0.05, 0.24))
    coat.add(rgb("#C3C8CC"), 0.50 * smooth(size, 0.1 * size, some.edge + size * 0.9 * (spots - 0.35)))
    coat.add(rgb("#1D2024"), 0.45 * smooth(3.5 * size, 0, some.corner))
    return coat.shade(0.45 + 0.55 * some.light)


def paint_snow(some):
    """Snow that lay for some time: white, blue in its hollows, with a thin crust at its lower edge."""
    p = some.place
    coat = Coat(some, rgb("#EDF2F8") * (0.965 + 0.05 * clouds(p, 0.7, 11))[:, None])
    coat.add(rgb("#C4D3E4"), 0.55 * smooth(0.45, 0.80, clouds(p, 2.1, 13)))
    coat.add(rgb("#B3C5DA"), 0.55 * smooth(0.4, -0.3, some.normal[:, 1]))
    coat.add(rgb("#FFFFFF"), 0.5 * smooth(0.12, 0.0, some.edge))
    return coat


SURFACES = {"rock": paint_rock, "snow": paint_snow}
