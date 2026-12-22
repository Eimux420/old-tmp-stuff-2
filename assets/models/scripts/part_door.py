"""door: the left door with its window, handle, mirror and inner panel. The right one is its mirror image."""

import sys

sys.dont_write_bytecode = True

import math

import numpy as np
from mathutils import Matrix, Vector

from coats import car_paint, chrome, gleam, hexagon, leather, photo, rust_on, sky
from kettu_shape import DOOR_FRONT, DOOR_REAR, GAP, SLOTS, WAIST, cabin, line, side, windscreen
from shared import Face, flat, loft, moved, post
from textures import Coat, clouds, grey, noise, rgb, smooth

# All places in this file are in the car's axes. `build` takes away the mount point at the end.
MOUNT = Vector(SLOTS["door_l"][0])
OUT, IN = (-1, 0, 0), (1, 0, 0)

# Heights of the metal part: lower edge, start of the round shoulder, upper edge.
LOW, ROUND, TOP = 1.01, 2.90, 3.04
# The flat inner side of the metal, and the face of the vinyl panel on it.
METAL, PANEL = -2.42, -2.375

# The window frame: upper and rear edge, how wide and thick its bars are, how far it lies behind the skin.
HEAD, TAIL, BAR, THICK, INSET = 4.70, 2.13, 0.16, 0.14, 0.035

HANDLE, LOCK = (2.63, 1.42), (2.41, 1.84)
# The hinges on the front edge: their heights, and where their two bolts sit.
HINGES, BOLT_X, BOLT_STEP = (1.40, 2.60), -2.555, 0.085
# The pleated part of the vinyl panel, how wide a pleat is, and the seam above.
PLEATS, PLEAT, SEAM = (1.80, 2.50), 0.188, 2.80
OPENER = (2.69, -0.28)
# Where rust eats the lower edge: place along the car, height, half its length.
RUSTY = ((-1.72, 0.16, 0.24), (0.42, 0.12, 0.30), (1.86, 0.17, 0.20))


def front(y):
    """The door's front edge: its z at a height."""
    return line(DOOR_FRONT, y) + GAP


def rear(y):
    return line(DOOR_REAR, y) - GAP


def skin(y, z=0.0):
    """The outer skin's x."""
    return -side(y, z)


def bar(y):
    """The front bar's edge at the glass."""
    slope = (windscreen(HEAD) - windscreen(TOP)) / (HEAD - TOP)
    return windscreen(y) + 0.16 + BAR * math.hypot(1, slope)


# ---------- shapes ----------


def seen(points, way, chart, surface):
    """A face that looks along `way`, with a flat picture of it as seen from there."""
    points = [Vector(p) for p in points]
    if Face(points, [], "", "").normal().dot(Vector(way)) < 0:
        points.reverse()
    return Face(points, flat(points, way), chart, surface)


def plate(foot, face, way, chart, surface):
    """A raised plate between two rings. It shares the picture of the big side it sits on."""
    shape = loft("hidden", [foot, face], surface)
    for one in shape:
        if one.normal().dot(Vector(way)) > 0.1:
            one.chart, one.spots = chart, [Vector(s) for s in flat(one.points, way)]
        else:
            one.spots = [s - one.spots[0] for s in one.spots]
            one.chart = "hidden"
    return shape


def level(x, y0, y1, z0, z1):
    """The four corners of an upright rectangle that looks to the side."""
    return [(x, y0, z0), (x, y1, z0), (x, y1, z1), (x, y0, z1)]


def shell():
    """The metal part: the outer skin in twelve pieces, the four edges and the flat inner side."""
    out, inside = [], []
    for y, tuck in ((LOW, 0.04), (LOW + 0.06, 0.0), (WAIST, 0.0), (ROUND, 0.0), (TOP, 0.02)):
        a, b = front(y), rear(y)
        out.append([(skin(y, z) + tuck + k, y, z)
                    for z, k in ((a, 0.05), (a + 0.06, 0.0), (b - 0.06, 0.0), (b, 0.05))])
        if y in (LOW, WAIST, TOP):
            inside.append([(METAL, y, a), (METAL, y, b)])
    shape = [
        seen((one[k], one[k + 1], two[k + 1], two[k]), OUT, "skin", "skin")
        for one, two in zip(out, out[1:]) for k in range(3)
    ]
    low, middle, high = inside
    for k, way, name in ((0, (0, 0, -1), "hinge"), (-1, (0, 0, 1), "latch")):
        shape += [
            seen((out[0][k], out[1][k], out[2][k], middle[k], low[k]), way, name, name),
            seen((out[2][k], out[3][k], out[4][k], high[k], middle[k]), way, name, name),
        ]
    return shape + [
        seen(out[0] + low[::-1], (0, -1, 0), "bottom", "bottom"),
        seen(out[4] + high[::-1], (0, 1, 0), "sill", "sill"),
        seen((low[0], middle[0], high[0], high[1], middle[1], low[1]), IN, "inner", "shell"),
    ]


def frame():
    """The three bars around the window, in one piece."""
    def ring(y, z, y2, z2):
        """The bar's outer edge and its edge at the glass, first outside, then inside."""
        return [(INSET - cabin(y), y, z), (INSET - cabin(y2), y2, z2),
                (INSET + THICK - cabin(y2), y2, z2), (INSET + THICK - cabin(y), y, z)]

    foot, low = TOP - 0.02, HEAD - BAR
    shape = loft("frame", [
        ring(foot, windscreen(foot) + 0.16, foot, bar(foot)),
        ring(HEAD, windscreen(HEAD) + 0.16, low, bar(low)),
        ring(HEAD, TAIL, low, TAIL - BAR),
        ring(foot, TAIL, foot, TAIL - BAR),
    ], "frame")
    # All bars share one strip of the texture. The upper one is the longest, so it comes first.
    for face in shape[:12]:
        start = min(spot.y for spot in face.spots)
        face.spots = [Vector((spot.x, spot.y - start)) for spot in face.spots]
    return shape[4:8] + shape[:4] + shape[8:]


def glass():
    """The pane. Its edges are hidden in the frame and in the metal."""
    low, high = TOP - 0.09, HEAD - 0.08
    corners = [(low, bar(low) - 0.09), (high, bar(high) - 0.09), (high, TAIL - 0.08), (low, TAIL - 0.08)]
    return loft("glass", [[(x - cabin(y), y, z) for y, z in corners] for x in (0.06, 0.10)], "glass")


def belt():
    """The chrome strip outside, where the glass goes down into the door."""
    rings = []
    for x, y0, y1, more in ((-2.60, 3.0, 3.085, 0.012), (-2.70, 3.015, 3.06, 0.0)):
        end = TAIL - BAR + more
        rings.append([(x, y0, bar(y0) - more), (x, y1, bar(y1) - more), (x, y1, end), (x, y0, end)])
    return plate(*rings, OUT, "skin", "chrome")


def vinyl():
    """The panel inside and its map pocket, which hangs open a little."""
    rings = [
        [(x, 1.20 + k, -1.73 + k), (x, WAIST, -1.80 + k), (x, 2.86 - k, -1.77 + k),
         (x, 2.86 - k, 1.96 - k), (x, WAIST, 1.96 - k), (x, 1.20 + k, 1.76 - k)]
        for x, k in ((METAL - 0.02, 0.0), (PANEL, 0.035))
    ]
    mouth = level(PANEL + 0.02, 1.29, 1.655, -1.42, 0.92)
    mouth[1:3] = [(PANEL + 0.085, y, z) for _, y, z in mouth[1:3]]
    pocket = plate(level(PANEL - 0.02, 1.26, 1.68, -1.45, 0.95), mouth, IN, "inner", "pocket")
    return [pocket, plate(*rings, IN, "inner", "vinyl")]


def on_skin(shape, y, z):
    """Puts a shape on the outer skin. Its x = 0 lies on the skin there, and minus x points out."""
    up = Vector((skin(y + 0.1) - skin(y - 0.1), 0.2, 0)).normalized()
    turn = Matrix((up.cross((0, 0, 1)), up, (0, 0, 1))).transposed()
    return moved(shape, Matrix.Translation((skin(y, z), y, z)) @ turn.to_4x4())


def handle():
    """A grip with a gap for the fingers behind it, and the lock."""
    rings = []
    for z, inner, outer, high in ((0.0, 0.02, -0.03, 0.055), (0.07, -0.045, -0.115, 0.07),
                                  (0.31, -0.045, -0.115, 0.07), (0.38, 0.02, -0.09, 0.07),
                                  (0.50, 0.02, -0.07, 0.06)):
        rings.append([(inner, -high, z), (outer, -high + 0.015, z),
                      (outer, high - 0.015, z), (inner, high, z)])
    grip = loft("handle", rings, "grip")
    lock = post("lock", (0.02, 0, 0), OUT, 0.062, 0.045, 8, "chrome", end=0.052, top="lock")
    return [on_skin(grip, *HANDLE), on_skin(lock, *LOCK)]


def mirror():
    """A chrome mirror on a short arm. The glass looks back."""
    rings = []
    for z, small in ((-1.46, 0.0), (-1.545, 0.0), (-1.63, 0.05)):
        x0, x1, y0, y1, c = -3.17 + small, -2.79 - small, 3.15 + small, 3.45 - small, 0.05
        rings.append([(x0 + c, y0, z), (x1 - c, y0, z), (x1, y0 + c, z), (x1, y1 - c, z),
                      (x1 - c, y1, z), (x0 + c, y1, z), (x0, y1 - c, z), (x0, y0 + c, z)])
    head = loft("mirror", rings, "chrome", ends=("mirror_glass", "chrome"))
    rings = []
    # The place of each ring, the way up on it, half its height and half its length along the car.
    for x, y, up, tall, deep in ((-2.655, 2.94, (-0.25, 0.97), 0.06, 0.115),
                                 (-2.725, 2.96, (-0.25, 0.97), 0.055, 0.10),
                                 (-2.77, 3.0, (0.3, 0.95), 0.065, 0.062),
                                 (-2.935, 3.21, (0.66, 0.75), 0.062, 0.06)):
        rings.append([(x + up[0] * a * tall, y + up[1] * a * tall, -1.54 + b * deep)
                      for a, b in ((-1, -1), (-1, 1), (1, 1), (1, -1))])
    return [head, loft("arm", rings, "chrome")]


def armrest():
    rings = []
    for z, deep, y0, y1 in ((-0.22, 0.09, 2.16, 2.30), (-0.05, 0.19, 2.08, 2.33), (0.95, 0.19, 2.08, 2.33),
                            (1.12, 0.11, 2.14, 2.30)):
        rings.append([(PANEL - 0.02, y0 - 0.03, z), (PANEL + deep * 0.75, y0, z),
                      (PANEL + deep, y1 - 0.08, z), (PANEL + deep * 0.9, y1, z),
                      (PANEL - 0.02, y1 + 0.01, z)])
    return loft("armrest", rings, "armrest")


def crank():
    """The window crank: a round foot, an arm and a plastic knob."""
    middle, turn = Vector((PANEL, 1.98, -0.92)), math.radians(40)
    way = Vector((0, math.cos(turn), math.sin(turn)))
    across = way.cross(Vector(IN))
    rings = []
    for far, wide, x in ((-0.055, 0.055, 0.045), (0.22, 0.05, 0.06), (0.43, 0.045, 0.085)):
        at = middle + way * far + Vector((x, 0, 0))
        top = at + Vector((0.055, 0, 0))
        rings.append([at - across * wide, at + across * wide,
                      top + across * wide * 0.8, top - across * wide * 0.8])
    return [
        post("foot", middle - Vector((0.02, 0, 0)), IN, 0.105, 0.075, 8, "chrome", end=0.08),
        loft("crank", rings, "chrome"),
        post("knob", middle + way * 0.385 + Vector((0.12, 0, 0)), IN, 0.05, 0.10, 6, "plastic", end=0.062),
    ]


def opener():
    """The lever that opens the door from inside."""
    y, z = OPENER
    rings = []
    for far, x, high in ((-0.18, 0.0, 0.05), (-0.08, 0.035, 0.05), (0.18, 0.07, 0.04)):
        rings.append([(PANEL + x - 0.02, y - high, z + far), (PANEL + x + 0.035, y - high * 0.8, z + far),
                      (PANEL + x + 0.035, y + high * 0.8, z + far), (PANEL + x - 0.02, y + high, z + far)])
    return loft("opener", rings, "chrome")


def build():
    """The left door. Its outside looks to minus x. The mount point is on its hinge line."""
    strip = plate(level(-2.77, 2.13, 2.27, -1.93, 2.09), level(-2.842, 2.15, 2.25, -1.91, 2.07),
                  OUT, "skin", "strip")
    pin = post("pin", (-2.475, TOP - 0.02, 1.70), (0, 1, 0), 0.040, 0.19, 6, "plastic", end=0.052)
    home = Matrix.Translation(-MOUNT)
    # What sits on a big flat side comes before that side, so it is the one that gets painted.
    door = [strip, belt(), *vinyl(), shell(), frame(), *handle(), *mirror(), armrest(), *crank(),
            opener(), pin]
    return {
        "meshes": {"Door": [moved(shape, home) for shape in door], "Glass": [moved(glass(), home)]},
        "sizes": {"hinge": 1.3, "latch": 1.1, "mirror.start": 1.6, "lock.top": 2.4,
                  "handle.start": 0.3, "handle.end": 0.5, "hidden": 0.1, "bottom": 0.35,
                  "foot.foot": 0.2, "lock.foot": 0.2, "knob.foot": 0.2, "pin.foot": 0.2,
                  "arm.start": 0.2, "arm.end": 0.2, "frame.start": 0.2, "frame.end": 0.2},
        "bolts": [tuple(Vector((BOLT_X, y, front(y))) - MOUNT)
                  for hinge in HINGES for y in (hinge - BOLT_STEP, hinge + BOLT_STEP)],
    }


# ---------- paint ----------


def car(some):
    """The pixels' places in the car's axes: x, y and z."""
    return (some.place + np.array(MOUNT)).T


def rounded(a, b, wide, high, r):
    """How far each place is outside a rectangle with round corners. Inside it is below 0."""
    a, b = np.abs(a) - wide + r, np.abs(b) - high + r
    return np.hypot(np.maximum(a, 0), np.maximum(b, 0)) + np.minimum(np.maximum(a, b), 0) - r


def flaked(coat, some, amount):
    """Rust where `amount` is above 0, with the pale rim of the paint that came off around it."""
    coat.add(rgb("#F6DEC6"), 0.6 * smooth(-0.026, -0.012, amount))
    coat.add(rgb("#8A4B24"), 0.92 * smooth(-0.012, 0.0, amount))
    return rust_on(coat, some, 0.75 * smooth(0.0, 0.03, amount) * smooth(0.25, 0.6, clouds(some.place, 0.09, 24)))


def rotten(coat, some, less=0.0):
    """Rust eats the lower edge from the inside, most of all in the corners. It runs around the edges."""
    _, y, z = car(some)
    high = 0.30 * (clouds(some.place, 0.16, 68) - 0.5) - 0.01
    for middle, tall, wide in RUSTY:
        high += tall * np.exp(-((z - middle) / wide) ** 2)
    return flaked(coat, some, high - less - (y - LOW))


def screw(coat, a, b, r):
    """A small round screw. `a` and `b` are the way from its middle."""
    far = np.hypot(a, b)
    coat.add(rgb("#120D0A"), 0.6 * smooth(r * 1.7, r, far))
    coat.add(rgb("#B9BDBE") * np.clip(1 + 0.45 * b / r, 0.4, 1.4)[:, None], smooth(r, r * 0.8, far))
    return coat.add(rgb("#2A2826"), 0.8 * smooth(r * 0.28, r * 0.12, np.abs(a + b * 0.5)) * (far < r * 0.8))


def paint_skin(some):
    """The outer skin: a dish for the fingers behind the handle, the lock, dirt from winter roads."""
    coat = car_paint(some, 12.8)
    _, y, z = car(some)
    # The upper half shines a little with the sky, the lower one with the ground.
    coat.add(rgb("#FFF6EA"), 0.14 * smooth(2.3, 3.0, y))
    coat.add(rgb("#1A1410"), 0.16 * smooth(2.1, 1.0, y))
    dish = rounded(z - HANDLE[1] - 0.20, y - HANDLE[0], 0.27, 0.125, 0.11)
    shadow = 0.50 + 0.30 * np.clip((y - HANDLE[0]) / 0.12, -1, 1)
    coat.add(rgb("#120D0A"), shadow * smooth(0.004, -0.02, dish))
    coat.add(rgb("#FBF3E8"), 0.35 * smooth(0.022, 0.0, np.abs(dish)) * smooth(0.02, -0.10, y - HANDLE[0]))
    coat.add(rgb("#120D0A"), 0.45 * smooth(0.10, 0.055, np.hypot(z - LOCK[1], y - LOCK[0])))
    # Water runs down from the two strips and leaves dirty lines.
    runs = smooth(0.50, 0.80, clouds(some.place * np.array([1, 0.10, 1]), 0.13, 61))
    coat.add(rgb("#2A1C12"), 0.30 * runs * smooth(2.5, TOP, y))
    coat.add(rgb("#2A1C12"), 0.35 * runs * smooth(1.5, WAIST, y) * (y < WAIST))
    # Salt and slush from the road, higher behind the front wheel.
    film = np.clip(1 - (y - LOW) / (0.55 + 0.6 * np.exp(-(z + 1.99) / 0.5)), 0, 1)
    coat.add(rgb("#857A6E"), film * (0.15 + 0.7 * clouds(some.place, 0.22, 62)))
    return rotten(coat, some)


def paint_strip(some):
    """The rubber strip against other people's doors, grey with age."""
    y = car(some)[1]
    spots = clouds(some.place, 0.25, 65)
    coat = Coat(some, rgb("#242426") * (0.8 + 0.5 * spots)[:, None])
    coat.add(rgb("#8A867F"), 0.55 * smooth(2.235, 2.26, y) + 0.25 * smooth(0.55, 0.85, spots))
    coat.add(rgb("#09090A"), 0.6 * smooth(0.014, 0.004, np.abs(y - 2.185)) + 0.5 * smooth(2.17, 2.14, y))
    return coat.shade(0.5 + 0.5 * some.light)


def paint_shell(some):
    """The metal around the panel inside, with the rubber seal along the edge."""
    coat = rotten(car_paint(some, 22), some)
    _, y, z = car(some)
    ys = np.array([LOW, WAIST, TOP])
    first, last = (np.interp(y, ys, [edge(v) for v in ys]) for edge in (front, rear))
    far = np.min([z - first, last - z, y - LOW], axis=0)
    coat.add(rgb("#120D0A"), 0.45 * smooth(0.055, 0.03, np.abs(far - 0.07)))
    coat.add(rgb("#242426"), smooth(0.034, 0.026, np.abs(far - 0.07)))
    return coat.add(rgb("#77736D"), 0.55 * smooth(0.012, 0.0, np.abs(far - 0.061)))


def paint_frame(some):
    """The window's bars: paint, a thin chrome line and black rubber at the glass."""
    coat = car_paint(some, 33, rust=0.5)
    # Around a bar: 0 to 0.19 is outside, to 0.33 at the glass, to 0.52 inside, to 0.66 the outer edge.
    u = some.spot[:, 0]
    coat.add(rgb("#1E1E20"), smooth(0.118, 0.124, u) * smooth(0.372, 0.364, u))
    coat.add(rgb("#5D5B58"), 0.5 * smooth(0.012, 0.0, np.abs(u - 0.355)))
    coat.add(rgb("#C9D0D4"), 0.9 * smooth(0.015, 0.009, np.abs(u - 0.112)))
    return coat.add(rgb("#1E1E20"), smooth(0.488, 0.494, u) * smooth(0.58, 0.57, u))


def paint_sill(some):
    """The upper edge: the slot of the window with its two rubber lips."""
    coat = car_paint(some, 5)
    x, _, z = car(some)
    slot = (z > bar(TOP) - 0.02) * (z < TAIL - BAR + 0.02)
    coat.add(rgb("#1B1B1D"), slot * smooth(-2.475, -2.485, x))
    return coat.add(rgb("#5F5C58"), 0.5 * slot * smooth(0.010, 0.0, np.abs(x + 2.492)))


def paint_hinge(some):
    """The front edge with its two hinges, each held by two bolts."""
    coat = car_paint(some, 11)
    x, y, _ = car(some)
    grain = np.clip(grey(some.photo(photo["grain"], 1.6)) / 0.40, 0.7, 1.3)[:, None]
    spots = clouds(some.place, 0.12, 71)
    for middle in HINGES:
        far = rounded(x - BOLT_X, y - middle, 0.088, 0.175, 0.03)
        rust_on(coat, some, 0.8 * smooth(0.06, 0.0, far + 0.09 * (spots - 0.4)))
        coat.add(rgb("#120D0A"), 0.6 * smooth(0.022, 0.0, far))
        coat.add(rgb("#7F8284") * grain, smooth(0.003, -0.004, far))
        coat.add(rgb("#E8EAEA"), 0.35 * smooth(0.012, 0.0, np.abs(far + 0.008)) * (y > middle))
        rust_on(coat, some, 0.7 * smooth(0.0, -0.02, far) * smooth(0.45, 0.7, spots))
        for k in (-1, 1):
            a, b = x - BOLT_X, y - middle - k * BOLT_STEP
            head = hexagon(a, b, 0.052, 0.3)
            coat.add(rgb("#120D0A"), 0.75 * smooth(-0.020, 0.0, head))
            coat.add(rgb("#A9ABA9") * np.clip(1 + 5 * b, 0.7, 1.35)[:, None], smooth(-0.002, 0.005, head))
            coat.add(rgb("#5B5D5E"), 0.6 * smooth(0.030, 0.024, np.hypot(a, b)))
        # The pin around which the hinge turns.
        a, b = x - BOLT_X + 0.093, y - middle
        far = rounded(a, b, 0.029, 0.135, 0.012)
        coat.add(rgb("#120D0A"), 0.75 * smooth(0.018, 0.002, far))
        coat.add(gleam(np.clip(-a / 0.029, -1, 1)) * 0.8, smooth(0.003, -0.004, far))
        for cut in (-0.045, 0.045):
            coat.add(rgb("#0C0B0B"), 0.85 * smooth(0.010, 0.004, np.abs(b - cut)) * (far < 0))
    return rotten(coat, some)


def paint_latch(some):
    """The rear edge with the latch that grabs the body."""
    coat = car_paint(some, 23)
    x, y, _ = car(some)
    a, b = x - BOLT_X, y - 2.52
    far = rounded(a, b, 0.085, 0.20, 0.025)
    grain = np.clip(grey(some.photo(photo["grain"], 1.6)) / 0.40, 0.7, 1.3)[:, None]
    coat.add(rgb("#120D0A"), 0.6 * smooth(0.025, 0.0, far))
    coat.add(rgb("#8C8F91") * grain, smooth(0.003, -0.004, far))
    # A round claw with a slot in it.
    coat.add(rgb("#0C0B0B"), smooth(0.004, -0.004, rounded(a + 0.015, b, 0.062, 0.080, 0.03)))
    claw = np.hypot(a, b)
    coat.add(rgb("#C3C6C6") * np.clip(1 + 4 * b, 0.6, 1.2)[:, None], smooth(0.056, 0.050, claw))
    coat.add(rgb("#0C0B0B"), smooth(0.017, 0.012, np.abs(b)) * (a < 0.0) * (claw < 0.06))
    for k in (-1, 1):
        screw(coat, a, b - k * 0.15, 0.030)
    return rotten(coat, some)


def seam(coat, off, along):
    """A sewn seam: a groove and a row of pale stitches beside it."""
    coat.add(rgb("#1E120A"), 0.6 * smooth(0.026, 0.004, np.abs(off)))
    stitches = smooth(0.32, 0.22, np.abs(along / 0.075 % 1 - 0.5))
    return coat.add(rgb("#C49E70"), 0.7 * smooth(0.016, 0.008, np.abs(off - 0.034)) * stitches)


def paint_vinyl(some):
    """The inner panel: smooth above, pleats in the middle, a kicked and dirty lower part."""
    coat = leather(some)
    _, y, z = car(some)
    low, high = PLEATS
    # Each pleat is round, so it is light in the middle and dark in the seam.
    t = (z + 1.80) / PLEAT % 1
    here = smooth(low - 0.005, low + 0.005, y) * smooth(high + 0.005, high - 0.005, y)
    coat.add(rgb("#1A0F08"), 0.62 * here * smooth(0.20, 0.0, np.minimum(t, 1 - t)))
    coat.add(rgb("#D9A877"), 0.24 * here * smooth(0.34, 0.0, np.abs(t - 0.42)))
    seam(coat, y - low, z)
    seam(coat, SEAM - y, z)
    # A chrome strip closes the pleats above.
    strip = (y - high - 0.02) / 0.030
    coat.add(rgb("#120D0A"), 0.55 * smooth(2.6, 1.0, np.abs(strip + 0.5)))
    shine = np.interp(strip, (-0.9, -0.3, 0.2, 0.7), (0.25, 0.42, 0.86, 0.93))[:, None]
    coat.add(rgb("#E4EBEF") * shine, smooth(1.12, 0.88, np.abs(strip)))
    # The dish of the door opener in its chrome rim.
    dish = rounded(z - OPENER[1], y - OPENER[0], 0.25, 0.088, 0.03)
    coat.add(rgb("#A9B2B8"), smooth(0.003, -0.004, dish))
    coat.add(rgb("#1B1210"), smooth(-0.014, -0.022, dish))
    # Shoes and wet clothes.
    spots = clouds(some.place, 0.25, 81)
    return coat.add(rgb("#6B5D4C"), 0.5 * smooth(0.65, 0.0, y - 1.2 + 0.5 * (spots - 0.5)))


def paint_pocket(some):
    """The map pocket: a loose bag with a hem that was pulled at for years."""
    coat = leather(some, seed=9)
    _, y, z = car(some)
    folds = clouds(some.place * np.array([1, 0.25, 1]), 0.16, 83)
    coat.add(rgb("#1A0F08"), 0.50 * smooth(0.50, 0.80, folds))
    coat.add(rgb("#D9A877"), 0.25 * smooth(0.50, 0.25, folds))
    seam(coat, 1.60 - y, z)
    coat.add(rgb("#0E0906"), 0.9 * (some.normal[:, 1] > 0.6))
    return coat.add(rgb("#6B5D4C"), 0.35 * smooth(0.30, 0.0, y - 1.27))


def paint_armrest(some):
    """Thicker vinyl, worn pale where the elbow lies."""
    coat = leather(some, seed=7)
    _, y, z = car(some)
    seam(coat, y - 2.235, z)
    worn = smooth(2.24, 2.33, y) * smooth(0.9, 0.2, np.abs(z - 0.55))
    coat.add(rgb("#C79B69"), 0.45 * worn * (0.2 + 0.8 * clouds(some.place, 0.2, 85)))
    return coat.add(rgb("#1A0F08"), 0.45 * (some.normal[:, 1] < -0.3))


def paint_plastic(some):
    """Black knobs, polished by hands."""
    coat = Coat(some, rgb("#1F1E1F") * (0.8 + 0.4 * noise(some.place, 0.05, 87))[:, None])
    coat.add(rgb("#8E8C8A"), 0.45 * smooth(0.022, 0.0, some.edge))
    return coat.shade(0.45 + 0.55 * some.light)


def paint_mirror_glass(some):
    """The mirror's glass in its chrome rim. It shows the lake behind the car."""
    coat = chrome(some)
    x, y, _ = car(some)
    a, b = x + 2.98, y - 3.30
    far = rounded(a, b, 0.165, 0.125, 0.035)
    ways = np.stack([a * 3.0, b * 3.0 + 0.10, np.ones(some.count)], 1)
    ways /= np.linalg.norm(ways, axis=1, keepdims=True)
    coat.add(rgb("#0F1012"), smooth(0.012, 0.004, far))
    return coat.add(sky().at(ways) * 0.82, smooth(0.002, -0.004, far))


def paint_grip(some):
    """The handle's chrome with a round push button at its rear end."""
    coat = chrome(some)
    _, y, z = car(some)
    r, out = np.hypot(y - HANDLE[0], z - HANDLE[1] - 0.435), some.normal[:, 0] < -0.5
    coat.add(rgb("#121315"), 0.9 * out * smooth(0.050, 0.043, r))
    return coat.add(gleam(np.clip((y - HANDLE[0]) / 0.045, -1, 1)), out * smooth(0.038, 0.032, r))


def paint_lock(some):
    """The lock's face with its slot for the key."""
    _, y, z = car(some)
    a, b = z - LOCK[1], y - LOCK[0]
    far = np.hypot(a, b)
    coat = Coat(some, gleam(np.clip(b / 0.06, -1, 1)))
    coat.add(rgb("#8E9498"), smooth(0.040, 0.036, far))
    coat.add(rgb("#1A1B1D"), 0.8 * smooth(0.005, 0.002, np.abs(far - 0.039)))
    coat.add(rgb("#0B0B0C"), smooth(0.0085, 0.0055, np.abs(a)) * smooth(0.026, 0.023, np.abs(b)))
    return coat.shade(0.5 + 0.5 * some.light)


SURFACES = {
    "skin": paint_skin,
    "bottom": lambda some: rotten(car_paint(some), some, 0.06),
    "strip": paint_strip,
    "shell": paint_shell,
    "hinge": paint_hinge,
    "latch": paint_latch,
    "sill": paint_sill,
    "frame": paint_frame,
    "grip": paint_grip,
    "lock": paint_lock,
    "vinyl": paint_vinyl,
    "pocket": paint_pocket,
    "armrest": paint_armrest,
    "plastic": paint_plastic,
    "mirror_glass": paint_mirror_glass,
}
