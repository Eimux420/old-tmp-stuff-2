"""The three small pictures that hang in the house, taken of our own finished models: Halvor and his crew of 1979, his Kettu with its
start number, and the village for the calendar.

bash blender.sh -b --factory-startup -P photos_home.py -- [folder] [crew,kettu,village]

They go to ../textures/home, and `part_wall_pictures.py` puts them into their frames and makes them old.
"""

import sys

sys.dont_write_bytecode = True

import math
import os

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy
import numpy as np
from mathutils import Matrix, Vector

from home_paint import CREW
from part_mirja import oval
from pictures import Stage, dress, place, plain, put
from pictures_01_kettu import UPLOAD, Parts
from pictures_06_farm import Files
from shared import MODELS, box, empty_scene, lathe, loft, make_mesh, post, prism
from textures import save_png

HOME = os.path.join(MODELS, "textures", "home")
SIZES = {"crew": (640, 400), "kettu": (560, 348), "village": (420, 300)}
SKIN = "#E3B08C"
# Two stand on each side of the car, and Halvor holds the cup. Where each of them stands: x, z, turn, how tall, the colour of the coat, and
# on which side the friend is. These are the colours of the four beds, because the crew of 1979 slept in this house.
CREW_OF_1979 = ((-6.5, -5.4, -10, 1.00, CREW[1], 1), (-4.35, -5.9, -4, 1.09, CREW[0], -1), (4.3, -5.9, 5, 0.94, CREW[3], 1), (6.4, -5.4, 12, 1.02, CREW[2], -1))


def thing(shapes, code, matrix, rough=0.9):
    return put(dress(make_mesh(f"Piece {len(bpy.data.objects)}", shapes, None, "piece"), plain(code, rough)), matrix)


def person(x, z, turn, tall, coat, friend, halvor=False):
    """Somebody in winter clothes, about 5 studs high. In the picture they are as big as a thumb."""
    at = place(x, 0, z, turn) @ Matrix.Scale(tall, 4)
    ring = lambda y, w, d, k=0.0: oval(y, w, d, k, 8)
    thing([loft("coat", [ring(1.75, 0.80, 0.56), ring(2.5, 0.72, 0.50), ring(3.5, 0.80, 0.48), ring(3.92, 0.42, 0.34)], "s")], coat, at)
    thing([box("leg", (s * 0.38 - 0.27, 0.35, -0.27), (s * 0.38 + 0.27, 1.95, 0.27), "s") for s in (-1, 1)], "#2C2F38", at)
    thing([box("boot", (s * 0.38 - 0.29, 0, -0.50), (s * 0.38 + 0.29, 0.48, 0.30), "s", top=(0.02, 0.10)) for s in (-1, 1)], "#4A3423", at)
    # One arm lies over the neighbour's shoulder. Halvor holds the cup up with his other one.
    arms = [post("arm", (0.62 * friend, 3.50, 0), (friend, 0.02, 0.25), 0.25, 1.35, 6, "s", 0.19)]
    from_ = Vector((-0.62 * friend, 3.55, 0))
    hand = from_ + Vector((-0.30 * friend, 1.0, -0.35)).normalized() * 1.45 if halvor else Vector((-0.98 * friend, 2.0, -0.1))
    arms.append(post("arm", from_, hand - from_, 0.25, (hand - from_).length, 6, "s", 0.19))
    thing(arms, coat, at)
    thing([box("mitten", tuple(hand - Vector((0.2, 0.2, 0.2))), tuple(hand + Vector((0.2, 0.2, 0.2))), "s")], "#E8DFC8", at)
    thing([loft("scarf", [ring(3.80, 0.52, 0.46), ring(4.08, 0.46, 0.42)], "s"), box("end", (0.10, 3.05, -0.60), (0.40, 3.95, -0.46), "s")],
          "#EFE6D0" if halvor else "#8E342C", at)
    thing([loft("head", [ring(3.98, 0.30, 0.30), ring(4.20, 0.42, 0.42), ring(4.62, 0.44, 0.44), ring(4.90, 0.30, 0.30)], "s")], SKIN, at)
    thing([box("eye", (s * 0.15 - 0.04, 4.45, -0.46), (s * 0.15 + 0.04, 4.54, -0.40), "s") for s in (-1, 1)], "#1E1A18", at)
    thing([box("smile", (-0.13, 4.15, -0.46), (0.13, 4.22, -0.39), "s", bottom=(0.06, 0))], "#F7F1E6", at)
    if halvor:
        thing([box("moustache", (-0.21, 4.22, -0.50), (0.21, 4.33, -0.40), "s", bottom=(0.0, 0.0))], "#6B4A2C", at)
    thing([loft("hat", [ring(4.60, 0.50, 0.50), ring(4.82, 0.50, 0.50), ring(5.10, 0.30, 0.30)], "s")], "#D9641E" if halvor else coat, at)
    thing([loft("edge", [ring(4.58, 0.53, 0.53), ring(4.74, 0.53, 0.53)], "s"),
           lathe("ball", ((0, 0.06), (0.14, 0.17), (0.28, 0.06)), 6, (("side", "strip", "s"),) * 2, at=(0, 5.05, 0), axis=(0, 1, 0))], "#EFE6D0", at)
    if halvor:
        cup = at @ Matrix.Translation(hand + Vector((0, 0.20, 0)))
        thing([lathe("cup", ((0, 0.24), (0.10, 0.22), (0.18, 0.06), (0.36, 0.06), (0.52, 0.26), (1.05, 0.40)), 10, (("side", "strip", "s"),) * 5,
                     axis=(0, 1, 0)),
               *(prism("ear", [(s * 0.32, 0.92, -0.03), (s * 0.60, 0.86, -0.03), (s * 0.54, 0.56, -0.03), (s * 0.26, 0.58, -0.03)], (0, 0, 0.06),
                       "s") for s in (-1, 1))], "#E8B838", cup, 0.3)


def number_on():
    """The start number: a white disc with a 7 on both doors."""
    # How far out the door is at the disc, seen from the side
    bpy.context.view_layer.update()
    depths = bpy.context.evaluated_depsgraph_get()
    for s in (-1, 1):
        hit, spot, *_ = bpy.context.scene.ray_cast(depths, Vector((s * 20, -0.55, 1.75)), Vector((-s, 0, 0)))
        x = spot.x + s * 0.05 if hit else s * 3.0
        thing([post("disc", (x, 1.75, 0.55), (s, 0, 0), 0.72, 0.03, 20, "s")], "#F4F1E8", place())
        seven = [(0.05 * s + x, 1.75 + b, 0.55 - s * c) for c, b in ((-0.30, 0.42), (0.32, 0.42), (0.32, 0.27), (0.02, -0.44), (-0.17, -0.44),
                                                                     (0.12, 0.25), (-0.30, 0.25))]
        thing([prism("seven", seven, (0.02 * s, 0, 0), "s")], "#1C1C1E", place())


def wood_edge(files, places):
    """The edge of the forest behind the ice"""
    for k, (x, z, high) in enumerate(places):
        name = ("spruce_a", "spruce_b", "spruce_c")[k % 3]
        at = place(x, 0, z, 47 * k) @ Matrix.Scale(high, 4)
        for model in (name, name + "_snow"):
            files.add(model, at)


def crew(stage, files):
    parts = Parts()
    parts.on_car()
    number_on()
    for k, one in enumerate(CREW_OF_1979):
        person(*one, halvor=k == 1)
    wood_edge(files, [(x, 60 + 9 * math.sin(x), 1.0 + 0.25 * math.sin(3 * x)) for x in range(-66, 67, 11)])
    stage.camera.data.angle = math.radians(36)
    stage.shoot("crew", SIZES["crew"], (2.4, 4.9, -31), (0.0, 3.15, -4), sun=1)


def kettu(stage, files):
    parts = Parts()
    parts.on_car()
    number_on()
    # Snow flies from its wheels.
    luck = np.random.default_rng(1979)
    flakes = []
    for _ in range(420):
        far = luck.random() ** 1.4
        x, y, z = luck.choice((-2.7, 2.7)) + luck.normal(0, 0.5 + far * 1.4), 0.15 + luck.random() * (0.6 + 2.4 * far), 5.0 + far * 9
        r = 0.03 + 0.09 * luck.random() * (1 + far)
        flakes.append(box("flake", (x - r, y - r, z - r), (x + r, y + r, z + r), "s"))
    thing(flakes, "#F3F7FA", place())
    wood_edge(files, [(-55 - 6 * math.sin(k), -40 + 11 * k, 1.0 + 0.2 * math.sin(3 * k)) for k in range(12)] + [(-75 + 11 * k, 70, 1.1) for k in range(12)])
    stage.camera.data.angle = math.radians(38)
    stage.shoot("kettu", SIZES["kettu"], (17, 4.6, -17), (0.2, 1.75, -1.1), sun=1)


def village():
    """A piece of the finished picture of the village's street."""
    source = os.path.join(MODELS, "pictures", "Set 10, the street by day.jpg")
    image = bpy.data.images.load(source)
    wide, high = image.size
    data = np.empty(wide * high * image.channels, np.float32)
    image.pixels.foreach_get(data)
    whole = data.reshape(high, wide, image.channels)[::-1, :, :3]
    # The church, the red house and the van: this part of the picture, made smaller
    x, y, part = 690, 0, 910
    size = SIZES["village"]
    k = part / size[0]
    rows, columns = (y + (np.arange(size[1] * 2) + 0.5) * k / 2).astype(int), (x + (np.arange(size[0] * 2) + 0.5) * k / 2).astype(int)
    fine = whole[np.minimum(rows, high - 1)][:, np.minimum(columns, wide - 1)]
    return fine.reshape(size[1], 2, size[0], 2, 3).mean((1, 3))


def main():
    after = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    folder = next((a for a in after if os.sep in a or "/" in a), HOME)
    what = next((a.split(",") for a in after if not (os.sep in a or "/" in a)), list(SIZES))
    for name in what:
        if name == "village":
            save_png(os.path.join(folder, "village.png"), village())
            continue
        empty_scene()
        stage, files = Stage(folder), Files(UPLOAD)
        {"crew": crew, "kettu": kettu}[name](stage, files)
    print("DONE")


if __name__ == "__main__":
    main()
