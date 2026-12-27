"""Checks the finished files of the tools (set 12): each file by itself, and the wrench on a wheel nut of the Kettu.

bash blender.sh -b --factory-startup -P check_tools.py -- [another folder than ../upload]

The numbers are in `wanted_tools.json`. The nut is that of the wheel (`part_wheel.py`), and how the game holds a tool comes
from `_HandTool.luau`: 8 steps to a turn, and 8 degrees of lean.
"""

import sys

sys.dont_write_bytecode = True

import json
import math
import os

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)

from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree

from check_models import Part, check, read_png
from pictures_12_tools import on_bolt
from shared import MODELS


def nut(about):
    """The six sides of a wheel nut behind its face, with a flat side to the left and to the right."""
    r, deep = about["corners"] / 2, about["deep"]
    ring = [(r * math.sin(math.tau * k / 6), r * math.cos(math.tau * k / 6)) for k in range(6)]
    corners = [(x, y, z) for z in (0.0, deep) for x, y in ring]
    sides = [(k, (k + 1) % 6, (k + 1) % 6 + 6, k + 6) for k in range(6)]
    return BVHTree.FromPolygons(corners, [*sides, tuple(range(6)), tuple(range(11, 5, -1))])


def on_the_nut(part, wanted):
    """The jaws around the nut, with the bolt's face in the zero point."""
    lines, skin = [], part.skin()
    low, high = wanted["gap"]
    for deep in (0.005, 0.040):
        left, right, up, down = (skin.ray_cast(Vector((0, 0, deep)), Vector(way), 2.0)[3] for way in ((-1, 0, 0), (1, 0, 0), (0, 1, 0), (0, -1, 0)))
        gap = (left or 9) + (right or 9)
        lines.append((f"the jaws are around the nut, {deep} behind its face", low <= gap <= high and abs(left - right) <= 0.002, f"{gap:.3f} apart"))
        lines.append(("the head is over the nut, and it is open below", up and wanted["nut"]["corners"] / 2 <= up <= 0.08 and down is None, f"{up:.3f} up"))
    lines.append(("no corner of the nut is in the steel", not skin.overlap(nut(wanted["nut"])), ""))
    head = [p for p in part.points() if p.y < 0.3]
    wide = max(p.x for p in head) - min(p.x for p in head)
    lines.append(("the head is not too wide", wide <= wanted["head_wide"], f"{wide:.2f} of {wanted['head_wide']}"))
    a, b = part.box()
    lines.append(("as long as the blocks were", wanted["long"][0] <= b[1] - a[1] <= wanted["long"][1] and b[1] > 1.0, f"{b[1] - a[1]:.2f}"))
    return lines


def on_the_wheel(part, wanted, folder):
    """On each of the four nuts, in each of the eight steps of a turn: does it go into the rim or the tyre?"""
    about = wanted["in_the_game"]
    with open(os.path.join(folder, "points.json"), encoding="utf-8") as file:
        points = json.load(file)["models"][about["wheel"]]["points"]
    # Without the hub cap and the nuts, which the jaws may cover.
    wheel, hits = Part(os.path.join(folder, about["wheel"] + ".glb")).skin(None, None, [about["off_the_wheel"]]), []
    for bolt, point in points.items():
        if bolt.startswith("Bolt"):
            hits += [f"{bolt}, step {step}" for step in range(about["steps"]) if part.skin(on_bolt(point, Matrix.Identity(4), step)).overlap(wheel)]
    return [("in no step of a turn it goes into the rim or the tyre", not hits, hits[:6] or "4 bolts, 8 steps each")]


def main():
    after = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    folder = os.path.abspath(after[0] if after else os.path.join(MODELS, "upload"))
    with open(os.path.join(HERE, "wanted_tools.json"), encoding="utf-8") as file:
        wanted = json.load(file)
    with open(os.path.join(folder, "tools_points.json"), encoding="utf-8") as file:
        points = json.load(file)["models"]
    lines = [("tools_points.json has every model of the list", set(points) == set(wanted["models"]), ", ".join(points))]
    for sheet, size in wanted["sheets"].items():
        wide, high, _, pixels = read_png(os.path.join(folder, sheet + ".png"))
        lines.append((f"{sheet}.png is {size} x {size}", (wide, high) == (size, size), f"{wide} x {high}"))
        lines.append((f"{sheet}.png is not see-through anywhere", pixels[..., 3].min() > 0.99, ""))
    answers = [("The list and the sheet", lines)]
    for name, one in wanted["models"].items():
        lines, part = check(name, one, folder, wanted["sheets"][one["sheet"]], points[name], {})
        lines.append(("Mount looks out of the bolt at the player", points[name]["points"]["Mount"].get("out") == wanted["looks_out"], ""))
        answers.append((name, lines))
        answers.append((f"{name} on a wheel nut", on_the_nut(part, wanted) + on_the_wheel(part, wanted, folder)))
    failed = 0
    for title, lines in answers:
        print(f"\n{title}")
        for question, good, seen in lines:
            failed += not good
            print(f"  {'yes' if good else 'NO '}  {question}{': ' + str(seen) if seen else ''}")
    print(f"\n{failed} lines say no" if failed else "\nEvery line says yes")
    sys.stdout.flush()
    os._exit(1 if failed else 0)


if __name__ == "__main__":
    main()
