"""bonnet_steel: the Kettu's steel bonnet with a raised middle field, its pressed frame and our badge."""

import sys

sys.dont_write_bytecode = True

import math

import numpy as np
from mathutils import Matrix, Vector
from mathutils.geometry import tessellate_polygon

from coats import car_paint, chrome, hexagon, metal, rust_on
from kettu_shape import BONNET_FRONT, BONNET_REAR, SLOTS, bonnet_edge, deck, half_width, line
from shared import Face, box, flat, loft, mirrored, moved, outward, prism
from textures import clouds, mix, noise, rgb, smooth, text, text_width

MOUNT = Vector(SLOTS["bonnet"][0])
# The body's lines bend at these places along the car.
ROWS = (BONNET_FRONT, -6.2, -4.2, BONNET_REAR)
# The raised field: its height, how wide its slanted side is, half its width in front and at the back.
RISE, SLANT, FIELD = 0.045, 0.05, (1.02, 1.32)
# How deep the edges are folded down at the corners, and how far the front edge leans back.
FOLD, LEAN = 0.11, 0.05
# The right half of the frame's openings, as (x, z), how deep they are and how wide their slanted walls.
MIDDLE = ((0.28, -5.75), (1.28, -2.99), (1.13, -2.80))
BESIDE = ((0.77, -6.02), (1.72, -6.02), (1.91, -5.82), (2.08, -3.35), (1.52, -3.35), (0.63, -5.80))
DEEP, WALL = 0.13, 0.07
# The hinge arm on the right, as (z, half its width, how far it stands out), and its two bolts.
ARM, ARM_X, ARM_BOLTS = ((-3.14, 0.12, 0.05), (-2.30, 0.15, 0.085)), 1.92, (-2.94, -2.54)
HOOK = -6.24
BADGE = (0.46, 0.105)


def spot(x, y, z):
    return Vector((x, y, z)) - MOUNT


def across(z):
    """The corners of the upper skin at one place along the car, from the left to the right."""
    rise, slant = (0, 0) if z == BONNET_FRONT else (RISE, SLANT)
    foot = line([(BONNET_FRONT, FIELD[0]), (BONNET_REAR, FIELD[1])], z)
    right = [(foot - slant, rise), (foot, 0), (0.55 * half_width(z), 0), (bonnet_edge(z), 0)]
    return [spot(s * x, deck(x, z) + up, z) for s, half in ((-1, right[::-1]), (1, right)) for x, up in half]


def inside(z):
    """The height of the frame inside. It is one flat plate from corner to corner."""
    return line([(at, deck(bonnet_edge(at), at) - FOLD) for at in (BONNET_FRONT, BONNET_REAR)], z)


def smaller(corners, by):
    """A flat outline whose sides all moved inward by the same way."""
    corners, done = [Vector(p) for p in corners], []
    for before, here, after in zip(corners[-1:] + corners[:-1], corners, corners[1:] + corners[:1]):
        a, b = (here - before).normalized(), (after - here).normalized()
        done.append(here + (b - a) * by / abs(a.cross(b)))
    return done


def panel():
    """The bonnet in one piece: skin, folded edges, and the frame with its openings."""
    shape = []

    def add(chart, surface, points, normal=None, spots=None, twice=False):
        """`twice`: the left side gets the same face, with the same piece of the texture."""
        points = [p for p, last in zip(points, points[-1:] + points[:-1]) if p != last]
        spots = spots or flat(points, normal)
        shape.append(Face(points, spots, chart, surface))
        if twice:
            shape.append(Face([(-p.x, p.y, p.z) for p in points[::-1]], spots[::-1], chart, surface))

    front, nose, bend, rear = (across(z) for z in ROWS)
    up, down = (0, 1, 0), (0, -1, 0)
    for k in range(7):
        add("skin", "skin", [front[k], nose[k], nose[k + 1], front[k + 1]], up)
        # Only the outer edges bend a second time.
        left, right = bend[:1] if k == 0 else [], bend[7:] if k == 6 else []
        add("skin", "skin", [nose[k], *left, rear[k], rear[k + 1], *right, nose[k + 1]], up)

    low = [spot(x, inside(z), z + lean) for x, z, lean in (
        (0, BONNET_FRONT, LEAN), (bonnet_edge(BONNET_FRONT), BONNET_FRONT, LEAN),
        (bonnet_edge(BONNET_REAR), BONNET_REAR, 0), (0, BONNET_REAR, 0))]
    other = [Vector((-p.x, p.y, p.z)) for p in low]
    edge = [front[7], nose[7], bend[7], rear[7]]
    add("fold.front", "skin", front + [low[1], low[0], other[1]])
    add("fold.rear", "skin", rear[::-1] + [other[2], low[3], low[2]])
    # The upper edge bends and the lower one is straight, so the folded side is made of flat triangles.
    for piece in ((edge[0], edge[1], low[1]), (edge[1], edge[2], low[1]), (edge[2], low[2], low[1]),
                  (edge[2], edge[3], low[2])):
        add("fold.side", "skin", list(piece), twice=True, spots=[(p.z, FOLD if p in low else 0) for p in piece])

    middle = [*MIDDLE, *[(-x, z) for x, z in MIDDLE[::-1]]]
    outlines = []
    for outline in (middle, BESIDE):
        rim = [spot(x, inside(z), z) for x, z in outline]
        floor = [spot(x, inside(z) + DEEP, z) for x, z in smaller(outline, WALL)]
        if outline is middle:
            # Only its right half: it starts and ends in the middle of the car.
            rim, floor = ([Vector((0, *p[0].yz)), *p[:3], Vector((0, *p[2].yz))] for p in (rim, floor))
        outlines.append(rim)
        for k in range(outline is middle, len(rim)):
            add("frame", "frame", [rim[k - 1], rim[k], floor[k], floor[k - 1]], down, twice=True)
        add("frame", "frame", floor, down, twice=True)
    plate = low + outlines[0][::-1]
    corners = plate + outlines[1]
    for triangle in tessellate_polygon([plate, outlines[1]]):
        points = [corners[k] for k in triangle]
        if Face(points, [], "", "").normal().y > 0:
            points.reverse()
        add("frame", "frame", points, down, twice=True)
    return outward(shape)


def arm_low(z):
    """The height of the hinge arm's lower side."""
    return inside(z) - line([(at, out) for at, _, out in ARM], z)


def build():
    rings = [
        [spot(ARM_X + s * wide, y, z) for s, y in (
            (-1, arm_low(z)), (1, arm_low(z)), (1, inside(z) + 0.03), (-1, inside(z) + 0.03))]
        for z, wide, _ in ARM
    ]
    arm = loft("arm", rings, "hinge", split=True)
    hook = prism(
        "hook", [spot(-0.07, inside(HOOK) + y, HOOK + z) for z, y in (
            (-0.12, 0.03), (-0.12, -0.08), (-0.06, -0.145), (0.19, -0.145), (0.15, -0.045), (0.0, -0.045),
            (0.0, 0.03))],
        (0.14, 0, 0), "steel",
    )
    # The badge lies on the slope between the front edge and the raised field.
    low, high = spot(0, deck(0, ROWS[0]), ROWS[0]), spot(0, deck(0, ROWS[1]) + RISE, ROWS[1])
    slope = math.atan2(high.y - low.y, high.z - low.z)
    x, z = BADGE
    badge = moved(
        box("badge", (-x, -0.03, -z), (x, 0.035, z), "chrome", top=(0.012, 0.012), top_side="badge"),
        Matrix.Translation((low + high) / 2) @ Matrix.Rotation(-slope, 4, "X"),
    )
    return {
        "meshes": {"Bonnet": [panel(), arm, mirrored(arm), hook, badge]},
        "sizes": {"fold.rear": 0.4, "badge.top": 2.4, "badge.bottom": 0.1, "badge": 0.5,
                  "arm.side0": 1.6, "arm.side2": 0.1, "arm": 0.5, "hook": 0.7},
        "bolts": [spot(s * ARM_X, arm_low(z), z) for s in (-1, 1) for z in ARM_BOLTS],
    }


# ---------- paint. x and z are the car's, so the front edge is at z -6.55 ----------


def place_of(some):
    return some.place[:, 0], some.place[:, 2] + MOUNT.z


def slot(x, z, one, two, wide):
    """How far each place is inside a slot with round ends, in studs. Below 0 it is outside."""
    (ax, az), (bx, bz) = one, two
    wx, wz = bx - ax, bz - az
    k = np.clip(((x - ax) * wx + (z - az) * wz) / max(wx * wx + wz * wz, 1e-9), 0, 1)
    return wide / 2 - np.hypot(x - ax - k * wx, z - az - k * wz)


def dots(some, chance):
    """Tiny stone chips: one in each small square, or none. How far each place is inside of it."""
    size = 0.10
    square = np.floor(some.spot / size)
    luck = [noise(np.column_stack([square, np.full(some.count, 8 + k)]), 1.0) for k in range(4)]
    away = np.hypot(*(some.spot[:, k] / size - square[:, k] - 0.2 - 0.6 * luck[k] for k in (0, 1)))
    return np.where(luck[2] < chance, (0.05 + 0.15 * luck[3] ** 2 - away) * size, -1.0)


def rusty(coat, some, eaten):
    """Rust under flaking paint. `eaten` is 0 where the paint is whole and 1 where it is long gone."""
    coat.add(rgb("#F6E6D2"), 0.6 * smooth(0.0, 0.3, eaten))
    coat.add(rgb("#8A4B24"), 0.92 * smooth(0.25, 0.5, eaten))
    spots = clouds(some.place, 0.09, 24)
    return rust_on(coat, some, 0.75 * smooth(0.45, 0.9, eaten) * smooth(0.25, 0.6, spots))


# Rust on the front edge, as (x, half its length, how far it has eaten in).
RUST = ((-2.02, 0.40, 0.21), (-0.92, 0.20, 0.07), (1.02, 0.34, 0.10), (2.14, 0.15, 0.25))


def paint_skin(some):
    """Skin and folded edges: dirty borders, scratches from the snow brush, chips and rust in front."""
    coat = car_paint(some, 8, wide=5.2)
    x, z = place_of(some)
    top, ahead = some.normal[:, 1] > 0.6, z - BONNET_FRONT
    spots, fine = clouds(some.place, 0.35, 8), clouds(some.place, 0.15, 21)
    side = np.interp(z, ROWS, [bonnet_edge(at) for at in ROWS]) - np.abs(x)
    border = np.minimum(side * 1.8, BONNET_REAR - z) + 0.4 * (spots - 0.5)
    coat.add(rgb("#FBF3E8"), 0.06 * smooth(0.05, 0.6, np.minimum(some.edge, some.corner)) * top)
    coat.add(rgb("#4E3F30"), 0.32 * smooth(0.34, 0.0, border) * top)
    coat.add(rgb("#4E3F30"), 0.28 * smooth(0.055, 0.0, some.corner))
    # Somebody stood on each side and swept the snow off, in arcs around the shoulder.
    swept = smooth(0.48, 0.7, clouds(some.place, 0.8, 9)) * top
    for left in (-1, 1):
        r = np.hypot(x - left * 3.3, z + 4.1 + 0.4 * left)
        brush = smooth(0.70, 0.95, noise(np.column_stack([r, r * 0, r * 0]), 0.025, 6 + left))
        coat.add(rgb("#FBF3E8"), 0.25 * brush * swept * (r < 2.6))
    chip = dots(some, 0.42 * smooth(1.4, 0.0, ahead) ** 2)
    coat.add(rgb("#EFE4D4"), 0.45 * smooth(-0.014, 0.004, chip))
    # Bigger flakes rust. They have no even shape and no pale rim, or they look like bullet holes.
    flake = clouds(some.place, 0.11, 23) - np.interp(ahead, (0.0, 0.6, 1.8), (0.66, 0.73, 0.84))
    coat.add(rgb("#8A4B24"), 0.85 * smooth(0.0, 0.03, flake))
    rust_on(coat, some, 0.6 * smooth(0.02, 0.07, flake))
    # Two jets that wash the windscreen.
    jet = 0.045 - np.hypot(np.abs(x) - 0.52, z + 2.52)
    coat.add(rgb("#2A2018"), 0.5 * smooth(-0.05, 0.0, jet) * top)
    coat.add(rgb("#1B1B1D"), smooth(-0.008, 0.008, jet) * top)
    coat.add(rgb("#9FA3A6"), 0.8 * smooth(0.024, 0.012, np.hypot(np.abs(x) - 0.52, z + 2.538)) * top)
    # Below the edge the rust goes on down the fold.
    lip = across(BONNET_FRONT)
    below = np.interp(x, [p.x for p in lip], [p.y for p in lip]) - some.place[:, 1]
    away = np.where(top, ahead, below + np.maximum(ahead - 0.06, 0))
    eaten = np.max([1 - np.hypot((x - at) / long, away / deep) for at, long, deep in RUST], axis=0)
    return rusty(coat, some, smooth(0.0, 0.55, eaten + 1.6 * (fine - 0.5)))


# The holes in the right half of the frame, as (one end, other end, width): five round ones along the
# rib, then the slots at the side, in front and at the back.
HOLES = [((0.443 + 0.3415 * t, -5.809 + 0.94 * t),) * 2 + (0.17,) for t in (0.40, 0.92, 1.44, 1.96, 2.48)] + [
    ((2.08, -5.55), (2.10, -5.15), 0.12), ((2.125, -4.75), (2.15, -4.35), 0.12),
    ((2.175, -3.95), (2.20, -3.55), 0.12),
    ((0.72, -6.20), (1.10, -6.20), 0.12), ((1.36, -6.20), (1.66, -6.20), 0.12),
    ((0.0, -2.54), (0.27, -2.54), 0.13), ((0.73, -2.54), (1.27, -2.54), 0.13),
]


def paint_frame(some):
    """The inside: holes that save weight, the folded seam, the lock's plate, oil from the engine."""
    # The openings' edges are bent, not cut, so they are worn wider and softer.
    some.edge = some.edge * 0.6
    coat = car_paint(some, 5, rust=0.7)
    x, z = place_of(some)
    x = np.abs(x)
    spots, fine = clouds(some.place, 0.3, 14), clouds(some.place, 0.15, 22)
    ends = (BONNET_FRONT, BONNET_REAR)
    frame = some.place[:, 1] + MOUNT.y < np.interp(z, ends, [inside(at) for at in ends]) + 0.01
    coat.add(rgb("#2B2118"), 0.45 * smooth(2.0, 0.4, np.hypot(x, (z + 4.0) * 0.8) + 1.2 * (spots - 0.5)))
    outer = np.interp(z, ends, [bonnet_edge(at) for at in ends]) - x
    outer = np.minimum(outer, np.minimum(z - BONNET_FRONT - LEAN, BONNET_REAR - z))
    coat.add(rgb("#FBF3E8"), 0.25 * smooth(0.03, 0.0, np.abs(outer - 0.085)))
    coat.add(rgb("#17110D"), 0.6 * smooth(0.025, 0.0, np.abs(outer - 0.115)))
    rusty(coat, some, smooth(0.0, 0.08, 0.16 * smooth(0.5, 0.95, spots) + 0.10 * (fine - 0.5) - outer))
    # The light falls from the front when the bonnet stands open.
    for one, two, wide in HOLES:
        coat.add(rgb("#FFF3E2"), 0.42 * smooth(-0.015, 0.01, slot(x, z - 0.03, one, two, wide)) * frame)
        coat.add(rgb("#17110D"), 0.55 * smooth(-0.015, 0.01, slot(x, z + 0.03, one, two, wide)) * frame)
        coat.add(rgb("#0E0B09"), 0.94 * smooth(-0.012, 0.012, slot(x, z, one, two, wide)) * frame)
    # The lock's plate with its rivets, and a rubber buffer in the corner.
    plate = np.minimum(0.27 - x, 0.19 - np.abs(z + 6.18))
    coat.add(rgb("#17110D"), 0.7 * smooth(-0.05, 0.0, plate) * frame)
    coat.add(rgb("#77797D") * (0.85 + 0.3 * fine)[:, None], smooth(-0.008, 0.008, plate) * frame)
    coat.add(rgb("#C9CBCC"), 0.6 * smooth(0.02, 0.0, np.abs(plate - 0.015)) * frame)
    rivet = 0.032 - np.hypot(x - 0.20, np.abs(z + 6.18) - 0.125)
    coat.add(rgb("#1A1512"), 0.7 * smooth(-0.025, 0.0, rivet) * frame)
    coat.add(rgb("#B9BABA"), smooth(-0.006, 0.006, rivet) * frame)
    rubber = 0.10 - np.hypot(x - 2.0, z + 6.18)
    coat.add(rgb("#18181A"), smooth(-0.01, 0.01, rubber))
    coat.add(rgb("#5C5B58"), 0.7 * smooth(0.02, 0.0, np.abs(rubber - 0.035)))
    return coat


def paint_hinge(some):
    """A steel strap with two bolts in it."""
    coat = metal(some, "#7A7C80", 10, rust=0.8)
    x, z = place_of(some)
    down = some.normal[:, 1] < -0.7
    for at in ARM_BOLTS:
        dx, dz = np.abs(x) - ARM_X, z - at
        r = np.hypot(dx, dz)
        head = hexagon(dx, dz, 0.052)
        coat.add(rgb("#1A1410"), 0.7 * smooth(0.125, 0.09, r) * down)
        coat.add(rgb("#8E8F90"), smooth(0.092, 0.084, r) * down)
        coat.add(rgb("#1A1410"), 0.8 * smooth(-0.014, 0.0, head) * down)
        steel = mix(rgb("#D2D0CA"), rgb("#8A8986"), smooth(-0.05, 0.05, dz))
        coat.add(steel, smooth(-0.003, 0.003, head) * down)
    return coat


def paint_badge(some):
    """Black enamel in a chrome rim: NORDIA."""
    coat = chrome(some)
    # Seen from the front of the car: x runs to the left, and z runs up.
    x, y = -some.spot[:, 0], some.spot[:, 1]
    enamel = np.minimum(BADGE[0] - 0.035 - np.abs(x), BADGE[1] - 0.03 - np.abs(y))
    coat.add(rgb("#141416"), smooth(0.0, 0.006, enamel))
    high, gap = 0.105, 0.62
    left = text_width("NORDIA", gap) * high / 2
    coat.add(rgb("#E9E6DC"), smooth(-0.003, 0.003, text(x + left, y + high / 2, "NORDIA", high, 0.022, gap)))
    return coat


SURFACES = {
    "skin": paint_skin,
    "frame": paint_frame,
    "hinge": paint_hinge,
    "badge": paint_badge,
}
