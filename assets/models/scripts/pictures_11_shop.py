"""Pictures of Mirja's shop (set 11), from the street and from inside.

bash blender.sh -b --factory-startup -P pictures_11_shop.py -- <folder> [view,view] [folder with the shop's files]
"""

import sys

sys.dont_write_bytecode = True

import math
import os

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from mathutils import Matrix, Vector

from check_models import fitted
from part_mirja import JOINTS
from pictures import Stage, place, put
from pictures_01_kettu import UPLOAD, Parts
from pictures_06_farm import Files, lamp
from set_11_shop import PLACES
from shared import empty_scene, linear

WIDE, PHONE = (1400, 800), (1600, 740)
VAN = "#7FA3AD"
FOOD = ("rye_bread", "meat_pie", "cinnamon_bun", "coffee_cup", "coffee_pack", "thermos")
# View: picture size, eye, target, angle, sun, what is there
VIEWS = {
    "street": (PHONE, (12, 6.8, -92), (-8, 8.6, 0), 50, 1, "snow,van,player"),
    "dusk": (PHONE, (12, 6.8, -92), (-8, 8.6, 0), 50, 1, "snow,van,player,lamp,dusk"),
    "summer": (WIDE, (-44, 9.0, -66), (0, 11, 0), 46, -1, "player"),
    "sign": (WIDE, (6, 6.0, -44), (0, 9.2, -20), 40, 1, "snow,player"),
    "counter": (PHONE, (4.5, 6.2, -8.5), (3.6, 5.2, 8), 62, 1, "lamp,food"),
    "mirja": (WIDE, (6.6, 6.0, -0.5), (8.6, 4.5, 8.6), 44, -1, "lamp,food"),
    "room": (PHONE, (-24, 8.5, -16), (4, 4.0, 6), 74, 1, "lamp"),
    "corner": (PHONE, (24, 8.5, 15), (-8, 3.4, -6), 74, 1, "lamp"),
    "food": (WIDE, (0, 3.2, -9.0), (0, 0.6, 0), 50, 1, "foods"),
    "back": (WIDE, (52, 16, 58), (0, 11, 0), 44, 1, "snow"),
}


def van(at):
    parts = Parts()
    for thing in parts.add("van_body", at, VAN) + parts.add("van_inside", at, VAN):
        thing.hide_render = False
    for slot in parts.wanted["van"]["slots"].values():
        parts.add(slot["model"], at @ fitted(slot), VAN)


def pose(things, matrix, turns):
    """Bends Mirja. `turns` has for a mesh how far it turns around x, y and z in its joint, in degrees. What hangs on it goes along."""
    done = {None: matrix}
    for name in sorted(JOINTS, key=depth):
        parent, _, at = JOINTS[name]
        x, y, z = (math.radians(a) for a in turns.get(name, (0, 0, 0)))
        turn = Matrix.Rotation(z, 4, "Z") @ Matrix.Rotation(y, 4, "Y") @ Matrix.Rotation(x, 4, "X")
        done[name] = done[parent] @ Matrix.Translation(at) @ turn @ Matrix.Translation(-Vector(at))
    for thing in things:
        put(thing, done[thing.name.split(" ")[0].split(".")[0]])


def depth(name):
    parent = JOINTS[name][0]
    return 1 + depth(parent) if parent else 0


# Her left hand lies on the desk, and she waves with her right.
WAVE = {"UpperTorso": (4, 0, 0), "Head": (-4, 6, 4), "LeftUpperArm": (28, 0, -6), "LeftLowerArm": (48, 0, 0), "LeftHand": (-8, 0, 0),
        "RightUpperArm": (22, 0, 38), "RightLowerArm": (0, 0, 98), "RightHand": (0, 70, 8)}


def samples():
    """What the game puts on the counter: a sample of each part."""
    parts = Parts()
    for model, x, up in (("battery_std", 5, 0.0), ("oilpump", 0, 0.0), ("headgasket", -5, 0.0)):
        for thing in parts.add(model, place(x, 4.6 + up, 6.85)):
            thing.hide_render = False


def main():
    folder, *rest = sys.argv[sys.argv.index("--") + 1 :]
    upload = rest[1] if len(rest) > 1 else UPLOAD
    for name in rest[0].split(",") if rest and rest[0] != "all" else VIEWS:
        size, eye, at, angle, sun, special = VIEWS[name]
        special = special.split(",")
        empty_scene()
        stage, files = Stage(folder), Files(upload)
        if special == ["foods"]:
            for k, model in enumerate(FOOD):
                files.add(model, place(3.3 - 1.35 * k, 0, 0.25 * (k % 2), 20))
            stage.camera.data.angle = math.radians(angle)
            stage.shoot(name, size, eye, at, sun=sun)
            continue
        files.add("shop")
        for model, spots in PLACES.items():
            for x, y, z, turn in spots if os.path.exists(os.path.join(upload, model + ".glb")) else ():
                there = place(x, y, z, turn + (75 if model == "shop_door" and "open" in special else 0))
                things = files.add(model, there)
                if model == "mirja":
                    pose(things, there, WAVE)
        if "snow" in special:
            files.add("shop_snow")
        if "van" in special:
            van(place(-19, 0, -36, 78))
        if "player" in special:
            stage.player(5.5, -25, 20)
        if "lamp" in special:
            for x in (-15, 15):
                lamp((x, 12.0, 0), 14000 if "dusk" in special else 3400, 0.4)
            samples()
        if "food" in special:
            # As the game puts it on the board above the samples, `FoodSamples.luau`
            for k, model in enumerate(FOOD[:4]):
                files.add(model, place(5.55 - 3.7 * k, 6.2, 6.85))
        stage.camera.data.angle = math.radians(angle)
        stage.camera.data.clip_start = 0.05
        if "dusk" in special:
            stage.sun.data.energy, stage.sun.data.color = 0.25, (0.55, 0.68, 1.0)
            for node in stage.scene.world.node_tree.nodes:
                if node.type == "BACKGROUND" and node.inputs["Color"].links:
                    node.inputs["Strength"].default_value = 0.10
                elif node.type == "BACKGROUND":
                    node.inputs["Color"].default_value = linear("#3A4A66")
        stage.shoot(name, size, eye, at, sun=sun)
    print("DONE")


if __name__ == "__main__":
    main()
