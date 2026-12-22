"""A quick look at the grey shell with the parts of set 1 on it.

bash blender.sh -b --factory-startup -P look_shell.py -- <folder for pictures> [names of views]
"""

import sys

sys.dont_write_bytecode = True

import os
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy
import numpy as np

import part_shell
import shared
from check_models import skin_faults
from pictures import Stage, dress, plain

# What each surface looks like while there is no paint: its colour and how rough it is.
GREYS = {"paint": ("#B4BAC2", 0.45), "jamb": ("#A2A8B0", 0.6), "bay": ("#8C939C", 0.7), "cabin": ("#8A7A6C", 0.8),
         "under": ("#50545A", 0.9), "arch": ("#3C3F44", 0.9), "seal": ("#26282B", 0.7), "gap": ("#26282B", 0.9),
         "grille": ("#33363A", 0.6), "chrome": ("#DDE1E4", 0.25), "rubber": ("#2C2E31", 0.8)}
# Each view: how far doors and bonnet are open, the size, the eye and what it looks at, the sun's side.
VIEWS = {
    "front": (0, (1300, 800), (-17.5, 7.6, -28.0), (-0.2, 2.35, 0.1), 1),
    "side": (0, (1300, 620), (-46.0, 4.2, 0.3), (0, 2.45, 0.3), 1),
    "back": (0, (1300, 800), (-17.0, 8.6, 29.0), (0.2, 2.35, 0.4), -1),
    "bay": (1, (1300, 800), (-4.4, 10.6, -13.8), (0.0, 1.9, -4.35), -1),
    "cabin": (1, (1300, 800), (-9.0, 5.4, -3.2), (0.6, 2.0, 1.0), 1),
    "seat": (0, (1300, 800), (-1.15, 3.95, 3.0), (-0.7, 2.6, -3.0), 1),
    "under": (0, (1300, 800), (-11.0, -13.0, -11.0), (0, 0.8, 0), 1),
    "open": (1, (1300, 800), (-15.5, 13.5, -26.5), (-0.6, 2.55, -0.9), -1),
}


def shell_things():
    """The shell in grey, as Blender meshes."""
    made = part_shell.build()
    things = []
    for name, shapes in made["meshes"].items():
        thing = shared.make_mesh(name, shapes, None, "test")
        if name == "Glass":
            things.append(dress(thing, plain("#9FB6C2", 0.1, 0.35)))
            continue
        thing.data.materials.clear()
        kinds = sorted({face.surface for shape in shapes for face in shape})
        for kind in kinds:
            grey = plain(*GREYS[kind])
            grey.use_backface_culling = True
            thing.data.materials.append(grey)
        faces = [face for shape in shapes for face in shape]
        for polygon, face in zip(thing.data.polygons, faces):
            polygon.material_index = kinds.index(face.surface)
        things.append(thing)
    return made, things


def main():
    start = time.time()
    folder, *rest = sys.argv[sys.argv.index("--") + 1 :]
    names = rest[0].split(",") if rest else list(VIEWS)
    shared.empty_scene()
    made, things = shell_things()
    for thing, shapes in zip(things, made["meshes"].values()):
        corners = np.array([p for shape in shapes for face in shape for p in face.points])
        print(thing.name, "triangles", shared.triangles(shapes), "box", corners.min(0).round(3), corners.max(0).round(3),
              "faults", skin_faults(thing))
    kinds = {}
    for shape in made["meshes"]["Shell"]:
        for face in shape:
            kinds[face.surface] = kinds.get(face.surface, 0) + len(face.points) - 2
    print("by surface", dict(sorted(kinds.items(), key=lambda one: -one[1])))
    from pictures_01_kettu import Parts

    for opened in sorted({VIEWS[name][0] for name in names}):
        shared.empty_scene()
        stage = Stage(folder)
        # The doors have a mesh called Glass too, so the shell comes first and keeps its names.
        shell_things()
        parts = Parts()
        parts.on_car(opened)
        for name in names:
            far_open, size, eye, at, sun = VIEWS[name]
            if far_open == opened:
                stage.shoot(name, size, eye, at, clear=name == "under", sun=sun)
    print("DONE in", round(time.time() - start, 1), "s")


main()
