"""The houses of the village, in three kinds, each just as big as the grey one it replaces (`_Village.luau`, `Houses.luau`,
`Rooms.luau`): the walls, the doorway, the windows, the roof, the chimney and the step stand where they stood.

A house has its zero point on the ground in its middle and looks to -z. Its walls take the colour of the part. The windows
`GlowWindows` are for the material Neon while somebody is at home. The snow on the roof is a model of its own.
"""

import sys

sys.dont_write_bytecode = True

from mathutils import Vector

import strips_map  # noqa: F401
from hall import Hall, bar, cover, facing, rect
from part_street_lamp import block

DOOR = (5.0, 0.6, 8.2)


class Home(Hall):
    """A house of the village. Its walls and its floor are thicker than on a farm."""

    WALL, FLOOR, FRAME, FOOT = 1.0, 0.6, 0.4, 0.3

    def __init__(self, size, rise):
        wide, high, _ = size
        middle = high * 0.52
        windows = [(side, "Window", x * wide * 0.31, 3.6, middle - 1.8, middle + 1.8) for side in ("Front", "Back") for x in (-1, 1)]
        super().__init__(size, rise, [("Front", "Door", 0.0, DOOR[0], DOOR[1], DOOR[2]), *windows])


def house(size, rise, wall, roof="shingles"):
    home = Home(size, rise)
    wide, high, deep = size
    front = -deep / 2
    out = skins(home, wall)
    out += home.foot("v_stone") + home.gables([wall]) + home.slab(0.0, 0.6, roof, "v_wood", "v_trim")
    out += home.frames("v_trim") + home.corners("v_trim", 0.9)
    # The step, and a small roof over the door on two struts
    out += block((-2.5, 0.0, front - 3.05), (2.5, 0.6, front - 0.05), "v_stone", hide=())
    out += bar((-3.4, 9.75, front - 1.25), (3.4, 9.75, front - 1.25), 2.9, 0.22, roof, (0, 1, -0.38))
    for x in (-2.95, 2.95):
        out += bar((x, 8.0, front - 0.1), (x, 9.35, front - 1.9), 0.25, 0.25, "v_trim", (0, 0, -1), hide=("start", "end"))
        out += bar((x, 9.38, front - 0.05), (x, 9.2, front - 2.4), 0.25, 0.25, "v_trim", (0, 1, 0), hide=("start",))
    # The chimney with a cap
    x, z, top = wide * 0.22, deep * 0.08, high + rise + 3.1
    for axis, k, way in ((0, 0, (-1, 0, 0)), (0, 1, (1, 0, 0)), (2, 0, (0, 0, -1)), (2, 1, (0, 0, 1))):
        a, b = [x - 1.1, top - 5.6, z - 1.1], [x + 1.1, top - 0.4, z + 1.1]
        a[axis] = (a, b)[k][axis]
        out += cover(rect(a, b, axis), way, ["v_brick"], base=top - 5.6)
    out += block((x - 1.3, top - 0.4, z - 1.3), (x + 1.3, top, z + 1.3), "v_stone")
    # A little window in each gable
    for s in (-1, 1):
        at, y = s * (wide / 2 + 0.06), high + rise * 0.33
        for dy in (-1.0, 1.0):
            out += bar((at, y + dy, -1.05), (at, y + dy, 1.05), 0.28, 0.24, "v_trim", (s, 0, 0))
        for dz in (-0.92, 0.0, 0.92):
            out += bar((at, y - 0.9, dz), (at, y + 0.9, dz), 0.28 if dz else 0.12, 0.2, "v_trim", (s, 0, 0), hide=("start", "end"))
        out.append(facing([Vector((at, y + a, b)) for a, b in ((-0.9, -0.8), (-0.9, 0.8), (0.9, 0.8), (0.9, -0.8))], [(0, 0), (1.6, 0), (1.6, 1.8), (0, 1.8)], (s, 0, 0), "v_dark"))
    return home, out, (x, z, top)


def skins(home, wall):
    """The outer side of the four walls only."""
    return [s for s in home.walls([wall], ["room_foot", "room", "ceiling"]) if s[0].chart == wall]


def room(home):
    """The inner side of the walls, the floor and the ceiling, on the sheet of the farm house."""
    inside = [s for s in home.walls(["siding"], ["room_foot", "room", "ceiling"]) if s[0].chart != "siding"]
    return inside + home.level(home.FLOOR, "floor", 1) + home.level(home.high - 0.4, "ceiling", -1, 5.0)


KINDS = {"house_c": ((32, 11, 22), 8, "siding", True)}


def build():
    models = {}
    for name, (size, rise, wall, has_room) in KINDS.items():
        home, out, (x, z, top) = house(size, rise, wall)
        meshes = {"House": out, "GlowWindows": home.panes()}
        if has_room:
            meshes["Room"] = room(home)
        front = -size[2] / 2
        models[name] = {"meshes": meshes, "points": {"Doorway": ((0.0, 0.6, front + 0.5), (0.0, 0.0, -1.0)), "Smoke": ((x, top, z), (0.0, 1.0, 0.0))}}
        snow = home.snow()
        for shape in snow:
            for face in shape:
                face.chart = face.surface = "v_snow"
        front_snow = bar((-3.45, 9.95, front - 1.25), (3.45, 9.95, front - 1.25), 2.9, 0.35, "v_snow", (0, 1, -0.38))
        models[name + "_snow"] = {"meshes": {"Snow": snow + front_snow + block((x - 1.3, top, z - 1.3), (x + 1.3, top + 0.5, z + 1.3), "v_snow")}}
    # The leaf of the door. Its zero point is in its middle and its hinge on the right.
    leaf = []
    for x in (-1.6, -0.8, 0.0, 0.8, 1.6):
        leaf += bar((x, -3.7, 0), (x, 3.7, 0), 0.8, 0.12, "v_wood", (0, 0, -1), hide=("left", "right"), shift=2.3 * x)
    for y, high in ((-3.4, 0.6), (-0.5, 0.5), (3.45, 0.5)):
        leaf += bar((-2.4, y, 0), (2.4, y, 0), high, 0.24, "v_wood", (0, 0, -1), shift=y)
    for x in (-2.15, 2.15):
        leaf += bar((x, -3.7, 0), (x, 3.7, 0), 0.5, 0.26, "v_wood", (0, 0, -1), shift=x)
    leaf += bar((-2.4, -3.4, -0.14), (2.4, -3.4, -0.14), 0.45, 0.03, "v_iron", (0, 0, -1))
    for s in (-1, 1):
        leaf += block((-2.3, -0.35, min(s * 0.13, s * 0.16)), (-2.0, 0.45, max(s * 0.13, s * 0.16)), "v_iron")
        leaf += block((-2.2, 0.0, min(s * 0.16, s * 0.34)), (-2.1, 0.1, max(s * 0.16, s * 0.34)), "v_iron")
        leaf += block((-2.2, 0.0, min(s * 0.28, s * 0.36)), (-1.6, 0.1, max(s * 0.28, s * 0.36)), "v_iron")
    models["home_door"] = {"meshes": {"Door": leaf}, "points": {"Hinge": ((2.4, 0.0, 0.0), (0.0, 1.0, 0.0))}}
    return models
