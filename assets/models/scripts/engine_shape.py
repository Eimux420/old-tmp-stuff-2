"""The Kettu's engine in numbers. All its parts are built to these, so they fit together.

Places are in studs, in the engine's own axes: x right, y up, z back, like the car's. The zero point is the
middle of the crankshaft. Cylinder 1 is in front, and they lie as far apart as the pipes of the carburettor.
"""

import math

# The four cylinders along the engine, their radius, and to which side each pin of the crankshaft looks. With all
# pins level, a player sees every bolt of the pistons equally well from below.
CYLINDERS, BORE, PINS = (-0.54, -0.18, 0.18, 0.54), 0.135, (1, -1, -1, 1)
THROW, ROD = 0.13, 0.42
# The middle of the pin in a piston, and the piston's top.
WRIST = math.sqrt(ROD**2 - THROW**2)
CROWN = WRIST + 0.09
# The block: its lower and its upper face, its front and its rear, half its width below and above.
BASE, DECK, FRONT, REAR = -0.07, 0.64, -0.80, 0.80
LOW_HALF, HIGH_HALF = 0.42, 0.33
# The camshaft: across, up, and the radius of its tunnel.
CAM, CAM_HOLE = (-0.225, 0.33), 0.082
# The lower end of the caps that hold the crankshaft, and where these caps are.
CAPS, CAP_LOW = (-0.36, 0.0, 0.36), -0.15
# Free room between two parts that lie on each other.
CLOSE = 0.005
# The gasket's thickness, and the lower face of the cylinder head.
THIN = 0.026
HEAD = DECK + THIN + 2 * CLOSE
# Where the two feet of the block stand: across, their lower end, and along.
FOOT, FOOT_LOW, FOOT_Z = 0.81, -0.375, -0.43

# Each slot of the engine. A part's zero point lies here, both on the stand and in the car.
SLOTS = {
    "block": (0.0, 0.0, 0.0), "pistons": (0.0, 0.30, 0.0), "cam": (CAM[0], CAM[1], FRONT), "oilpump": (0.0, CAP_LOW, 0.36),
    "oilpan": (0.0, BASE, 0.0), "gasket": (0.0, DECK, 0.0), "head": (0.0, round(HEAD, 4), 0.0),
}
# The zero point of the engine in the car and on its stand, whose own zero point is on the floor.
IN_CAR, ON_STAND = (0.0, 1.24, -4.0), (0.0, 2.45, 0.0)


def home(name, shapes):
    """The shapes of a part, counted from its own slot."""
    from mathutils import Matrix, Vector

    from shared import moved

    return [moved(shape, Matrix.Translation(-Vector(SLOTS[name]))) for shape in shapes]


def spot(name, x, y, z):
    """A place on the engine, counted from a slot."""
    return tuple(a - b for a, b in zip((x, y, z), SLOTS[name]))
