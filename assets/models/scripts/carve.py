"""Joins closed shapes and cuts others out of them, for a model full of holes like the Kettu's shell.

All shapes are for the right half of the car and reach over its middle, to x below 0. `faces` cuts
there and adds the left half as a mirror image, so both halves share their piece of the texture.
"""

import sys

sys.dont_write_bytecode = True

import math

import bmesh
import bpy
from mathutils import Vector

from shared import Face, flat

# Faces that bend less than this against each other become one.
LEVEL = math.radians(1.2)
# A face narrower than this, in studs, is a splinter, unless it is level with a face beside it. Two lines
# of the body that nearly meet leave one, and from close by it looks like a tear in the metal.
SPLINTER, BENT = 0.02, math.radians(3)


def solid(shape):
    """A Blender object in the car's axes, with one material for each surface."""
    names = sorted({face.surface for face in shape})
    bm, seen = bmesh.new(), {}
    for face in shape:
        corners = []
        for p in face.points:
            key = tuple(round(c, 5) for c in p)
            if key not in seen:
                seen[key] = bm.verts.new(p)
            corners.append(seen[key])
        bm.faces.new(corners).material_index = names.index(face.surface)
    # A side with four corners can be twisted, and only triangles are always flat. Flat sides stay
    # whole, or their diagonals leave tiny faces along the cut.
    bm.normal_update()
    twisted = [f for f in bm.faces if max(abs(f.normal.dot(v.co - f.verts[0].co)) for v in f.verts) > 1e-4]
    bmesh.ops.triangulate(bm, faces=twisted)
    data = bpy.data.meshes.new("Carve")
    bm.to_mesh(data)
    bm.free()
    for name in names:
        data.materials.append(bpy.data.materials.get("carve " + name) or bpy.data.materials.new("carve " + name))
    thing = bpy.data.objects.new("Carve", data)
    bpy.context.scene.collection.objects.link(thing)
    return thing


def splinter(face):
    narrow = 2 * face.calc_area() / face.calc_perimeter() < SPLINTER
    return narrow and all(edge.calc_face_angle(math.pi) > BENT for edge in face.edges)


class Carved:
    def __init__(self, shape):
        self.body = solid(shape)

    def _volume(self):
        bm = bmesh.new()
        bm.from_mesh(self.body.data)
        size, broken = bm.calc_volume(), sum(not edge.is_manifold for edge in bm.edges)
        bm.free()
        return size, broken

    def _change(self, how, shapes):
        for shape in shapes:
            before = self._volume()[0]
            tool = solid(shape)
            change = self.body.modifiers.new("Carve", "BOOLEAN")
            # The solver "EXACT" lost the whole body at the rear wheel arch.
            change.operation, change.solver, change.object = how, "MANIFOLD", tool
            change.material_mode = "TRANSFER"
            with bpy.context.temp_override(object=self.body, active_object=self.body):
                bpy.ops.object.modifier_apply(modifier=change.name)
            bpy.data.objects.remove(tool)
            after, broken = self._volume()
            worked = after > before + 1e-4 if how == "UNION" else before * 0.4 < after < before - 1e-4
            # Blender says nothing when it goes wrong.
            assert worked and not broken, f"{shape[0].chart}: {before:.3f} to {after:.3f}, {broken} open edges"
        return self

    def join(self, *shapes):
        return self._change("UNION", shapes)

    def cut(self, *shapes):
        """The walls of a hole get the surface of the shape that made it."""
        return self._change("DIFFERENCE", shapes)

    def faces(self, mirror=True):
        """The whole thing as one closed shape: the right half and its mirror image. Without `mirror` it is only
        what was carved, for something that lies on one side of the car."""
        bm = bmesh.new()
        bm.from_mesh(self.body.data)
        names = [m.name.removeprefix("carve ") for m in self.body.data.materials]
        everything = [*bm.verts, *bm.edges, *bm.faces]
        if mirror:
            bmesh.ops.bisect_plane(bm, geom=everything, plane_co=(0, 0, 0), plane_no=(1, 0, 0), clear_inner=True)
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=2e-4)
        for v in bm.verts:
            if mirror and abs(v.co.x) < 2e-4:
                v.co.x = 0.0
        bmesh.ops.dissolve_limit(bm, angle_limit=LEVEL, use_dissolve_boundaries=True, verts=bm.verts,
                                 edges=bm.edges, delimit={"MATERIAL"})
        splinters = [f.calc_center_median().to_tuple(2) for f in bm.faces if splinter(f)]
        assert not splinters, f"splinters at {splinters}: shift one of the lines that nearly meet there"
        bmesh.ops.triangulate(bm, faces=bm.faces, quad_method="BEAUTY", ngon_method="BEAUTY")
        shape = []
        for face in bm.faces:
            points, surface = [v.co.copy() for v in face.verts], names[face.material_index]
            way = max(range(3), key=lambda k: abs(face.normal[k]))
            chart = f"{surface}.{'xyz'[way]}{'+' if face.normal[way] > 0 else '-'}"
            if way == 2:
                # The back of the car and the inside of its nose look the same way, and would share pixels.
                chart += ".front" if points[0].z < 0 else ".rear"
            axis = Vector([math.copysign(1, face.normal[k]) if k == way else 0 for k in range(3)])
            spots = flat(points, axis)
            shape.append(Face(points, spots, chart, surface))
            if mirror:
                shape.append(Face([(-p.x, p.y, p.z) for p in points[::-1]], spots[::-1], chart, surface))
        bm.free()
        bpy.data.objects.remove(self.body)
        return shape
