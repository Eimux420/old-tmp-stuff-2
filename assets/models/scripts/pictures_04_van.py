"""Pictures of the Valko van, made from the finished files, not from the scripts.

bash blender.sh -b --factory-startup -P pictures_04_van.py -- <folder> [names of views] [grey]

`sheet_van.py` puts them together for the developer.
"""

import sys

sys.dont_write_bytecode = True

import json
import math
import os

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy
from mathutils import Matrix, Vector

from check_models import fitted
from pictures import Stage, dress, plain, put
from pictures_01_kettu import UPLOAD, Parts
from shared import box, empty_scene, make_mesh

BLUE, GREY = "#7FA3AD", "#A9ADB2"
WIDE, PHONE = (1300, 800), (1600, 740)
# How the game's camera sees (DrivingCamera.luau): this many degrees from the top of the screen to its bottom.
SEAT, CHASE = 75, 70
EYE = (-1.85, 5.1, -2.5)
# Each view: its size, the eye, what it looks at, how wide it sees in degrees, the sun's side, and what is special.
VIEWS = {
    "front": (WIDE, (-19.5, 7.5, -29.0), (0.6, 2.9, -0.6), 29, 1, "player"),
    "side": (WIDE, (-46.0, 5.4, 0.2), (0, 3.1, 0.2), 25, 1, ""),
    "back": (WIDE, (-19.0, 9.0, 31.0), (0.2, 3.0, 0.4), 25, -1, ""),
    "nose": (WIDE, (0, 3.4, -36.0), (0, 3.2, 0), 25, 1, ""),
    "tail": (WIDE, (0, 3.8, 36.0), (0, 3.2, 0), 25, 1, ""),
    "open": (WIDE, (-15.5, 9.5, 23.0), (0.0, 2.9, 0.8), 32, -1, "open"),
    "chase": (PHONE, (0, 11.5, 25), (0, 5, 0), CHASE, 1, "road"),
    "seat": (PHONE, EYE, (-1.85, 5.1, -10), SEAT, 1, "road"),
    "down": (WIDE, EYE, (-1.55, 3.75, -4.4), 62, 1, "road"),
    "dash": (WIDE, (0.6, 5.7, -0.75), (-0.75, 3.55, -4.6), 68, 1, "road"),
    "friend": (PHONE, (1.9, 5.1, -2.5), (0.2, 4.4, -6.0), SEAT, -1, "road"),
    "bay": (WIDE, (-1.2, 5.9, -0.7), (0.35, 2.5, 6.0), 74, 1, ""),
    "box": (WIDE, (-1.6, 5.7, 6.9), (0.45, 3.0, -1.0), 74, 1, "road"),
    "door": (WIDE, (-9.6, 6.0, 1.6), (-0.9, 3.3, -2.7), 40, 1, "open"),
    "under": (WIDE, (-14.0, -13.0, -14.0), (0, 1.0, 0), 25, 1, "clear"),
    "lamp": (WIDE, (7.4, 3.4, -13.4), (1.2, 2.3, -7.6), 32, -1, ""),
    "wheel": (WIDE, (-9.6, 2.9, -8.2), (-2.6, 1.9, -4.0), 34, 1, ""),
}
OPENED = {"DoorL": ("door_l", -62), "DoorR": ("door_r", 62), "BackDoorL": ("back_door_l", -100), "BackDoorR": ("back_door_r", 100)}


def add_van(parts, colour, opened=False):
    """The van with its inside and its four wheels. `opened` opens all four doors."""
    van = parts.wanted["van"]
    with open(os.path.join(UPLOAD, "points.json"), encoding="utf-8") as file:
        points = json.load(file)["models"][van["body"]]["points"]
    for thing in parts.add(van["body"], None, colour):
        name = thing.name.split(" ")[0].replace("GlassBack", "BackDoor").replace("GlassDoor", "Door")
        if opened and name in OPENED:
            point, turn = OPENED[name]
            at = Vector(points[point]["at"])
            put(thing, Matrix.Translation(at) @ Matrix.Rotation(math.radians(turn), 4, "Y") @ Matrix.Translation(-at))
    parts.add(van["inside"])
    for slot in van["slots"].values():
        parts.add(slot["model"], fitted(slot))


def road():
    """A road between two banks of snow, so that the driver has something to look at."""
    shapes = {"Road": ([box("r", (-12, 0.0, -400), (12, 0.02, 60), "r")], "#8D97A1"),
              "Banks": ([box("b", (s * 22 - 10, 0, -400), (s * 22 + 10, 2.6, 60), "b", top=(4.0, 0)) for s in (-1, 1)], "#EDF2F6")}
    for name, (shape, code) in shapes.items():
        dress(make_mesh(name, shape, None, "road"), plain(code, 0.95))


def main():
    folder, *rest = sys.argv[sys.argv.index("--") + 1 :]
    colour = GREY if "grey" in rest else BLUE
    rest = [one for one in rest if one != "grey"]
    for name in rest[0].split(",") if rest else VIEWS:
        size, eye, at, angle, sun, special = VIEWS[name]
        empty_scene()
        stage, parts = Stage(folder), Parts()
        add_van(parts, colour, special == "open")
        if special == "road":
            road()
        if special == "player":
            stage.player(6.2, -9.0, 160)
        # Blender counts an angle over the wider side, and the game over the height.
        high = math.radians(angle)
        stage.camera.data.angle = high if angle < SEAT and size == WIDE else 2 * math.atan(math.tan(high / 2) * size[0] / size[1])
        stage.camera.data.clip_start = 0.02
        stage.shoot(name, size, eye, at, clear=special == "clear", sun=sun)
    print("DONE")


if __name__ == "__main__":
    main()
