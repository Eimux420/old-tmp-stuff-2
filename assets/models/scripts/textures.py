"""Paints the texture sheets.

Every pixel of a sheet belongs to a place on a model. `Texels` finds that place, the way it looks,
how near the next edge is and how much light reaches it. The painting rules of a set use this and
the photos to colour the pixel, so rust sits on edges and dirt in corners by itself.

Colours here are screen colours from 0 to 1.
"""

import sys

sys.dont_write_bytecode = True

import math
import struct
import zlib

import bpy
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from mathutils.geometry import tessellate_polygon

# Pixels are painted this many times finer and then averaged.
FINE = 2
# Things up to this many studs away keep light out of a place. It is asked along so many rays.
REACH, RAYS = 0.6, 32


# ---------- small helpers ----------


def rgb(code):
    return np.array([int(code[i : i + 2], 16) / 255 for i in (1, 3, 5)])


def smooth(low, high, x):
    """0 below `low`, 1 above `high`, a soft step between them. Works downward too."""
    t = np.clip((x - low) / (high - low), 0, 1)
    return t * t * (3 - 2 * t)


def mix(a, b, k):
    return a + (b - a) * np.asarray(k)[..., None]


def grey(colour):
    return colour @ np.array([0.30, 0.59, 0.11])


def noise(places, size, seed=0):
    """Soft spots of about `size` studs, from 0 to 1, always the same for the same seed."""
    q = places / size + np.array([seed * 7.13, seed * 3.71, seed * 5.37])
    cell = np.floor(q).astype(np.int64)
    f = q - cell
    f = f * f * (3 - 2 * f)
    total = np.zeros(len(q))
    for corner in range(8):
        step = np.array([corner & 1, corner >> 1 & 1, corner >> 2 & 1])
        c = cell + step
        h = (c[:, 0] * 374761393 + c[:, 1] * 668265263 + c[:, 2] * 1440662683) & 0xFFFFFFFF
        h = ((h ^ (h >> 13)) * 1274126177) & 0xFFFFFFFF
        value = ((h ^ (h >> 16)) & 0xFFFF) / 65535
        weight = np.prod(np.where(step, f, 1 - f), axis=1)
        total += value * weight
    return total


def clouds(places, size, seed=0):
    """Noise with small spots in the big ones."""
    return (
        noise(places, size, seed) * 0.55
        + noise(places, size / 2.3, seed + 1) * 0.29
        + noise(places, size / 5.1, seed + 2) * 0.16
    )


# ---------- photos ----------


class Photo:
    """A photo with smaller and smaller copies of itself, so that shrinking it doesn't flicker."""

    def __init__(self, path):
        image = bpy.data.images.load(path)
        wide, high = image.size
        data = np.empty(wide * high * image.channels, np.float32)
        image.pixels.foreach_get(data)
        first = data.reshape(high, wide, image.channels)[::-1, :, :3].astype(np.float64)
        bpy.data.images.remove(image)
        self.wide = wide
        self.mean = first.reshape(-1, 3).mean(0)
        self.levels = [first]
        while min(self.levels[-1].shape[:2]) > 8:
            a = self.levels[-1]
            a = a[: a.shape[0] // 2 * 2, : a.shape[1] // 2 * 2]
            self.levels.append((a[0::2, 0::2] + a[1::2, 0::2] + a[0::2, 1::2] + a[1::2, 1::2]) / 4)

    def at(self, x, y, shrink):
        """Colours at pixels of the photo. `shrink` is how many of them become one on the sheet."""
        level = int(np.clip(round(math.log2(max(shrink, 1))), 0, len(self.levels) - 1))
        a = self.levels[level]
        high, wide = a.shape[:2]
        x, y = np.asarray(x) / 2**level - 0.5, np.asarray(y) / 2**level - 0.5
        x0, y0 = np.floor(x).astype(int), np.floor(y).astype(int)
        fx, fy = (x - x0)[:, None], (y - y0)[:, None]
        x0, x1, y0, y1 = x0 % wide, (x0 + 1) % wide, y0 % high, (y0 + 1) % high
        return (a[y0, x0] * (1 - fx) + a[y0, x1] * fx) * (1 - fy) + (
            a[y1, x0] * (1 - fx) + a[y1, x1] * fx
        ) * fy


# ---------- the place of every pixel ----------


class Texels:
    """The pixels of one model on its sheet. Each array has one row for each pixel."""

    def __init__(self, shapes, plan):
        self.plan = plan
        self.density = plan.density * FINE
        faces = [face for shape in shapes for face in shape]
        self.names = sorted({f.surface for f in faces})
        self.charts = sorted({f.chart for f in faces})
        self._find(faces)
        self._edges(shapes)
        self._light(shapes)

    def _find(self, faces):
        x0, y0, wide, high = (k * FINE for k in self.plan.room)
        self.shape = (high, wide)
        owner = np.full((high, wide), -1, np.int32)
        place, spot = np.zeros((high, wide, 3)), np.zeros((high, wide, 2))
        for number, face in enumerate(faces):
            pixels = [
                (np.array(self.plan.pixel(face.chart, s)) * FINE - (x0, y0)) for s in face.spots
            ]
            for a, b, c in tessellate_polygon([face.points]):
                pa, pb, pc = pixels[a], pixels[b], pixels[c]
                area = (pb[0] - pa[0]) * (pc[1] - pa[1]) - (pb[1] - pa[1]) * (pc[0] - pa[0])
                if abs(area) < 1e-9:
                    continue
                left = max(int(min(pa[0], pb[0], pc[0])) - 1, 0)
                right = min(int(max(pa[0], pb[0], pc[0])) + 2, wide)
                top = max(int(min(pa[1], pb[1], pc[1])) - 1, 0)
                low = min(int(max(pa[1], pb[1], pc[1])) + 2, high)
                y, x = np.mgrid[top:low, left:right] + 0.5
                kb = ((x - pa[0]) * (pc[1] - pa[1]) - (y - pa[1]) * (pc[0] - pa[0])) / area
                kc = ((pb[0] - pa[0]) * (y - pa[1]) - (pb[1] - pa[1]) * (x - pa[0])) / area
                ka = 1 - kb - kc
                hit = (np.minimum(np.minimum(ka, kb), kc) >= -1e-6) & (owner[top:low, left:right] < 0)
                if not hit.any():
                    continue
                owner[top:low, left:right][hit] = number
                k = np.stack([ka[hit], kb[hit], kc[hit]], 1)
                place[top:low, left:right][hit] = k @ np.array([face.points[i] for i in (a, b, c)])
                spot[top:low, left:right][hit] = k @ np.array([face.spots[i] for i in (a, b, c)])
        self.y, self.x = np.nonzero(owner >= 0)
        self.face = owner[self.y, self.x]
        self.place, self.spot = place[self.y, self.x], spot[self.y, self.x]
        self.normal = np.array([f.normal() for f in faces])[self.face]
        self.surface = np.array([self.names.index(f.surface) for f in faces])[self.face]
        self.chart = np.array([self.charts.index(f.chart) for f in faces])[self.face]

    def _edges(self, shapes):
        """`edge` and `corner`: studs to the next sharp edge that sticks out or goes in."""
        owners = set(np.unique(self.face).tolist())
        out, into = {}, {}
        number = 0
        for shape in shapes:
            meet = {}
            for face in shape:
                middle = sum(face.points, Vector()) / len(face.points)
                bent = max(abs(face.normal().dot(p - middle)) for p in face.points)
                assert bent < 0.015, f"a face of {face.chart} is bent by {bent:.3f} studs: make it out of flat pieces"
                keys = [tuple(round(c, 5) for c in p) for p in face.points]
                for a, b in zip(keys, keys[1:] + keys[:1]):
                    meet.setdefault((min(a, b), max(a, b)), []).append((number, face, a < b))
                number += 1
            for (a, b), pair in meet.items():
                assert len(pair) == 2, f"open edge in {pair[0][1].chart}"
                (i, one, way), (j, two, other) = pair
                assert way != other, f"{one.chart} and {two.chart} look different ways at {a}"
                n1, n2 = one.normal(), two.normal()
                if n1.angle(n2, 0) < math.radians(30):
                    continue
                away = sum(two.points, Vector()) / len(two.points) - Vector(a)
                kind = out if n1.dot(away) < 0 else into
                for k, face in ((i, one), (j, two)):
                    if k in owners:
                        kind.setdefault(self.charts.index(face.chart), set()).add((a, b))
        self.edge = self._near(out)
        self.corner = self._near(into)

    def _near(self, lines):
        far = np.full(len(self.place), 9.0)
        for chart, some in lines.items():
            rows = np.nonzero(self.chart == chart)[0]
            p, best = self.place[rows], np.full(len(rows), 81.0)
            for a, b in sorted(some):
                a, b = np.array(a), np.array(b)
                way = b - a
                k = np.clip((p - a) @ way / max(way @ way, 1e-12), 0, 1)
                d = p - a - k[:, None] * way
                best = np.minimum(best, np.einsum("ij,ij->i", d, d))
            far[rows] = np.sqrt(best)
        return far

    def _light(self, shapes):
        """`light`: 1 where a place sees the open sky, 0 deep in a hole."""
        corners, polygons = [], []
        for shape in shapes:
            for face in shape:
                polygons.append(range(len(corners), len(corners) + len(face.points)))
                corners.extend(face.points)
        tree = BVHTree.FromPolygons(corners, [tuple(p) for p in polygons])
        # One pixel in every small square is asked. The others take over its answer.
        square = 4
        key = (self.y // square) * 100000 + self.x // square
        key = key * 1000 + self.chart
        _, first, back = np.unique(key, return_index=True, return_inverse=True)
        p, n = self.place[first], self.normal[first]
        up = np.where(np.abs(n[:, 1:2]) < 0.9, [[0.0, 1.0, 0.0]], [[1.0, 0.0, 0.0]])
        a = np.cross(up, n)
        a /= np.linalg.norm(a, axis=1, keepdims=True)
        b = np.cross(n, a)
        k = np.arange(RAYS)
        far, turn = np.sqrt((k + 0.5) / RAYS), k * 2.399963
        ways = (
            a[:, None] * (far * np.cos(turn))[None, :, None]
            + b[:, None] * (far * np.sin(turn))[None, :, None]
            + n[:, None] * np.sqrt(1 - far**2)[None, :, None]
        )
        start = (p + n * 0.004).tolist()
        cast = tree.ray_cast
        seen = np.empty(len(p))
        for i, (at, some) in enumerate(zip(start, ways.tolist())):
            dark = 0.0
            for way in some:
                distance = cast(at, way, REACH)[3]
                if distance is not None:
                    dark += 1 - distance / REACH
            seen[i] = 1 - dark / RAYS
        self.light = self._soft(seen[back], 5)

    def _soft(self, values, width):
        """Blurs values, but only inside each chart."""
        done = np.zeros(len(values))
        for chart in np.unique(self.chart):
            rows = np.nonzero(self.chart == chart)[0]
            y, x = self.y[rows], self.x[rows]
            top, left = y.min(), x.min()
            sheet = np.zeros((2, y.max() - top + 1, x.max() - left + 1))
            sheet[0, y - top, x - left] = values[rows]
            sheet[1, y - top, x - left] = 1
            for axis in (1, 2):
                total = np.zeros_like(sheet)
                for step in range(-width, width + 1):
                    total += shifted(sheet, step, axis)
                sheet = total
            done[rows] = (sheet[0] / np.maximum(sheet[1], 1e-9))[y - top, x - left]
        return done

    def only(self, *surfaces):
        """The pixels of some surfaces."""
        wanted = [self.names.index(s) for s in surfaces if s in self.names]
        return Some(self, np.nonzero(np.isin(self.surface, wanted))[0])


def shifted(a, step, axis):
    """Moves an array by some steps and fills up with zeros."""
    if step == 0:
        return a
    done = np.zeros_like(a)
    here, there = [slice(None)] * a.ndim, [slice(None)] * a.ndim
    here[axis] = slice(step, None) if step > 0 else slice(None, step)
    there[axis] = slice(None, -step) if step > 0 else slice(-step, None)
    done[tuple(here)] = a[tuple(there)]
    return done


class Some:
    """Some of the pixels, with the same arrays."""

    def __init__(self, texels, rows):
        self.texels, self.rows, self.density = texels, rows, texels.density
        for name in ("place", "normal", "spot", "edge", "corner", "light", "chart"):
            setattr(self, name, getattr(texels, name)[rows])
        self.count = len(rows)

    def on(self, start):
        """1 on the charts whose names start like this, else 0."""
        wanted = [i for i, name in enumerate(self.texels.charts) if name.startswith(start)]
        return np.isin(self.chart, wanted)

    def photo(self, photo, studs, shift=(0.0, 0.0)):
        """A photo laid flat on the model. `studs` is how wide the whole photo is."""
        side = np.argmax(np.abs(self.normal), axis=1)
        p = self.place
        u = np.where(side == 0, p[:, 2], p[:, 0])
        v = np.where(side == 1, p[:, 2], -p[:, 1])
        k = photo.wide / studs
        return photo.at((u + shift[0]) * k, (v + shift[1]) * k, k / self.density)


class Coat:
    """Colours over each other. Where they are see-through, the part's own colour in Roblox shows."""

    def __init__(self, some, base=None):
        self.colour = np.zeros((some.count, 3))
        self.cover = np.zeros(some.count)
        if base is not None:
            self.add(base, 1.0)

    def add(self, colour, cover):
        cover = np.broadcast_to(np.clip(cover, 0, 1), self.cover.shape)
        under = self.cover * (1 - cover)
        whole = cover + under
        self.colour = (
            np.broadcast_to(colour, self.colour.shape) * cover[:, None] + self.colour * under[:, None]
        ) / np.maximum(whole, 1e-6)[:, None]
        self.cover = whole
        return self

    def shade(self, light):
        """Darkens. `light` is 1 where nothing changes and 0 where it gets nearly black."""
        return self.add(rgb("#120D0A"), 1 - np.clip(light, 0, 1))


def finish(texels, coats):
    """The pixels of a room as RGBA from 0 to 1, with colours that run a little over the edges."""
    high, wide = texels.shape
    sheet, there = np.zeros((high, wide, 4)), np.zeros((high, wide))
    for some, coat in coats:
        y, x = texels.y[some.rows], texels.x[some.rows]
        sheet[y, x, :3] = np.clip(coat.colour, 0, 1) * coat.cover[:, None]
        sheet[y, x, 3] = coat.cover
        there[y, x] = 1
    assert there.sum() == len(texels.y), "some surface has no paint rule"

    def small(a):
        return a.reshape(high // FINE, FINE, wide // FINE, FINE, *a.shape[2:]).sum((1, 3))

    total, count = small(sheet), small(there)
    done = total / np.maximum(count, 1)[..., None]
    known = count > 0
    for _ in range(10):
        near, weight = np.zeros_like(done), np.zeros(known.shape)
        for step, axis in ((1, 0), (-1, 0), (1, 1), (-1, 1)):
            near += shifted(done * known[..., None], step, axis)
            weight += shifted(known.astype(float), step, axis)
        fresh = ~known & (weight > 0)
        done[fresh] = near[fresh] / weight[fresh][:, None]
        known = known | fresh
    done[~known] = done[known].mean(0)
    cover = done[..., 3:]
    done[..., :3] = done[..., :3] / np.maximum(cover, 1e-4)
    return np.clip(done, 0, 1)


# ---------- our own letters, drawn with straight strokes. Nobody else's font is in the game ----------

LETTERS = {
    "W": (0.84, "0,1 .20,0 .42,.72 .64,0 .84,1"),
    "J": (0.46, ".46,1 .46,.18 .30,0 .14,0 0,.16"),
    "'": (0.0, "0,1 0,.76"),
    "N": (0.62, "0,0 0,1 .62,0 .62,1"),
    "O": (0.62, "0,.2 0,.8 .18,1 .44,1 .62,.8 .62,.2 .44,0 .18,0 0,.2"),
    "S": (0.54, ".54,.84 .38,1 .16,1 0,.84 0,.66 .14,.53 .4,.47 .54,.34 .54,.16 .38,0 .16,0 0,.16"),
    "R": (0.60, "0,0 0,1 .42,1 .6,.86 .6,.62 .42,.48 0,.48|.3,.48 .6,0"),
    "D": (0.62, "0,0 0,1 .4,1 .62,.78 .62,.22 .4,0 0,0"),
    "I": (0.0, "0,0 0,1"),
    "A": (0.64, "0,0 .32,1 .64,0|.12,.34 .52,.34"),
    "V": (0.64, "0,1 .32,0 .64,1"),
    "1": (0.22, "0,.8 .22,1 .22,0"),
    "2": (0.56, "0,.8 .16,1 .4,1 .56,.82 .56,.62 0,0 .56,0"),
    "0": (0.56, "0,.2 0,.8 .16,1 .4,1 .56,.8 .56,.2 .4,0 .16,0 0,.2"),
    "3": (0.54, "0,.85 .15,1 .38,1 .54,.85 .54,.65 .38,.52 .2,.52|.38,.52 .54,.38 .54,.16 .38,0 .15,0 0,.15"),
    "4": (0.58, "0.42,0 .42,1 0,.3 .58,.3"),
    "5": (0.54, ".5,1 .05,1 0,.55 .36,.6 .54,.42 .54,.16 .38,0 .14,0 0,.14"),
    "6": (0.54, ".48,1 .2,.8 0,.4 0,.16 .16,0 .38,0 .54,.16 .54,.38 .38,.54 .16,.54 0,.38"),
    "7": (0.54, "0,1 .54,1 .18,0"),
    "8": (0.54, ".16,.52 0,.66 0,.86 .16,1 .38,1 .54,.86 .54,.66 .38,.52 .16,.52 0,.36 0,.16 .16,0 .38,0 .54,.16 .54,.36 .38,.52"),
    "C": (0.58, ".58,.82 .42,1 .18,1 0,.8 0,.2 .18,0 .42,0 .58,.18"),
    "E": (0.52, ".52,0 0,0 0,1 .52,1|0,.52 .42,.52"),
    "F": (0.52, "0,0 0,1 .52,1|0,.52 .42,.52"),
    "H": (0.60, "0,0 0,1|.6,0 .6,1|0,.5 .6,.5"),
    "B": (0.58, "0,0 0,1 .4,1 .56,.86 .56,.66 .42,.52 0,.52|.42,.52 .58,.38 .58,.14 .42,0 0,0"),
    "G": (0.60, ".58,.82 .42,1 .18,1 0,.8 0,.2 .18,0 .42,0 .6,.18 .6,.46 .34,.46"),
    "K": (0.60, "0,0 0,1|.58,1 0,.42|.2,.58 .6,0"),
    "L": (0.50, "0,1 0,0 .5,0"),
    "M": (0.74, "0,0 0,1 .37,.4 .74,1 .74,0"),
    "P": (0.58, "0,0 0,1 .42,1 .58,.86 .58,.6 .42,.46 0,.46"),
    "T": (0.60, "0,1 .6,1|.3,1 .3,0"),
    "U": (0.60, "0,1 0,.2 .18,0 .42,0 .6,.2 .6,1"),
    "Y": (0.62, "0,1 .31,.5 .62,1|.31,.5 .31,0"),
    "+": (0.6, "0,.5 .6,.5|.3,.2 .3,.8"),
    "-": (0.5, "0,.5 .5,.5"),
    " ": (0.25, ""),
}


def text_width(text, gap=0.26):
    return sum(LETTERS[c][0] + gap for c in text) - gap


def text(x, y, words, high, stroke, gap=0.26):
    """How far each place is inside the strokes of a word, in studs. Below 0 it is outside.

    x and y are studs from the word's left foot. `high` is the letter height.
    """
    best = np.full(len(x), 9.0)
    left = 0.0
    for letter in words:
        wide, lines = LETTERS[letter]
        for line in filter(None, lines.split("|")):
            points = [tuple(float(n) for n in p.split(",")) for p in line.split()]
            for (ax, ay), (bx, by) in zip(points, points[1:]):
                ax, bx = (left + ax) * high, (left + bx) * high
                ay, by = ay * high, by * high
                wx, wy = bx - ax, by - ay
                k = np.clip(((x - ax) * wx + (y - ay) * wy) / (wx * wx + wy * wy), 0, 1)
                best = np.minimum(best, np.hypot(x - ax - k * wx, y - ay - k * wy))
        left += wide + gap
    return stroke / 2 - best


# ---------- picture files ----------


def save_png(path, pixels):
    """Writes RGBA from 0 to 1 as an 8 bit .png. The same pixels always give the same file."""
    data = np.round(np.clip(pixels, 0, 1) * 255).astype(np.uint8)
    high, wide, depth = data.shape
    line = data.reshape(high, wide * depth).astype(np.int16)
    left = np.zeros_like(line)
    left[:, depth:] = line[:, :-depth]
    up = np.zeros_like(line)
    up[1:] = line[:-1]
    both = np.zeros_like(line)
    both[1:, depth:] = line[:-1, :-depth]
    guess = left + up - both
    da, db, dc = abs(guess - left), abs(guess - up), abs(guess - both)
    paeth = np.where((da <= db) & (da <= dc), left, np.where(db <= dc, up, both))
    ways = np.stack([line, line - left, line - up, line - (left + up) // 2, line - paeth]) & 255
    cost = np.minimum(ways, 256 - ways).sum(2)
    best = cost.argmin(0)
    raw = b"".join(
        bytes([best[y]]) + ways[best[y], y].astype(np.uint8).tobytes() for y in range(high)
    )

    def chunk(kind, body):
        return (
            struct.pack(">I", len(body)) + kind + body
            + struct.pack(">I", zlib.crc32(kind + body) & 0xFFFFFFFF)
        )

    with open(path, "wb") as file:
        file.write(
            b"\x89PNG\r\n\x1a\n"
            + chunk(b"IHDR", struct.pack(">IIBBBBB", wide, high, 8, 6 if depth == 4 else 2, 0, 0, 0))
            + chunk(b"sRGB", b"\0")
            + chunk(b"IDAT", zlib.compress(raw, 9))
            + chunk(b"IEND", b"")
        )
