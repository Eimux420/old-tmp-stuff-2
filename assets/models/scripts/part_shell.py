"""kettu_shell: the bare body of the Kettu, onto which every other part is bolted.

It is one closed skin, outside and inside: the cabin, the engine bay, the wheel arches and the
underside. The boot stays shut, so there is nothing in it. All places are in the car's axes, and its
zero point is the car's own: on the ground, in the middle between the four wheels.
"""

import sys

sys.dont_write_bytecode = True

import math

import kettu_shape as k
from carve import Carved
from shared import box, loft, mirrored, post, prism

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
        "sizes": {},
        "bolts": [],
    }
