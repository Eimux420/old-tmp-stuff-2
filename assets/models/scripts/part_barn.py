"""The barn: 60 studs wide and 40 deep, with the big door in two leaves. The numbers are those of `buildBarn.luau`."""

import sys

sys.dont_write_bytecode = True

from hall import FLOOR, FOOT, ROOF, WALL, Hall, bar, cover, rect

DOOR_WIDE, DOOR_TOP = 22.0, 12.5
HALL = Hall((60.0, 15.0, 40.0), 11.0, (
    ("Front", "Door", 0.0, DOOR_WIDE, 0.0, DOOR_TOP),
    ("Left", "Window", 0.0, 6.0, 6.0, 10.0), ("Right", "Window", 0.0, 6.0, 6.0, 10.0),
))
# One leaf reaches from its hinge to the middle of the doorway. Its zero point is the lower end of the hinge.
LEAF = (DOOR_WIDE / 2, DOOR_TOP - FLOOR, 0.4)
HINGES = ((-DOOR_WIDE / 2, FLOOR, -19.6), (DOOR_WIDE / 2, FLOOR, -19.6))


def outside():
    h = HALL
    shapes = h.walls(["red_foot", "red"], ["raw"]) + h.gables(["red"]) + h.foot() + h.frames("white") + h.corners("white", top=14.6)
    shapes += h.slab(0.0, ROOF, "tar", "raw", "white")
    # The threshold, on which the doors shut.
    shapes += cover(rect((-11.0, FLOOR, -20.0), (11.0, FLOOR, -19.2), 1), (0, 1, 0), ["worn"], up=(0, 0, 1), base=-20.0)
    shapes += cover(rect((-11.0, 0.05, -20.0), (11.0, FLOOR, -20.0), 2), (0, 0, -1), ["beam"], base=0.0)
    for end in (-1, 1):
        # A hatch under the ridge, for hay. It is nailed shut.
        x = end * 30.0
        shapes += cover(rect((x + end * 0.06, 16.2, -2.2), (x + end * 0.06, 20.6, 2.2), 0), (end, 0, 0), ["raw"], base=16.0)
        for a, b in (((16.0, -2.4), (20.8, -2.4)), ((16.0, 2.4), (20.8, 2.4))):
            shapes += bar((x + end * 0.08, a[0], a[1]), (x + end * 0.08, b[0], b[1]), 0.4, 0.16, "white", (end, 0, 0), hide=("back",))
        for y in (16.0, 20.8):
            shapes += bar((x + end * 0.09, y, -2.7), (x + end * 0.09, y, 2.7), 0.4, 0.18, "white", (end, 0, 0), hide=("back",))
        shapes += bar((x + end * 0.10, 16.3, 2.1), (x + end * 0.10, 20.5, -2.1), 0.4, 0.12, "white", (end, 0, 0), hide=("back", "start", "end"))
    return shapes


def frame():
    """The posts and the beams that carry the barn, seen from inside. No post stands behind a wheel at the wall."""
    x, z = HALL.wide / 2 - WALL, HALL.deep / 2 - WALL
    shapes = []
    for a in (-23.0, -12.6, 12.6, 23.0):
        shapes += bar((a, FLOOR, -z + 0.15), (a, 14.2, -z + 0.15), 0.6, 0.3, "beam", (0, 0, 1), hide=("back", "start", "end"), shift=a)
    # Not evenly, because the workbench stands between two of them.
    for a in (-23.0, -10.0, 3.0, 17.0):
        shapes += bar((a, FLOOR, z - 0.15), (a, 14.2, z - 0.15), 0.6, 0.3, "beam", (0, 0, -1), hide=("back", "start", "end"), shift=a)
        shapes += bar((a, 14.55, -z), (a, 14.55, z), 0.7, 0.9, "beam", (0, -1, 0), hide=("back", "start", "end"), shift=a)
    for side in (-1, 1):
        for b in (-10.0, 10.0):
            shapes += bar((side * (x - 0.15), FLOOR, b), (side * (x - 0.15), 14.2, b), 0.6, 0.3, "beam", (-side, 0, 0), hide=("back", "start", "end"), shift=b)
        shapes += bar((side * (x - 0.2), 14.5, -z), (side * (x - 0.2), 14.5, z), 0.6, 0.4, "beam", (-side, 0, 0), hide=("back", "start", "end"))
        # Braces from the posts up to the beams.
        for a in (-23.0,) if side < 0 else (-23.0, 17.0):
            shapes += bar((a, 11.6, side * (z - 0.3)), (a, 14.3, side * (z - 3.0)), 0.4, 0.4, "beam", (1, 0, 0), hide=("start", "end"))
    return shapes


def leaf(side):
    """One leaf of the door, with its boards, a frame and a slanting board. `side` 1 reaches to plus x from its hinge."""
    wide, high, thick = LEAF
    wide -= 0.03
    far = side * wide
    shapes = cover(rect((min(0, far), 0, -0.12), (max(0, far), high, -0.12), 2), (0, 0, -1), ["red_foot", "red"], shift=2.0)
    shapes += cover(rect((min(0, far), 0, 0.12), (max(0, far), high, 0.12), 2), (0, 0, 1), ["raw"], shift=1.0)
    for z, strip in ((-1, "white"), (1, "beam")):
        # The three layers of boards end 0.02 studs behind one another, or they would flicker from far away.
        lying, upright, slanting = (z * (0.12 + thick / 2) for thick in (0.08, 0.06, 0.04))
        for y in (0.4, 6.2, high - 0.4):
            shapes += bar((0, y, lying), (far, y, lying), 0.8, 0.08, strip, (0, 0, z), hide=("back", "start", "end"))
        for x in (side * 0.4, far - side * 0.4):
            shapes += bar((x, 0, upright), (x, high, upright), 0.8, 0.06, strip, (0, 0, z), hide=("back", "start", "end"))
        for low, top in ((0.75, 5.85), (6.55, high - 0.75)):
            shapes += bar((side * 0.8, low, slanting), (far - side * 0.8, top, slanting), 0.7, 0.04, strip, (0, 0, z), hide=("back", "start", "end"))
        # The straps of the hinges, and a handle that a mitten can hold.
        for y in (1.6, high - 1.6):
            shapes += bar((side * 0.04, y, z * 0.185), (side * 3.4, y, z * 0.185), 0.36, 0.03, "iron", (0, 0, z), hide=("back",))
    for x in (0.0, far):
        shapes += cover(rect((x, 0, -0.12), (x, high, 0.12), 0), (1 if x > 0 or (x == 0 and side < 0) else -1, 0, 0), ["red_foot", "red"])
    for y, way in ((0.0, -1), (high, 1)):
        shapes += cover(rect((min(0, far), y, -0.12), (max(0, far), y, 0.12), 1), (0, way, 0), ["beam"], up=(0, 0, 1), base=-0.12)
    for z in (-1, 1):
        shapes += bar((far - side * 0.4, 3.4, z * 0.2), (far - side * 0.4, 4.8, z * 0.2), 0.16, 0.08, "iron", (0, 0, z), hide=())
    return shapes


def build():
    """The meshes of the barn, by the names that the game gives them, each with its own zero point."""
    room = HALL.level(FLOOR, "worn", 1) + HALL.level(HALL.high, "raw", -1, 6.0)
    return {
        "barn": {"meshes": {"Barn": outside(), "Inside": room + frame(), "Glass": HALL.panes()}},
        "barn_door_l": {"meshes": {"Leaf": leaf(1)}},
        "barn_door_r": {"meshes": {"Leaf": leaf(-1)}},
        "barn_snow": {"meshes": {"Snow": HALL.snow()}},
    }
