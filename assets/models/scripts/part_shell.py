"""kettu_shell: the bare body of the Kettu, onto which every other part is bolted.

It is one closed skin, outside and inside: the cabin, the engine bay, the wheel arches and the
underside. The boot stays shut, so there is nothing in it. All places are in the car's axes, and its
zero point is the car's own: on the ground, in the middle between the four wheels.
"""

import sys

sys.dont_write_bytecode = True

import math

import numpy as np

import kettu_shape as k
from carve import Carved
from coats import car_paint, leather, metal, photo, rust_on
from part_door import flaked
from shared import box, loft, mirrored, post, prism
from textures import Coat, clouds, grey, rgb, smooth

# How far the solid shapes reach over the middle of the car, and the ones that cut. No two shapes may
# end on the same plane there, or a cut can fail.
SOLID, OVER = -1.0, -1.6
# The slanted border along the shoulder and the ends, and the cabin's corners in front and behind.
EDGE, CORNERS = 0.06, (0.16, 0.07)
# The body's cross sections, as z and how much smaller they are. Lines of the body that nearly meet leave
# splinters, so none of these lies close to the foot of a post or the edge of a door.
ROWS = ((k.NOSE + 0.20, EDGE), (k.NOSE + 0.28, 0), (-6.2, 0), (-4.2, 0), (-1.93, 0), (4.42, 0), (5.6, 0),
        (6.9, 0), (k.TAIL - 0.26, 0), (k.TAIL - 0.18, EDGE))
# How thick the cabin's walls are: at the sides, where the door frames lie in them, and elsewhere.
SIDE_WALL, WALL = 0.24, 0.13

# The wheel arches: their radius, how high above the hub their middle is, and their inner walls. A
# spring lets its wheel move up by 0.29, and the front wheels steer, so they need more room inside.
ARCH, ARCH_UP, INNER_FRONT, INNER_REAR = 1.28, 0.10, 1.44, 1.80

# The cabin: its floor, half its width, the tunnel's top, the rear seat's pan. A player's head is about
# 3.6 above the seat and the roof is at 4.80 inside, so a pan higher than this puts heads through it.
FLOOR, INSIDE, TUNNEL, PAN = 0.80, 2.32, 1.32, 0.95
# The belt line. Up to here the cabin is only that wide, because the doors lie in the wall behind it, and
# they are thicker below their windows. From one height to the other the wall slopes out, on both sides.
BELT_LOW, BELT_HIGH = 3.08, 3.22
# The windows' lower and upper edge.
GLASS_LOW, GLASS_HIGH = BELT_HIGH, 4.68
# How wide the posts beside the windscreen are.
POST = 0.27
# Where the doors' inner side lies, below the belt line and beside the windows (from the cabin's side), and
# how wide the body's flange behind it is.
DOOR_DEEP, FRAME_DEEP, FLANGE = 2.40, 0.185, 0.09
QUARTER = ((GLASS_LOW, 2.40), (GLASS_HIGH - 0.04, 2.40), (GLASS_HIGH - 0.04, 3.04), (GLASS_LOW, 3.52))
LAMP = (1.98, 2.17, 0.385)
# The gap around the boot lid. It is wider than the others, or the driving camera on a phone shows it
# as a row of dots.
LID = 0.06
# The rubber strips between the wheels, as z from and to. The doors have the piece in the middle.
STRIPS = ((-6.35, -5.16), (-3.41, -2.05), (2.21, 3.41), (5.16, 6.95))


def along(profile, x0, x1, surface):
    """A shape with one outline, given as (z, y), all the way from x0 to x1."""
    return prism("cut", [(x0, y, z) for z, y in profile], (x1 - x0, 0, 0), surface)


def back(y):
    """The rear window's side edge: its z at a height."""
    return k.BACK + (k.ROOF_REAR - k.BACK) * (y - k.BELT) / (k.RAIL - k.BELT)


# ---------- the outside ----------


def hull():
    """Everything below the windows, still without holes."""
    rings = []
    for z, small in ROWS:
        top, edge = k.line(k.SHOULDER, z) - small, k.half_width(z) - 0.12 - EDGE
        right = [(k.side(k.SILL, z), k.SILL), (k.side(k.WAIST, z), k.WAIST), (k.side(top - EDGE, z), top - EDGE),
                 (edge, k.deck(edge, z) - small), (k.half_width(z) * 0.55, k.line(k.CROWN, z) - small)]
        rings.append([(SOLID, k.SILL, z), *[(x - small, y, z) for x, y in right],
                      (SOLID, k.line(k.CROWN, z) - small, z)])
    shape = loft("hull", rings, "paint")
    for face in shape:
        if all(abs(p.y - k.SILL) < 1e-6 for p in face.points):
            face.surface = "under"
    return shape


def cabin(low, side, wall, corners, surface, middle, room=False):
    """The cabin above the belt line. With thicker walls it is the room inside."""
    rings, (fore, aft) = [], corners
    lower = [(low, INSIDE), (BELT_LOW, INSIDE), (BELT_HIGH, None)] if room else [(low, None)]
    for y, x in (*lower, (k.RAIL - wall * 0.4, None), (k.ROOF - wall, k.cabin(k.RAIL) - 0.32 - side * 0.3)):
        x, front, rear = x or k.cabin(y) - side, k.windscreen(y) + wall, back(y) - wall
        if y > k.RAIL:
            front, rear = k.ROOF_FRONT + 0.42, k.ROOF_REAR - 0.42
        sides = [(x, y, front), (x, y, rear)]
        if fore:
            sides = [(x - fore, y, front), (x, y, front + fore), (x, y, rear - aft), (x - aft, y, rear)]
        rings.append([(middle, y, front), *sides, (middle, y, rear)])
    return loft("cabin", rings, surface)


# ---------- what is cut out ----------


def ends():
    """The slanted lower edges in front of the front wheels and behind the rear ones."""
    return [along([(-7.2, 0.3), (-7.2, 1.09), (-5.40, 0.60), (-5.40, 0.3)], OVER, 3.2, "under"),
            along([(7.8, 0.3), (7.8, 1.10), (5.45, 0.60), (5.45, 0.3)], OVER, 3.2, "under")]


def arches():
    """The wheel arches: round above the hub and straight down below it, as on a real car."""
    middle, made = k.RADIUS + ARCH_UP, []
    for inner, z in ((INNER_FRONT, -k.AXLE), (INNER_REAR, k.AXLE)):
        bow = [(z + ARCH * math.cos(math.pi * n / 12), middle + ARCH * math.sin(math.pi * n / 12)) for n in range(13)]
        made.append(along([(z + ARCH, 0.3), *bow, (z - ARCH, 0.3)], inner, inner + 2.0, "arch"))
    return made


def engine_bay():
    """The bay between two frame rails. It is open to the ground, like in a real car."""
    front, rear = k.BONNET_FRONT - k.GAP, k.BONNET_REAR + k.GAP
    rows = (front, -6.2, -4.2, rear)
    outline = [(OVER, 2.62, front), *[(k.bonnet_edge(z) + k.GAP, 2.62, z) for z in rows], (OVER, 2.62, rear)]
    return [
        box("bay", (OVER, 1.15, -6.30), (1.40, 4.4, -2.42), "bay"),
        box("bay", (OVER, 0.30, -6.12), (1.02, 1.30, -2.62), "bay"),
        box("bay", (OVER, 2.46, -6.42), (2.24, 4.3, -2.42), "bay"),
        box("bay", (OVER, 1.90, -6.30), (2.24, 4.2, -5.42), "bay"),
        prism("bay", outline, (0, 1.4, 0), "paint"),
    ]


def room_inside():
    """The room for the people. The rear seat lies between the two wheel arches."""
    high, seat, slope, arch = 2.96, 3.45, 3.90, 2.48
    behind = seat + (slope - seat) * (arch - PAN) / (high - PAN)
    return [
        cabin(2.90, SIDE_WALL, WALL, (0, 0), "cabin", OVER, room=True),
        # The bay reaches further back under the bonnet's rear edge, so the front wall steps back there.
        along([(-2.22, 1.35), (-1.72, FLOOR), (2.35, FLOOR), (2.47, PAN), (2.90, PAN), (2.90, high), (-2.10, high),
               (-2.10, 2.58), (-2.22, 2.48)], OVER, INSIDE, "cabin"),
        along([(2.60, PAN), (seat, PAN), (slope, high), (2.60, high)], OVER, 1.68, "cabin"),
        along([(2.70, arch), (behind, arch), (slope, high), (2.70, high)], OVER, INSIDE, "cabin"),
    ]


def tunnel(up, foot, wide, z0, z1, surface, middle):
    """The hump over the gearbox and the driveshaft, higher in front. Smaller, it is the hollow below."""
    rings = [[(middle, 0.70 - up * 4, z), (foot, 0.70 - up * 4, z), (wide, top - up, z), (middle, top - up, z)]
             for z, top in ((z0, TUNNEL + 0.34), (-1.1, TUNNEL), (z1, TUNNEL))]
    return loft("tunnel", rings, surface)


def rear_axle():
    """Room for the axle to move, and for the fuel tank behind it.

    The wheel arches keep their inner walls, or a bright gap shows behind the wheels. Only the axle
    itself goes through them, in a slot high enough for its way up and down.
    """
    return [along([(3.42, 0.3), (3.70, 1.72), (5.02, 1.72), (5.16, 1.18), (7.08, 1.18), (7.08, 0.3)], OVER, 1.68, "under"),
            along([(3.96, 0.3), (3.96, 1.50), (4.08, 1.62), (4.49, 1.62), (4.61, 1.50), (4.61, 0.3)], 1.50, 1.95, "under")]


def door():
    """The door's opening: a deep edge in which the door lies, and a smaller hole behind it.

    The door reaches further to the front than its window, so the edge steps back at the belt line.
    """
    last, high, f = k.DOOR_REAR[-1][1], k.RAIL - 0.03, FLANGE
    (low, z0), (_, z1), (_, z2) = k.DOOR_FRONT
    (_, r0), (_, r1), _ = k.DOOR_REAR

    def beside(y):
        return k.windscreen(y) + 0.13

    def deep(y):
        window = k.cabin(max(y, BELT_HIGH)) - FRAME_DEEP
        return window if y >= BELT_HIGH else k.line([(BELT_LOW, DOOR_DEEP), (BELT_HIGH, window)], y)

    over = BELT_LOW + 0.012
    rows = [(low, z0, r0), (k.WAIST, z1, r1), (BELT_LOW, z2, last),
            *[(y, beside(y), last) for y in (over, BELT_HIGH, high)]]
    hole = [(low + f, z0 + f), (k.WAIST, z1 + f), (3.0, z2 + f), (3.12, beside(3.12) + f - 0.01),
            (high - f, beside(high - f) + f - 0.01), (high - f, last - f), (k.WAIST, last - f), (low + f, r0 - f)]
    return [
        loft("edge", [[(deep(y), y, a), (3.4, y, a), (3.4, y, b), (deep(y), y, b)] for y, a, b in rows], "jamb"),
        along([(z, y) for y, z in hole], 1.6, 2.7, "seal"),
    ]


def windows():
    low, high = GLASS_LOW, GLASS_HIGH
    front = [(OVER, low), (k.cabin(low) - POST, low), (k.cabin(high) - POST, high), (OVER, high)]
    return [
        prism("hole", [(x, y, -2.6) for x, y in front], (0, 0, 2.2), "seal"),
        prism("hole", [(x, y, 2.9) for x, y in front], (0, 0, 1.8), "seal"),
        prism("hole", [(1.6, y, z) for y, z in QUARTER], (1.6, 0, 0), "seal"),
    ]


def face():
    """The flat place of the grille with a window to the radiator, and the places of all four lamps."""
    x, y, r = LAMP
    nose, tail = ROWS[0][0], ROWS[-1][0]
    return [
        box("grille", (OVER, 1.74, nose - 0.4), (k.half_width(nose) - 0.17, 2.60, nose + 0.07), "grille"),
        box("radiator", (OVER, 1.84, nose - 0.2), (1.30, 2.42, -6.25), "grille"),
        post("lamp", (x, y, nose + 0.28), (0, 0, -1), r, 0.6, 12, "grille"),
        box("lamp", (1.46, 1.95, tail - 0.06), (2.40, 2.55, tail + 0.4), "under"),
    ]


def boot():
    """The gap around the lid of the boot."""
    front, side, low, half = 4.62, 2.22, 2.72, LID / 2
    return [
        box("lid", (side - half, low, front), (side + half, 3.7, 7.7), "gap"),
        box("lid", (OVER, low + 0.08, front - half), (side + half, 3.6, front + half), "gap"),
        box("lid", (OVER, low - half, 7.2), (side + half, low + half, 7.6), "gap"),
    ]


# ---------- what is put on ----------


def strips():
    """The rubber strip that goes on from the doors."""
    made = []
    for a, b in STRIPS:
        rings = [[(k.side(k.WAIST, z) - 0.03, y0, z), (k.side(k.WAIST, z) + 0.042, y0 + 0.02, z),
                  (k.side(k.WAIST, z) + 0.042, y1 - 0.02, z), (k.side(k.WAIST, z) - 0.03, y1, z)]
                 for z, y0, y1 in ((a, 2.13, 2.27), (b, 2.13, 2.27))]
        made.append(loft("strip", rings, "rubber"))
    return made


def fittings():
    """Everything that is welded on: the strut towers, the battery's tray, the engine's beam, the filler cap."""
    x, y, z = k.SLOTS["battery"][0]
    tower = post("tower", (1.86, 2.44, -k.AXLE), (0, 1, 0), 0.36, 0.18, 8, "bay", end=0.30)
    out = k.side(2.62, 5.95)
    return [
        tower, mirrored(tower),
        box("tray", (x - 0.44, y - 0.09, z - 0.38), (x + 0.44, y - 0.005, z + 0.38), "bay"),
        box("cross", (-1.15, 0.64, -4.62), (1.15, 0.86, -4.24), "under"),
        post("cap", (out - 0.03, 2.62, 5.95), (1, 0, 0), 0.14, 0.08, 8, "cap", end=0.12),
    ]


def glass():
    """The rear window and the two small side windows. The windscreen is a part of its own."""
    low, high, over = GLASS_LOW - 0.03, GLASS_HIGH + 0.03, 0.03
    rear = [[(s * (k.cabin(y) - POST + over), y, back(y) - deep) for s, y in ((-1, low), (1, low), (1, high), (-1, high))]
            for deep in (0.05, 0.09)]
    (y0, z0), (y1, _), (_, z2), (_, z3) = QUARTER
    side = [[(k.cabin(y) - deep, y, z) for y, z in (
        (y0 - over, z0 - over), (y1 + over, z0 - over), (y1 + over, z2 + over), (y0 - over, z3 + over))]
        for deep in (0.06, 0.10)]
    quarter = loft("quarter", side, "glass")
    return [loft("rear", rear, "glass"), quarter, mirrored(quarter)]


def build():
    shell = Carved(hull()).join(cabin(2.80, 0.0, 0.0, CORNERS, "paint", SOLID + 0.1))
    shell.cut(*ends(), *room_inside())
    shell.join(tunnel(0.0, 0.60, 0.44, -2.32, 3.60, "cabin", SOLID + 0.2))
    shell.cut(tunnel(0.10, 0.50, 0.34, -2.72, 3.75, "under", OVER), *rear_axle(), *engine_bay(), *arches(), *door(),
              *windows(), *face(), *boot())
    side = strips()
    return {
        "meshes": {"Shell": [shell.faces(), *side, *map(mirrored, side), *fittings()], "Glass": glass()},
        # The round surfaces. All others are flat panels with crisp edges.
        "soft": {"arch", "grille"},
        # Nobody looks long at these places, so they get fewer pixels and the paint outside gets more.
        "sizes": {"under": 0.35, "arch": 0.4, "seal": 0.4, "gap": 0.4, "cross": 0.4, "grille": 0.5,
                  "tray": 0.5, "tower": 0.5, "strip": 0.5},
        "bolts": [],
    }


# ---------- paint. All places are the car's own, and both halves share their pixels ----------

# Where rust eats the sill from below: place along the car, height, half its length.
RUSTY = ((-2.62, 0.13, 0.34), (-0.55, 0.06, 0.30), (1.15, 0.09, 0.42), (2.72, 0.20, 0.30))
# The heights and the place across the car of the bolts that hold a door's hinges (part_door.py), and of
# the catch for its latch.
HINGES, HINGE_X, CATCH = (1.40, 2.60), 2.555, 2.52
# Where the bumpers sat: from and to which height. The front one has three bolts and the rear one two (file
# 01, section 3), at these places across the car.
BUMPER, BOLTS_FRONT, BOLTS_REAR = (1.02, 1.36), (0.0, 1.80), (1.80,)


def hole(coat, a, b, r):
    """An empty bolt hole with a rusty rim. `a` and `b` are the way from its middle."""
    far = np.hypot(a, b)
    coat.add(rgb("#6B3A1E"), 0.65 * smooth(r * 2.3, r * 1.1, far))
    return coat.add(rgb("#0C0A09"), smooth(r * 1.15, r * 0.85, far))


def from_arch(y, z):
    """How far a place on the side is from the edge of the nearest wheel arch."""
    up = np.maximum(y - k.RADIUS - ARCH_UP, 0)
    return np.hypot(np.abs(z) - k.AXLE, up) - ARCH


def paint_outside(some):
    """The outside: as worn as the doors and the bonnet, bleached on the roof, rust along the sills."""
    x, y, z = some.place.T
    # The petrol cap is only on the right, so its shadow may not go on the pixels that the left side shares.
    some.light = np.where((np.hypot(y - 2.62, z - 5.95) < 0.33) * (some.normal[:, 0] > 0.7), 1.0, some.light)
    # On these big panels the round chips of the photo look like bullet holes, so they are smaller and weaker.
    # Near the middle the two halves would join the marks into faces, so there are none.
    coat = car_paint(some, 12.8, rust=0.45, wide=6.5, deep=0.15 * smooth(0.10, 1.0, np.abs(x)))
    side, top = np.abs(some.normal[:, 0]) > 0.7, some.normal[:, 1] > 0.6
    spots, fine = clouds(some.place, 0.35, 41), clouds(some.place, 0.15, 42)
    # The same light on the sides as on the doors, or they look like parts of another car.
    coat.add(rgb("#FFF6EA"), 0.14 * smooth(2.3, 3.0, y) * smooth(4.6, 3.1, y) * ~top)
    coat.add(rgb("#1A1410"), 0.16 * smooth(2.1, 1.0, y) * ~top)

    # The sun bleached the roof most of all, in big soft patches down to the primer.
    roof = top * (y > 4.6)
    # Wide across the car, or the two halves, which share their pixels, make one big butterfly.
    bleached = 0.6 * clouds(some.place * np.array([0.35, 1, 1]), 0.9, 43) + 0.4 * clouds(some.place, 0.55, 70)
    coat.add(rgb("#F0DCC6"), roof * (0.22 + 0.24 * smooth(0.30, 0.75, bleached)))
    coat.add(rgb("#B9A28C"), 0.30 * roof * smooth(0.62, 0.80, 0.6 * bleached + 0.4 * fine))
    coat.add(rgb("#F0DCC6"), 0.14 * top * ~roof * smooth(0.3, 0.8, bleached))

    # Dirt lies along every seam, and around the lid of the boot in a soft dark line.
    coat.add(rgb("#4E3F30"), 0.28 * smooth(0.06, 0.0, some.corner))
    lid = np.where(z > 4.4, np.where(
        top, np.minimum(np.abs(np.abs(x) - 2.22) + 9 * (z < 4.6), np.abs(z - 4.62) + 9 * (np.abs(x) > 2.24)),
        np.abs(y - 2.72) + 9 * (np.abs(x) > 2.24) + 9 * (z < 7.0)), 9.0)
    coat.add(rgb("#1A120C"), 0.60 * smooth(0.12, 0.03, lid + 0.04 * (spots - 0.5)))

    # Water runs down from the windows and from the rubber strips.
    runs = smooth(0.50, 0.80, clouds(some.place * np.array([0.8, 0.10, 1]), 0.13, 61))
    coat.add(rgb("#2A1C12"), 0.26 * runs * smooth(2.5, 3.04, y) * smooth(3.26, 3.10, y) * side)
    coat.add(rgb("#2A1C12"), 0.32 * runs * smooth(1.5, k.WAIST, y) * (y < k.WAIST) * side)

    # Salt and slush from the road: a film below, thrown higher behind each wheel.
    wheel = from_arch(y, z)
    thrown = 0.7 * np.exp(-np.maximum(wheel, 0) / 0.45) * ~top
    film = np.clip(1 - (y - k.SILL) / (0.75 + thrown), 0, 1) * ~top
    coat.add(rgb("#857A6E"), film * (0.12 + 0.62 * clouds(some.place, 0.22, 62)))
    coat.add(rgb("#5E5246"), 0.32 * side * smooth(0.14, 0.0, wheel + 0.16 * (spots - 0.4)))

    # Behind the bumpers the paint never saw the sun, and their bolt holes are empty.
    ends = np.abs(some.normal[:, 2]) > 0.8
    strip = np.minimum(y - BUMPER[0], BUMPER[1] - y) + 0.02 * (fine - 0.5)
    coat.add(rgb("#3A1E10"), 0.20 * ends * smooth(-0.01, 0.03, strip))
    coat.add(rgb("#4E3F30"), 0.45 * ends * smooth(0.03, 0.0, np.abs(strip)))
    for places, here in ((BOLTS_FRONT, ends * (z < 0)), (BOLTS_REAR, ends * (z > 0))):
        for out in places:
            hole(coat, np.abs(x) - out + np.where(here, 0.0, 9.0), y - 1.19, 0.045)
    # The lock of the boot, in the middle under the lid's edge.
    if (ends * (z > 7)).any():
        far = np.hypot(x, y - 2.60) + np.where(ends * (z > 7), 0.0, 9.0)
        coat.add(rgb("#120D0A"), 0.7 * smooth(0.095, 0.065, far))
        coat.add(rgb("#A9B2B8"), smooth(0.068, 0.058, far))
        coat.add(rgb("#1A1A1C"), smooth(0.012, 0.007, np.abs(x)) * smooth(0.040, 0.034, np.abs(y - 2.60)) * (far < 1))

    # Rust: the sills from below, the lips of the arches in a few places.
    high = 0.22 * (clouds(some.place, 0.16, 68) - 0.5) - 0.02
    for middle, tall, long in RUSTY:
        high += tall * np.exp(-((z - middle) / long) ** 2)
    sill = np.where(np.abs(z) < k.AXLE - 1.0, high - (y - k.SILL), -9.0)
    lip = np.where(side, 0.11 * smooth(0.55, 0.72, clouds(some.place, 0.5, 69)) - 0.05 + 0.05 * (fine - 0.5) - wheel, -9.0)
    flaked(coat, some, np.maximum(sill, lip))
    return coat


def paint_jamb(some):
    """The door frame: paint that nobody ever washed, the pads of the hinges, the catch of the latch."""
    coat = car_paint(some, 22, rust=0.8)
    x, y, z = some.place.T
    x = np.abs(x)
    spots = clouds(some.place, 0.22, 44)
    coat.add(rgb("#3A2C20"), 0.45 * smooth(0.45, 0.8, spots))
    coat.add(rgb("#4E3F30"), 0.50 * smooth(1.5, 0.95, y) * (0.4 + 0.6 * spots))
    front, rear = (z < 0) * (some.normal[:, 2] > 0.7), (z > 0) * (some.normal[:, 2] < -0.7)
    for middle in HINGES:
        pad = np.maximum(np.abs(x - HINGE_X) - 0.10, np.abs(y - middle) - 0.19) + np.where(front, 0.0, 9.0)
        coat.add(rgb("#120D0A"), 0.6 * smooth(0.03, 0.0, np.abs(pad)))
        rust_on(coat, some, 0.6 * smooth(0.02, -0.02, pad) * smooth(0.35, 0.65, spots))
        for step in (-0.085, 0.085):
            hole(coat, x - HINGE_X + np.where(front, 0.0, 9.0), y - middle - step, 0.036)
    plate = np.maximum(np.abs(x - HINGE_X) - 0.10, np.abs(y - CATCH) - 0.17) + np.where(rear, 0.0, 9.0)
    coat.add(rgb("#120D0A"), 0.7 * smooth(0.03, 0.0, plate))
    coat.add(rgb("#7F8284") * (0.75 + 0.4 * spots)[:, None], smooth(0.005, -0.005, plate))
    coat.add(rgb("#121011"), smooth(0.0, -0.012, plate + 0.055) * (np.abs(y - CATCH) < 0.09))
    # The sill was stepped on for seventeen years.
    step = (some.normal[:, 1] > 0.7) * (y < 1.4)
    coat.add(rgb("#8B8983"), 0.55 * step * smooth(0.50, 0.70, clouds(some.place * np.array([1, 1, 0.4]), 0.25, 45)))
    return coat


def paint_bay(some):
    """The engine bay: body colour gone dull, with oil below and acid under the battery."""
    coat = car_paint(some, 31, rust=0.9, deep=0.18)
    x, y, z = some.place.T
    x = np.abs(x)
    spots, fine = clouds(some.place, 0.45, 46), clouds(some.place, 0.14, 47)
    coat.add(rgb("#5A4636"), 0.20 + 0.25 * smooth(0.4, 0.8, spots))
    coat.add(rgb("#221A14"), 0.80 * smooth(2.5, 0.8, y + 0.9 * (spots - 0.5)))
    # Beads pressed into the wall behind the engine: a light line above, a dark one below.
    wall = (np.abs(some.normal[:, 2]) > 0.7) * (z > -3.2) * (x < 1.9)
    for up in (1.75, 2.15):
        bead = np.abs(y - up) + np.where(wall > 0, 0.0, 9.0)
        coat.add(rgb("#120D0A"), 0.5 * smooth(0.055, 0.02, np.abs(y - up + 0.045) + np.where(wall > 0, 0.0, 9.0)))
        coat.add(rgb("#FBE6D2"), 0.28 * smooth(0.04, 0.0, bead))
    # The battery's acid ate the paint around its tray, on both sides because they share the pixels.
    bx, by, bz = k.SLOTS["battery"][0]
    acid = 0.72 - np.hypot(x - bx, z - bz) - 0.4 * np.abs(y - by + 0.05) + 0.9 * (fine - 0.5)
    return flaked(coat, some, 0.16 * smooth(0.0, 0.5, acid) - 0.07 + 0.12 * (fine - 0.5))


def paint_cabin(some):
    """Brown vinyl on the walls, a pale headlining, rubber mats, and bare painted metal under the seat."""
    x, y, z = some.place.T
    x = np.abs(x)
    up, side = some.normal[:, 1], np.abs(some.normal[:, 0]) > 0.7
    coat = leather(some, seed=6)
    spots, fine = clouds(some.place, 0.35, 48), clouds(some.place, 0.10, 49)

    # The side panels beside the rear seat, with the pleats and the strip of the doors.
    # The front of the wheel box has them too.
    front = (some.normal[:, 2] < -0.7) * (z > 2.5) * (z < 3.0) * (x > 1.68)
    panel = side * (z > 2.0) * (y > 1.0)
    t = (np.where(front, x, z) + 1.80) / 0.188 % 1
    here = (panel + front) * smooth(1.795, 1.805, y) * smooth(2.505, 2.495, y)
    coat.add(rgb("#1A0F08"), 0.62 * here * smooth(0.20, 0.0, np.minimum(t, 1 - t)))
    coat.add(rgb("#D9A877"), 0.24 * here * smooth(0.34, 0.0, np.abs(t - 0.42)))
    # The pleats end in a seam with pale stitches.
    seam, stitch = np.abs(y - 1.80), np.abs((np.where(front, x, z) / 0.075) % 1 - 0.5)
    coat.add(rgb("#120A05"), 0.75 * (panel + front) * smooth(0.030, 0.010, seam))
    coat.add(rgb("#D8B98C"), 0.75 * (panel + front) * smooth(0.014, 0.006, np.abs(y - 1.755)) * (stitch < 0.30))
    strip = np.abs(y - 2.52) + np.where(panel, 0.0, 9.0)
    coat.add(rgb("#120D0A"), 0.55 * smooth(0.06, 0.03, strip))
    coat.add(rgb("#B5BCC0"), smooth(0.028, 0.020, strip))

    # The headlining and the inside of the posts: pale once, now yellow, darkest over the seats.
    # A piped edge at the foot of the windows parts them from the vinyl.
    head = smooth(3.215, 3.225, y)
    grain = np.clip(grey(some.photo(photo["leather"], 1.6)) / grey(photo["leather"].mean), 0.75, 1.25)
    coat.add(rgb("#B7A78C") * (grain * (0.86 + 0.24 * spots))[:, None], head)
    coat.add(rgb("#6E5A40"), 0.45 * head * smooth(0.55, 0.8, clouds(some.place, 0.8, 50)))
    coat.add(rgb("#1A0F08"), 0.8 * smooth(0.035, 0.012, np.abs(y - 3.225)))
    coat.add(rgb("#A98055"), 0.8 * smooth(0.014, 0.006, np.abs(y - 3.190)))
    bow = np.abs((z + 0.2) / 1.15 % 1 - 0.5) * 1.15
    coat.add(rgb("#5A4934"), 0.55 * (up < -0.7) * (y > 4.5) * smooth(0.025, 0.0, bow))

    # Rubber mats on the floor, with ribs, dirt from boots, and dried salt.
    floor = (up > 0.7) * (y < 0.9)
    ribs = np.abs(x / 0.13 % 1 - 0.5) * 2
    coat.add(rgb("#2A2725") * (0.8 + 0.5 * spots)[:, None], floor)
    coat.add(rgb("#0E0D0C"), 0.55 * floor * smooth(0.45, 0.15, ribs))
    coat.add(rgb("#7A6A56"), 0.55 * floor * smooth(0.42, 0.72, spots))
    coat.add(rgb("#C9C4BA"), 0.30 * floor * smooth(0.62, 0.85, 0.5 * fine + 0.5 * clouds(some.place, 0.7, 51)))
    # Everything low was kicked and got wet.
    coat.add(rgb("#6B5D4C"), 0.55 * ~floor * smooth(0.75, 0.0, y - 0.8 + 0.5 * (spots - 0.5)))
    # The wall behind the engine wears black felt, because the dashboard hides it.
    felt = (np.abs(some.normal[:, 2]) > 0.35) * (z < -1.6) * (y < 3.0)
    coat.add(rgb("#231F1D") * (0.75 + 0.6 * fine)[:, None], felt * 0.92)

    # Under the rear seat and behind it nobody ever put vinyl: plain metal in the body's colour.
    pan = ((z > 2.36) * (z < 3.95) * (x < 1.68) * (y < 2.55) * (~side)
           * (up > -0.2) * ((y > 0.9) + (z > 3)) * ~((up > 0.9) * (x < 0.5) * (y > 1.2) * (y < 1.4))) > 0
    metal_ = car_paint(some, 27, rust=1.0)
    metal_.add(rgb("#3A2C20"), 0.22 + 0.4 * smooth(0.45, 0.8, spots))
    coat.colour = np.where(pan[:, None], metal_.colour, coat.colour)
    coat.cover = np.where(pan, metal_.cover, coat.cover)
    # The vinyl of the rear wall ends in a hem above the bare metal.
    hem = ~side * (z > 3.2) * (z < 3.95) * (x < 1.68)
    coat.add(rgb("#1A0F08"), 0.8 * hem * smooth(0.035, 0.012, np.abs(y - 2.55)))
    return coat.add(rgb("#A98055"), 0.7 * hem * smooth(0.016, 0.006, np.abs(y - 2.59)))


def paint_under(some):
    """Black underseal with road dirt on it, and rust where stones broke it."""
    grain = np.clip(grey(some.photo(photo["grain"], 1.4)) / 0.40, 0.6, 1.4)
    spots = clouds(some.place, 0.30, 52)
    coat = Coat(some, rgb("#2E2A27") * grain[:, None])
    coat.add(rgb("#6E6152"), 0.45 * smooth(0.45, 0.8, spots))
    rust_on(coat, some, 0.75 * smooth(0.66, 0.78, clouds(some.place, 0.42, 53)))
    rust_on(coat, some, 0.6 * smooth(0.03, 0.005, some.edge + 0.06 * spots))
    return coat.shade(0.45 + 0.55 * some.light)


def paint_arch(some):
    """The wheel arches: underseal, and dried slush where the wheel throws it."""
    grain = np.clip(grey(some.photo(photo["grain"], 1.4, (0.4, 0.7))) / 0.40, 0.6, 1.4)
    spots = clouds(some.place, 0.28, 54)
    coat = Coat(some, rgb("#262321") * grain[:, None])
    coat.add(rgb("#77695A"), 0.55 * smooth(0.42, 0.75, spots) * smooth(2.5, 1.0, some.place[:, 1]))
    rust_on(coat, some, 0.5 * smooth(0.70, 0.82, clouds(some.place, 0.4, 55)))
    return coat.shade(0.40 + 0.60 * some.light)


def paint_grille(some):
    """Satin black behind the grille and the lamps, dusty on every ledge."""
    spots = clouds(some.place, 0.22, 56)
    coat = Coat(some, rgb("#232427") * (0.8 + 0.4 * spots)[:, None])
    coat.add(rgb("#8A7F72"), 0.40 * (some.normal[:, 1] > 0.5) + 0.22 * smooth(0.55, 0.85, spots))
    coat.add(rgb("#6B6A68"), 0.45 * smooth(0.025, 0.0, some.edge))
    rust_on(coat, some, 0.6 * smooth(0.72, 0.84, clouds(some.place, 0.35, 57)))
    return coat.shade(0.45 + 0.55 * some.light)


def paint_rubber(some):
    """The strip against other people's doors, grey with age, the same as on the doors."""
    y, spots = some.place[:, 1], clouds(some.place, 0.25, 65)
    coat = Coat(some, rgb("#242426") * (0.8 + 0.5 * spots)[:, None])
    coat.add(rgb("#8A867F"), 0.55 * smooth(2.235, 2.26, y) + 0.25 * smooth(0.55, 0.85, spots))
    coat.add(rgb("#09090A"), 0.6 * smooth(0.014, 0.004, np.abs(y - 2.185)) + 0.5 * smooth(2.17, 2.14, y))
    return coat.shade(0.5 + 0.5 * some.light)


def paint_seal(some):
    """Black rubber around the doors and the windows, with a thin worn edge."""
    coat = Coat(some, rgb("#1C1C1E") * (0.8 + 0.5 * clouds(some.place, 0.2, 58))[:, None])
    coat.add(rgb("#6E6B67"), 0.35 * smooth(0.02, 0.0, some.edge))
    return coat.shade(0.5 + 0.5 * some.light)


def paint_cap(some):
    """The petrol cap: dull metal with a bar to turn it, on a dark ring."""
    coat = metal(some, "#8E9398", 9, rust=0.3)
    _, y, z = some.place.T
    a, b, face = z - 5.95, y - 2.62, some.normal[:, 0] > 0.9
    r = np.hypot(a, b)
    coat.add(rgb("#17130F"), 0.9 * ~face)
    coat.add(rgb("#17130F"), 0.7 * face * smooth(0.016, 0.004, np.abs(r - 0.088)))
    bar = np.maximum(np.abs(a) - 0.022, np.abs(b) - 0.075)
    coat.add(rgb("#2A2622"), 0.7 * face * smooth(0.018, 0.0, bar))
    return coat.add(rgb("#C9CDD0"), 0.9 * face * smooth(0.002, -0.006, bar))


SURFACES = {
    "paint": paint_outside,
    "jamb": paint_jamb,
    "bay": paint_bay,
    "cabin": paint_cabin,
    "under": paint_under,
    "arch": paint_arch,
    "grille": paint_grille,
    "rubber": paint_rubber,
    "seal": paint_seal,
    "gap": lambda some: Coat(some, rgb("#0E0D0D")).shade(0.6 + 0.4 * some.light),
    "cap": paint_cap,
}
