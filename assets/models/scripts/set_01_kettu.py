"""The models of both cars: the Kettu's (sets 1 to 3), the Valko van (set 4), the Kettu's engine and seats (set 5),
and its lamps, bumpers and all other parts that it still needs (set 7).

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
from mathutils import Matrix, Vector
from mathutils.geometry import closest_point_on_tri

import coats
import engine_shape
import valko_shape
from kettu_shape import SLOTS, STANDS
from shared import MODELS, Plan, empty_scene, make_mesh, moved, save_glb
from textures import Texels, finish, save_png

# Model: its script, its sheet, and its own room on that sheet as x, y, width and height in pixels.
# A room never moves once its model is in Roblox. New models get the free places.
SHEETS = {"wheel": 256, "engine": 512, "body": 512, "body_2": 1024, "chassis": 512, "cabin": 512,
          "body_van": 1024, "van_inside": 512, "engine_2": 1024, "fittings": 1024, "engine_3": 1024}
PARTS = {
    "wheel_steel": ("part_wheel", "wheel", (0, 0, 256, 256)),
    "battery_std": ("part_battery", "engine", (0, 0, 216, 232)),
    "carb_single": ("part_carburettor", "engine", (216, 0, 296, 312)),
    "door": ("part_door", "body", (0, 0, 512, 232)),
    "bonnet_steel": ("part_bonnet", "body", (0, 232, 512, 280)),
    "kettu_shell": ("part_shell", "body_2", (0, 0, 1024, 1024)),
    "corner_front": ("part_corner", "chassis", (0, 0, 288, 288)),
    "axle_rear": ("part_axle", "chassis", (288, 0, 224, 288)),
    "brakes_rear": ("part_brakes_rear", "chassis", (0, 288, 160, 224)),
    "rack": ("part_rack", "chassis", (160, 288, 208, 224)),
    "block_wood": ("part_wood", "chassis", (368, 288, 144, 224)),
    "dash": ("part_dash", "cabin", (0, 0, 512, 312)),
    "heater": ("part_heater", "cabin", (0, 312, 224, 200)),
    "windscreen": ("part_windscreen", "cabin", (224, 312, 96, 96)),
    "van_body": ("part_van_body", "body_van", (0, 0, 1024, 1024)),
    "van_inside": ("part_van_inside", "van_inside", (0, 0, 512, 512)),
    "block_1300": ("part_block", "engine_2", (0, 0, 512, 512)),
    "seat_front": ("part_seat", "engine_2", (512, 0, 512, 512)),
    "head_1300": ("part_head", "engine_2", (0, 512, 352, 512)),
    "cam_stock": ("part_cam", "engine_2", (352, 512, 288, 288)),
    "pistons_1300": ("part_pistons", "engine_2", (640, 512, 192, 288)),
    "oilpan": ("part_oilpan", "engine_2", (832, 512, 192, 288)),
    "oilpump": ("part_oilpump", "engine_2", (352, 800, 192, 224)),
    "headgasket": ("part_gasket", "engine_2", (544, 800, 224, 224)),
    "engine_stand": ("part_engine_stand", "engine_2", (768, 800, 256, 224)),
    "bumper_front": ("part_bumpers", "fittings", (0, 0, 512, 256)),
    "bumper_rear": ("part_bumper_rear", "fittings", (512, 0, 256, 160)),
    "rearlights": ("part_rearlights", "fittings", (512, 160, 256, 96)),
    "headlights": ("part_headlights", "fittings", (768, 0, 256, 256)),
    "seat_rear": ("part_seat_rear", "fittings", (0, 256, 320, 256)),
    "wheel_steer": ("part_steering", "fittings", (320, 256, 256, 256)),
    "radio": ("part_radio", "fittings", (576, 256, 192, 128)),
    "handbrake": ("part_handbrake", "fittings", (576, 384, 192, 128)),
    "arb_front": ("part_arb_front", "fittings", (832, 768, 192, 128)),
    "skidplate": ("part_skidplate", "fittings", (640, 896, 192, 128)),
    "lightbar": ("part_lightbar", "fittings", (640, 768, 192, 128)),
    "rollcage": ("part_rollcage", "fittings", (384, 768, 256, 256)),
    "brakelines": ("part_brakelines", "engine_3", (256, 512, 256, 192)),
    "fuellines": ("part_lines", "engine_3", (0, 512, 256, 192)),
    "fuelpump": ("part_fuelpump", "engine_3", (768, 256, 160, 192)),
    "alternator": ("part_alternator", "engine_3", (256, 0, 256, 256)),
    "starter": ("part_starter", "engine_3", (320, 256, 224, 192)),
    "clutch_stock": ("part_clutch", "engine_3", (544, 256, 224, 256)),
    "dist_stock": ("part_dist", "engine_3", (512, 0, 256, 256)),
    "plugs": ("part_plugs", "engine_3", (928, 256, 96, 192)),
    "exmani_stock": ("part_exmani", "engine_3", (0, 256, 320, 256)),
    "valvecover": ("part_valvecover", "engine_3", (768, 0, 256, 256)),
    "waterpump": ("part_waterpump", "engine_3", (0, 0, 256, 256)),
    "thermostat": ("part_thermostat", "fittings", (832, 896, 192, 128)),
    "loom": ("part_loom", "engine_3", (512, 512, 256, 256)),
    "master_cyl": ("part_master_cyl", "fittings", (768, 384, 256, 128)),
    "radiator": ("part_radiator", "fittings", (288, 512, 288, 256)),
    "shocks_rear": ("part_shocks_rear", "fittings", (0, 896, 192, 128)),
    "tank_40": ("part_tank", "fittings", (576, 512, 224, 256)),
    "exhaust_stock": ("part_exhaust", "fittings", (800, 512, 224, 256)),
    "driveshaft": ("part_driveshaft", "fittings", (0, 768, 192, 128)),
    "gearbox_4": ("part_gearbox", "fittings", (0, 512, 288, 256)),
    "wipers": ("part_wipers", "fittings", (768, 256, 256, 128)),
}
# Some models are made more than once from the same script and share one piece of the sheet. Roblox can't
# mirror a mesh, so the door and the front corner have one for each side. The van's wheel is a larger one of the
# Kettu's: 0.62 m high, and 0.66 studs wide as on the van that the game drives now.
SAME, MIRROR = Matrix.Identity(4), Matrix.Diagonal((-1, 1, 1, 1))
FILES = {"door": (("door_l", SAME), ("door_r", MIRROR)), "corner_front": (("corner_front_l", MIRROR), ("corner_front_r", SAME)),
         "seat_front": (("seat_front", SAME), ("seat_front_r", MIRROR)),
         "wheel_steel": (("wheel_steel", SAME), ("van_wheel", Matrix.Diagonal((0.66 / 0.58, 1.107 / 1.036, 1.107 / 1.036, 1))))}
# A mesh whose name starts like this has no picture on it. Roblox makes it clear.
GLASS = "Glass"


def part_of(model):
    return importlib.import_module(PARTS[model][0])


def paint(model, made):
    """The texture plan of a model and the finished pixels of its room. A model of bare glass has none."""
    _, sheet, room = PARTS[model]
    skins = [s for name, shapes in made["meshes"].items() if not name.startswith(GLASS) for s in shapes]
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
        make_mesh(name, shapes, *((None, "glass") if name.startswith(GLASS) else (plan, sheet)), soft)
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


def points_of(meshes, bolts, more):
    """What Roblox needs to know: its own zero point is the middle of a mesh, not the mount point. `more` has
    points that are no bolts, by name, each with its place and the way it looks."""
    whole = [shape for shapes in meshes.values() for shape in shapes]
    about = {"meshes": {}, "points": {"Mount": {"at": [0.0, 0.0, 0.0]}}}
    for name, shapes in meshes.items():
        corners = np.array([p for shape in shapes for face in shape for p in face.points])
        low, high = corners.min(0), corners.max(0)
        about["meshes"][name] = {"middle": tidy((low + high) / 2), "size": tidy(high - low)}
    for number, bolt in enumerate(bolts, 1):
        about["points"][f"Bolt{number}"] = {"at": tidy(bolt), "out": tidy(looks_out(whole, Vector(bolt)))}
    for name, (at, out) in more.items():
        about["points"][name] = {"at": tidy(at), "out": tidy(out)}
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
            models.update({name: there[name] for name, _ in FILES.get(model, ((model, SAME),))})
            continue
        made = part_of(model).build()
        plan, pixels = paint(model, made)
        if plan:
            if pixels[..., 3].min() < 1 and sheets[sheet].shape[2] == 3:
                # Car paint is see-through, so this sheet needs a fourth channel.
                sheets[sheet] = np.dstack([sheets[sheet], np.ones(sheets[sheet].shape[:2])])
            x, y, wide, high = room
            sheets[sheet][y : y + high, x : x + wide] = pixels[..., : sheets[sheet].shape[2]]
        for name, change in FILES.get(model, ((model, SAME),)):
            one = made
            if change != SAME:
                one = {
                    "meshes": {n: [moved(shape, change) for shape in s] for n, s in made["meshes"].items()},
                    "bolts": [tuple(change @ Vector(bolt)) for bolt in made["bolts"]],
                    "soft": made.get("soft"),
                }
            empty_scene()
            path, old = os.path.join(folder, name + ".glb"), None
            if os.path.exists(path):
                with open(path, "rb") as file:
                    old = file.read()
            size = save_glb(model_meshes(one, plan, sheet), path)
            keep_old(path, old)
            models[name] = {"sheet": sheet, **points_of(one["meshes"], one["bolts"], one.get("points", {}))}
            print(f"{name}.glb: {size / 1024:.0f} kB")
    for name, pixels in sheets.items():
        path = os.path.join(folder, name + ".png")
        save_png(path, pixels)
        print(f"{name}.png: {os.path.getsize(path) / 1024:.0f} kB")
    slots, stands, van = ({name: {"at": list(at), "turn": turn} for name, (at, turn) in some.items()} for some in (SLOTS, STANDS, valko_shape.SLOTS))
    with open(os.path.join(folder, "points.json"), "w", encoding="utf-8", newline="\n") as file:
        json.dump({"models": models, "slots": slots, "stands": stands, "van_slots": van,
                   "engine": {"in_car": list(engine_shape.IN_CAR)}}, file, indent=1)
        file.write("\n")
    print(f"DONE in {time.time() - start:.1f} s")


if __name__ == "__main__":
    main()
