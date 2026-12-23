"""Pictures of the farm (set 6): the buildings from outside and from inside, with the cars and a player.

bash blender.sh -b --factory-startup -P pictures_06_farm.py -- <folder> [view,view] [folder with the farm's files]
"""

import sys

sys.dont_write_bytecode = True

import math
import os

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy
import numpy as np
from mathutils import Matrix, Vector

from check_models import fitted
from pictures import Stage, copy, dress, painted, place, plain, put
from pictures_01_kettu import FOX, GLASS, UPLOAD, Parts
from shared import empty_scene, linear, surface_of

WIDE, PHONE = (1400, 800), (1600, 740)
# The doors of the barn turn around these places. `open` is how far, in degrees. They open away from the player.
BARN_DOORS = (("barn_door_l", (-11.0, 0.2, -19.6), -1), ("barn_door_r", (11.0, 0.2, -19.6), 1))

# View: which building, picture size, eye, target, angle, sun, what is there
VIEWS = {
    "farm": ("farm", PHONE, (-6, 7.5, 128), (-10, 9.5, 0), 48, -1, "snow,player"),
    "barn_front": ("barn", WIDE, (-26, 7.5, -92), (0, 11.5, 0), 38, -1, "player"),
    "barn_open": ("barn", PHONE, (5, 5.2, -44), (0, 7.2, 0), 50, 1, "open,kettu,player"),
    "barn_side": ("barn", WIDE, (-66, 13, -46), (0, 11, 0), 42, 1, ""),
    "barn_snow": ("barn", WIDE, (30, 6.0, -98), (0, 12, 0), 38, -1, "snow,player"),
    "barn_in": ("barn", PHONE, (2, 5.4, -15.5), (-9, 4.6, 6), 70, -1, "open,kettu,lamp"),
    "barn_boxes": ("barn", WIDE, (-12, 5.2, -3), (-25, 1.6, 0.5), 62, 1, "lamp"),
    "barn_bench": ("barn", WIDE, (6, 5.6, 6), (11, 3.8, 19), 62, 1, "lamp"),
    "barn_back": ("barn", PHONE, (-20, 5.4, 16), (8, 5.0, -12), 74, 1, "open,kettu,lamp"),
    "house_front": ("house", WIDE, (24, 7.0, -62), (0, 8.0, 0), 38, 1, "player"),
    "house_back": ("house", WIDE, (-52, 14, 44), (0, 8, 0), 40, -1, ""),
    "house_snow": ("house", WIDE, (-28, 6.0, -62), (0, 8.0, 0), 38, -1, "snow,player"),
    "house_in": ("house", PHONE, (13, 5.4, -12), (-5, 3.6, 7), 72, -1, "lamp"),
    "house_beds": ("house", PHONE, (-13, 5.4, -10), (8, 3.0, 9), 66, 1, "lamp"),
    "gate": ("gate", WIDE, (13, 6.5, -46), (0, 7.6, 0), 42, 1, "free,snow,player"),
    "house_free": ("house", WIDE, (24, 7.0, -62), (0, 8.0, 0), 38, 1, "free,snow"),
    "house_stove": ("house", WIDE, (-10, 5.0, 2), (-12.5, 2.6, 12), 58, 1, "lamp,fire"),
}


# These shine only while the stove burns.
FIRE = ("GlowDoor", "GlowFire")


class Files:
    """The farm's models, opened when they are asked for."""

    def __init__(self, folder):
        # Where the building stands that is being filled, and whether its stove burns.
        self.base, self.burning = Matrix.Identity(4), False
        self.folder, self.sheets, self.things = folder, {}, {}

    def sheet(self, name):
        if name not in self.sheets:
            image = bpy.data.images.load(os.path.join(self.folder, name + ".png"))
            wide, high = image.size
            pixels = np.empty(wide * high * 4, np.float32)
            image.pixels.foreach_get(pixels)
            self.sheets[name] = pixels.reshape(high, wide, 4)[::-1]
            bpy.data.images.remove(image)
        return self.sheets[name]

    def add(self, model, matrix=None, colour="#FFFFFF"):
        if model not in self.things:
            before = set(bpy.data.objects)
            bpy.ops.import_scene.gltf(filepath=os.path.join(self.folder, model + ".glb"))
            self.things[model] = [t for t in bpy.data.objects if t not in before]
            for thing in self.things[model]:
                thing.hide_render = True
        made = []
        for thing in self.things[model]:
            if thing.name.startswith(FIRE) and not self.burning:
                continue
            twin = copy(thing)
            twin.data = thing.data.copy()
            sheet = thing.data.materials[0].name.split(".")[0]
            dress(twin, plain("#9FB6C2", 0.1, 0.35) if thing.name.startswith(GLASS) else shining("#FF7A2A" if thing.name.startswith(FIRE) else "#FFE9C4") if thing.name.startswith("Glow") else painted(sheet, self.sheet(sheet), colour))
            twin.hide_render = False
            put(twin, self.base @ (matrix or Matrix.Identity(4)))
            made.append(twin)
        return made


def shining(code="#FFE9C4"):
    made = plain(code, 0.5)
    surface = surface_of(made)
    surface.inputs["Emission Color"].default_value, surface.inputs["Emission Strength"].default_value = linear(code), 2.5
    return made


def lamp(at, strength, size=0.5):
    light = bpy.data.lights.new("Lamp", "POINT")
    light.energy, light.color, light.shadow_soft_size = strength, (1.0, 0.80, 0.55), size
    thing = bpy.data.objects.new("Lamp", light)
    bpy.context.scene.collection.objects.link(thing)
    put(thing, place(*at))


# Where things stand in a building, as in `FarmLayout`, on the floor or under the ceiling
IN_BARN = (("box_motor", place(-24, 0.2, -8, -90)), ("box_body", place(-24, 0.2, 0, -90)), ("box_seats", place(-24, 0.2, 8, -90)),
           ("workbench", place(10, 0.2, 17.6)), ("work_lamp", place(9, 0.2, -9)), ("barn_lamp", place(-15, 15, 0)), ("barn_lamp", place(15, 15, 0)))


def turned(at, target):
    """Turns a lamp's head so that it shines on a place."""
    way = (Vector(target) - Vector(at)).normalized()
    side = way.cross(Vector((0, 1, 0))).normalized()
    turn = Matrix((side, side.cross(way), -way)).transposed().to_4x4()
    return Matrix.Translation(at) @ turn @ Matrix.Translation((0, -6.3, 0))


def add_barn(files, special):
    files.add("barn")
    for name, where in IN_BARN:
        for thing in files.add(name, where):
            if name == "work_lamp" and "Stand" not in thing.name:
                put(thing, files.base @ turned((9, 6.5, -9), (0, 2.2, 1)))
    for name, at, way in BARN_DOORS:
        files.add(name, place(*at, turn=way * (105 if "open" in special else 0)))
    if "snow" in special:
        files.add("barn_snow")
    if "kettu" in special:
        parts, there = Parts(), files.base @ place(0, 0.2, 1)
        parts.add(parts.wanted["car"]["body"], there, FOX)
        for slot in parts.wanted["slots"].values():
            parts.add(slot["model"], there @ fitted(slot), FOX)


IN_HOUSE = (("stove", place(-15, 0.2, 11)), ("woodbox", place(-8, 0.2, 12)), ("house_lamp", place(0, 10, 0)), ("home", place()),
            *((f"bed", place(x, 0.2, 10)) for x in (2, 7, 12, 17)))
BLANKETS = ("#8E342C", "#34547C", "#566E46", "#B0843E")


def add_house(files, special):
    files.burning = "fire" in special
    files.add("house")
    if "free" in special:
        for x, z, turn in ((-12, -15, 0), (12, -15, 0), (-20, 0, 90), (20, 0, -90), (0, 15, 180)):
            files.add("boards_house", place(x, 5.2, z, turn))
    files.add("house_door", place(-2.2, 0.2, -14.6, turn=-100 if "open" in special else 0))
    if "snow" in special:
        files.add("house_snow")
    beds = 0
    for name, where in IN_HOUSE:
        files.add(name, where, BLANKETS[beds] if name == "bed" else "#FFFFFF")
        beds += name == "bed"
    for k in range(10):
        files.add("log", place(-8, 0.2, 12) @ place(-1.8 + k % 5 * 0.9, 0.7 + k // 5 * 0.5, 0, 90))


def add_gate(files, special):
    files.add("gate")
    files.add("name_koivuranta", place(0, 13, 0))
    if "snow" in special:
        files.add("gate_snow")
    if "free" in special:
        files.add("sign_free_farm", place(-8.5, 0, -9, 14))


def add_farm(files, special):
    """The whole farm, with the van on its way in, as a player sees it from the gate."""
    for build, where in ((add_house, place(-42, 0, 5, -90)), (add_barn, place(0, 0, -58, 180)), (add_gate, place(0, 0, 146))):
        files.base = where
        build(files, special)
    van = Parts()
    for thing in van.add("van_body", place(5, 0, 74), "#7FA3AD") + van.add("van_inside", place(5, 0, 74), "#7FA3AD"):
        thing.hide_render = False
    for slot in van.wanted["van"]["slots"].values():
        van.add(slot["model"], place(5, 0, 74) @ fitted(slot), "#7FA3AD")


def main():
    folder, *rest = sys.argv[sys.argv.index("--") + 1 :]
    upload = rest[1] if len(rest) > 1 else UPLOAD
    for name in rest[0].split(",") if rest and rest[0] != "all" else VIEWS:
        building, size, eye, at, angle, sun, special = VIEWS[name]
        empty_scene()
        stage, files = Stage(folder), Files(upload)
        {"barn": add_barn, "house": add_house, "gate": add_gate, "farm": add_farm}[building](files, special)
        if "lamp" in special and building == "house":
            lamp((0, 7.5, 0), 1500, 0.2)
        elif "lamp" in special:
            for spot in ((-15, 12.6, 0), (15, 12.6, 0)):
                lamp(spot, 2200)
            lamp((8.2, 6.3, -8.2), 1200)
        if "player" in special:
            stage.player(*{"barn": (-6, -25, 20), "house": (5, -20, 20), "gate": (4, -4, 20), "farm": (-9, 104, 170)}[building])
        stage.camera.data.angle = math.radians(angle)
        stage.camera.data.clip_start = 0.05
        stage.shoot(name, size, eye, at, sun=sun)
    print("DONE")


if __name__ == "__main__":
    main()
