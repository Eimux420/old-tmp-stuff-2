"""A quick look at one part while you work on it.

bash blender.sh -b --factory-startup -P look.py -- <model> <folder for pictures> [views] [paint] [zoom]

`model` is a name from PARTS in set_01_kettu.py, so "door" for both doors.
`views` are directions to look from, as "heading,above;heading,above". Heading 0 stands in front of
the car, 90 on the car's left side, 180 behind it. `above` is how far the camera looks down.
`paint` is the body colour. Writes <model>.jpg with all views, and <model>_room.png, its texture.
"""

import sys

sys.dont_write_bytecode = True

import os
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy
import numpy as np

import set_01_kettu as kettu
import shared
from pictures import Stage, dress, painted, plain
from textures import save_png


def main():
    start = time.time()
    model, folder, *rest = sys.argv[sys.argv.index("--") + 1 :]
    folder = os.path.abspath(folder)
    views = rest[0] if rest else "40,22;-40,22;140,22;90,0"
    colour = rest[1] if len(rest) > 1 else "#D9641E"
    zoom = float(rest[2]) if len(rest) > 2 else 1.0
    shared.empty_scene()
    _, sheet, room = kettu.PARTS[model]
    made = kettu.part_of(model).build()
    everything = [shape for shapes in made["meshes"].values() for shape in shapes]
    corners = np.array([p for shape in everything for face in shape for p in face.points])
    print("triangles", {name: shared.triangles(s) for name, s in made["meshes"].items()},
          "together", shared.triangles(everything))
    print("box from", corners.min(0).round(3), "to", corners.max(0).round(3), "size", np.ptp(corners, 0).round(3))
    plan, pixels = kettu.paint(model, made)
    os.makedirs(folder, exist_ok=True)
    stage = Stage(folder, ground=False)
    skin, glass = None, plain("#9FB6C2", 0.1, 0.35)
    if plan:
        print("pixels for a stud:", round(plan.density, 1))
        save_png(os.path.join(folder, f"{model}_room.png"), pixels)
        size = kettu.SHEETS[sheet]
        whole = np.ones((size, size, 4))
        x, y, wide, high = room
        whole[y : y + high, x : x + wide] = pixels
        skin = painted(sheet, whole, colour)
    things = [
        dress(thing, glass if thing.name == kettu.GLASS else skin)
        for thing in kettu.model_meshes(made, plan, sheet)
    ]
    wide, high, tiles = 720, 640, []
    for number, view in enumerate(views.split(";")):
        heading, above = map(float, view.split(","))
        eye, at = stage.fit(things, heading, above, (wide, high), 1.08 / zoom)
        name = f"{model}_{number}"
        stage.shoot(name, (wide, high), eye, at)
        path = os.path.join(folder, name + ".png")
        image = bpy.data.images.load(path)
        tile = np.empty(wide * high * 4, np.float32)
        image.pixels.foreach_get(tile)
        tiles.append(tile.reshape(high, wide, 4))
        bpy.data.images.remove(image)
        os.remove(path)
    across = min(2, len(tiles))
    while len(tiles) % across:
        tiles.append(np.ones_like(tiles[0]))
    rows = [np.hstack(tiles[i : i + across]) for i in range(0, len(tiles), across)]
    all_ = np.vstack(rows[::-1])
    image = bpy.data.images.new("look", all_.shape[1], all_.shape[0])
    image.pixels.foreach_set(all_.astype(np.float32).ravel())
    image.file_format, image.filepath_raw = "JPEG", os.path.join(folder, f"{model}.jpg")
    image.save()
    print("DONE in", round(time.time() - start, 1), "s:", os.path.join(folder, f"{model}.jpg"))


main()
