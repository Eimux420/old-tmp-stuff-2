"""The Kettu's finished models: wheel, battery, door, carburettor, bonnet and the bare body.

bash blender.sh -b --factory-startup -P set_01_kettu.py -- [another folder than ../upload] [sheets]

`sheets`, like "body_2,wheel", builds only the models on these sheets again and leaves the others.

Writes each model as a .glb, the texture sheets as .png, and `points.json`, which has the mount and
bolt points. Change a number, run it again, and every part is made anew.

Each part has its own file, `part_<name>.py`, with two things in it:
- `build()` gives the part's closed shapes, standing in its mount point and turned like on the car;
- `SURFACES` has the paint rules that only this part needs. The others are in `coats.py`.
"""

import sys

sys.dont_write_bytecode = True

import importlib
import json
import os
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import numpy as np
from mathutils import Vector
from mathutils.geometry import closest_point_on_tri

import coats
from kettu_shape import SLOTS
from shared import MODELS, Plan, empty_scene, make_mesh, mirrored, save_glb
from textures import Texels, finish, save_png

# Model: its script, its sheet, and its own room on that sheet as x, y, width and height in pixels.
# A room never moves once its model is in Roblox. New models get the free places.
SHEETS = {"wheel": 256, "engine": 512, "body": 512, "body_2": 1024}
PARTS = {
    "wheel_steel": ("part_wheel", "wheel", (0, 0, 256, 256)),
    "battery_std": ("part_battery", "engine", (0, 0, 216, 232)),
    "carb_single": ("part_carburettor", "engine", (216, 0, 296, 312)),
    "door": ("part_door", "body", (0, 0, 512, 232)),
    "bonnet_steel": ("part_bonnet", "body", (0, 232, 512, 280)),
    "kettu_shell": ("part_shell", "body_2", (0, 0, 1024, 1024)),
}
# Roblox can't mirror a mesh, so the door is made twice, once for each side.
FILES = {"door": (("door_l", False), ("door_r", True))}
# This mesh has no picture on it. Roblox makes it clear.
GLASS = "Glass"


def part_of(model):
    return importlib.import_module(PARTS[model][0])


def paint(model, made):
    """The texture plan of a model and the finished pixels of its room. A model of bare glass has none."""
    _, sheet, room = PARTS[model]
    skins = [s for name, shapes in made["meshes"].items() if name != GLASS for s in shapes]
    if not skins:
        return None, None
    plan = Plan(skins, room, SHEETS[sheet], made["sizes"])
    texels = Texels(skins, plan)
    rules = {**coats.COMMON, **part_of(model).SURFACES}
    done = []
    for name in texels.names:
        some = texels.only(name)
        done.append((some, rules[name](some)))
    return plan, finish(texels, done)


def model_meshes(made, plan, sheet):
    """The Blender meshes of a model, each named after its texture sheet."""
    soft = made.get("soft")
    return [
        make_mesh(name, shapes, None if name == GLASS else plan, "glass" if name == GLASS else sheet, soft)
        for name, shapes in made["meshes"].items()
    ]


def looks_out(shapes, point):
    """The direction of the face on which a bolt sits."""
    best = None
    for shape in shapes:
        for face in shape:
            p = face.points
            for i in range(1, len(p) - 1):
                far = (closest_point_on_tri(point, p[0], p[i], p[i + 1]) - point).length
                if best is None or far < best[0] - 1e-6:
                    best = far, face.normal()
    assert best[0] < 0.02, f"the bolt at {tuple(point)} is {best[0]:.3f} studs away from the model"
    return best[1]


def keep_old(path, old):
    """Puts an old .glb back if the new one differs only in the version of Blender's exporter. The models
    in Roblox were made from the old files, so those stay as they are."""
    def about(data):
        length = int.from_bytes(data[12:16], "little")
        words = json.loads(data[20 : 20 + length])
        words["asset"].pop("generator", None)
        return words, data[20 + length :]

    with open(path, "rb") as file:
        new = file.read()
    if old and old != new and about(old) == about(new):
        with open(path, "wb") as file:
            file.write(old)


def tidy(values):
    return [round(float(v), 4) + 0.0 for v in values]


def points_of(meshes, bolts):
    """What Roblox needs to know: its own zero point is the middle of a mesh, not the mount point."""
    whole = [shape for shapes in meshes.values() for shape in shapes]
    about = {"meshes": {}, "points": {"Mount": {"at": [0.0, 0.0, 0.0]}}}
    for name, shapes in meshes.items():
        corners = np.array([p for shape in shapes for face in shape for p in face.points])
        low, high = corners.min(0), corners.max(0)
        about["meshes"][name] = {"middle": tidy((low + high) / 2), "size": tidy(high - low)}
    for number, bolt in enumerate(bolts, 1):
        about["points"][f"Bolt{number}"] = {"at": tidy(bolt), "out": tidy(looks_out(whole, Vector(bolt)))}
    return about


def main():
    start = time.time()
    after = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    folder = after[0] if after else os.path.join(MODELS, "upload")
    os.makedirs(folder, exist_ok=True)
    wanted = after[1].split(",") if len(after) > 1 else list(SHEETS)
    sheets = {name: np.zeros((SHEETS[name], SHEETS[name], 3)) for name in wanted}
    there, models = {}, {}
    if len(wanted) < len(SHEETS):
        with open(os.path.join(folder, "points.json"), encoding="utf-8") as file:
            there = json.load(file)["models"]
    for model, (_, sheet, room) in PARTS.items():
        if sheet not in wanted:
            models.update({name: there[name] for name, _ in FILES.get(model, ((model, False),))})
            continue
        made = part_of(model).build()
        plan, pixels = paint(model, made)
        if plan:
            if pixels[..., 3].min() < 1 and sheets[sheet].shape[2] == 3:
                # Car paint is see-through, so this sheet needs a fourth channel.
                sheets[sheet] = np.dstack([sheets[sheet], np.ones(sheets[sheet].shape[:2])])
            x, y, wide, high = room
            sheets[sheet][y : y + high, x : x + wide] = pixels[..., : sheets[sheet].shape[2]]
        for name, flip in FILES.get(model, ((model, False),)):
            one = made
            if flip:
                one = {
                    "meshes": {n: [mirrored(shape) for shape in s] for n, s in made["meshes"].items()},
                    "bolts": [(-x, y, z) for x, y, z in made["bolts"]],
                    "soft": made.get("soft"),
                }
            empty_scene()
            path, old = os.path.join(folder, name + ".glb"), None
            if os.path.exists(path):
                with open(path, "rb") as file:
                    old = file.read()
            size = save_glb(model_meshes(one, plan, sheet), path)
            keep_old(path, old)
            models[name] = {"sheet": sheet, **points_of(one["meshes"], one["bolts"])}
            print(f"{name}.glb: {size / 1024:.0f} kB")
    for name, pixels in sheets.items():
        path = os.path.join(folder, name + ".png")
        save_png(path, pixels)
        print(f"{name}.png: {os.path.getsize(path) / 1024:.0f} kB")
    slots = {name: {"at": list(at), "turn": turn} for name, (at, turn) in SLOTS.items()}
    with open(os.path.join(folder, "points.json"), "w", encoding="utf-8", newline="\n") as file:
        json.dump({"models": models, "slots": slots}, file, indent=1)
        file.write("\n")
    print(f"DONE in {time.time() - start:.1f} s")


if __name__ == "__main__":
    main()
