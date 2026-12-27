"""Pictures of the furniture (set 13): each piece alone on the snowy stage, and all of it in the rooms of the house.

bash blender.sh -b --factory-startup -P pictures_13_home.py -- <folder> [view,view or all or one=model,model] [folder with the set's files]

`one=` takes only some pieces, each from two sides. The house, the stove, the beds and the jackets come from ../upload.
"""

import sys

sys.dont_write_bytecode = True

import math
import os

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bmesh
import bpy
from mathutils import Matrix, Vector

from pictures import Stage, dress, painted, place, plain, put
from pictures_01_kettu import UPLOAD
from pictures_06_farm import BLANKETS, Files, lamp
from set_13_home import PLACES
from shared import AXES, box, empty_scene, make_mesh

FLOOR, CEILING = 0.2, 10
# From where each piece is looked at: heading and how far from above, twice
SIDES = {"wall": ((-24, 8), (28, 14)), "floor": ((-32, 18), (34, 30))}
SQUARE, PHONE, ABOVE = (760, 620), (1600, 740), (1600, 1130)
# What hangs on a wall reaches from its zero point to minus z.
HUNG = ("kitchen_shelf", "house_phone", "photo_crew", "photo_kettu", "ice_cup_pennant", "calendar_1995")

# The inner walls, the beds, the lamps and what else stands there, typed in from `FarmLayout.luau` of the branch house-things
DOORWAYS, HALF, DOORWAY_TOP = (-6.4, 5.7), 2.2, 7.6
BEDS = (-6.4, 0, 5.7, 11.4)
LAMPS = ((-6.5, 0, 1500), (12.8, -8.9, 420), (12.8, 5.5, 620))
THERE = (("stove", place(-15, FLOOR, 11)), ("woodbox", place(-8, FLOOR, 12)), ("home", place()), ("jackets", place(-6, FLOOR, -12.95, 180)),
         ("shop_mat", place(0, FLOOR, -11.9)),
         ("coffee_cup", place(-11.5, FLOOR + 2.6, -8.7)), ("thermos", place(-12.4, FLOOR + 2.6, -8.9)))
# Halvor's papers: where, how wide and high, his words in lines, and how high a line is
PAPERS = ((place(6.05, FLOOR + 5.7, 1.45, 90), 2.8, 2.6, "Four beds. In 1979\nmy whole race crew\nslept here. The Kettu\nneeds a crew again.\nHalvor", 0.36),
          (place(19.2, FLOOR + 4.7, -6.4, 90), 2.2, 1.4, "The quiet room\nis yours.\nHalvor", 0.33))
# The two strips of `farm_house` around the rooms: from which height, the first row and how many rows. Each is 5 studs high and 20 long.
STRIPS = ((FLOOR, 204, 192), (FLOOR + 5, 404, 182))

# View: eye, target, angle, sun, and "above" without the roof or "night" with the stove burning
VIEWS = {
    "kitchen": ((4.6, 6.3, 5.2), (-15.5, 2.6, -5.0), 66, 1, ""),
    "living": ((-15.5, 6.2, -5.4), (4.2, 2.9, 5.6), 68, -1, ""),
    "table": ((-5.0, 6.4, -3.0), (-15.0, 2.5, -10.4), 62, 1, ""),
    "sofa": ((-6.4, 5.6, -3.4), (6.0, 4.1, 0.7), 60, 1, ""),
    "door": ((-4.4, 5.8, 2.4), (-0.9, 4.0, -14.2), 68, 1, ""),
    "owner": ((6.9, 6.5, -4.4), (16.0, 3.0, -10.6), 84, 1, ""),
    "friends": ((7.2, 6.5, 13.6), (15.2, 2.2, 1.6), 80, -1, ""),
    "wall": ((17.6, 5.8, 7.4), (6.4, 4.0, 5.4), 82, 1, ""),
    "above": ((0.0, 52.0, -27.0), (0.0, 0.0, -0.4), 45, 1, "above"),
    "evening": ((4.6, 6.0, -3.4), (-9.0, 3.0, 11.0), 70, 1, "night"),
    "evening_sofa": ((-13.2, 5.8, -5.0), (4.4, 3.1, 4.2), 66, -1, "night"),
}


def wallpaper(files, walls):
    """Sides of walls: for each its lower left and its upper right corner, as one sees them who looks at it."""
    bm = bmesh.new()
    layer = bm.loops.layers.uv.new("UVMap")
    for left, right in walls:
        a, b = Vector(left), Vector(right)
        across = 0 if abs(b.x - a.x) > abs(b.z - a.z) else 2
        way = 1 if b[across] > a[across] else -1
        for bottom, row, rows in STRIPS:
            low, high = max(a.y, bottom), min(b.y, bottom + 5)
            if low < high:
                corners = [Vector((one.x, y, one.z)) for one, y in ((a, low), (b, low), (b, high), (a, high))]
                face = bm.faces.new([bm.verts.new(AXES @ p) for p in corners])
                for loop, p in zip(face.loops, corners):
                    loop[layer].uv = (way * p[across] / 20, 1 - (row + rows * (bottom + 5 - p.y) / 5) / 1024)
    data = bpy.data.meshes.new("Wallpaper")
    bm.to_mesh(data)
    bm.free()
    thing = bpy.data.objects.new("Wallpaper", data)
    bpy.context.scene.collection.objects.link(thing)
    return dress(thing, painted("farm_house", files.sheet("farm_house"), "#FFFFFF"))


def add_walls(files, top):
    """The walls between the rooms with their two doorways, as `buildRooms.luau` makes them. `top` is where they are cut off."""
    ends = sorted([-14.2, 14.2, *(z + s * HALF for z in DOORWAYS for s in (-1, 1))])
    pieces = [(a, b, FLOOR if k % 2 == 0 else DOORWAY_TOP) for k, (a, b) in enumerate(zip(ends, ends[1:]))]
    sides = [side for a, b, low in pieces for side in (((6.05, low, a), (6.05, CEILING, b)), ((6.45, low, b), (6.45, CEILING, a)))]
    sides += [((19.2, FLOOR, -3.6), (6.45, CEILING, -3.6)), ((6.45, FLOOR, -3.2), (19.2, CEILING, -3.2))]
    wallpaper(files, [(a, (b[0], min(b[1], top), b[2])) for a, b in sides if a[1] < top])
    boards = [box("board", (6.05, top - 0.03, -14.2), (6.45, top, 14.2), "board"),
              box("board", (6.45, top - 0.03, -3.6), (19.2, top, -3.2), "board")] if top == CEILING else [
        *(box("board", (6.05, top - 0.03, a), (6.45, top, b), "board") for a, b, low in pieces if low < top),
        box("board", (6.45, top - 0.03, -3.6), (19.2, top, -3.2), "board")]
    for z in DOORWAYS:
        boards += [box("board", (5.95, FLOOR, z + s * (HALF + 0.2) - 0.2), (6.55, DOORWAY_TOP + 0.4, z + s * (HALF + 0.2) + 0.2), "board") for s in (-1, 1)]
        boards.append(box("board", (5.95, DOORWAY_TOP, z - HALF), (6.55, DOORWAY_TOP + 0.4, z + HALF), "board"))
    dress(make_mesh("Boards", boards, None, "board"), plain("#EEECE4", 0.8))


def add_papers():
    """The game writes on them by itself (`buildPapers.luau`). Here a hand of Windows stands in for the one of Roblox."""
    path = "C:/Windows/Fonts/Inkfree.ttf"
    for number, (where, wide, high, text, size) in enumerate(PAPERS):
        put(dress(make_mesh(f"Paper {number}", [box("paper", (-wide / 2, -high / 2, -0.1), (wide / 2, high / 2, 0), "paper")], None, "paper"),
                  plain("#F0E8D0", 0.9)), where)
        words = bpy.data.curves.new(f"Words {number}", "FONT")
        words.body, words.size, words.align_x, words.align_y = text, size, "CENTER", "CENTER"
        if os.path.exists(path):
            words.font = bpy.data.fonts.load(path, check_existing=True)
        thing = bpy.data.objects.new(words.name, words)
        bpy.context.scene.collection.objects.link(thing)
        words.materials.append(plain("#262C48", 0.9))
        # Whoever reads it has minus x on the right.
        thing.matrix_world = AXES.to_4x4() @ where @ Matrix.Translation((0, 0, -0.105)) @ Matrix.Rotation(math.pi, 4, "Y")


def without_roof(things):
    """Only the inner sides of the house stay, and of those not the ceiling. So from above one looks into the rooms, through the walls
    that are nearer."""
    for thing in things:
        thing.hide_render = thing.name.startswith("Glass")
        bm = bmesh.new()
        bm.from_mesh(thing.data)
        gone = []
        for face in bm.faces:
            p = AXES.inverted() @ face.calc_center_median()
            if abs(p.x) > 19.3 or abs(p.z) > 14.3 or p.y > CEILING - 0.1 or p.y < 0.1:
                gone.append(face)
        bmesh.ops.delete(bm, geom=gone, context="FACES")
        bm.to_mesh(thing.data)
        bm.free()


def add_rooms(house, files, special):
    """The house with all that stands in it. `files` has the new furniture, `house` everything that was there before."""
    open_above, house.burning = special == "above", special == "night"
    shell = house.add("house")
    if open_above:
        without_roof(shell)
    house.add("house_door", place(-2.2, FLOOR, -14.6))
    add_walls(house, FLOOR + 5 if open_above else CEILING)
    for name, where in THERE:
        house.add(name, where)
    add_papers()
    for z, blanket in zip(BEDS, BLANKETS):
        house.add("bed", place(15.5, FLOOR, z, 90), blanket)
    for k in range(10):
        house.add("log", place(-8, FLOOR, 12) @ place(-1.8 + k % 5 * 0.9, 0.7 + k // 5 * 0.5, 0, 90))
    for x, z, strength in LAMPS:
        if not open_above:
            house.add("house_lamp", place(x, CEILING, z))
        lamp((x, 7.3, z), strength * {"above": 0.6, "night": 1.7}.get(special, 1), 0.25)
    if special == "night":
        lamp((-15, 2.0, 8.4), 420, 0.4)
    for name, spots in PLACES.items():
        for spot in spots:
            files.add(name, place(*spot))


def dark(stage):
    """A winter evening: outside it is nearly night."""
    stage.sun.data.energy = 0.05
    for node in stage.scene.world.node_tree.nodes:
        if node.type == "BACKGROUND":
            node.inputs["Strength"].default_value *= 0.05


def alone(folder, upload, names):
    """Each piece by itself, from two sides."""
    for name in names:
        empty_scene()
        stage, files = Stage(folder), Files(upload)
        high = PLACES[name][0][1] - FLOOR if name in HUNG else 0
        things = files.add(name, place(0, high, 0))
        if high:
            put(dress(make_mesh("Wall", [box("wall", (-6.5, 0, 0), (6.5, 9, 0.4), "wall")], None, "wall"), plain("#CFC09A", 0.95)), place())
        for k, (heading, above) in enumerate(SIDES["wall" if high else "floor"]):
            eye, at = stage.fit(things, heading, above, SQUARE, 1.16)
            stage.shoot(f"one_{name}_{k}", SQUARE, eye, at, sun=-1 if k else 1)


def main():
    folder, *rest = sys.argv[sys.argv.index("--") + 1 :]
    what = rest[0] if rest else "all"
    upload = rest[1] if len(rest) > 1 else UPLOAD
    if what.startswith("one="):
        alone(folder, upload, list(PLACES) if what == "one=all" else what[4:].split(","))
    else:
        for name in VIEWS if what == "all" else what.split(","):
            eye, at, angle, sun, special = VIEWS[name]
            empty_scene()
            stage = Stage(folder)
            add_rooms(Files(UPLOAD), Files(upload), special)
            if special == "above":
                put(stage.player(), place(-3.0, FLOOR, 1.5, 20))
            elif special == "night":
                dark(stage)
            stage.camera.data.angle, stage.camera.data.clip_start = math.radians(angle), 0.05
            # So many small shadows need more room than the usual.
            stage.scene.eevee.shadow_pool_size = "1024"
            stage.shoot(name, ABOVE if special == "above" else PHONE, eye, at, sun=sun)
    print("DONE")


if __name__ == "__main__":
    main()
