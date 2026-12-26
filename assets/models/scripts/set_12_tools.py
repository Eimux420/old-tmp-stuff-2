"""The tools that the game holds on a bolt (set 12). So far it is one: the adjustable wrench.

bash blender.sh -b --factory-startup -P set_12_tools.py -- [another folder than ../upload] [grey]

The tools have a small sheet of their own, `tools.png`, so that a new one never touches the sheets that are in Roblox.
`tools_points.json` has the middle and the size of every mesh, and the point `Mount`: the middle of the bolt's face, looking
out of the bolt at the player. `grey` leaves out the paint.
"""

import sys

sys.dont_write_bytecode = True

import json
import os
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from set_06_farm import paint_things
from shared import MODELS

THINGS = {"tools": 256}
# Part: its script, its sheet, and its room there as x, y, width and height in pixels
PARTS = {"wrench": ("part_wrench", "tools", (0, 0, 256, 256))}


def main():
    start = time.time()
    after = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    folder = next((a for a in after if a != "grey"), os.path.join(MODELS, "upload"))
    os.makedirs(folder, exist_ok=True)
    models = paint_things(PARTS, THINGS, folder, "grey" in after)
    # Every part has one model of its own name here, so its sheet is known.
    models = {name: {"sheet": PARTS[name][1], **about} for name, about in models.items()}
    with open(os.path.join(folder, "tools_points.json"), "w", encoding="utf-8", newline="\n") as file:
        json.dump({"models": models}, file, indent=1)
        file.write("\n")
    print(f"DONE in {time.time() - start:.1f} s")


if __name__ == "__main__":
    main()
