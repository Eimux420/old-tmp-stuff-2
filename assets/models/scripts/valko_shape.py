"""The Valko's body in numbers: a boxy van of 1987 with a short nose.

The sizes and the places of seats, cargo, lamps and wheels are those of file 01, section 13, and of
docs/specs/van-body.md, "What the finished model needs". Places are in studs, in the van's axes: x right,
y up, z back (the nose is at minus z). The zero point lies on the ground in the middle between the wheels.
"""

import math

AXLE, TRACK, RADIUS = 4.64, 2.59, 1.107
NOSE, TAIL = -7.80, 7.86

# Heights: the lower edge, the widest place, the foot of the windows, the rain gutter, the roof.
SILL, WIDE, BELT, RAIL, ROOF = 0.62, 1.50, 3.42, 6.50, 6.96
HALF = 3.09

# The windscreen from the side, as (z, y): its foot at the bonnet and its head at the roof.
COWL, HEAD = (-5.50, 3.50), (-4.35, 6.72)

# The cab's floor and the cargo bay's, and where one becomes the other.
FLOOR, BAY, STEP = 1.10, 2.10, 0.05

# Where the driver's eyes are (VehicleCatalog.luau).
EYE = (-1.85, 5.1, -2.5)
SEATS = {"DriverSeat": (-1.85, 2.30, -2.00), "MiddleSeat": (0.10, 2.30, -2.00),
         "PassengerSeat": (1.90, 2.30, -2.00), "CargoSeat": (1.00, 3.05, 1.30)}
CARGO = ((-1.10, BAY, 3.70), (1.10, BAY, 3.70), (-1.10, BAY, 6.40), (1.10, BAY, 6.40))
LAMP = (2.30, 2.05, -8.10)

# The front door's opening as z from and to and y from and to, and a back door's as x and y.
DOOR = (-3.16, 0.14, 0.88, 6.36)
BACK_DOOR = (0.0, 2.64, 1.80, 6.36)

# The gauges: the middle of their panel, half its width and height, and how far it leans back so that it
# looks the driver in the eyes.
PANEL, PANEL_HALF, PANEL_LEAN = (-1.85, 4.242, -4.362), (0.86, 0.26), math.radians(24.75)
# The steering wheel: its middle, its radius, how far it leans away from upright.
WHEEL, WHEEL_RADIUS, WHEEL_LEAN = (-1.85, 3.58, -3.453), 0.74, math.radians(50)


# Each wheel's place, as in docs/specs/van-body.md. The left ones are the same model turned half around.
SLOTS = {name: ((x, RADIUS, z), 180 if x < 0 else 0) for name, x, z in (
    ("wheel_fl", -TRACK, -AXLE), ("wheel_fr", TRACK, -AXLE), ("wheel_rl", -TRACK, AXLE), ("wheel_rr", TRACK, AXLE))}


def side(y):
    """How far out the body's side is at a height."""
    if y <= WIDE:
        return HALF - 0.11 * (WIDE - y) / (WIDE - SILL)
    if y <= BELT:
        return HALF
    return HALF - 0.16 * (y - BELT) / (RAIL - BELT)


def windscreen(y):
    """The z of the windscreen's outside at a height."""
    (z0, y0), (z1, y1) = COWL, HEAD
    return z0 + (z1 - z0) * (y - y0) / (y1 - y0)


def on_panel(x, up, out):
    """A place on the gauges' panel: from its middle to the right, up along it, and out towards the eyes."""
    c, s = math.cos(PANEL_LEAN), math.sin(PANEL_LEAN)
    return PANEL[0] + x, PANEL[1] + up * c + out * s, PANEL[2] - up * s + out * c
