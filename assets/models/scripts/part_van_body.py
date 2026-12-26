"""van_body: the Valko from outside, with its four doors, its glass and its lamps.

The body is one closed skin, outside and inside. The doors, the lamps, the wipers, the fan and the exhaust
are meshes of their own, so that the game can move, light or change them. The zero point is the van's own:
on the ground, in the middle between the four wheels.
"""

import sys

sys.dont_write_bytecode = True

import math

from mathutils import Matrix, Vector

import valko_shape as v
from carve import Carved
from paint_van import BODY, CAP
from shared import box, lathe, loft, mirrored, moved, post, prism

# How far the solid shapes reach over the middle, and the ones that cut. No two may end on the same plane.
SOLID, OVER = -1.0, -1.6
# The walls' inner side: below the windows, at the gutter, and behind the back doors.
INSIDE, INSIDE_TOP, BACK_WALL, FIREWALL = 2.88, 2.73, 7.64, -5.0
# The wheel arches: their radius, how high above the hub their middle is, and their inner walls. The front
# wheels steer 41 degrees, so they need more room inside. A spring lets its wheel go up by 0.29.
ARCH, ARCH_UP, INNER_FRONT, INNER_REAR = 1.31, 0.13, 1.55, 2.225
# How thick the metal around the arches is inside. The cargo reaches to 2.15.
SKIN = 0.06
# How round the inner edge of the housings over the front wheels is, and how much the arch under it is slanted
# for that, so that the metal stays as thick there.
ROUND, SLANT = 0.20, 0.12
# How deep a door lies in the body, how wide the flange behind it is, and the gap around it.
DEEP, FLANGE, GAP = 0.11, 0.10, 0.028
# The windows as (y, z) or (x, y).
QUARTER = ((3.64, -5.00), (6.20, -4.08), (6.20, -3.25), (3.64, -3.25))
DOOR_WINDOW = ((3.64, -2.98), (6.16, -2.98), (6.16, -0.05), (3.64, -0.05))
BACK_WINDOW = ((0.30, 4.10), (2.30, 4.10), (2.24, 6.02), (0.30, 6.02))
SCREEN = ((3.68, 2.78), (6.44, 2.64))
# The black front with the lamps, and the opening behind the bars.
MASK, GRILLE = (2.90, 1.50, 2.62, -7.87), (1.50, 1.60, 2.52, -7.10)
FAN = (0.0, 2.06, -7.42)
# The heights of a back door's two hinges, and the z of the line around which it turns.
HINGES, HINGE = (2.02, 6.15), v.TAIL + 0.045
EXHAUST = (-1.35, 0.72, 7.98)


def along(profile, x0, x1, surface):
    """A shape with one outline, given as (z, y), all the way from x0 to x1."""
    return prism("cut", [(x0, y, z) for z, y in profile], (x1 - x0, 0, 0), surface)


def on_side(name, outline, deep, out, surface):
    """A plate that lies along the body's side. `outline` has (y, z), and the plate goes from `deep` inside the
    side to `out` outside of it."""
    rings = [[(v.side(y) + at, y, z) for y, z in outline] for at in (-deep, out)]
    return loft(name, rings, surface)


# ---------- the body ----------


def hull():
    """The whole van, still without holes. Its rings run from the nose to the tail."""
    def ring(z, top, small=0.0, up=None):
        """`top` has the corners above the belt line: across, height and z."""
        low = [(SOLID, v.SILL, z), (v.side(v.SILL) - small, v.SILL, z), (v.HALF - small, v.WIDE, z)]
        return low + [(x - small, y, at) for x, y, at in top] + [(SOLID, up or top[-1][1] + 0.03, top[-1][2])]

    def bonnet(z, y, small=0.0):
        return ring(z, [(v.HALF, y - 0.10, z), (v.HALF - 0.03, y - 0.03, z), (v.HALF - 0.12, y + 0.02, z),
                        (2.40, y + 0.06, z)], small)

    def house(z, lean=0.0, small=0.0):
        """`lean` moves the upper corners forward, for the ring at the windscreen's head."""
        top = [(v.HALF, v.BELT, z), (v.side(v.RAIL), v.RAIL, z), (2.80, 6.73, z), (2.42, 6.86, z)]
        if lean:
            top = [(x, min(y, 6.68), z) for x, y, z in top]
        return ring(z, [(x, y - small, z) for x, y, z in top], small)

    head = v.HEAD[0]
    rings = [bonnet(v.NOSE, 2.90, 0.12), bonnet(v.NOSE + 0.16, 2.94), bonnet(v.COWL[0], 3.40), house(head, 1.0),
             house(head + 0.42), house(v.TAIL - 0.12), house(v.TAIL, 0.0, 0.10)]
    return loft("hull", rings, "paint")


def room():
    """The room for the people and the cargo."""
    # The roof is not yet at its full height right behind the windscreen, so the ceiling rises to there too.
    low, high = v.BELT, 6.80
    front = [v.windscreen(y) + 0.15 for y in (low, v.RAIL, high)]
    return [
        along([(FIREWALL, v.FLOOR), (v.STEP, v.FLOOR), (v.STEP, v.BAY), (BACK_WALL, v.BAY), (BACK_WALL, low),
               (FIREWALL, low)], OVER, INSIDE, "cabin"),
        loft("room", [[(OVER, y, a), (x, y, a), (x, y, b), (OVER, y, b)] for y, x, a, b in (
            (low - 0.3, INSIDE - 0.2, FIREWALL + 0.2, BACK_WALL - 0.2), (low, INSIDE, front[0], BACK_WALL), (v.RAIL, INSIDE_TOP, front[1], BACK_WALL),
            (high, 2.40, v.HEAD[0] + 0.48, BACK_WALL))], "cabin"),
    ]


def bow(z, radius):
    """Half a ring around the middle of a wheel's arch, as (z, y), from its back to its front."""
    middle = v.RADIUS + ARCH_UP
    return [(z + radius * math.cos(math.pi * n / 12), middle + radius * math.sin(math.pi * n / 12)) for n in range(13)]


def housing():
    """The housing over a front wheel, beside the feet of who sits there. A square box looked like a block that
    somebody left in the cab, so it follows the arch from the floor to under the dashboard. In front of the wheel's
    middle, where nobody sees it, it is level and ends in the solid nose."""
    rings, inner = [], INNER_FRONT - SKIN
    for x, less in ((inner, ROUND), (inner + 0.35 * ROUND, 0.35 * ROUND), (inner + ROUND, 0.0), (2.98, 0.0)):
        back = bow(-v.AXLE, ARCH + SKIN - less)[:7]
        outline = [(back[0][0], 1.0), *back, (-5.3, back[-1][1]), (-5.3, 1.0)]
        rings.append([(x, y, z) for z, y in outline])
    return loft("hump", rings, "mat")


def humps():
    """What the wheel arches take from the room inside. The arches are cut out of these afterwards."""
    top = v.RADIUS + ARCH_UP + ARCH + SKIN
    return [housing(), box("hump", (INNER_REAR - SKIN, 2.0, v.AXLE - ARCH - SKIN), (2.98, top, v.AXLE + ARCH + SKIN), "cabin")]


def arches():
    def ring(x, z, radius):
        return [(x, y, at) for at, y in ((z + radius, 0.3), *bow(z, radius), (z - radius, 0.3))]

    front, rear = INNER_FRONT, INNER_REAR
    return [loft("cut", [ring(front, -v.AXLE, ARCH - SLANT), ring(front + SLANT, -v.AXLE, ARCH), ring(front + 2.2, -v.AXLE, ARCH)], "arch"),
            loft("cut", [ring(rear, v.AXLE, ARCH), ring(rear + 2.2, v.AXLE, ARCH)], "arch")]


def door_levels(y0, y1):
    return [y0, *(y for y in (v.WIDE, v.BELT) if y0 < y < y1), y1]


def slab(name, z0, z1, y0, y1, deep, out, surface):
    """A piece of the side between two depths below its skin."""
    return loft(name, [[(v.side(y) - deep, y, z0), (v.side(y) + out, y, z0), (v.side(y) + out, y, z1), (v.side(y) - deep, y, z1)]
                       for y in door_levels(y0, y1)], surface)


def openings():
    """Every opening: first the step in which a door lies, then the smaller hole behind it."""
    z0, z1, y0, y1 = v.DOOR
    f = FLANGE
    x1, b0, b1 = v.BACK_DOOR[1:]
    low, high = SCREEN
    return [
        slab("step", z0, z1, y0, y1, DEEP, 0.3, "jamb"),
        prism("hole", [(2.3, y, z) for y, z in ((v.FLOOR + 0.04, z0 + f), (y1 - f, z0 + f), (y1 - f, z1 - f), (v.FLOOR + 0.04, z1 - f))],
              (1.2, 0, 0), "seal"),
        box("step", (OVER, b0, v.TAIL - DEEP), (x1, b1, v.TAIL + 0.3), "jamb"),
        box("hole", (OVER - 0.1, v.BAY + 0.03, 7.3), (x1 - f, b1 - f, v.TAIL + 0.2), "seal"),
        prism("hole", [(OVER, low[0], -6.4), (low[1], low[0], -6.4), (high[1], high[0], -6.4), (OVER, high[0], -6.4)], (0, 0, 2.9), "seal"),
        prism("hole", [(2.2, y, z) for y, z in QUARTER], (1.4, 0, 0), "seal"),
    ]


def pressed():
    """Shallow fields pressed into the side where a bus would have windows."""
    return [on_side("field", [(3.66, a), (6.14, a), (6.14, b), (3.66, b)], 0.06, 0.3, "paint")
            for a, b in ((0.52, 3.86), (4.12, 7.46))]


def nose():
    """The black front, which stands out a little, and the opening for the cold air."""
    x, y0, y1, z = MASK
    gx, g0, g1, gz = GRILLE
    return (box("mask", (SOLID + 0.1, y0, z), (x, y1, v.NOSE + 0.2), "mask"),
            box("air", (OVER, g0, z - 0.3), (gx, g1, gz), "dark"))


# ---------- the doors ----------


def front_door():
    """The right front door. Its outer plate lies in the step and its inner side goes through the hole."""
    z0, z1, y0, y1 = v.DOOR
    g, f = GAP, FLANGE + GAP
    door = Carved(slab("door", z0 + g, z1 - g, y0 + g, y1 - g, DEEP - 0.012, 0.0, "paint"))
    door.join(slab("inner", z0 + f, z1 - f, v.FLOOR + 0.07, y1 - f, 0.235, -0.05, "trim"))
    door.cut(prism("hole", [(2.3, y, z) for y, z in DOOR_WINDOW], (1.2, 0, 0), "seal"))
    strip = slab("strip", z0 + g + 0.02, z1 - g - 0.02, 1.52, 1.68, 0.02, 0.032, "rubber")
    y, z = 3.12, -0.46
    handle = box("handle", (v.side(y) - 0.02, y - 0.06, z - 0.27), (v.side(y) + 0.033, y + 0.05, z + 0.27), "handle", top=(0.01, 0.04))
    pull = box("pull", (2.78, 2.72, -1.5), (2.87, 2.84, -0.7), "handle")
    return [door.faces(mirror=False), strip, handle, pull]


def back_door():
    """The right one of the two back doors. The handle comes on in `back_strip`, because only this one has it."""
    _, x1, y0, y1 = v.BACK_DOOR
    g, f = GAP, FLANGE + GAP
    door = Carved(box("door", (g / 2, y0 + g, v.TAIL - DEEP + 0.012), (x1 - g, y1 - g, v.TAIL), "paint"))
    door.join(box("inner", (g / 2 + 0.03, v.BAY + 0.06, 7.66), (x1 - f, y1 - f, v.TAIL - 0.05), "trim"))
    door.cut(prism("hole", [(x, y, 7.4) for x, y in BACK_WINDOW], (0, 0, 0.9), "seal"))
    straps = [box("strap", (x1 - 0.55, y - 0.05, v.TAIL - 0.03), (x1 - 0.045, y + 0.05, v.TAIL + 0.025), "handle") for y in HINGES]
    return [door.faces(mirror=False), *straps]


def back_strip():
    """The rubber strip that closes the slit between the two back doors, and their one handle. Both hang on the right door."""
    y0, y1 = v.BACK_DOOR[2:]
    return [box("strip", (-0.05, y0 + GAP + 0.02, v.TAIL + 0.004), (0.05, y1 - GAP - 0.02, v.TAIL + 0.03), "rubber"),
            box("grip", (0.15, 3.20, v.TAIL - 0.02), (0.27, 3.66, v.TAIL + 0.09), "handle", top=(0.02, 0.03), bottom=(0.02, 0.03))]


# ---------- what is put on ----------


def lamp():
    """The right headlight. The game's light sits just in front of it."""
    x, y, _ = v.LAMP
    return [lathe("lamp", ((0.0, 0.47), (0.10, 0.47), (0.12, 0.41), (0.17, 0.24)), 12,
                  (("ring", "strip", "chrome"), ("front", "disc", "lens"), ("front", "disc", "lens")),
                  at=(x, y, MASK[3] + 0.02), axis=(0, 0, -1), caps=(("foot", "chrome"), ("front", "lens")))]


def bumper(z, way):
    """A bumper from one side to the other. `way` is -1 in front and 1 at the back."""
    outline = [(3.12, z - way * 0.80), (3.12, z - way * 0.26), (2.92, z), (-2.92, z), (-3.12, z - way * 0.26), (-3.12, z - way * 0.80),
               (-3.00, z - way * 0.80), (-3.00, z - way * 0.30), (3.00, z - way * 0.30), (3.00, z - way * 0.80)]
    return prism("bumper", [(x, 0.86, at) for x, at in outline], (0, 0.40, 0), "bumper")


def mirror():
    """The right mirror on its arm. A driver sees the left one past the window's edge."""
    head = box("mirror", (3.17, 3.92, -4.42), (3.67, 4.66, -4.28), "handle", top=(0.03, 0), bottom=(0.03, 0), back="mirror")
    arm = prism("arm", [(3.02, 3.42, -4.42), (3.02, 3.52, -4.42), (3.36, 4.02, -4.39), (3.44, 3.98, -4.39)], (0, 0, 0.07), "handle")
    return [arm, head]


def outside():
    """Everything that is fixed to the outside."""
    gx, g0, g1, _ = GRILLE
    gutter = loft("gutter", [[(v.side(y) - 0.03, y, z) for y in (6.44, 6.52)] + [(v.side(6.5) + 0.045, 6.52, z), (v.side(6.5) + 0.045, 6.47, z)]
                             for z in (v.HEAD[0] + 0.1, v.TAIL - 0.16)], "paint")
    strips = [slab("strip", a, b, 1.52, 1.68, 0.02, 0.032, "rubber") for a, b in ((-7.5, -v.AXLE - ARCH - 0.05), (0.17, v.AXLE - ARCH - 0.05),
                                                                                (v.AXLE + ARCH + 0.05, 7.66))]
    hinges = [post("hinge", (v.BACK_DOOR[1], y - 0.10, HINGE), (0, 1, 0), 0.038, 0.20, 6, "handle") for y in HINGES]
    pairs = [gutter, *strips, *mirror(), *hinges,
             box("blink", (1.72, 1.29, v.NOSE - 0.05), (2.42, 1.43, v.NOSE + 0.05), "amber")]
    bars = [box("bar", (-gx - 0.04, y - 0.045, MASK[3] + 0.015), (gx + 0.04, y + 0.045, MASK[3] + 0.075), "mask")
            for y in (g0 + 0.115 + 0.23 * n for n in range(4))]
    return [
        *pairs, *map(mirrored, pairs), *bars,
        box("badge", (-0.62, 2.64, v.NOSE - 0.03), (0.62, 2.84, v.NOSE + 0.05), "badge"),
        bumper(-8.04, -1), bumper(8.04, 1),
        box("plate", (-0.80, 1.36, v.TAIL - 0.03), (0.80, 1.72, v.TAIL + 0.04), "plate"),
        post("cap", (v.side(CAP[0]) - 0.05, *CAP), (1, 0, 0), 0.17, 0.083, 8, "handle", end=0.15),
        # `Carved` cuts the exhaust's channel on both sides, and only the left one has a pipe in it.
        box("fill", (-EXHAUST[0] - 0.29, 0.64, 0.78), (-EXHAUST[0] + 0.29, 1.07, v.TAIL - 0.02), "paint"),
        box("vent", (-0.55, 6.86, 2.6), (0.55, 6.96, 3.5), "paint", top=(0.08, 0.10)),
    ]


def tail_lamp():
    return [box("tail", (2.685, 2.02, v.TAIL - 0.04), (2.945, 3.36, v.TAIL + 0.07), "tail", top=(0.015, 0.015), bottom=(0.015, 0.015))]


def channel():
    """The exhaust lies in a channel under the floor, so that it doesn't hang lower than the body."""
    x = -EXHAUST[0]
    return box("channel", (x - 0.27, 0.3, 0.8), (x + 0.27, 1.05, 8.4), "arch")


def exhaust():
    x, y, z = EXHAUST
    return [post("silencer", (x, 0.82, 1.0), (0, 0, 1), 0.19, 1.9, 8, "steel"),
            loft("pipe", [[(x + 0.085 * math.cos(a), h + 0.085 * math.sin(a), at) for a in (math.tau * n / 6 for n in range(6))]
                          for h, at in ((0.82, 2.86), (0.82, 7.3), (y, 7.6), (y, z))], "steel", ends=("steel", "dark"))]


def fan():
    """Six blades that turn behind the bars of the grille."""
    x, y, z = FAN
    made = [post("fan", (x, y, z - 0.06), (0, 0, 1), 0.13, 0.12, 6, "blade")]
    blade = box("blade", (-0.10, 0.07, -0.012), (0.12, 0.44, 0.012), "blade")
    for n in range(6):
        made.append(moved(blade, Matrix.Translation(FAN) @ Matrix.Rotation(math.tau * (n + 0.25) / 6, 4, "Z") @ Matrix.Rotation(math.radians(28), 4, "Y")))
    return made


def wiper(x):
    """An arm with its blade, lying on the lower edge of the windscreen. `x` is where it turns."""
    out = Vector((0, 0.336, -0.942))
    foot = Vector((x, 3.56, v.windscreen(3.56)))
    end = foot + Vector((-1.75, 0.34, 0.34 * 0.357))
    up = out.cross(end - foot).normalized() * 0.034
    arm = prism("arm", [foot - up + out * 0.06, foot + up + out * 0.06, end + up + out * 0.06, end - up + out * 0.06], out * 0.03, "handle")
    way = (end - foot).normalized()
    a, b = end - way * 1.15, end + way * 0.35
    up = up * 0.45
    blade = prism("blade", [a - up + out * 0.022, a + up + out * 0.022, b + up + out * 0.022, b - up + out * 0.022], out * 0.045, "rubber")
    return [post("arm", foot - out * 0.02, out, 0.06, 0.14, 6, "handle"), arm, blade]


# ---------- the glass ----------


def pane(name, outline, thick):
    return prism(name, outline, thick, "glass")


def side_pane(outline):
    """Glass along the leaning side, a little in from its outside."""
    return on_side("pane", outline, 0.10, -0.07, "glass")


def larger(outline, by):
    """An outline that reaches a little into the frame."""
    middle = [sum(p[k] for p in outline) / len(outline) for k in (0, 1)]
    return [tuple(p[k] + math.copysign(by, p[k] - middle[k]) for k in (0, 1)) for p in outline]


def build():
    mask, air = nose()
    low, high = SCREEN
    body = Carved(hull()).join(mask)
    body.cut(*room()).join(*humps()).cut(*arches(), *openings(), *pressed(), air, channel())
    front, back, head, tail = front_door(), back_door(), lamp(), tail_lamp()
    screen = [(s * (x + 0.03), y, v.windscreen(y) + 0.06) for s, y, x in (
        (-1, low[0] - 0.03, low[1]), (1, low[0] - 0.03, low[1]), (1, high[0] + 0.03, high[1]), (-1, high[0] + 0.03, high[1]))]
    quarter = side_pane(larger(QUARTER, 0.03))
    door_glass = side_pane(larger(DOOR_WINDOW, 0.03))
    back_glass = pane("back", [(x, y, v.TAIL - 0.10) for x, y in larger(BACK_WINDOW, 0.03)], (0, 0, 0.03))
    x1, z0 = v.BACK_DOOR[1], v.DOOR[0]
    wipers = {"WiperR": wiper(2.05), "WiperL": wiper(-0.25)}
    return {
        "meshes": {
            "Body": [body.faces(), *outside()],
            "DoorL": [mirrored(s) for s in front], "DoorR": front,
            "BackDoorL": [mirrored(s) for s in back], "BackDoorR": [*back, *back_strip()],
            "HeadlightL": [mirrored(s) for s in head], "HeadlightR": head,
            "TailLights": [*tail, *map(mirrored, tail)],
            **wipers, "Fan": fan(), "Exhaust": exhaust(),
            "Glass": [pane("screen", screen, (0, 0, 0.03)), quarter, mirrored(quarter)],
            "GlassDoorL": [mirrored(door_glass)], "GlassDoorR": [door_glass],
            "GlassBackL": [mirrored(back_glass)], "GlassBackR": [back_glass],
        },
        # The round surfaces. All others are flat panels with crisp edges.
        "soft": {"arch", "chrome", "lens", "steel", "mat"},
        "sizes": {"arch": 0.35, "seal": 0.4, "dark": 0.4, "jamb": 0.5, "cabin": 0.55, "mat": 1.2, "trim": 0.7, "paint.y-": 0.25,
                  "silencer": 0.35, "pipe": 0.35, "strip": 0.5, "fan": 0.6, "blade": 0.6, "badge.front": 3.6, "bumper": 0.7},
        "bolts": [],
        "points": {
            "door_l": ((-v.HALF, 0.0, z0), (0, 1, 0)), "door_r": ((v.HALF, 0.0, z0), (0, 1, 0)),
            "back_door_l": ((-x1, 0.0, HINGE), (0, 1, 0)), "back_door_r": ((x1, 0.0, HINGE), (0, 1, 0)),
            "headlight_l": ((-v.LAMP[0], *v.LAMP[1:]), (0, 0, -1)), "headlight_r": (v.LAMP, (0, 0, -1)),
            "wiper_l": ((-0.25, 3.56, v.windscreen(3.56)), (0, 0.336, -0.942)), "wiper_r": ((2.05, 3.56, v.windscreen(3.56)), (0, 0.336, -0.942)),
            "fan": (FAN, (0, 0, -1)), "exhaust": (EXHAUST, (0, 0, 1)),
        },
    }


SURFACES = BODY
