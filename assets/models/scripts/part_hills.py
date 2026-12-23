"""Makes the three far ridges of `hills_shape.py` into models. Every one is a single light sheet."""

import sys

sys.dont_write_bytecode = True

import os

import bpy
import numpy as np

from set_01_kettu import keep_old, tidy
from shared import empty_scene, material, save_glb

import hills_shape as hills


def make(folder, points):
    for name in hills.RIDGES:
        empty_scene()
        corners = hills.sheet(name)
        rows, columns, _ = corners.shape
        flat = corners.reshape(-1, 3)
        faces = []
        for r in range(rows - 1):
            for c in range(columns - 1):
                a, b, d, e = r * columns + c, r * columns + c + 1, (r + 1) * columns + c, (r + 1) * columns + c + 1
                # The fold goes the way that keeps the slope round.
                faces += [(a, e, b), (a, d, e)] if (r + c) % 2 else [(a, d, b), (b, d, e)]
        data = bpy.data.meshes.new("Hills")
        data.from_pydata([(x, -z, y) for x, y, z in flat], [], faces)
        layer = data.uv_layers.new(name="UVMap")
        for loop in data.loops:
            x, y, _ = flat[loop.vertex_index]
            layer.data[loop.index].uv = hills.spot(name, x, y)
        data.shade_smooth()
        data.materials.append(material("hills_winter"))
        thing = bpy.data.objects.new("Hills", data)
        bpy.context.scene.collection.objects.link(thing)
        path, old = os.path.join(folder, name + ".glb"), None
        if os.path.exists(path):
            with open(path, "rb") as file:
                old = file.read()
        size = save_glb([thing], path)
        keep_old(path, old)
        low, high = flat.min(0), flat.max(0)
        points[name] = {"meshes": {"Hills": {"middle": tidy((low + high) / 2), "size": tidy(high - low)}}, "points": {"Mount": {"at": [0.0, 0.0, 0.0]}}}
        print(f"{name}.glb: {size / 1024:.0f} kB, {len(faces)} triangles")
