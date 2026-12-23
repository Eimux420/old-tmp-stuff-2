"""Pictures of the newest set of Kettu parts, made from the finished files, not from the scripts.

bash blender.sh -b --factory-startup -P pictures_01_kettu.py -- <folder for the pictures> [parts,row,car,engine,cabin,rude]

`sheet.py` puts them together for the developer, `rude_check.py` for the rude check.
"""

import sys

sys.dont_write_bytecode = True

import json
import os

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)

import bpy
import numpy as np
from bpy_extras.object_utils import world_to_camera_view
from mathutils import Matrix, Vector

import test_car
from check_models import GLASS, fitted
from pictures import Stage, copy, dress, painted, place, plain, put
from shared import AXES, MODELS, empty_scene

UPLOAD = os.path.join(MODELS, "upload")
FOX = "#D9641E"
# The set that gets its own pictures. Its number stands with each model in wanted.json.
SET = 5
# The views of each part: heading and how far from above, for the sheet with single parts.
VIEWS = {
    "wheel_steel": ((-55, 14), (55, 10), (-90, 0)),
    "battery_std": ((-30, 28), (150, 28), (0, 6)),
    "carb_single": ((-55, 22), (35, 28), (-65, 55)),
    "door_l": ((68, 10), (-72, 12), (20, 16)),
    "bonnet_steel": ((22, 34), (160, 38), (15, -38)),
    "kettu_shell": ((38, 18), (-145, 20), (12, 48)),
    "corner_front_r": ((-60, 12), (20, 14), (120, 16)),
    "axle_rear": ((35, 24), (180, 20), (30, -35)),
    "brakes_rear": ((-55, 14), (55, 14), (0, 8)),
    "rack": ((35, 30), (150, 24), (90, 10)),
    "heater": ((165, 14), (205, 18), (15, 14)),
    "dash": ((180, 14), (150, 24), (20, 24)),
    "windscreen": ((25, 12), (0, 4), (170, 12)),
    "block_wood": ((35, 24), (-50, 14), (0, 0)),
    "block_1300": ((-35, 24), (150, 20), (-30, -35)),
    "pistons_1300": ((-35, 20), (80, 4), (-60, -30)),
    "cam_stock": ((-40, 14), (150, 18), (-90, 8)),
    "oilpump": ((-40, -25), (60, 10), (-60, 40)),
    "oilpan": ((-40, 24), (55, 10), (40, -30)),
    "headgasket": ((-35, 30), (55, 16), (0, 80)),
    "head_1300": ((-35, 28), (145, 20), (-50, -30)),
    "seat_front": ((-35, 18), (60, 14), (155, 14)),
    "engine_stand": ((-35, 18), (60, 14), (150, 28)),
}
# Where each part stands in the family picture: its place, and how it is turned and tilted.
ROW = {
    "wheel_steel": (-4.6, -62, 0), "battery_std": (-2.4, 160, 0), "carb_single": (-0.4, 155, 0),
    "door_l": (3.1, 90, 0), "bonnet_steel": (8.7, 180, -78),
    "kettu_shell": (19.5, 118, 0),
    "corner_front_r": (-5.2, 110, 0), "brakes_rear": (-1.6, 200, 0), "axle_rear": (3.5, 195, 0), "rack": (8.2, 150, 0),
    "block_1300": (-5.6, 150, 0), "pistons_1300": (-3.4, 150, 0), "cam_stock": (-1.4, 215, 0), "oilpump": (0.3, 150, 0),
    "oilpan": (1.8, 145, 0), "headgasket": (3.7, 180, -60), "head_1300": (5.5, 145, 0), "seat_front": (7.9, 150, 0),
    "engine_stand": (10.6, 150, 0),
    "heater": (11.3, 20, 0), "dash": (14.8, 10, 0), "windscreen": (20.3, 185, 0), "block_wood": (24.2, 30, 0),
}


class Parts:
    """Opens the finished files. Each part can be put into the scene many times."""

    def __init__(self):
        with open(os.path.join(HERE, "wanted.json"), encoding="utf-8") as file:
            self.wanted = json.load(file)
        self.sheets, self.things = {}, {}
        for sheet, size in self.wanted["car"]["sheets"].items():
            image = bpy.data.images.load(os.path.join(UPLOAD, sheet + ".png"))
            pixels = np.empty(size * size * 4, np.float32)
            image.pixels.foreach_get(pixels)
            self.sheets[sheet] = pixels.reshape(size, size, 4)[::-1]
            bpy.data.images.remove(image)
        for model in self.wanted["models"]:
            before = set(bpy.data.objects)
            bpy.ops.import_scene.gltf(filepath=os.path.join(UPLOAD, model + ".glb"))
            self.things[model] = [t for t in bpy.data.objects if t not in before]
            for thing in self.things[model]:
                thing.hide_render = True

    def add(self, model, matrix=None, colour=FOX):
        """A copy of a part, in the look it has in Roblox."""
        sheet = self.wanted["models"][model].get("sheet")
        made = []
        for thing in self.things[model]:
            twin = copy(thing)
            twin.data = thing.data.copy()
            glass = thing.name.startswith(GLASS)
            dress(twin, plain("#9FB6C2", 0.1, 0.35) if glass else painted(sheet, self.sheets[sheet], colour))
            if matrix is not None:
                put(twin, matrix)
            made.append(twin)
        return made

    def different(self):
        """The models of the newest set. One that is the mirror image of another needs no pictures of its own."""
        return [name for name, one in self.wanted["models"].items() if one["set"] == SET and "mirror_of" not in one]

    def on_car(self, opened=0.0, colour=FOX):
        """The painted body with every part of the list on it."""
        made = self.add(self.wanted["car"]["body"], None, colour)
        for slot in self.wanted["slots"].values():
            made += self.add(slot["model"], fitted(slot, opened), colour)
        return made


def corners(things):
    back = AXES.inverted()
    return [back @ (t.matrix_world @ v.co) for t in things for v in t.data.vertices]


def stand(things, x, turn, tilt):
    """Puts a part on the ground at a place, turned around itself."""
    points = corners(things)
    middle = (Vector(map(min, zip(*points))) + Vector(map(max, zip(*points)))) / 2
    turned = place(turn=turn, tilt=tilt) @ Matrix.Translation(-middle)
    low = min((turned @ p).y for p in points)
    for thing in things:
        put(thing, Matrix.Translation((x, -low, 0)) @ turned)
    bpy.context.view_layer.update()
    return max(p.y for p in corners(things))


def fresh(folder, **more):
    empty_scene()
    return Stage(folder, **more), Parts()


def single_parts(folder, side=640):
    stage, parts = fresh(folder, ground=False)
    for model in parts.different():
        made = parts.add(model)
        for number, (heading, above) in enumerate(VIEWS[model]):
            eye, at = stage.fit(made, heading, above, (side, side), 1.10)
            stage.shoot(f"{model}_{number}", (side, side), eye, at, clear=True)
        for thing in made:
            bpy.data.objects.remove(thing)


def family_row(folder, size=(2600, 640)):
    """All parts next to a player, all in the same scale."""
    stage, parts = fresh(folder)
    stage.player(-8.4, 0, 180)
    spots = {"player": (-8.4, 5.0, 0)}
    for model in parts.different():
        x, turn, tilt = ROW[model]
        made = parts.add(model)
        spots[model] = (x, stand(made, x, turn, tilt), 0)
    ends = [x for x, _, _ in spots.values()]
    middle, half = (min(ends) + max(ends)) / 2, (max(ends) - min(ends)) / 2 + 2.6
    stage.shoot("row", size, (middle, 8.4, 4.7 * half), (middle, 2.45, 0))
    labels = {}
    for name, spot in spots.items():
        seen = world_to_camera_view(stage.scene, stage.camera, AXES @ Vector(spot))
        labels[name] = [seen.x * size[0], (1 - seen.y) * size[1]]
    with open(os.path.join(folder, "row.json"), "w", encoding="utf-8") as file:
        json.dump(labels, file)


def on_the_car(folder, size=(1300, 800)):
    """The parts on the Kettu, with grey blocks for what is missing: closed, open, and in three more colours."""
    stage, parts = fresh(folder)
    test_car.build(body=False)
    parts.on_car(1.0)
    stage.shoot("car_open", size, (-15.5, 15.5, -28.5), (-1.2, 2.55, -1.2))
    stage.shoot("car_engine", size, (4.6, 8.6, -12.6), (0.75, 2.35, -4.5))
    for number, colour in enumerate((FOX, "#E9E4D4", "#2F5D8C", "#3F6B3A")):
        stage, parts = fresh(folder)
        test_car.build(body=False)
        parts.on_car(0.0, colour)
        stage.shoot(f"car_{number}", size, (-19.5, 8.0, -29.5), (-0.3, 2.2, 0.1), sun=1)


def engine_grows(folder, size=(760, 760)):
    """The engine on its stand: whole, from two sides, and after each part that goes on."""
    stage, parts = fresh(folder)
    engine, slots = parts.wanted["engine"], parts.wanted["slots"]
    with open(os.path.join(UPLOAD, "points.json"), encoding="utf-8") as file:
        spot = json.load(file)["models"][engine["stand"]]["points"]["Engine"]["at"]
    here = Matrix.Translation(Vector(spot) - Vector(engine["in_car"]))
    parts.add(engine["stand"])
    # From below for the parts that are bolted on from below.
    low = {"pistons": (-0.9, 0.75, -5.0), "oilpump": (1.0, 0.75, -5.0), "oilpan": (1.3, 0.75, -5.0)}
    made = []
    for number, name in enumerate(engine["order"]):
        made += parts.add(slots[name]["model"], here @ fitted(slots[name]))
        eye = low.get(name, (3.9, 5.6, -5.1))
        stage.shoot(f"engine_{number}", size, eye, (0, 2.55, 0.05))
        if name == "pistons":
            stage.shoot("engine_top", size, (2.2, 6.2, -2.8), (0, 2.75, 0.0))
    stage.player(-3.6, 1.0, 150)
    stage.shoot("engine_whole", (1500, 1100), (7.4, 5.6, -11.2), (-1.0, 2.1, 0.0))
    stage.shoot("engine_left", (1500, 1100), (-7.6, 5.4, -8.2), (-0.4, 2.0, 0.1))


def in_the_cabin(folder, size=(1300, 900)):
    """The seats, seen through the open door, and from the front without the car around them."""
    stage, parts = fresh(folder)
    test_car.build(body=False)
    parts.on_car(1.0)
    stage.shoot("cabin_door", size, (-9.6, 5.0, 3.6), (-1.3, 2.45, -0.1))
    stage, parts = fresh(folder, ground=False)
    for slot in ("seat_d", "seat_p"):
        parts.add(parts.wanted["slots"][slot]["model"], fitted(parts.wanted["slots"][slot]))
    stage.shoot("cabin_in", size, (-3.6, 5.6, -10.5), (0.0, 2.05, 0.45))


def rude_views(folder, side=560):
    """The front, the side, the back and the top of each part, exactly as a player meets them."""
    stage, parts = fresh(folder, ground=False)
    for model in parts.different():
        made = parts.add(model)
        for name, heading, above in (("front", 0, 0), ("side", 90, 0), ("back", 180, 0), ("above", 0, 88)):
            eye, at = stage.fit(made, heading, above, (side, side), 1.15)
            stage.shoot(f"rude_{model}_{name}", (side, side), eye, at, clear=True)
        for thing in made:
            bpy.data.objects.remove(thing)


def finished(folder, size=(1600, 900)):
    """The whole Kettu with everything on it: from the front, from behind, and with the doors and the bonnet open."""
    for opened, views in ((0.0, (("whole_front", 34, 13, -1), ("whole_rear", 214, 14, 1))), (1.0, (("whole_open", 30, 24, -1),))):
        stage, parts = fresh(folder)
        things = parts.on_car(opened)
        for name, heading, above, sun in views:
            eye, at = stage.fit(things, heading, above, size, 1.10)
            stage.shoot(name, size, eye, at, sun=sun)


def finished_near(folder, size=(1500, 1000)):
    """The open engine bay, the cabin through the open door and from the rear seat, and the car from below."""
    stage, parts = fresh(folder)
    parts.on_car(1.0)
    stage.shoot("bay", size, (-3.2, 11.5, -12.2), (0.0, 1.9, -4.4))
    stage.shoot("bay_right", size, (6.4, 9.0, -10.9), (0.1, 1.9, -4.2), sun=1)
    stage.shoot("cabin_left", size, (-11.0, 6.2, 3.2), (0.0, 2.1, 0.2))
    stage, parts = fresh(folder, ground=False)
    parts.on_car(0.0)
    stage.camera.data.lens *= 0.45
    stage.shoot("cabin_rear_seat", size, (0.35, 4.0, 2.6), (-0.15, 2.5, -1.6))
    stage.shoot("below", size, (-9.0, -10.5, -7.0), (0.0, 0.9, 0.0))


def main():
    folder, *which = sys.argv[sys.argv.index("--") + 1 :]
    kinds = {"parts": single_parts, "row": family_row, "car": on_the_car, "engine": engine_grows,
             "cabin": in_the_cabin, "whole": finished, "near": finished_near, "rude": rude_views}
    for name in which[0].split(",") if which else kinds:
        kinds[name](folder)
    print("DONE")


if __name__ == "__main__":
    main()
