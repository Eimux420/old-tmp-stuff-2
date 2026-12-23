"""Quick pictures of Mirja while you work on her: from the front, from the side, from behind, and her face.

bash blender.sh -b --factory-startup -P look_mirja.py -- <folder> [folder with her files]
"""

import sys

sys.dont_write_bytecode = True

import math
import os

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy
import numpy as np

from pictures import Stage
from pictures_01_kettu import UPLOAD
from pictures_06_farm import Files
from shared import empty_scene

folder, *rest = sys.argv[sys.argv.index("--") + 1 :]
empty_scene()
stage, files = Stage(folder), Files(rest[0] if rest else UPLOAD)
files.add("mirja")
stage.camera.data.angle = math.radians(26)
tiles, size = [], (520, 760)
for k, (eye, at) in enumerate((((-4, 3.6, -12.5), (0, 2.7, 0)), ((12.5, 3.6, -3), (0, 2.7, 0)), ((5, 4, 12), (0, 2.7, 0)), ((-0.9, 4.75, -3.3), (0, 4.62, 0)), ((1.9, 4.7, -2.6), (0, 4.62, 0)))):
    stage.shoot(f"m{k}", size, eye, at)
    image = bpy.data.images.load(os.path.join(stage.folder, f"m{k}.png"))
    tile = np.empty(size[0] * size[1] * 4, np.float32)
    image.pixels.foreach_get(tile)
    tiles.append(tile.reshape(size[1], size[0], 4))
row = np.hstack(tiles)
image = bpy.data.images.new("row", row.shape[1], row.shape[0])
image.pixels.foreach_set(row.ravel())
image.file_format, image.filepath_raw = "JPEG", os.path.join(stage.folder, "mirja.jpg")
image.save()
print("DONE")
