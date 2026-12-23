"""Pictures of the land (set 9), from the finished files: the shape, the ground pictures, the rocks and the far hills.

bash blender.sh -b --factory-startup -P pictures_09_land.py -- <folder> [view,view] [folder with the models]

The spruces here are simple ones for the picture. The real ones belong to `road-models`.
"""

import sys

sys.dont_write_bytecode = True

import math
import os

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)

import bpy
import numpy as np
from mathutils import Matrix, Vector

import land_places
import land_shape as land
import land_today as t
from check_models import fitted
from land_shape import STUDS
from pictures import SKY, Stage, dress, painted, place, plain, put
from pictures_01_kettu import FOX, UPLOAD, Parts
from pictures_06_farm import Files
from shared import AXES, MODELS, Face, box, empty_scene, linear, make_mesh, outward, surface_of

GROUND = os.path.join(MODELS, "textures", "ground")
WIDE, PHONE = (1400, 800), (1600, 740)
# SMALL=1 in front of the command makes quick little pictures.
PART = 0.5 if os.environ.get("SMALL") else 1
# View: size, the road and the studs along it, the eye and the target as studs ahead, to the right and up from there, the
# angle, the sun, how far the land goes, and what stands there
VIEWS = {
    "first": (PHONE, "Loop", 2190, (-30, 6, 7.0), (22, -6, 5.5), 58, -1, 1300, "kettu,trees,boulders,rocks"),
    # Without a road: the place as in file 03, and the way there as degrees from north to east
    "above": (WIDE, None, (1500, 2900, 262), (-1750, 0, 1500), (330, 0, 0), 56, -1, 3400, "trees,rocks,farms,clear"),
    "stream": (PHONE, None, (1330, 2565, 262), (-60, 14, 10), (60, -4, 6), 60, 1, 1100, "trees,rocks,hills"),
    "summer": (PHONE, "Loop", 4030, (0, 5, 8), (60, -2, 10), 62, -1, 1800, "trees,rocks,hills,summer"),
    "row": (PHONE, None, (4000, -8000, 0), (0, 4, 9), (0, 0, 4), 46, -1, 0, "row,snow"),
    "row_bare": (PHONE, None, (4000, -8000, 0), (0, 4, 9), (0, 0, 4), 46, -1, 0, "row"),
    "village": (PHONE, None, (3900, 1080, 352), (0, 0, 10), (60, 0, 14), 56, 1, 1500, "trees,rocks,hills"),
    "road": (PHONE, "Loop", 4030, (0, 5, 8), (60, -2, 10), 62, -1, 1800, "trees,rocks,hills"),
}


def at_road(road, along):
    """A place on a road, and the way it goes there."""
    if not road:
        east, north, turn = along
        return np.array(t.at(east, north)), np.array((math.sin(math.radians(turn)), -math.cos(math.radians(turn))))
    steps = t.road_steps()[road][1]
    place_, way, _ = min(steps, key=lambda step: abs(step[2] - along))
    return place_, way


def from_edge(x, z, kinds=("Loop", "F1", "F2")):
    """Studs from the edge of the nearest road. On it the number is below 0."""
    return np.min([t.nearest(x, z, [s[0] for s in t.road_steps()[k][1]]) - t.road_steps()[k][0] / 2 for k in kinds], axis=0)


def lines(middle, reach):
    """Places for the corners of the land: close together near the eye, further apart far away."""
    made, step, at = [0.0], 4.0, 0.0
    while at < reach:
        at += step
        made.append(at)
        step = 4.0 if at < 170 else 8.0 if at < 420 else 16.0
    return np.unique(np.concatenate([-np.array(made), made])) + np.round(middle / 4) * 4


def picture(name):
    image = bpy.data.images.load(os.path.join(GROUND, name + ".png"), check_existing=True)
    return image


def ground_material(names, haze):
    """Several ground pictures that fade into each other. The colours of the mesh say where, as red, green and blue."""
    made = plain("#FFFFFF", 0.92)
    made = made.copy()
    made.name = "Land " + names[0]
    nodes, links = made.node_tree.nodes, made.node_tree.links
    where = nodes.new("ShaderNodeNewGeometry")
    parts = nodes.new("ShaderNodeVertexColor")
    parts.layer_name = "Where"
    split = nodes.new("ShaderNodeSeparateColor")
    links.new(parts.outputs["Color"], split.inputs["Color"])
    colour = None
    for k, name in enumerate(names):
        scale = nodes.new("ShaderNodeVectorMath")
        scale.operation = "SCALE"
        scale.inputs["Scale"].default_value = 1 / STUDS[name]
        links.new(where.outputs["Position"], scale.inputs[0])
        texture = nodes.new("ShaderNodeTexImage")
        texture.image = picture(name)
        links.new(scale.outputs["Vector"], texture.inputs["Vector"])
        if colour is None:
            colour = texture.outputs["Color"]
            continue
        mix = nodes.new("ShaderNodeMix")
        mix.data_type = "RGBA"
        links.new(split.outputs[k - 1], mix.inputs["Factor"])
        links.new(colour, mix.inputs[6])
        links.new(texture.outputs["Color"], mix.inputs[7])
        colour = mix.outputs[2]
    links.new(colour, surface_of(made).inputs["Base Color"])
    return made


def hazy(strength=1 / 5200):
    """Far things fade into the sky, as Roblox's Atmosphere does it."""
    for made in bpy.data.materials:
        if not made.node_tree or made.node_tree.nodes.get("Haze"):
            continue
        nodes, links = made.node_tree.nodes, made.node_tree.links
        out = next((n for n in nodes if n.type == "OUTPUT_MATERIAL"), None)
        if not out or not out.inputs["Surface"].links:
            continue
        seen = out.inputs["Surface"].links[0].from_socket
        eye, sums, sky, blend = (nodes.new(k) for k in ("ShaderNodeCameraData", "ShaderNodeMath", "ShaderNodeEmission", "ShaderNodeMixShader"))
        blend.name = "Haze"
        sums.operation, sums.inputs[1].default_value = "MULTIPLY", strength
        soft = nodes.new("ShaderNodeMath")
        soft.operation, soft.inputs[1].default_value, soft.use_clamp = "MINIMUM", 0.62, True
        links.new(eye.outputs["View Distance"], sums.inputs[0])
        links.new(sums.outputs[0], soft.inputs[0])
        links.new(soft.outputs[0], blend.inputs["Fac"])
        sky.inputs["Color"].default_value = linear(SKY)
        links.new(seen, blend.inputs[1])
        links.new(sky.outputs["Emission"], blend.inputs[2])
        links.new(blend.outputs["Shader"], out.inputs["Surface"])


# Where the rocks stand side by side: model, x, z and turn
ROW = (("boulder_1", -23, -8, 20), ("boulder_2", -13, -6, 0), ("boulder_3", 4, -5, 10), ("boulder_4", 25, -3, 0), ("rock_face_1", -24, 19, 0), ("rock_face_2", 12, 22, 0))


def show_row(folder, upload, name, size, special):
    """All rocks beside each other, with a player and the van's length in mind, with and without their snow."""
    stage, files = Stage(folder), Files(upload)
    if "snow" not in special:
        dress(stage.ground, plain("#7D8468", 0.95))
    for model, x, z, turn in ROW:
        for thing in files.add(model, place(x, 0, z, turn)):
            thing.hide_render = thing.name.startswith("Snow") and "snow" not in special
    stage.player(-5.5, -13, 160)
    stage.camera.data.angle = math.radians(44)
    stage.shoot(name, tuple(round(k * PART) for k in size), (1, 13, -92), (1, 6.0, 6), sun=-1)


def add_land(middle, reach, names=("snow_fresh", "snow_packed", "ice", "asphalt"), only_built=True, summer=False):
    xs, zs = lines(middle[0], reach), lines(middle[1], reach)
    x, z = np.meshgrid(xs, zs, indexing="ij")
    y, edge, inland = land.height(x, z), from_edge(x, z), t.get_inland(x, z)
    brook = land.on_stream(x, z)[0]
    on_street = (from_edge(x, z, ("Loop",)) < 4) & (t.from_box(x, z, *t.VILLAGE) < 4)
    # The ploughed snow beside the road, only for the picture
    bank = 1.7 * np.exp(-(((edge - 3) / 2.4) ** 2)) * (0.75 + 0.5 * t.noise(x / 9, z / 9, 4.4)) * ~on_street
    y = np.where(inland < 0, t.ICE, y + bank * (not summer))
    road = 1 - t.smooth((edge + 1) / 3)
    colours = np.stack([road, np.maximum(1 - t.smooth((brook - land.HALF + 2) / 4), (inland < 0) * np.clip(0.75 - 2.2 * t.noise(x / 210, z / 210, 4.4), 0, 1)), road * on_street, np.ones_like(x)], -1)
    if summer:
        i, j = np.clip(np.round((x - land.X0) / land.STEP).astype(int), 0, land.COLUMNS - 1), np.clip(np.round((z - land.Z0) / land.STEP).astype(int), 0, land.ROWS - 1)
        colours[..., 2] = (land.kinds()[i, j] == "F") * (1 - road)
    built = np.array(sorted(t.tiles()))
    keys = set(map(tuple, built))
    many, more = x.shape
    number = np.arange(many * more).reshape(many, more)
    cx, cz = (xs[:-1] + xs[1:]) / 2, (zs[:-1] + zs[1:]) / 2
    there = np.array([[(int(a // t.TILE), int(b // t.TILE)) in keys for b in cz] for a in cx]) if only_built else np.ones((many - 1, more - 1), bool)
    there |= t.get_inland(*np.meshgrid(cx, cz, indexing="ij")) < 0
    corners = np.stack([number[:-1, :-1], number[:-1, 1:], number[1:, 1:], number[1:, :-1]], -1)[there]
    data = bpy.data.meshes.new("Land")
    data.from_pydata(np.stack([x, -z, y], -1).reshape(-1, 3).tolist(), [], corners.tolist())
    data.shade_smooth()
    layer = data.color_attributes.new("Where", "FLOAT_COLOR", "POINT")
    layer.data.foreach_set("color", colours.reshape(-1))
    data.materials.append(ground_material(names, 0))
    thing = bpy.data.objects.new("Land", data)
    bpy.context.scene.collection.objects.link(thing)
    return thing


def cone(low, high, radius, top, sides, name):
    ring = [(radius * math.cos(math.tau * k / sides), low, radius * math.sin(math.tau * k / sides)) for k in range(sides)]
    tip = [(top * math.cos(math.tau * k / sides), high, top * math.sin(math.tau * k / sides)) for k in range(sides)]
    faces_ = [Face([ring[k], ring[(k + 1) % sides], tip[(k + 1) % sides], tip[k]], [(0, 0)] * 4, name, name) for k in range(sides)]
    return outward([*faces_, Face(ring[::-1], [(0, 0)] * sides, name, name), Face(tip, [(0, 0)] * sides, name, name)])


def add_trees(eye, reach, summer=False, wild=False):
    """Simple spruces where `_Forest.luau` would plant them, on the new land."""
    green = make_mesh("TreeGreen", [cone(0, 0.2, 0.05, 0.04, 6, "g"), *(cone(0.12 + 0.2 * k, 0.45 + 0.19 * k, 0.5 - 0.11 * k, 0.05, 7, "g") for k in range(4))], None, "g")
    white = make_mesh("TreeSnow", [cone(0.24 + 0.2 * k, 0.47 + 0.19 * k, 0.40 - 0.10 * k, 0.05, 7, "s") for k in range(4)], None, "s")
    dress(green, plain("#33463A" if not summer else "#3F5A34", 0.9))
    dress(white, plain("#E4ECF5", 0.9))
    for thing in (green, white):
        thing.hide_render = True
    random = np.random.default_rng(3)
    x, z = (v.ravel() for v in np.meshgrid(np.arange(eye[0] - reach, eye[0] + reach, 36), np.arange(eye[1] - reach, eye[1] + reach, 36)))
    x, z = x + random.uniform(-13, 13, x.size), z + random.uniform(-13, 13, x.size)
    letters = land.kinds()
    i, j = np.round((x - land.X0) / land.STEP).astype(int), np.round((z - land.Z0) / land.STEP).astype(int)
    keys = set(t.tiles())
    fine = (i >= 0) & (j >= 0) & (i < land.COLUMNS) & (j < land.ROWS)
    fine[fine] = letters[i[fine], j[fine]] == "F"
    fine &= (np.hypot(x - eye[0], z - eye[1]) < reach) & (np.hypot(x - eye[0], z - eye[1]) > 14) & (t.get_distance(x, z) > 40)
    fine &= wild | np.array([(int(a // t.TILE), int(b // t.TILE)) in keys for a, b in zip(x, z)])
    x, z = x[fine], z[fine]
    for model, a, _, b, _, size in land_places.rocks():
        far = np.hypot(x - a, z - b) > (22 if "face_2" in model else 13 if "face" in model else 7) * size
        x, z = x[far], z[far]
    y = land.height(x, z)
    for a, b, c in zip(x, y, z):
        size, kind = random.uniform(), random.uniform()
        for thing in (green, white) if not summer else (green,):
            twin = bpy.data.objects.new("Tree", thing.data)
            bpy.context.scene.collection.objects.link(twin)
            twin.matrix_world = Matrix.Translation(AXES @ Vector((a, b - 0.6, c))) @ Matrix.Rotation(6 * size, 4, "Z") @ Matrix.Diagonal((12 + 6 * kind, 12 + 6 * kind, 26 + 18 * size, 1))
    return len(x)


def add_rocks(files, eye, reach, snow=True):
    for model, x, y, z, turn, size in land_places.rocks():
        if math.hypot(x - eye[0], z - eye[1]) < reach:
            for thing in files.add(model, place(x, y, z, turn) @ Matrix.Scale(size, 4)):
                if thing.name.startswith("Snow") and not snow:
                    thing.hide_render = True


def add_kettu(where, way, dip=0.0):
    parts = Parts()
    turn = math.degrees(math.atan2(-way[0], -way[1]))
    there = place(where[0], float(t.base_height(np.array(where[0]), np.array(where[1]))) + dip, where[1], turn)
    parts.add(parts.wanted["car"]["body"], there, FOX)
    for slot in parts.wanted["slots"].values():
        parts.add(slot["model"], there @ fitted(slot), FOX)


def main():
    folder, *rest = sys.argv[sys.argv.index("--") + 1 :]
    upload = rest[1] if len(rest) > 1 else UPLOAD
    for name in rest[0].split(",") if rest and rest[0] != "all" else VIEWS:
        size, road, along, eye, target, angle, sun, reach, special = VIEWS[name]
        empty_scene()
        if "row" in special:
            show_row(folder, upload, name, size, special)
            continue
        summer = "summer" in special
        more = {"names": ("grass", "asphalt", "ice", "forest_floor"), "summer": True} if summer else {}
        stage, files = Stage(folder, ground=False), Files(upload)
        spot, way = at_road(road, along)
        right = np.array((-way[1], way[0]))

        def where(ahead, side, up):
            x, z = spot + ahead * way + side * right
            return (x, float(land.height(np.array(x), np.array(z))) + up, z)

        eye, target = where(*eye), where(*target)
        add_land((eye[0], eye[2]), reach, only_built="clear" not in special, **more)
        if "trees" in special:
            print("trees:", add_trees((eye[0], eye[2]), reach * (1 if "clear" in special else 0.8), wild="clear" in special, summer=summer))
        if "rocks" in special:
            add_rocks(files, (eye[0], eye[2]), reach, not summer)
        if "hills" in special:
            season = "hills_summer" if "summer" in special else "hills_winter"
            for model, x, y, z, turn, big in land_places.hills():
                for thing in files.add(model, place(x, y, z, turn) @ Matrix.Diagonal((1, big, 1, 1))):
                    dress(thing, painted(season, files.sheet(season), "#FFFFFF"))
        if "boulders" in special:
            for model, ahead, side, turn in (("boulder_3", 20, -27, 40), ("boulder_1", 5, 21.5, 100), ("boulder_2", 30, 25, 200)):
                x, y, z = where(ahead, side, 0)
                files.add(model, place(x, y, z, turn))
        if "farms" in special:
            # The farm of set 6 on both plots, and grey blocks for the village
            for middle, _, level, _ in t.PLOTS:
                turn = -90 if middle[0] > -3200 else 90
                for model, a, b, more in (("house", -42, 5, -90), ("house_snow", -42, 5, -90), ("barn", 0, -58, 180), ("barn_snow", 0, -58, 180)):
                    files.add(model, place(middle[0], level, middle[1], -turn) @ place(a, 0, b, more))
            for k in range(8):
                x, z = t.at(3700 + 85 * k, 900 + (80 if k % 2 else -80))
                put(dress(make_mesh(f"House {k}", [box("h", (-16, 0, -12), (16, 14, 12), "h"), box("h", (-17, 14, -13), (17, 24, 13), "h", top=(0, 12.5))], None, "h"), plain("#8C97A3")), place(x, 6, z))
        if "kettu" in special:
            add_kettu(spot + 9 * right * 0.4, way)
        hazy(1 / 30000 if "clear" in special else 1 / 5200)
        stage.camera.data.angle = math.radians(angle)
        stage.camera.data.clip_start, stage.camera.data.clip_end = 0.1, 12000
        stage.shoot(name, tuple(round(k * PART) for k in size), eye, target, sun=sun)
    print("DONE")


if __name__ == "__main__":
    main()
