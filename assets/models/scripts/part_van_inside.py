"""van_inside: what the people in the Valko see and sit on, and the wooden box in the cargo bay.

`Dash` is the dashboard with everything that stays where it is. The steering wheel, the choke knob, the
key and the gas pedal are meshes of their own, because the game moves them. `Gauges` is the panel on which
the game draws its dials. The walls, the floors and the doors belong to van_body.

The dashboard is made for the driver's eyes (valko_shape.EYE). On a level look a player sees 37 degrees
down, and the road starts 16 degrees down over the hood. So the gauges, the key and the choke lie between.
"""

import sys

sys.dont_write_bytecode = True

import math

import numpy as np
from mathutils import Matrix, Vector

import valko_shape as v
from coats import grey_coat
from shared import box, lathe, loft, moved, post, prism

HALF = 2.835
# The dashboard from the side, as (z, y).
SIDE = ((-4.96, 2.78), (-4.96, 3.36), (-5.20, 3.44), (-5.16, 3.62), (-4.95, 3.74), (-4.22, 3.80), (-4.06, 3.70), (-4.00, 3.46),
        (-4.18, 2.96), (-4.30, 2.78))
# The housing of the gauges reaches to the right for the key and the choke. Across from the panel's middle.
HOUSE = (-0.95, 1.55)
# The key and the choke on the panel: to the right of its middle, and up.
KEY, CHOKE = (1.09, -0.08), (1.36, 0.06)
# How far the game should pull the choke knob out, in studs. The rod is only a little longer.
CHOKE_TRAVEL = 0.38
OUT = Vector((0, math.sin(v.PANEL_LEAN), math.cos(v.PANEL_LEAN)))
SEAT_WIDE = 0.83
PEDALS = {"clutch": -2.42, "brake": -1.94, "gas": -1.42}
BOX, BOX_HALF, BOX_HIGH, LID = (1.00, v.BAY, 1.30), 0.85, 0.85, 0.20


def on_dash(y):
    """The z of the dashboard's sloped front at a height."""
    (z0, y0), (z1, y1) = SIDE[7], SIDE[8]
    return z0 + (z1 - z0) * (y0 - y) / (y0 - y1)


def plate(name, x0, x1, y0, y1, thick, surface):
    """A flat piece on the front of the dashboard."""
    out = Vector((0, on_dash(y1) - on_dash(y0), y0 - y1)).normalized()
    out = Vector((0, -abs(out.y), abs(out.z)))
    return prism(name, [(x, y, on_dash(y) - 0.02) for x, y in ((x0, y0), (x1, y0), (x1, y1), (x0, y1))], out * (thick + 0.02), surface)


def panel_piece(name, x0, x1, up0, up1, low, high, surface):
    """A flat piece on the panel of the gauges."""
    points = [v.on_panel(x, up, low) for x, up in ((x0, up0), (x1, up0), (x1, up1), (x0, up1))]
    return prism(name, points, OUT * (high - low), surface)


def dashboard():
    a, b = HOUSE
    x = v.PANEL[0]
    body = prism("body", [(-HALF, y, z) for z, y in SIDE], (2 * HALF, 0, 0), "vinyl")

    def across(name, points, x0, x1, surface="vinyl"):
        return prism(name, [v.on_panel(x0, up, out) for up, out in points], (x1 - x0, 0, 0), surface)

    house = across("house", [(-0.44, 0.03), (0.30, 0.03), (0.35, -0.10), (0.24, -0.52), (-0.50, -0.42)], a, b)
    hood = across("hood", [(0.275, 0.0), (0.262, 0.21), (0.315, 0.22), (0.365, -0.10)], a - 0.02, b + 0.02)
    cheeks = [across("cheek", [(-0.32, 0.0), (-0.30, 0.07), (0.27, 0.20), (0.27, 0.0)], c, c + 0.05) for c in (a - 0.015, 0.905, b - 0.035)]
    return [body, house, hood, *cheeks]


def controls():
    """What a hand reaches for: the barrel of the key, the plate of the choke, the heater, the radio."""
    kx, ku = KEY
    cx, cu = CHOKE
    return [
        panel_piece("choke_plate", cx - 0.125, cx + 0.125, cu - 0.17, cu + 0.13, 0.0, 0.05, "plate"),
        post("sleeve", v.on_panel(cx, cu, 0.04), OUT, 0.050, 0.035, 8, "chrome"),
        post("barrel", v.on_panel(kx, ku, 0.02), OUT, 0.085, 0.055, 10, "chrome"),
        plate("heater", -0.62, 0.22, 3.12, 3.38, 0.03, "heater"), plate("radio", 0.34, 1.14, 3.12, 3.38, 0.035, "radio"),
        plate("lid", 1.30, 2.62, 3.04, 3.40, 0.03, "lid"),
        *[box("vent", (c - 0.36, 3.755, -4.86), (c + 0.36, 3.815, -4.72), "vent") for c in (0.55, 2.1)],
    ]


def floor_things():
    """The steering column, the stalk, two pedals, the gear lever and the handbrake."""
    wheel, lean = Vector(v.WHEEL), v.WHEEL_LEAN
    down = Vector((0, -math.sin(lean), -math.cos(lean)))
    column = post("column", wheel + down * 0.13, down, 0.12, 1.32, 8, "black", end=0.10)
    stalk = prism("stalk", [wheel + down * 0.30 + Vector((-0.05, 0.02, 0)), wheel + down * 0.30 + Vector((-0.05, -0.02, 0)),
                            wheel + down * 0.16 + Vector((-0.62, 0.0, 0)), wheel + down * 0.16 + Vector((-0.62, 0.035, 0))], (0, 0, 0.035), "black")
    made = [column, stalk]
    for name in ("clutch", "brake"):
        made += pedal(PEDALS[name], 0.17)
    foot = Vector((-0.86, v.FLOOR - 0.02, -3.45))
    top = Vector((-0.74, 2.98, -3.20))
    made += [post("boot", foot, (0, 1, 0), 0.22, 0.22, 8, "black", end=0.09),
             post("lever", foot + Vector((0, 0.15, 0)), top - foot, 0.035, (top - foot).length - 0.12, 6, "chrome"),
             lathe("knob", ((0, 0.05), (0.05, 0.10), (0.14, 0.09), (0.18, 0.04)), 8, (("side", "strip", "black"),) * 3, at=top, axis=top - foot,
                   caps=(("foot", "black"), ("top", "black")))]
    brake = Vector((-0.86, 1.10, -1.95))
    made += [post("handbrake", brake, (0, 0.55, -0.84), 0.045, 1.15, 6, "black", end=0.055)]
    return made


def pedal(x, half):
    """A pad on its arm. The driver's feet come from behind."""
    pad = prism("pad", [(x - half, 1.52, -3.10), (x + half, 1.52, -3.10), (x + half, 1.90, -3.22), (x - half, 1.90, -3.22)],
                Vector((0, 0.30, 0.95)) * 0.06, "black")
    arm = prism("arm", [(x - 0.04, 1.80, -3.21), (x + 0.04, 1.80, -3.21), (x + 0.04, 2.86, -4.10), (x - 0.04, 2.86, -4.10)],
                (0, 0.0, -0.08), "steel")
    return [arm, pad]


def above():
    """The mirror in the middle of the windscreen and the two sun visors."""
    glass = [box("mirror", (-0.42, 5.98, -4.36), (0.42, 6.22, -4.28), "black", back="mirror", top=(0.02, 0), bottom=(0.02, 0)),
             box("stem", (-0.04, 6.18, -4.34), (0.04, 6.62, -4.30), "black")]
    return glass + [prism("visor", [(x - 0.62, 6.66, -3.98), (x + 0.62, 6.66, -3.98), (x + 0.62, 6.44, -4.16), (x - 0.62, 6.44, -4.16)],
                          Vector((0, -0.63, 0.77)) * 0.05, "visor") for x in (-1.6, 1.6)]


def rim(name, sides=20):
    """The ring of the steering wheel, with five flat sides around."""
    r, t = v.WHEEL_RADIUS, 0.058
    around = [(t * math.sin(a), r + t * math.cos(a)) for a in (math.tau * n / 5 + math.pi / 5 for n in range(5))]
    return lathe(name, around, sides, (("ring", "strip", "black"),) * 5, closed=True, axis=(0, 0, 1))


def steering_wheel():
    """It lies flat, as in a lorry. In its own axes it looks along z and stands upright; `lay` puts it in its place."""
    lay = Matrix.Translation(v.WHEEL) @ Matrix.Rotation(-v.WHEEL_LEAN, 4, "X")
    hub = lathe("hub", ((-0.10, 0.10), (-0.05, 0.19), (0.05, 0.17), (0.07, 0.12)), 10, (("side", "strip", "black"),) * 3, axis=(0, 0, 1),
                caps=(("foot", "black"), ("top", "horn")))
    spokes = []
    for degrees in (0, 180, 270):
        turn = Matrix.Rotation(math.radians(degrees), 4, "Z")
        spokes.append(moved(box("spoke", (0.10, -0.075, -0.03), (v.WHEEL_RADIUS, 0.075, 0.015), "black"), turn))
    return [moved(shape, lay) for shape in (rim("rim"), hub, *spokes)]


def choke_knob():
    x, up = CHOKE
    return [post("rod", v.on_panel(x, up, -CHOKE_TRAVEL - 0.03), OUT, 0.026, CHOKE_TRAVEL + 0.12, 6, "chrome"),
            lathe("choke", ((0.08, 0.05), (0.10, 0.092), (0.20, 0.100), (0.225, 0.075)), 10,
                  (("side", "strip", "knob"), ("side", "strip", "knob"), ("top", "disc", "knob")), at=v.on_panel(x, up, 0), axis=OUT,
                  caps=(("foot", "knob"), ("top", "knob")))]


def key():
    """The key in its barrel, with a tag on a ring."""
    x, up = KEY
    return [panel_piece("blade", x - 0.012, x + 0.012, up - 0.04, up + 0.04, 0.05, 0.12, "steel"),
            panel_piece("bow", x - 0.022, x + 0.022, up - 0.075, up + 0.075, 0.12, 0.24, "key"),
            panel_piece("tag", x - 0.05, x + 0.05, up - 0.27, up - 0.10, 0.155, 0.185, "tag")]


def cushion(x0, x1):
    """The seat and the back of one seat or of the bench."""
    seat = loft("cushion", [[(x0 + i, 2.12, z0), (x1 - i, 2.12, z0), (x1 - i, y - i, z0), (x0 + i, y - i, z0)]
                            for z0, y, i in ((-2.92, 2.40, 0.05), (-2.80, 2.50, 0.0), (-1.05, 2.42, 0.0))], "seat")
    def back(y, i, front):
        z = -1.06 + (y - 2.36) * 0.13
        i += 0.02
        return [(x0 + i, y, z - front), (x1 - i, y, z - front), (x1 - i, y, z + 0.16), (x0 + i, y, z + 0.16)]
    rest = loft("back", [back(2.36, 0.0, 0.18), back(4.18, 0.0, 0.18), back(4.44, 0.10, 0.10)], "seat")
    return [seat, rest]


def seats():
    x = v.SEATS["DriverSeat"][0]
    bench = v.SEATS["MiddleSeat"][0] - SEAT_WIDE, v.SEATS["PassengerSeat"][0] + SEAT_WIDE + 0.02
    made = [*cushion(x - SEAT_WIDE, x + SEAT_WIDE), *cushion(*bench)]
    for a, b in ((x - 0.70, x + 0.70), (bench[0] + 0.08, bench[1] - 0.08)):
        made.append(box("base", (a, v.FLOOR - 0.03, -2.70), (b, 2.14, -1.10), "base"))
    return made


def cargo():
    """The wooden box, on which a friend sits: planks with two battens, and its lid."""
    x, y, z = BOX
    h = BOX_HALF - 0.03
    crate = box("crate", (x - h, y - 0.01, z - h), (x + h, y + BOX_HIGH + 0.01, z + h), "wood")
    lid = box("lid", (x - BOX_HALF, y + BOX_HIGH, z - BOX_HALF), (x + BOX_HALF, y + BOX_HIGH + LID, z + BOX_HALF), "wood_lid", top=(0.02, 0.02))
    battens = [box("batten", (x + a - 0.09, y + 0.04, z + s * h - 0.035), (x + a + 0.09, y + BOX_HIGH - 0.03, z + s * h + 0.035), "wood")
               for a in (-0.6, 0.6) for s in (-1, 1)]
    return [crate, lid, *battens]


def build():
    wheel_out = (0, math.sin(v.WHEEL_LEAN), math.cos(v.WHEEL_LEAN))
    x, up = v.PANEL_HALF
    gauges = panel_piece("gauges", -x, x, -up, up, 0.0, 0.05, "gauges")
    return {
        "meshes": {"Dash": [*dashboard(), *controls(), *floor_things(), *above()], "Gauges": [gauges], "SteeringWheel": steering_wheel(),
                   "ChokeKnob": choke_knob(), "Key": key(), "GasPedal": pedal(PEDALS["gas"], 0.13), "Seats": seats(), "Cargo": cargo()},
        "sizes": {"gauges.front": 0.3, "gauges.back": 3.0, "gauges": 0.5, "body.back": 0.5},
        "bolts": [],
        "points": {
            "Gauges": (v.on_panel(0, 0, 0.05), tuple(OUT)), "steering_wheel": (v.WHEEL, wheel_out),
            "choke_knob": (v.on_panel(*CHOKE, 0.0), tuple(OUT)), "key": (v.on_panel(*KEY, 0.075), tuple(OUT)),
            "gas_pedal": ((PEDALS["gas"], 2.86, -4.10), (1, 0, 0)),
        },
    }


GREYS = {"vinyl": "#4B4E53", "gauges": "#17181A", "black": "#26272A", "chrome": "#B9BDC2", "plate": "#8D9196", "heater": "#2F3135",
         "radio": "#1D1E20", "lid": "#565A60", "vent": "#1D1E20", "steel": "#7D8084", "horn": "#3A3C40", "mirror": "#C9D3DA", "visor": "#8E9296", "knob": "#141516", "key": "#A9ACB0",
         "tag": "#C98A2B", "seat": "#6B6F76", "base": "#3A3C40", "wood": "#9A7B57", "wood_lid": "#A98A64"}
SURFACES = {name: grey_coat(code) for name, code in GREYS.items()}
