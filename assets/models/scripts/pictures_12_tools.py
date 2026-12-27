"""Pictures of the tools (set 12), made from the finished files: close up, and on a wheel nut of the Kettu the way the game
holds them.

bash blender.sh -b --factory-startup -P pictures_12_tools.py -- <folder> [view,view]

`sheet_tools.py` puts them together for the developer.
"""

import sys

sys.dont_write_bytecode = True

import json
import math
import os

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy
import numpy as np
from mathutils import Matrix, Vector

from check_models import fitted
from pictures import Stage, dress, painted, plain, put
from pictures_01_kettu import UPLOAD, Parts
from shared import box, empty_scene, make_mesh

# How the game places a tool on a bolt (`_HandTool.luau`): a turn has 8 steps, and a wrench leans away from the part.
STEPS, LEAN = 8, math.radians(-8)
# The five blocks that the game shows until the model is there: their size, their middle and their colour.
BLOCKS = (((0.10, 0.34, 0.10), (0.13, 0.02, -0.06), "#BCC0C8"), ((0.09, 0.26, 0.10), (-0.12, 0.06, -0.06), "#BCC0C8"),
          ((0.35, 0.16, 0.10), (0, 0.24, -0.06), "#BCC0C8"), ((0.14, 0.40, 0.06), (0, 0.48, -0.06), "#BCC0C8"),
          ((0.18, 0.48, 0.10), (0, 0.86, -0.06), "#B02A24"))
# Close up: where the camera stands (heading and how far above, in degrees), and how near it comes. Heading 0 is the
# player's side.
CLOSE = {"close_front": (0, 0, 1.0), "close_side": (38, 16, 1.0), "close_back": (150, 12, 1.0), "close_head": (24, 10, 2.5)}
# On the wheel: which bolt, how many steps it is turned, how far the camera stands aside and above, in degrees, and how
# far away it is. "blocks" shows the five blocks instead.
WHEEL = {"wheel": (1, 1, 16, 12, 5.0, ""), "wheel_blocks": (1, 1, 16, 12, 5.0, "blocks"), "wheel_near": (1, 0, 30, 24, 1.9, ""),
         "wheel_side": (1, 0, 74, 8, 2.4, ""), "wheel_turned": (2, 5, 16, 12, 5.0, "")}


def on_bolt(point, matrix, steps):
    """The place of a tool on a bolt, like `CFrame.lookAlong(at, out, up)` with the turn and the lean behind it."""
    out, up = (matrix.to_3x3() @ Vector(point["out"])).normalized(), Vector((0, 1, 0))
    right = out.cross(up).normalized()
    axes = Matrix((right, right.cross(out), -out)).transposed().to_4x4()
    return Matrix.Translation(matrix @ Vector(point["at"])) @ axes @ Matrix.Rotation(math.tau * steps / STEPS, 4, "Z") @ Matrix.Rotation(LEAN, 4, "X")


def tool(name, sheet="tools"):
    """The finished file, with its sheet on it."""
    image = bpy.data.images.load(os.path.join(UPLOAD, sheet + ".png"))
    pixels = np.ones(image.size[0] * image.size[1] * 4, np.float32)
    image.pixels.foreach_get(pixels)
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=os.path.join(UPLOAD, name + ".glb"))
    look = painted(sheet, pixels.reshape(image.size[1], image.size[0], 4)[::-1], "#FFFFFF")
    return [dress(thing, look) for thing in bpy.data.objects if thing not in before]


def blocks():
    made = []
    for number, (size, at, code) in enumerate(BLOCKS):
        low, high = ([a + s * d / 2 for a, d in zip(at, size)] for s in (-1, 1))
        made.append(dress(make_mesh(f"Block {number}", [box("b", low, high, "b")], None, "block"), plain(code, 0.5)))
    return made


def main():
    folder, *rest = sys.argv[sys.argv.index("--") + 1 :]
    names = rest[0].split(",") if rest else [*CLOSE, *WHEEL]
    for name in names:
        empty_scene()
        if name in CLOSE:
            heading, above, near = CLOSE[name]
            stage, size = Stage(folder, ground=False), (640, 1000) if near == 1 else (1000, 1000)
            things = tool("wrench")
            eye, at = stage.fit(things, heading, above, size, 1.10)
            if near > 1:
                # Only the head: the same way to look, nearer to the bolt.
                at, eye = Vector((0, 0.10, 0)), Vector((0, 0.10, 0)) + (eye - at) / near
            stage.shoot(name, size, eye, at)
            continue
        number, steps, aside, above, far, special = WHEEL[name]
        stage, parts = Stage(folder), Parts()
        wanted = parts.wanted
        with open(os.path.join(UPLOAD, "points.json"), encoding="utf-8") as file:
            point = json.load(file)["models"]["wheel_steel"]["points"][f"Bolt{number}"]
        parts.add(wanted["car"]["body"])
        for slot in ("corner_fr", "wheel_fr", "bumper_f"):
            parts.add(wanted["slots"][slot]["model"], fitted(wanted["slots"][slot]))
        parts.add("block_wood", fitted(wanted["stands"]["stand_fr"]))
        wheel = fitted(wanted["slots"]["wheel_fr"])
        for thing in blocks() if special == "blocks" else tool("wrench"):
            put(thing, on_bolt(point, wheel, steps))
        a, b = math.radians(aside), math.radians(above)
        middle = wheel @ Vector(point["at"]) if far < 3 else wheel @ Vector((0.2, 0.12, -0.12))
        way = Vector((math.cos(a) * math.cos(b), math.sin(b), -math.sin(a) * math.cos(b)))
        stage.camera.data.angle = math.radians(46 if far < 3 else 40)
        stage.camera.data.clip_start = 0.02
        stage.shoot(name, (1300, 860), middle + way * far, middle)
    print("DONE")


if __name__ == "__main__":
    main()
