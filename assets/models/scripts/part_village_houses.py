"""The six houses of the village, in three kinds, each just as big as the grey one it replaces (`_Village.luau`, `Houses.luau`,
`Rooms.luau`): the walls, the doorway, the windows, the roof, the chimney and the step stand where they stood.

The boards take the colour of the part. `GlowWindows` is for the material Neon while somebody is at home. The snow on a house
is a model of its own.
"""

import sys

sys.dont_write_bytecode = True

import math

from mathutils import Vector

from hall import bar, cover, facing
from village_shape import SNOWY, Home, block, drift, mound, stack, tube

# Name: size, how high the roof rises, its kind, its colour, whether players go in
HOUSES = {
    "house_1": ((30, 11, 22), 9, "cottage", "#8A3C32", False),
    "house_2": ((28, 13, 24), 9, "villa", "#C4BCA6", False),
    "house_3": ((32, 11, 22), 8, "croft", "#708490", True),
    "house_4": ((28, 12, 24), 10, "villa", "#C6A660", True),
    "house_5": ((34, 11, 22), 9, "cottage", "#6A7A62", False),
    "house_6": ((28, 11, 22), 9, "croft", "#A05C42", False),
}
# Kind: the strips of its walls from the ground up, of its gables, its roof, the bars of its windows, its little roof, its door
KINDS = {
    "cottage": (["vi_batten"], "vi_batten", "vi_slate", "cross", "shed", "vi_door"),
    "croft": (["vi_lap"], "vi_batten", "vi_tin", "six", "gabled", "vi_wood"),
    "villa": (["vi_lap", "vi_lap", "vi_batten"], "vi_batten", "vi_slate", "cross", "flat", "vi_door"),
}
ROOM_DOOR, DOOR = (5.0, 0.6, 8.2), (3.4, 0.6, 7.4)


def leaf(z, strip):
    """A shut door in a house that nobody goes into: upright boards, and a small window that glows."""
    wide, low, top = DOOR
    x, shapes = wide / 2, []
    a, b, sill, head = -0.55, 0.55, 4.9, 6.6
    upright = lambda x0, x1, y0, y1: facing([Vector(p) for p in ((x0, y0, z), (x1, y0, z), (x1, y1, z), (x0, y1, z))], [(y0 + x0, 0), (y0 + x0, 0.9), (y1 + x0, 0.9), (y1 + x0, 0)], (0, 0, -1), strip)
    for k in range(4):
        x0 = -x + k * wide / 4
        shapes += [upright(x0, x0 + wide / 4, low, sill), upright(x0, x0 + wide / 4, head, top)]
    shapes += [upright(-x, a, sill, head), upright(b, x, sill, head)]
    for y in (sill, head):
        shapes += bar((a - 0.12, y, z - 0.05), (b + 0.12, y, z - 0.05), 0.2, 0.12, "vi_trim", hide=("back",))
    for s in (a, b, 0):
        shapes += bar((s, sill, z - 0.04), (s, head, z - 0.04), 0.2 if s else 0.1, 0.1, "vi_trim", hide=("back", "start", "end"))
    shapes += bar((-x, 1.05, z - 0.03), (x, 1.05, z - 0.03), 0.7, 0.06, "vi_iron", hide=("back", "start", "end"))
    shapes += block((-1.45, 3.7, z - 0.32), (-0.95, 3.82, z - 0.22), "vi_iron") + block((-1.5, 3.4, z - 0.22), (-1.35, 4.1, z), "vi_iron", hide=("back",))
    glow = facing([Vector(p) for p in ((a, sill, z + 0.02), (b, sill, z + 0.02), (b, head, z + 0.02), (a, head, z + 0.02))], [(0, 0)] * 4, (0, 0, -1), SNOWY)
    return shapes, [glow]


def canopy(kind, z, roof, top):
    """The little roof over the door and its snow. `top` is the upper edge of the door's frame."""
    out, snow = [], []
    if kind == "shed":
        a, b = Vector((0, top + 1.45, z)), Vector((0, top + 0.45, z - 2.75))
        tilt = (0, b.z - a.z, b.y - a.y)
        middle, away = (a + b) / 2, Vector((3.4, 0, 0))
        wide = (b - a).length
        up = Vector((0, -tilt[1], tilt[2])).normalized()
        out += bar(middle - away, middle + away, wide, 0.22, roof, up)
        snow += bar(middle - away * 1.01 + up * 0.32, middle + away * 1.01 + up * 0.32, wide + 0.1, 0.42, SNOWY, up)
        for x in (-2.95, 2.95):
            out += bar((x, top - 0.6, z - 0.1), (x, top + 0.55, z - 2.1), 0.25, 0.25, "vi_trim", (0, 0, -1), hide=("start", "end"))
    elif kind == "gabled":
        half, low, high, far = 3.3, top + 0.15, top + 1.45, 2.7
        for s in (-1, 1):
            up = Vector((s * (high - low), half, 0)).normalized()
            middle = Vector((s * half / 2, (low + high) / 2, z - far / 2)) + up * 0.1
            # One side reaches a little further, so that the two do not flicker where they meet.
            along = Vector((0, 0, far / 2 + 0.02 * (s > 0)))
            wide = math.hypot(half, high - low) + 0.12
            out += bar(middle - along, middle + along, wide, 0.2, roof, up)
            snow += bar(middle - along - Vector((0, 0, 0.05)) + up * 0.32, middle + along + up * 0.32, wide + 0.1, 0.44, SNOWY, up)
            out += bar((s * 2.9, top - 1.1, z - 0.1), (s * 2.9, low + 0.1, z - 2.0), 0.25, 0.25, "vi_trim", (0, 0, -1), hide=("start", "end"))
            out += bar((s * 2.9, low + 0.1, z), (s * 2.9, low + 0.1, z - far + 0.1), 0.25, 0.25, "vi_trim", hide=("start",))
        for d, way in ((-far + 0.15, -1), (-far + 0.25, 1)):
            out += cover([(-half + 0.1, low, z + d), (half - 0.1, low, z + d), (0, high, z + d)], (0, 0, way), ["vi_lap"], base=low)
    else:
        out += block((-3.3, top + 0.35, z - 2.6), (3.3, top + 0.75, z), "vi_trim", hide=())
        out += block((-3.55, top + 0.75, z - 2.85), (3.55, top + 0.95, z), roof, hide=())
        snow += mound((-3.55, top + 0.95, z - 2.85), (3.55, top + 1.5, z), 0.22)
        for x in (-2.95, 2.95):
            out += bar((x, top - 1.2, z - 0.1), (x, top + 0.4, z - 2.1), 0.28, 0.28, "vi_trim", (0, 0, -1), hide=("start", "end"))
    return out, snow


def chimney(home, kind):
    """Where the grey one stands. The villa's has two pots, and the others a flat stone and an aerial for the television."""
    wide, high, deep = home.wide, home.high, home.deep
    x, z, top = wide * 0.22, deep * 0.08, high + home.rise + 3.1
    out = stack((x - 1.1, top - 5.6, z - 1.1), (x + 1.1, top - 0.4, z + 1.1), "vi_brick", ("left", "right", "front", "back"))
    out += block((x - 1.3, top - 0.4, z - 1.3), (x + 1.3, top, z + 1.3), "vi_stone")
    if kind != "villa":
        p = lambda y, a=0.0: Vector((x - 1.25, y, z + a))
        out += tube([p(top - 3.0), p(top + 4.6)], [0.07, 0.07], 4, "vi_iron")
        out += bar(p(top + 4.3, -1.7), p(top + 4.3, 1.7), 0.09, 0.09, "vi_iron", (0, 1, 0))
        for k, long in enumerate((1.5, 1.25, 1.05, 0.9)):
            at = p(top + 4.36, -1.5 + k * 1.0)
            out += bar(at - Vector((long, 0, 0)), at + Vector((long, 0, 0)), 0.07, 0.07, "vi_iron", (0, 1, 0))
    return out, (x, z, top)


def gable_window(home, bars):
    shapes, glow = [], []
    wide, tall = (1.5, 2.2) if bars == "villa" else (1.8, 1.8)
    for s in (-1, 1):
        at, y = s * home.wide / 2, home.high + home.rise * 0.33
        for dz in (-wide / 2 - 0.12, wide / 2 + 0.12):
            shapes += bar((at + s * 0.05, y - tall / 2 - 0.2, dz), (at + s * 0.05, y + tall / 2 + 0.2, dz), 0.3, 0.2, "vi_trim", (s, 0, 0), hide=("back", "start", "end"))
        for dy in (-tall / 2 - 0.12, tall / 2 + 0.12):
            shapes += bar((at + s * 0.08, y + dy, -wide / 2 - 0.35), (at + s * 0.08, y + dy, wide / 2 + 0.35), 0.3, 0.26, "vi_trim", (s, 0, 0), hide=("back",))
        shapes += bar((at + s * 0.04, y - tall / 2, 0), (at + s * 0.04, y + tall / 2, 0), 0.12, 0.1, "vi_trim", (s, 0, 0), hide=("back", "start", "end"))
        pane = facing([Vector((at + s * 0.03, y + a * tall / 2, b * wide / 2)) for a, b in ((-1, -1), (-1, 1), (1, 1), (1, -1))], [(0, 0), (1.6, 0), (1.6, 1.8), (0, 1.8)], (s, 0, 0), "vi_dark")
        shapes.append(pane)
    return shapes, glow


def build_house(name):
    size, rise, kind, _, has_room = HOUSES[name]
    walls, gable, roof, bars, over, door = KINDS[kind]
    wide, high, deep = size
    middle = high * 0.52
    home = Home(size, rise, ROOM_DOOR if has_room else DOOR, [(side, s * wide * 0.31, 3.6, middle - 1.8, middle + 1.8) for side in ("Front", "Back") for s in (-1, 1)], has_room)
    front = -deep / 2
    out = home.outer(*dict.fromkeys(walls)) if len(walls) == 1 else [s for s in home.walls(walls, ["vi_room_foot", "vi_room"]) if s[0].chart in walls]
    out += home.gables([gable]) + home.foot("vi_stone") + home.slab(0.0, 0.6, roof, "vi_wood", "vi_trim")
    out += home.frames("vi_trim", bars, 0.14 if kind == "villa" else 0.0) + home.corners("vi_trim", 0.9)
    # A belt where the boards change their way
    if kind == "villa":
        y, x, z = 9.7, wide / 2, deep / 2
        for s in (-1, 1):
            out += bar((-x, y, s * (z + 0.07)), (x, y, s * (z + 0.07)), 0.5, 0.14, "vi_trim", (0, 0, s), hide=("back", "start", "end"))
            out += bar((s * (x + 0.07), y, -z), (s * (x + 0.07), y, z), 0.5, 0.14, "vi_trim", (s, 0, 0), hide=("back", "start", "end"))
    if kind != "cottage":
        for s in (-1, 1):
            out += bar((s * (wide / 2 + 0.07), high + 0.1, front), (s * (wide / 2 + 0.07), high + 0.1, -front), 0.5, 0.14, "vi_trim", (s, 0, 0), hide=("back", "start", "end"))
    top = home.openings[0][5] + home.FRAME
    little, little_snow = canopy(over, front, roof, top)
    pipe, (x, z, cap) = chimney(home, kind)
    attic, _ = gable_window(home, kind)
    out += little + pipe + attic + block((-2.5, 0.0, front - 3.05), (2.5, 0.6, front - 0.05), "vi_stone", hide=("back", "bottom"))
    glow = home.panes()
    if not has_room:
        boards, shine = leaf(front + 0.3, door)
        out, glow = out + boards, glow + shine
    # The lamp beside the door
    side = home.openings[0][3] / 2 + 0.95
    out += bar((side, 6.9, front), (side, 6.9, front - 0.7), 0.12, 0.12, "vi_iron", (0, 1, 0), hide=("start",)) + block((side - 0.24, 6.72, front - 0.94), (side + 0.24, 6.84, front - 0.46), "vi_iron")
    glow += tube([(side, 6.72, front - 0.7), (side, 6.5, front - 0.7), (side, 6.24, front - 0.7)], [0.15, 0.21, 0.0], 6, SNOWY)
    meshes = {"House": out, "GlowWindows": glow}
    if has_room:
        meshes["Room"] = home.room()
    seed = list(HOUSES).index(name) * 10 + 5
    snow = home.snow(seed) + home.sill_snow() + little_snow + drift(wide + 0.6, deep + 0.6, 6.4, seed + 1) + mound((x - 1.32, cap, z - 1.32), (x + 1.32, cap + 0.55, z + 1.32), 0.3)
    points = {"Doorway": ((0.0, 0.6, front + 0.5), (0.0, 0.0, -1.0)), "Smoke": ((x, cap, z), (0.0, 1.0, 0.0)), "PorchLight": ((side, 6.4, front - 0.7), (0.0, -1.0, 0.0))}
    return {name: {"meshes": meshes, "points": points}, name + "_snow": {"meshes": {"Snow": snow}}}


def door():
    """The leaf for house 3 and 4. Its zero point is its middle and its hinge on the right, like `buildDoor` in `Rooms.luau`."""
    shapes = []
    for x in (-1.6, -0.8, 0.0, 0.8, 1.6):
        shapes += bar((x, -3.7, 0), (x, 3.7, 0), 0.8, 0.10, "vi_door", (0, 0, -1), hide=("left", "right", "start", "end"), shift=2.3 * x)
    for y, high in ((-3.4, 0.6), (-0.5, 0.5), (3.45, 0.5)):
        shapes += bar((-1.9, y, 0), (1.9, y, 0), high, 0.15, "vi_door", (0, 0, -1), hide=("start", "end"), shift=y)
    for x in (-2.15, 2.15):
        shapes += bar((x, -3.7, 0), (x, 3.7, 0), 0.5, 0.18, "vi_door", (0, 0, -1), shift=x)
    for s in (-1, 1):
        shapes += block((-2.3, -0.35, min(s * 0.08, s * 0.12)), (-2.0, 0.45, max(s * 0.08, s * 0.12)), "vi_brass")
        shapes += block((-2.2, 0.0, min(s * 0.10, s * 0.26)), (-2.1, 0.1, max(s * 0.10, s * 0.26)), "vi_brass")
        shapes += block((-2.2, -0.02, min(s * 0.28, s * 0.36)), (-1.6, 0.12, max(s * 0.28, s * 0.36)), "vi_brass")
    return shapes


def build():
    models = {}
    for name in HOUSES:
        models.update(build_house(name))
    models["home_door"] = {"meshes": {"Door": door()}, "points": {"Hinge": ((2.4, 0.0, 0.0), (0.0, 1.0, 0.0))}}
    return models
