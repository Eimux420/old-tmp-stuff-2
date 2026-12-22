"""Throwaway: breaks the finished files in many ways and looks whether check_models.py notices.
-- <scripts> <good upload folder> <folder for the broken copies>"""
import json, os, shutil, sys, time
sys.dont_write_bytecode = True
here, good, out, *part = sys.argv[sys.argv.index("--") + 1:]
sys.path.insert(0, here)
import bmesh, bpy
from mathutils import Matrix, Vector
import check_models as c
from shared import AXES, empty_scene, save_glb
from textures import save_png
import numpy as np

def edit(folder, model, change, names=None):
    """Opens a file, changes its meshes in the car's axes, and saves it again."""
    empty_scene()
    path = os.path.join(folder, model + ".glb")
    bpy.ops.import_scene.gltf(filepath=path)
    things = [t for t in bpy.context.scene.objects if t.type == "MESH"]
    for t in things:
        bm = bmesh.new(); bm.from_mesh(t.data)
        bm.transform(AXES.inverted().to_4x4())
        change(bm, t)
        bm.transform(AXES.to_4x4())
        bm.to_mesh(t.data); bm.free()
    save_glb(things, path)

def scale(x, y, z):
    return lambda bm, t: bm.transform(Matrix.Diagonal((x, y, z, 1)))
def move(x, y, z):
    return lambda bm, t: bm.transform(Matrix.Translation((x, y, z)))
def hole(bm, t):
    bm.faces.ensure_lookup_table(); bmesh.ops.delete(bm, geom=[bm.faces[0]], context="FACES")
def inside_out(bm, t):
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4)
    bmesh.ops.reverse_faces(bm, faces=list(next(iter(c.parts_of(bm)))))
def many(bm, t):
    bmesh.ops.subdivide_edges(bm, edges=bm.edges, cuts=1, use_grid_fill=True)
def shift_uv(bm, t):
    layer = bm.loops.layers.uv.active
    for f in bm.faces:
        for l in f.loops: l[layer].uv.y -= 0.12
def twin_block(bm, t):
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4)
    block = max(c.parts_of(bm), key=lambda b: sum(f.calc_area() for f in b))
    new = bmesh.ops.duplicate(bm, geom=list(block))["geom"]
    bmesh.ops.translate(bm, verts=[v for v in new if isinstance(v, bmesh.types.BMVert)], vec=(0.004, 0.003, 0.004))
def material(bm, t):
    t.data.materials[0].name = "other"
def both_sides(bm, t):
    t.data.materials[0].use_backface_culling = False
def one_pixel(name):
    def do(bm, t):
        layer = bm.loops.layers.uv.active
        if t.name == name:
            for f in bm.faces:
                for l in f.loops: l[layer].uv = (0.5, 0.5)
    return do
def no_picture(name):
    def do(bm, t):
        if t.name == name: bm.loops.layers.uv.remove(bm.loops.layers.uv.active)
    return do
def same_block(bm, t):
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4)
    block = min(c.parts_of(bm), key=lambda b: (len(b), sum(f.calc_area() for f in b)))
    bmesh.ops.duplicate(bm, geom=list(block))
def corner(where, by):
    """Cuts a corner off: moves the points there."""
    def do(bm, t):
        for v in bm.verts:
            if t.name != "Glass" and where(v.co): v.co = by(v.co)
    return do
def upside_down(bm, t):
    layer = bm.loops.layers.uv.active
    if t.name == "Door":
        for f in bm.faces:
            for l in f.loops: l[layer].uv = (1 - l[layer].uv.x, (232 - 512 * (1 - l[layer].uv.y)) / 512 * -1 + 1)
def bad_name(bm, t):
    t.name = t.name + "_Att"

def boxes(folder, model):
    """points.json as the build would write it for the changed file."""
    part = c.Part(os.path.join(folder, model + ".glb"))
    def change(p):
        for n, m in part.meshes.items():
            ends = [(min(q[k] for q in m["points"]), max(q[k] for q in m["points"])) for k in range(3)]
            p["models"][model]["meshes"][n] = {"middle": [round((a + b) / 2, 4) for a, b in ends], "size": [round(b - a, 4) for a, b in ends]}
    points(change)(folder)
def door_corners(folder):
    for model in ("door_l", "door_r"):
        edit(folder, model, corner(lambda p: p.z > 3.7 and p.y < -0.92, lambda p: p + Vector((0, 0, -0.5)))); boxes(folder, model)
def bonnet_corners(folder):
    edit(folder, "bonnet_steel", corner(lambda p: p.z < -4.2 and abs(p.x) > 2.0, lambda p: Vector((p.x - 0.6 * (1 if p.x > 0 else -1), p.y, p.z)))); boxes(folder, "bonnet_steel")
def carb_height(by):
    def do(folder):
        edit(folder, "carb_single", move(0, by, 0)); boxes(folder, "carb_single")
        def change(p):
            for n, q in p["models"]["carb_single"]["points"].items():
                if n != "Mount": q["at"][1] += by
        points(change)(folder)
    return do
def stranger(folder):
    shutil.copy(os.path.join(folder, "battery_std.glb"), os.path.join(folder, "starter.glb")); edit(folder, "starter", scale(10, 10, 10))
def sheet(name, change):
    def do(folder):
        path = os.path.join(folder, name + ".png"); change(path)
    return do
def black(path): save_png(path, np.zeros((512, 512, 3)))
def solid(path):
    image = bpy.data.images.load(path); a = np.empty(512 * 512 * 4, np.float32); image.pixels.foreach_get(a)
    a = a.reshape(512, 512, 4)[::-1].copy(); a[..., 3] = 1; bpy.data.images.remove(image); save_png(path, a)
def cut_off(path):
    data = open(path, "rb").read(); open(path, "wb").write(data[:1000])
def listed(change, then=None):
    """Another wanted.json, only for this copy."""
    def do(folder):
        w = json.load(open(os.path.join(here, "wanted.json"))); change(w); json.dump(w, open(os.path.join(folder, "wanted.json"), "w"))
        if then: then(folder)
    return do
def another(name, more, height=1.0):
    """A second battery with its own room and its own points."""
    def in_list(w):
        w["car"]["sheets"]["engine_2"] = 512
        w["models"][name] = {**w["models"]["battery_std"], "sheet": "engine_2", "size": [0.76, 0.70 * height, 0.64], **more}
    def in_folder(folder):
        def other_sheet(bm, t): t.data.materials[0].name = "engine_2"
        shutil.copy(os.path.join(folder, "battery_std.glb"), os.path.join(folder, name + ".glb"))
        shutil.copy(os.path.join(folder, "engine.png"), os.path.join(folder, "engine_2.png"))
        edit(folder, name, lambda bm, t: (bm.transform(Matrix.Diagonal((1, height, 1, 1))), other_sheet(bm, t)))
        def in_points(p):
            p["models"][name] = json.loads(json.dumps(p["models"]["battery_std"])); p["models"][name]["sheet"] = "engine_2"
            for n, q in p["models"][name]["points"].items(): q["at"][1] *= height
        points(in_points)(folder); boxes(folder, name)
    return listed(in_list, in_folder)
def moved_room(w): w["models"]["carb_single"]["room"] = [100, 0, 296, 312]
def no_bolts(folder):
    def change(p): p["models"]["battery_std"]["points"] = {"Mount": p["models"]["battery_std"]["points"]["Mount"]}
    points(change)(folder)
def points(change):
    def do(folder):
        path = os.path.join(folder, "points.json")
        p = json.load(open(path)); change(p); json.dump(p, open(path, "w"))
    return do
def small_sheet(folder):
    save_png(os.path.join(folder, "engine.png"), np.full((256, 256, 3), 0.5))
def clear_sheet(folder):
    save_png(os.path.join(folder, "wheel.png"), np.full((256, 256, 4), 0.5))
def same_door(folder):
    shutil.copy(os.path.join(folder, "door_l.glb"), os.path.join(folder, "door_r.glb"))
def bolt_away(p): p["models"]["wheel_steel"]["points"]["Bolt2"]["at"][0] += 0.1
def bolt_gone(p): del p["models"]["carb_single"]["points"]["Bolt4"]
def slot_away(p): p["slots"]["battery"]["at"][1] += 0.2
def one_spot(p):
    q = p["models"]["wheel_steel"]["points"]
    for k in "234": q["Bolt" + k]["at"] = list(q["Bolt1"]["at"])
def slanted(p):
    for n, q in p["models"]["wheel_steel"]["points"].items():
        if n != "Mount": q["out"] = [0.5, 0.866, 0.0]
def other_sheet(p): p["models"]["wheel_steel"]["sheet"] = "engine"
def square_corner(size):
    """Cuts a square corner out of the left door, at the bottom and at the back, and keeps the mesh closed."""
    def do(folder):
        empty_scene()
        path = os.path.join(folder, "door_l.glb")
        bpy.ops.import_scene.gltf(filepath=path)
        things = [t for t in bpy.context.scene.objects if t.type == "MESH"]
        door = next(t for t in things if t.name == "Door")
        low, rear = -0.99, 3.89
        bpy.ops.mesh.primitive_cube_add(size=1)
        tool = bpy.context.object
        y0, y1, z0, z1 = -3.0, low + size, rear - size, rear + 2.0
        tool.location = (0, -(z0 + z1) / 2, (y0 + y1) / 2); tool.scale = (4, z1 - z0, y1 - y0)
        bpy.context.view_layer.update()
        cut = door.modifiers.new("Cut", "BOOLEAN")
        cut.operation, cut.solver, cut.object, cut.use_self = "DIFFERENCE", "EXACT", tool, True
        with bpy.context.temp_override(object=door, active_object=door): bpy.ops.object.modifier_apply(modifier="Cut")
        bpy.data.objects.remove(tool)
        save_glb(things, path)
    return do
def slot_at(slot, at):
    """The same wrong place in the list and in points.json, like a typing mistake of the maker."""
    return listed(lambda w: w["slots"][slot].update(at=at), points(lambda p: p["slots"][slot].update(at=at)))
def ways(out):
    def change(p):
        for n, q in p["models"]["wheel_steel"]["points"].items():
            if n != "Mount": q["out"] = out
    return points(change)
def clear(path):
    image = bpy.data.images.load(path); a = np.empty(512 * 512 * 4, np.float32); image.pixels.foreach_get(a)
    a = a.reshape(512, 512, 4)[::-1].copy(); a[..., 3] = 0; bpy.data.images.remove(image); save_png(path, a)
def one_more(p): p["models"]["starter"] = json.loads(json.dumps(p["models"]["battery_std"]))
def middle_away(p): p["models"]["battery_std"]["meshes"]["Battery"]["middle"][1] += 0.05

def hold(model, **how):
    return listed(lambda w: w["models"][model]["held"].update(how))

CASES = [
    ("held close to the ground", hold("battery_std", middle=[0, -2.6, -1.5]), ["in the hands: above the ground"]),
    ("held crooked", hold("carb_single", right=[0.7, 0.7, 0]), ["in the hands: straight"]),
    ("held inside the player", hold("battery_std", middle=[0, -0.8, 0]), ["in the hands: in front of the player or beside them"]),
    ("a door across the player", hold("door_l", middle=[1.0, -0.7, -0.4]), ["in the hands: in front of the player or beside them"]),
    ("held before the eyes", hold("battery_std", middle=[0, 1.2, -2.0]), ["in the hands: the view ahead is free"]),
    ("a wheel held too high", hold("wheel_steel", middle=[0, 0.2, -1.8]), ["in the hands: the view ahead is free"]),
    ("a door held 25 studs away", hold("door_l", middle=[25.0, -0.7, -0.4]), ["in the hands: near enough to hold"]),
    ("a battery held 50 studs up", hold("battery_std", middle=[0, 50, -1.5]), ["in the hands: near enough to hold"]),
    ("a battery held 20 studs behind", hold("battery_std", middle=[2.5, -0.8, 20]), ["in the hands: near enough to hold"]),
    ("a bonnet held 24 studs away", hold("bonnet_steel", middle=[24, -0.45, -0.3]), ["in the hands: near enough to hold"]),
    ("GOOD a battery held at the left side", hold("battery_std", middle=[-2.6, -0.8, 0]), None),
    ("battery 10% too big", lambda f: edit(f, "battery_std", scale(1.1, 1.1, 1.1)), ["size like in the list"]),
    ("wheel moved sideways", lambda f: edit(f, "wheel_steel", move(0.06, 0, 0)), ["zero point: middle"]),
    ("carburettor too high", lambda f: edit(f, "carb_single", move(0, 0.08, 0)), ["fits under the bonnet"]),
    ("a face is missing", lambda f: edit(f, "bonnet_steel", hole), ["every mesh is closed and none is inside out"]),
    ("a block is inside out", lambda f: edit(f, "battery_std", inside_out), ["every mesh is closed and none is inside out"]),
    ("too many triangles", lambda f: edit(f, "wheel_steel", many), ["triangles", "triangles of all parts on the car"]),
    ("texture outside its room", lambda f: edit(f, "door_l", shift_uv), ["inside its own room on the sheet"]),
    ("the same block twice", lambda f: edit(f, "battery_std", twin_block), ["no two faces that flicker"]),
    ("wrong sheet", lambda f: edit(f, "carb_single", material), ["on the right texture sheet"]),
    ("Roblox's own ending", lambda f: edit(f, "battery_std", bad_name), ["names without .001 and without Roblox's own endings"]),
    ("two left doors", same_door, ["is door_l in a mirror"]),
    ("door too long for its hole", lambda f: edit(f, "door_l", scale(1, 1, 1.02)), ["no part sticks in the car"]),
    ("door sticks out of the body", lambda f: edit(f, "door_l", move(-0.08, 0, 0)), ["door_l is level with the body"]),
    ("door too short for its hole", lambda f: edit(f, "door_r", scale(1, 1, 0.97)), ["an even gap around door_r"]),
    ("bonnet too narrow", lambda f: edit(f, "bonnet_steel", scale(0.97, 1, 1)), ["an even gap around bonnet"]),
    ("wheel too big for its arch", lambda f: edit(f, "wheel_steel", scale(1, 1.3, 1.3)), ["no part sticks in the car"]),
    ("battery in the wing", lambda f: edit(f, "battery_std", move(0.3, 0, 0)), ["no part sticks in the car"]),
    ("bonnet too low", lambda f: edit(f, "bonnet_steel", move(0, -0.3, 0)), ["no part sticks in the car"]),
    ("sheet too small", small_sheet, ["engine.png is 512 x 512"]),
    ("wheel sheet see-through", clear_sheet, ["wheel.png is see-through only if it is for car paint"]),
    ("bolt in the air", points(bolt_away), ["every bolt point lies on the part"]),
    ("bolt missing", points(bolt_gone), ["bolts"]),
    ("slot moved", points(slot_away), ["points.json has the slots of the list"]),
    ("middle wrong", points(middle_away), ["points.json has the right middles"]),
    ("faces drawn twice", lambda f: edit(f, "carb_single", both_sides), ["faces are drawn from one side only"]),
    ("rim texture in one point", lambda f: edit(f, "wheel_steel", one_pixel("Rim")), ["has pixels on every side"]),
    ("rim without texture places", lambda f: edit(f, "wheel_steel", no_picture("Rim")), ["has pixels on every side"]),
    ("battery without texture places", lambda f: edit(f, "battery_std", no_picture("Battery")), ["has pixels on every side"]),
    ("a block twice in the same place", lambda f: edit(f, "battery_std", same_block), ["every mesh is closed and none is inside out"]),
    ("doors without a lower corner", door_corners, ["an even gap around door_l"]),
    ("bonnet without front corners", bonnet_corners, ["an even gap around bonnet"]),
    ("a model nobody listed", stranger, ["the list has the same models as the folder"]),
    ("black sheet", sheet("engine", black), ["the room of battery_std is painted"]),
    ("car paint not see-through", sheet("body", solid), ["the room of door_l is painted"]),
    ("sheet cut off", sheet("body", cut_off), ["the room of door_l is painted"]),
    ("rooms over each other", listed(moved_room), ["carb_single shares its room with nobody"]),
    ("a listed model without a slot", another("starter", {}), ["every model has a slot"]),
    ("a taller battery in the same slot", another("battery_tall", {"try_in": "battery"}, 1.9), ["no part sticks in another one", "no part sticks in the car"]),
    ("four bolts in one place", points(one_spot), ["no two bolts in the same place"]),
    ("bolts point aside", points(slanted), ["every bolt points straight out of the part"]),
    ("points.json names another sheet", points(other_sheet), ["points.json has the right sheet"]),
    ("carburettor a bit too low", carb_height(-0.10), ["zero point: left side"]),
    ("carburettor a bit too high", carb_height(0.04), ["zero point: left side"]),
    ("right door with another texture", lambda f: edit(f, "door_r", upside_down), ["is door_l in a mirror"]),
    ("door with a corner of 0.85 cut out", square_corner(0.85), ["an even gap around door_l"]),
    ("door with a corner of 1.0 cut out", square_corner(1.0), ["an even gap around door_l"]),
    ("a wheel far beside the car", slot_at("wheel_fr", [5.357, 1.036, -4.286]), ["no part hangs in the air"]),
    ("the battery above the roof", slot_at("battery", [0.0, 7.0, 1.0]), ["no part hangs in the air"]),
    ("bolts 45 degrees off, with big numbers", ways([1.0, 1.0, 0.0]), ["every bolt points straight out of the part"]),
    ("bolt directions twice as long", ways([2.0, 0.0, 0.0]), ["every bolt points straight out of the part"]),
    ("car paint see-through everywhere", sheet("body", clear), ["the room of door_l is painted"]),
    ("a model that is only in points.json", points(one_more), ["the list has the same models as the folder"]),
    # These two are fine and have to stay fine.
    ("GOOD a second battery in the same slot", another("battery_worn", {"try_in": "battery"}), None),
    ("GOOD a battery without bolts", lambda f: (no_bolts(f), listed(lambda w: w["models"]["battery_std"].update(bolts=0))(f)), None),
]

def failed(folder):
    c.HERE = folder if os.path.exists(os.path.join(folder, "wanted.json")) else here
    return [(title, q) for title, lines in c.check_all(folder) for q, ok, _ in lines if not ok]

start = time.time()
if part:
    # "1/3" runs the first third of the cases
    k, n = map(int, part[0].split("/")); CASES = CASES[k - 1::n]
first = failed(good)
print("GOOD FILES:", first or "every line says yes")
missed = 0
for name, change, expected in CASES:
    folder = os.path.join(out, "".join(k for k in name.replace(" ", "_") if k.isalnum() or k == "_"))
    shutil.rmtree(folder, ignore_errors=True)
    shutil.copytree(good, folder)
    change(folder)
    found = failed(folder)
    new = [f for f in found if f not in first]
    seen = any(q in expected for _, q in new) if expected else not new
    missed += not seen
    print(("FOUND  " if seen and expected else "FINE   " if seen else "MISSED ") + name + ": " + "; ".join(q for _, q in new)[:230], flush=True)
print(f"CASES {len(CASES)}, missed {missed}, {time.time() - start:.0f} s")
