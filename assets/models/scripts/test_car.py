"""The grey test Kettu: the real body in plain grey, and simple blocks for the parts that have no model yet.

It is only for measuring and for pictures, never for the game.
"""

import sys

sys.dont_write_bytecode = True

import kettu_shape as k
import part_shell
from pictures import dress, plain
from shared import box, make_mesh, post

SILVER, LAMP, AMBER, RED = "#D3D7DB", "#F1EEDD", "#D98A2B", "#A33A32"
# Each surface of the body has its own shade: a colour, and how rough it is.
SHADES = {
    "paint": ("#B4BAC2", 0.45), "jamb": ("#A2A8B0", 0.6), "bay": ("#8C939C", 0.7), "cabin": ("#8A7A6C", 0.8),
    "under": ("#50545A", 0.9), "arch": ("#3C3F44", 0.9), "seal": ("#26282B", 0.7), "gap": ("#26282B", 0.9),
    "grille": ("#33363A", 0.6), "cap": ("#8E9398", 0.35), "rubber": ("#2C2E31", 0.8),
}
# The names of the things that make the outside of the body.
BODY = "Test shell"


def thing(name, shapes, colour, rough=0.6):
    return dress(make_mesh(name, shapes, None, "test"), plain(colour, rough))


def both(make):
    """The same thing on the left and on the right side of the car."""
    return [make(side) for side in (-1, 1)]


def shell():
    """The body. Its glass is clear, everything else is grey."""
    made = part_shell.build()
    meshes = made["meshes"]
    glass = dress(make_mesh("Test glass", meshes["Glass"], None, "test"), plain("#9FB6C2", 0.1, 0.35))
    body = make_mesh(BODY, meshes["Shell"], None, "test", made["soft"])
    faces = [face for shape in meshes["Shell"] for face in shape]
    kinds = sorted({face.surface for face in faces})
    body.data.materials.clear()
    for kind in kinds:
        shade = plain(*SHADES[kind])
        # A face that looks the wrong way is a hole in Roblox, and here too.
        shade.use_backface_culling = True
        body.data.materials.append(shade)
    for polygon, face in zip(body.data.polygons, faces):
        polygon.material_index = kinds.index(face.surface)
    return [body, glass]


def later():
    """Bumpers, grille and lamps, which are parts of their own and come later."""
    front, rear, wide = k.NOSE, k.TAIL, k.half_width(k.NOSE)
    # The car is 4.05 m long with its bumpers, so they stick out by less than 0.2.
    bumpers = [box("bumper", (-wide - 0.05, 1.02, z - 0.12), (wide + 0.05, 1.36, z + 0.12), "x")
               for z in (front + 0.12, rear - 0.12)]
    x, y, r = part_shell.LAMP
    lamps = both(lambda s: post("lamp", (s * x, y, front + 0.42), (0, 0, -1), r - 0.02, 0.28, 20, "x"))
    rear_lamps = both(lambda s: box("lamp", (min(s * 1.48, s * 2.38), 1.97, rear - 0.23),
                                    (max(s * 1.48, s * 2.38), 2.53, rear - 0.14), "x"))
    turn_lamps = both(lambda s: box("lamp", (min(s * 1.6, s * 2.3), 1.46, front + 0.12),
                                    (max(s * 1.6, s * 2.3), 1.62, front + 0.24), "x"))
    grille = [box("bar", (0.10 + r - x, up - 0.025, front + 0.19), (x - r - 0.10, up + 0.025, front + 0.30), "x")
              for up in (1.90, 2.08, 2.26, 2.44)]
    plate = box("plate", (-1.40, 1.77, front + 0.24), (1.40, 2.57, front + 0.27), "x")
    return [thing("Test bumpers", bumpers + grille, SILVER, 0.3), thing("Test lamps", lamps, LAMP, 0.3),
            thing("Test grille", [plate], "#2A2C2F", 0.8),
            thing("Test turn lamps", turn_lamps, AMBER, 0.3), thing("Test rear lamps", rear_lamps, RED, 0.3)]


def engine():
    """A block in the place of the engine. The carburettor sits on it."""
    return thing("Test engine", [
        box("block", (-0.32, 1.0, -4.95), (0.32, 2.42, -3.05), "x"),
        box("head", (-0.26, 2.40, -4.85), (0.26, 2.62, -3.15), "x"),
    ], "#8A9098", 0.8)


def blocks():
    """The four wooden blocks on which the car stands in the barn, until its wheels are on.

    They lie so far out that one sees them beside the sills, or the car seems to float.
    """
    return thing("Test blocks", [box("block", (s * 2.2 - 0.6, 0, z - 0.45), (s * 2.2 + 0.6, k.SILL, z + 0.45), "x")
                                 for s in (-1, 1) for z in (-2.35, 2.35)], "#8B6B45", 0.9)


def build(body=True):
    """Without `body` there is room for the painted one."""
    return [*(shell() if body else ()), engine(), *later()]
