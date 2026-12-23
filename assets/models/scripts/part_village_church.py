"""The church, as big as the grey one of `_Village.luau`: a long house behind, and at the street a tower of 60 studs with a spire.

Its zero point is on the ground in the middle of the long house, and it looks to -z, where the tower stands. The boards take the
colour of the part. `GlowWindows` is for the material Neon in the evening.
"""

import sys

sys.dont_write_bytecode = True

import math
import random

from mathutils import Matrix, Vector

from hall import bar, cover, facing
from village_shape import SNOWY, UP, Home, block, drift, grid, mound, stack, tube, turned

SIZE, RISE = (60, 20, 40), 24
# The tower: the middle of its foot, half its width, its height, and the louvres
TOWER, HALF, HIGH, LOUVRE = -34.0, 9.0, 59.0, (44.5, 53.5)
SIDES = [Matrix.Rotation(k * math.pi / 2, 4, "Y") for k in range(4)]
# The long house looks to the side, like the grey one.
ACROSS = Matrix.Rotation(math.pi / 2, 4, "Y")
WINDOWS = [(side, at, 3.6, 5.6, 14.6) for side in ("Front", "Back") for at in (-18.6, -9.3, 9.3, 18.6)] + [("Back", 0.0, 3.6, 5.6, 14.6)]


def nave():
    home = Home(SIZE, RISE, (3.4, 0.6, 7.4), WINDOWS, False)
    out = [s for s in home.walls(["vi_lap"], ["vi_room_foot", "vi_room"]) if s[0].chart == "vi_lap"]
    out += home.gables(["vi_lap"]) + home.foot("vi_stone") + home.slab(0.0, 0.6, "vi_slate", "vi_wood", "vi_trim")
    out += home.frames("vi_trim", "many", curtains=False) + home.corners("vi_trim", 0.9)
    z = -SIZE[2] / 2
    # A pointed board over every window
    for side, _, at, wide, low, top in home.openings[1:]:
        way, _, spot = home.spots(side, at)
        for s in (-1, 1):
            out += bar(spot(s * 2.5, top + 0.45, 0.12 + 0.02 * s), spot(0, top + 1.75, 0.12 + 0.02 * s), 0.32, 0.24, "vi_trim", way, hide=("back",))
        out += cover([spot(-2.2, top + 0.4, 0.05), spot(2.2, top + 0.4, 0.05), spot(0, top + 1.6, 0.05)], way, ["vi_dark"], base=top + 0.4)
    # The door at the side, with its step
    x = 1.7
    out += cover([Vector(p) for p in ((-x, 0.6, z + 0.3), (x, 0.6, z + 0.3), (x, 7.4, z + 0.3), (-x, 7.4, z + 0.3))], (0, 0, -1), ["vi_wood"], base=0.6)
    out += bar((0, 0.6, z + 0.27), (0, 7.4, z + 0.27), 0.16, 0.08, "vi_iron", hide=("back", "start", "end"))
    out += block((-2.5, 0.0, z - 3.05), (2.5, 0.6, z - 0.05), "vi_stone", hide=("back",))
    cx, cz, top = SIZE[0] * 0.22, SIZE[2] * 0.08, SIZE[1] + RISE + 3.1
    out += stack((cx - 1.1, top - 5.6, cz - 1.1), (cx + 1.1, top - 0.4, cz + 1.1), "vi_brick", ("left", "right", "front", "back"))
    out += block((cx - 1.3, top - 0.4, cz - 1.3), (cx + 1.3, top, cz + 1.3), "vi_stone")
    snow = home.snow(91, 10) + home.sill_snow() + mound((cx - 1.32, top, cz - 1.32), (cx + 1.32, top + 0.55, cz + 1.32), 0.3)
    return turned(out, ACROSS), turned(home.panes(), ACROSS), turned(snow, ACROSS), ACROSS @ Vector((cx, top, cz))


def ring(points, y):
    return [Vector((x, y, z)) for x, z in points]


# Eight corners of the spire's foot, which is square, and of the spire above it
FOOT = [(a, b) for a, b in ((-1, -1), (0, -1), (1, -1), (1, 0), (1, 1), (0, 1), (-1, 1), (-1, 0))]
ROUND = [(math.cos(math.radians(225 + 45 * k)), math.sin(math.radians(225 + 45 * k))) for k in range(8)]


def spire(lift, strip, lip=None):
    """The skin of the spire. Its foot is wide and flat, so snow stays there."""
    low = ring([(x * (10.7 + lift), z * (10.7 + lift)) for x, z in FOOT], 58.7 + lift)
    middle = ring([(x * (6.4 + lift * 0.4), z * (6.4 + lift * 0.4)) for x, z in ROUND], 63.4 + lift)
    tip = Vector((0, 87.6, 0))
    shapes = []
    for k in range(8):
        j = (k + 1) % 8
        for points in ((low[k], low[j], middle[j]), (low[k], middle[j], middle[k])) + (((middle[k], middle[j], tip),) if lip is None else ()):
            points = [Vector(p) for p in points]
            way = (points[1] - points[0]).cross(points[2] - points[0]).normalized()
            way = way if way.y > 0 else -way
            up = (UP - way * way.y).normalized()
            shapes += cover(points, way, [strip], up=up, base=min(up.dot(p) for p in points), shift=k * 3.0)
    return shapes, low, middle


def tower():
    out, glow, snow = [], [], []
    for number, turn in enumerate(SIDES):
        side, shine, white = [], [], []
        z = -HALF
        low, top = LOUVRE
        square = lambda x0, x1, y0, y1, d=0.0: [Vector(p) for p in ((x0, y0, z - d), (x1, y0, z - d), (x1, y1, z - d), (x0, y1, z - d))]
        holes = [(-3.0, 3.0, low, top)] + ([(-3.0, 3.0, 0.0, 9.0), (-1.5, 1.5, 20.0, 27.0)] if number == 0 else [])
        # The wall in rows between the edges of its holes
        edges = sorted({0.3, HIGH, *(y for h in holes for y in h[2:] if y > 0.3)})
        for a, b in zip(edges, edges[1:]):
            hole = next((h for h in holes if h[2] <= a + 0.31 and h[3] >= b), None)
            for x0, x1 in ((-HALF, hole[0]), (hole[1], HALF)) if hole else ((-HALF, HALF),):
                side += cover(square(x0, x1, a, b), (0, 0, -1), ["vi_lap"], base=-0.3, shift=number * 5.0)
        side += cover(square(-HALF - 0.3, HALF + 0.3, -1.8, 0.36, 0.3), (0, 0, -1), ["vi_stone"], base=-1.8)
        side += cover([Vector(p) for p in ((-HALF - 0.3, 0.36, z - 0.3), (HALF + 0.3, 0.36, z - 0.3), (HALF, 0.36, z), (-HALF, 0.36, z))], (0, 1, 0), ["vi_stone"], up=(0, 0, 1), base=z - 0.3)
        for s in (-1, 1):
            side += bar((s * (HALF - 0.5), 0.3, z - 0.06), (s * (HALF - 0.5), HIGH - 0.9, z - 0.06), 1.1, 0.12, "vi_trim", hide=("back", "start", "end"))
        # Three belts, and the board under the spire
        for y, tall, far in ((17.0, 0.7, 0.4), (41.5, 0.7, 0.4), (HIGH - 0.6, 1.2, 0.5)):
            # Only the front and the back go around the corner.
            long, hide = (HALF + far, ("back",)) if number % 2 == 0 else (HALF, ("back", "start", "end"))
            side += bar((-long, y, z - far / 2), (long, y, z - far / 2), tall, far, "vi_trim", hide=hide)
        # The louvres of the bell chamber
        side.append(facing(square(-3.0, 3.0, low, top, -0.7), [(0, 0), (6, 0), (6, 2.5), (0, 2.5)], (0, 0, -1), "vi_dark"))
        for k in range(6):
            y = low + 0.9 + k * 1.5
            side += bar((-3.0, y, z + 0.3), (3.0, y, z + 0.3), 1.1, 0.14, "vi_wood", (0, 0.6, -0.8), hide=("back", "start", "end"))
        frames = [(3.0, low, top, True)] + ([(3.0, 0.0, 9.0, False), (1.5, 20.0, 27.0, True)] if number == 0 else [])
        for x, y0, y1, has_sill in frames:
            for s in (-1, 1):
                side += bar((s * (x + 0.25), y0, z + 0.2), (s * (x + 0.25), y1, z + 0.2), 0.5, 0.8, "vi_trim", hide=("back", "start", "end") if has_sill else ("back", "end"))
            side += bar((-x - 0.5, y1 + 0.25, z + 0.2), (x + 0.5, y1 + 0.25, z + 0.2), 0.5, 0.8, "vi_trim", hide=("back",))
            for s in (-1, 1):
                side += bar((s * (x + 0.8), y1 + 0.55, z - 0.12 - 0.02 * s), (0, y1 + 0.55 + (x + 0.8) * 0.5, z - 0.12 - 0.02 * s), 0.4, 0.3, "vi_trim", hide=("back",))
            side += cover([Vector((-x - 0.5, y1 + 0.5, z - 0.05)), Vector((x + 0.5, y1 + 0.5, z - 0.05)), Vector((0, y1 + 0.5 + (x + 0.5) * 0.5, z - 0.05))], (0, 0, -1), ["vi_dark" if x < 2 else "vi_lap"], base=y1 + 0.5)
            if has_sill:
                side += bar((-x - 0.7, y0 - 0.2, z), (x + 0.7, y0 - 0.2, z), 0.4, 0.9, "vi_trim", hide=("back",))
                white += mound((-x - 0.7, y0, z - 0.45), (x + 0.7, y0 + 0.4, z + 0.1), 0.15)
        if number == 0:
            # A double door of slanting boards, with long hinges, and two steps
            for s in (-1, 1):
                x0, x1 = sorted((0.0, s * 3.0))
                side += cover(square(x0, x1, 0.6, 9.0, -0.35), (0, 0, -1), ["vi_door"], up=(s * 0.7, 0.7, 0), base=-3.0)
                for y in (2.2, 7.2):
                    side += bar((s * 2.9, y, z + 0.32), (s * 0.6, y, z + 0.32), 0.28, 0.06, "vi_iron", hide=("back",))
                side += block((s * 0.42 - 0.12, 4.2, z + 0.05), (s * 0.42 + 0.12, 5.0, z + 0.35), "vi_brass", hide=("back",))
            side += bar((0, 0.6, z + 0.30), (0, 9.0, z + 0.30), 0.22, 0.12, "vi_trim", hide=("back", "start", "end"))
            side += block((-4.2, -0.3, z - 3.2), (4.2, 0.3, z), "vi_stone", hide=("back",)) + block((-3.4, 0.3, z - 1.9), (3.4, 0.6, z + 0.35), "vi_stone", hide=("back",))
            for y in (21.75, 23.5, 25.25):
                side += bar((-1.5, y, z + 0.25), (1.5, y, z + 0.25), 0.14, 0.14, "vi_trim", hide=("back", "start", "end"))
            side += bar((0, 20.0, z + 0.25), (0, 27.0, z + 0.25), 0.18, 0.17, "vi_trim", hide=("back", "start", "end"))
            shine.append(facing(square(-1.5, 1.5, 20.0, 27.0, -0.38), [(0, 0)] * 4, (0, 0, -1), SNOWY))
        out += turned(side, turn)
        glow += turned(shine, turn)
        snow += turned(white, turn)
    skin, low, _ = spire(0.0, "vi_slate")
    out += skin
    out.append(facing([low[k] for k in (0, 2, 4, 6)], [(0, 0), (4, 0), (4, 0.6), (0, 0.6)], (0, -1, 0), "vi_trim"))
    # The ball on the spire
    out += tube([(0, 87.0, 0), (0, 87.35, 0), (0, 88.0, 0), (0, 89.0, 0), (0, 89.55, 0), (0, 89.7, 0)], [0.0, 0.62, 1.16, 1.16, 0.62, 0.0], 8, "vi_brass")
    out += tube([(0, 89.6, 0), (0, 91.4, 0)], [0.09, 0.0], 4, "vi_brass")
    # Snow lies on the wide foot of the spire and ends in an uneven line.
    dice = random.Random(97)
    rows = [[], [], [], [], []]
    for k in range(17):
        a, b = FOOT[k // 2 % 8], FOOT[(k + 1) // 2 % 8]
        c, d = ROUND[k // 2 % 8], ROUND[(k + 1) // 2 % 8]
        x, z, u, w = (a[0] + b[0]) / 2, (a[1] + b[1]) / 2, (c[0] + d[0]) / 2, (c[1] + d[1]) / 2
        j = 0.0 if k in (0, 16) else dice.uniform(-0.15, 0.25)
        rise = 0.0 if k in (0, 16) else dice.uniform(0.0, 1.5)
        far = 10.7 + j
        rows[0].append(Vector((x * (far - 0.3), 58.72, z * (far - 0.3))))
        rows[1].append(Vector((x * (far + 0.15), 59.0, z * (far + 0.15))))
        rows[2].append(Vector((x * (far - 0.5), 59.75, z * (far - 0.5))))
        rows[3].append(Vector((x * 5.35 + u * 3.3, 61.75, z * 5.35 + w * 3.3)))
        far = 6.55 * (1 - rise * 0.041)
        rows[4].append(Vector((u * far, 63.6 + rise, w * far)))
    snow += grid(rows, SNOWY, UP)
    # A line of snow on the two belts, all the way around
    for y in (17.35, 41.85):
        ring_at = lambda r, up: [Vector((a * r, y + up, b * r)) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1), (-1, -1))]
        snow += grid([ring_at(HALF + 0.42, 0.0), ring_at(HALF + 0.36, 0.17), ring_at(HALF, 0.34)], SNOWY, UP)
    there = Matrix.Translation((0, 0, TOWER))
    return turned(out, there), turned(glow, there), turned(snow, there)


def build():
    house, light, snow, smoke = nave()
    front, shine, white = tower()
    # Along the long house and around the tower, but not before the doors
    white += turned(drift(SIZE[0] + 0.6, SIZE[2] + 0.6, 6.4, 93, 1.0, 2.2), ACROSS)
    white += turned(drift(2 * HALF + 0.6, 2 * HALF + 0.6, 9.0, 95, 0.9, 1.9), Matrix.Translation((0, 0, TOWER)))
    return {
        "church": {"meshes": {"Church": house, "Tower": front, "GlowWindows": light + shine},
                   "points": {"Doorway": ((0.0, 0.6, TOWER - HALF), (0.0, 0.0, -1.0)), "Bell": ((0.0, 49.0, TOWER), (0.0, 1.0, 0.0)), "Smoke": (tuple(smoke), (0.0, 1.0, 0.0))}},
        "church_snow": {"meshes": {"Snow": snow + white}},
    }
