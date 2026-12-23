"""What the parts of set 7 share. They are drawn where they sit on the car, in the car's own places, and `at_home` moves
them so that their zero point is that of their slot."""

import sys

sys.dont_write_bytecode = True

import math

from mathutils import Matrix, Vector

from kettu_shape import SLOTS
from shared import loft, moved, post


def stick(name, a, b, wide, thick, out, surface, end=None):
    """A flat bar from a to b. `out` is the way its broad side looks, `end` its (wide, thick) in b."""
    a, b = Vector(a), Vector(b)
    along = (b - a).normalized()
    out = Vector(out)
    out = (out - along * along.dot(out)).normalized()
    side = along.cross(out)
    rings = []
    for p, (w, t) in ((a, (wide, thick)), (b, end or (wide, thick))):
        rings.append([p + side * (i * w / 2) + out * (j * t / 2) for i, j in ((-1, -1), (1, -1), (1, 1), (-1, 1))])
    return loft(name, rings, surface)


def pipe(name, path, radius, sides, surface, radii=None):
    """A bent pipe through places. The rings lie square on it."""
    path = [Vector(p) for p in path]
    first = (path[1] - path[0]).normalized()
    one = first.cross(Vector((0, 1, 0)) if abs(first.y) < 0.9 else Vector((1, 0, 0))).normalized()
    rings = []
    for k, p in enumerate(path):
        way = ((path[min(k + 1, len(path) - 1)] - p).normalized() + (p - path[max(k - 1, 0)]).normalized()).normalized()
        one = (one - way * way.dot(one)).normalized()
        two = way.cross(one)
        r = radii[k] if radii else radius
        rings.append([p + (one * math.cos(t) + two * math.sin(t)) * r for t in (math.tau * n / sides for n in range(sides))])
    return loft(name, rings, surface)


def nut(at, out, radius=0.05, high=0.045):
    """A nut that starts a little inside its part, and the place of its bolt."""
    at, out = Vector(at), Vector(out).normalized()
    return post("nut", at - out * 0.01, out, radius, high + 0.01, 6, "nut"), at + out * high


def at_home(slot, meshes, nuts, sizes, points=None, **more):
    """The finished `build` of a part. `nuts` goes into the first mesh, or is a table: mesh, its nuts."""
    home = Matrix.Translation(-Vector(SLOTS[slot][0]))
    if not isinstance(nuts, dict):
        nuts = {next(iter(meshes)): nuts}
    meshes = {name: [*shapes, *(shape for shape, _ in nuts.get(name, ()))] for name, shapes in meshes.items()}
    return {
        "meshes": {name: [moved(shape, home) for shape in shapes] for name, shapes in meshes.items()},
        "bolts": [tuple(home @ at) for some in nuts.values() for _, at in some],
        "sizes": {"nut.foot": 0.15, **sizes},
        "points": {name: (tuple(home @ Vector(at)), out) for name, (at, out) in (points or {}).items()},
        **more,
    }
