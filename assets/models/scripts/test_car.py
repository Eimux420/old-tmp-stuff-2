"""A grey test Kettu with a hole for each part of the first set.

It is only for measuring and for pictures, never for the game: the real body is a set of its own.
Its lines come from `kettu_shape.py`, like those of the parts, so what fits here fits there.
"""

import sys

sys.dont_write_bytecode = True

import bpy

import kettu_shape as k
from pictures import dress, plain
from shared import box, loft, make_mesh, post, prism

GREY, INSIDE, TRIM, SILVER = "#AEB4BC", "#737981", "#3A3D42", "#D3D7DB"
LAMP, AMBER, RED = "#F1EEDD", "#D98A2B", "#A33A32"


def thing(name, shapes, colour, rough=0.6):
    return dress(make_mesh(name, shapes, None, "test"), plain(colour, rough))


def cut(body, shapes):
    """Takes shapes away from a body for good."""
    for number, shape in enumerate(shapes):
        tool = thing(f"{body.name} cut {number}", [shape], INSIDE, 0.9)
        change = body.modifiers.new("Cut", "BOOLEAN")
        change.operation, change.solver, change.object = "DIFFERENCE", "EXACT", tool
        body.data.materials.append(tool.data.materials[0])
        with bpy.context.temp_override(object=body, active_object=body):
            bpy.ops.object.modifier_move_to_index(modifier=change.name, index=0)
            bpy.ops.object.modifier_apply(modifier=change.name)
        bpy.data.objects.remove(tool)
    return body


def both(make):
    """The same thing on the left and on the right side of the car."""
    return [make(side) for side in (-1, 1)]


def door_hole(side):
    """The door's opening in the body, up to the foot of its window."""
    outline = k.DOOR_FRONT + [(3.4, -1.98), (3.4, k.DOOR_REAR[-1][1])] + k.DOOR_REAR[::-1]
    return prism("hole", [(side * 2.18, y, z) for y, z in outline], (side * 1.2, 0, 0), "x")


def window_hole(side):
    """The opening of the door's window frame."""
    low, high = 2.8, k.RAIL - 0.03
    outline = [(low, k.windscreen(low) + 0.13), (high, k.windscreen(high) + 0.13), (high, 2.18), (low, 2.18)]
    return prism("hole", [(side * 1.9, y, z) for y, z in outline], (side * 1.4, 0, 0), "x")


def bonnet_hole():
    front, rear = k.BONNET_FRONT - k.GAP, k.BONNET_REAR + k.GAP
    rows = (front, -6.2, -5.2, -4.2, -3.2, rear)
    right = [(k.bonnet_edge(z) + k.GAP, 2.62, z) for z in rows]
    return prism("hole", right + [(-x, y, z) for x, y, z in right[::-1]], (0, 1.5, 0), "x")


def body():
    rings = []
    rows = sorted({z for z, _ in k.SHOULDER} | {-5.0, -4.2, -3.2, 3.2, 5.4})
    for z in rows:
        low = k.SILL + (0.30 if z in (rows[0], rows[-1]) else 0.0)
        flat = k.half_width(z) * 0.55
        right = [(k.side(low, z), low), (k.side(k.WAIST, z), k.WAIST), (k.half_width(z) - 0.12, k.line(k.SHOULDER, z)),
                 (flat, k.deck(flat, z))]
        rings.append([(x, y, z) for x, y in right] + [(-x, y, z) for x, y in right[::-1]])
    arch = k.RADIUS + 0.26
    return cut(thing("Test body", [loft("body", rings, "x")], GREY), [
        *[post("arch", (side * 1.72, k.RADIUS + 0.02, z), (side, 0, 0), arch, 1.5, 28, "x")
          for side in (-1, 1) for z in (-k.AXLE, k.AXLE)],
        box("bay", (-1.62, 1.35, -6.30), (1.62, 4.5, -2.42), "x"),
        box("bay", (-2.24, 2.42, -6.44), (2.24, 4.5, -2.42), "x"),
        box("bay", (-2.24, 1.90, -6.30), (2.24, 4.5, -5.42), "x"),
        bonnet_hole(),
        *both(door_hole),
        box("cabin", (-2.2, 0.95, -1.9), (2.2, 4.0, 2.8), "x"),
        box("cabin", (-2.2, 2.5, -1.9), (2.2, 4.0, 3.9), "x"),
    ])


def cabin():
    """The roof with its posts. The front and rear windows are holes too."""
    def skin(inside):
        low, high = k.BELT - (0.3 if inside else 0), k.RAIL - inside * 0.4
        rings = []
        for y in (low, high):
            x, front = k.cabin(y) - inside, k.windscreen(y) + inside
            back = k.BACK + (k.ROOF_REAR - k.BACK) * (y - k.BELT) / (k.RAIL - k.BELT) - inside
            rings.append([(-x, y, front), (x, y, front), (x, y, back), (-x, y, back)])
        x, front, back = k.cabin(k.RAIL) - 0.32, k.ROOF_FRONT + 0.42, k.ROOF_REAR - 0.42
        rings.append([(-x, k.ROOF - inside, front), (x, k.ROOF - inside, front),
                      (x, k.ROOF - inside, back), (-x, k.ROOF - inside, back)])
        return loft("cabin", rings, "x")

    def quarter(side):
        low, high = k.BELT + 0.12, k.RAIL - 0.14
        outline = [(low, 2.42), (high, 2.42), (high, 2.92), (low, 3.35)]
        return prism("hole", [(side * 1.9, y, z) for y, z in outline], (side * 1.4, 0, 0), "x")

    front = [(-2.30, k.BELT + 0.12), (2.30, k.BELT + 0.12), (2.02, k.RAIL - 0.12), (-2.02, k.RAIL - 0.12)]
    return cut(thing("Test cabin", [skin(0)], GREY), [
        skin(0.13), *both(window_hole), *both(quarter),
        prism("hole", [(x, y, -2.6) for x, y in front], (0, 0, 2.2), "x"),
        prism("hole", [(x, y, 2.9) for x, y in front], (0, 0, 1.8), "x"),
    ])


def trims():
    """What makes a grey box look like a car: bumpers, lamps, grille and the rubber strip."""
    front, rear, wide = k.NOSE, k.TAIL, k.half_width(k.NOSE)
    bumpers = [box("bumper", (-wide - 0.05, 1.02, z - 0.12), (wide + 0.05, 1.36, z + 0.12), "x")
               for z in (front + 0.02, rear - 0.02)]
    top, middle = 2.62, 2.17
    grille = box("grille", (-wide + 0.16, 1.72, front + 0.05), (wide - 0.16, top, front + 0.4), "x")
    lamps = both(lambda s: post("lamp", (s * (wide - 0.62), middle, front + 0.10), (0, 0, -1), 0.38, 0.14, 20, "x"))
    rear_lamps = both(lambda s: box("lamp", (min(s * 1.5, s * 2.4), 1.95, rear - 0.5),
                                    (max(s * 1.5, s * 2.4), 2.5, rear - 0.12), "x"))
    turn_lamps = both(lambda s: box("lamp", (min(s * 1.6, s * 2.3), 1.45, front + 0.02),
                                    (max(s * 1.6, s * 2.3), 1.62, front + 0.3), "x"))
    strips = []
    for side in (-1, 1):
        for a, b in ((-6.3, -5.62), (-2.95, -2.05), (2.21, 2.95), (5.62, 6.9)):
            one, two = (side * (k.side(k.WAIST, z) + 0.04) for z in (a, b))
            strips.append(prism("strip", [(one, 2.13, a), (two, 2.13, b), (two, 2.27, b), (one, 2.27, a)],
                                (-side * 0.10, 0, 0), "x"))
    return [
        thing("Test bumpers", bumpers, SILVER, 0.3), thing("Test grille", [grille], TRIM),
        thing("Test lamps", lamps, LAMP, 0.3), thing("Test turn lamps", turn_lamps, AMBER, 0.3),
        thing("Test rear lamps", rear_lamps, RED, 0.3), thing("Test strips", strips, TRIM, 0.8),
    ]


def engine():
    """Place holders for what the parts sit on: the engine block and the battery tray."""
    x, y, z = k.SLOTS["battery"][0]
    return thing("Test engine", [
        box("block", (-0.32, 1.0, -4.95), (0.32, 2.42, -3.05), "x"),
        box("head", (-0.26, 2.40, -4.85), (0.26, 2.62, -3.15), "x"),
        box("tray", (x - 0.44, y - 0.09, z - 0.38), (x + 0.44, y - 0.005, z + 0.38), "x"),
    ], "#8A9098", 0.8)


def build():
    return [body(), cabin(), engine(), *trims()]
