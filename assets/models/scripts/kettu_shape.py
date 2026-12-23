"""The Kettu's body in numbers: shape A, "the box", which the developer picked on 22 December 2026.

All body panels and the grey test car follow these lines, so their edges meet. Places are in studs,
in the car's axes: x right, y up, z back (the nose is at minus z). The zero point lies on the ground
in the middle between the four wheels. Most functions give the car's right half, so x is positive.
"""

import engine_shape

AXLE, TRACK, RADIUS = 4.286, 2.357, 1.036
NOSE, TAIL = -6.93, 7.53

# Heights: the body's lower edge, its widest line, the foot of the windows, the top of the side
# windows, the roof.
SILL, WAIST, BELT, RAIL, ROOF = 0.62, 2.2, 3.06, 4.76, 4.93
HALF = 2.80

# The body's upper edge along the car, as (z, y): at its sides and in its middle.
SHOULDER = [(NOSE + 0.20, 2.86), (-6.2, 2.96), (-2.0, 3.06), (2.2, 3.08), (4.1, 3.08), (6.9, 3.02),
            (TAIL - 0.18, 2.98)]
CROWN = [(NOSE + 0.26, 2.95), (-6.2, 3.06), (-2.0, 3.18), (2.2, 3.18), (4.1, 3.18), (6.9, 3.12),
         (TAIL - 0.24, 3.06)]

# The cabin, seen from the side, as z: foot and head of the windscreen, head and foot of the rear one.
COWL, ROOF_FRONT, ROOF_REAR, BACK = -2.05, -1.02, 3.42, 4.12

# Free room between a panel and the panels around it.
GAP = 0.03

# The door's opening in the body, as (y, z), from the bottom up.
DOOR_FRONT = [(0.98, -1.92), (2.2, -2.02), (3.04, -1.98)]
DOOR_REAR = [(0.98, 1.95), (2.2, 2.18), (3.04, 2.18)]

# The bonnet's front and rear edge.
BONNET_FRONT, BONNET_REAR = -6.55, -2.26


def line(points, at):
    """The height of a line of points at a place."""
    for (a, one), (b, two) in zip(points, points[1:]):
        if a <= at <= b:
            return one + (two - one) * (at - a) / (b - a)
    return points[0][1] if at < points[0][0] else points[-1][1]


def half_width(z):
    """Half the body's width at its waist. It gets a little narrower to both ends."""
    if z < -4.2:
        return HALF - 0.16 * ((-4.2 - z) / 2.7) ** 1.5
    if z > 4.4:
        return HALF - 0.16 * ((z - 4.4) / 3.1) ** 1.5
    return HALF


def side(y, z):
    """The body's side below the windows: how far out it is at a height."""
    if y <= WAIST:
        return half_width(z) - 0.10 * (WAIST - y) / (WAIST - SILL)
    return half_width(z) - 0.12 * (y - WAIST) / (line(SHOULDER, z) - WAIST)


def deck(x, z):
    """The height of the body's upper face, bonnet and boot lid included."""
    low, high = line(SHOULDER, z), line(CROWN, z)
    edge, flat = half_width(z) - 0.12, half_width(z) * 0.55
    return low + (high - low) * min(1.0, max(0.0, (edge - abs(x)) / (edge - flat)))


def cabin(y):
    """The cabin's side, which leans in: how far out it is at a height from BELT to RAIL."""
    return 2.66 - 0.34 * (y - BELT) / (RAIL - BELT)


def windscreen(y):
    """The windscreen's side edge: its z at a height from BELT to RAIL."""
    return COWL + (ROOF_FRONT - COWL) * (y - BELT) / (RAIL - BELT)


def bonnet_edge(z):
    """Half the bonnet's width."""
    return half_width(z) - line([(-6.55, 0.44), (-6.31, 0.42), (-6.0, 0.38), (-2.23, 0.30)], z)


# Where each slot of this set sits on the car, and how far the part is turned around up there.
SLOTS = {
    "wheel_fl": ((-TRACK, RADIUS, -AXLE), 180),
    "wheel_fr": ((TRACK, RADIUS, -AXLE), 0),
    "wheel_rl": ((-TRACK, RADIUS, AXLE), 180),
    "wheel_rr": ((TRACK, RADIUS, AXLE), 0),
    "battery": ((1.75, 1.95, -5.80), 0),
    "carb": ((0.34, 2.10, -4.0), 0),
    # Doors and bonnet turn around a line through these places. It lies on their outermost edge, so
    # that nothing turns into the body.
    "door_l": ((-HALF, 2.0, -1.97), 0),
    "door_r": ((HALF, 2.0, -1.97), 0),
    "bonnet": ((0.0, 3.22, BONNET_REAR), 0),
    # Set 3. The zero point of a front corner, and of the axle with its brakes, is on the line of the wheels.
    "corner_fl": ((-TRACK, RADIUS, -AXLE), 0),
    "corner_fr": ((TRACK, RADIUS, -AXLE), 0),
    "axle": ((0.0, RADIUS, AXLE), 0),
    "brakes_r": ((0.0, RADIUS, AXLE), 0),
    "rack": ((0.0, 0.78, -4.12), 0),
    "heater": ((0.0, 2.0, -2.215), 0),
    "dash": ((0.0, 2.68, -2.09), 0),
    "windscreen": ((0.0, 3.22, -1.953), 0),
    # Set 7: what one sees from outside and from the seat
    "bumper_f": ((0, 1.19, -6.665), 0),
    "bumper_r": ((0, 1.19, 7.352), 0),
    "headlights": ((0, 2.17, -6.48), 0),
    "rearlights": ((0, 2.25, 7.302), 0),
    "wipers": ((0, 3.186, -2.115), 0),
    "wheel_steer": ((-1.38, 2.47, -0.85), 0),
    "radio": ((0, 2.57, -1.3945), 0),
    "seat_r": ((0, 0.965, 3.0), 0),
    "handbrake": ((0, 1.327, 0.8), 0),
    "gearbox": ((0, 1.24, -3.122), 0),
    "driveshaft": ((0, 1.0, -0.862), 0),
    "exhaust": ((-0.62, 0.865, -3.02), 0),
    "tank": ((0, 1.168, 6.05), 0),
    "shocks_r": ((0, 1.036, 4.286), 0),
    "radiator": ((0, 1.17, -6.1), 0),
    "master": ((-1.16, 2.12, -2.424), 0),
    "loom": ((0, 2.464, -4.4), 0),
    "thermostat": ((0, 2.216, -4.796), 0),
    "waterpump": ((0.205, 1.66, -4.806), 0),
    "valvecover": ((0, 2.32, -4.0), 0),
    "exmani": ((-0.336, 2.03, -4.0), 0),
    "plugs": ((-0.334, 2.221, -4.0), 0),
    "dist": ((0.375, 1.48, -3.42), 0),
    "clutch": ((0, 1.24, -3.074), 0),
    "starter": ((0.665, 1.1, -3.135), 0),
    "alternator": ((0.8, 1.3, -4.62), 0),
    "fuelpump": ((0.424, 1.33, -4.06), 0),
    "fuellines": ((0.86, 0.614, 0), 0),
    "brakelines": ((-1.16, 0.614, 0), 0),
    "lightbar": ((0, 4.934, -0.4), 0),
    "skidplate": ((0, 0.614, -4.0), 0),
    "arb": ((0, 0.614, -5.33), 0),
    # Set 5: the seats, whose zero points are on the floor, and the engine's parts, which are built to engine_shape.py.
    "seat_d": ((-1.38, 0.80, 0.30), 0),
    "seat_p": ((1.38, 0.80, 0.30), 0),
    **{name: (tuple(round(a + b, 4) for a, b in zip(at, engine_shape.IN_CAR)), 0) for name, at in engine_shape.SLOTS.items()},
}

# Where the four stacks of beams stand under the body in the barn. They are no parts of the car.
STANDS = {
    "stand_fl": ((-2.2, 0.0, -2.35), 0),
    "stand_fr": ((2.2, 0.0, -2.35), 0),
    "stand_rl": ((-2.2, 0.0, 2.35), 0),
    "stand_rr": ((2.2, 0.0, 2.35), 0),
}
