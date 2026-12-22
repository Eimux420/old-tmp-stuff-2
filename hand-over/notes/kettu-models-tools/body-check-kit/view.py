"""Takes pictures of the grey body with the finished doors, bonnet, wheels, battery and carburettor on it.

bash <frozen>/assets/models/scripts/blender.sh -b --factory-startup -P view.py -- <views.json> <folder for the pictures>

views.json is a list. Each view: "name", "eye" and "at" (places in the car's axes, in studs), "fov" (the
upright field of view in degrees, as in Roblox), "size" (pixels, [wide, high]). These may be left out:
"open" (0 closed to 1 open, for the doors and the bonnet), "missing" (slots without their part),
"later" (true adds simple bumpers and lamps), "engine" (true adds a block for the engine), "blocks" (true
puts the car on the four wooden blocks of the first day; name the missing parts in "missing"), "paint" (a colour
like "#D9641E" for the painted places instead of grey), "clear" (true leaves out the ground), "sun" (1 or -1,
the side it stands on), "boxes" (blocks of your own: [{"low": [x, y, z], "high": [x, y, z], "colour": "#D040D0"}]).
"""
import sys
sys.dont_write_bytecode = True
import json, math, os
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "frozen", "assets", "models", "scripts"))
import time
import bpy
import shared, test_car
from check_models import fitted
from pictures import Stage
from pictures_01_kettu import Parts
from shared import box



def on_the_processor(scene, samples=24):
    """Draws without the graphics card, which may be full of Studio windows."""
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    # The laptop gets hot, and other programs need the processor too.
    scene.render.threads_mode, scene.render.threads = "FIXED", 8
    scene.cycles.samples = samples
    scene.cycles.use_denoising = True
    scene.cycles.denoiser = "OPENIMAGEDENOISE"
    scene.cycles.max_bounces = 4
    scene.cycles.transparent_max_bounces = 16


def one_sided():
    """Roblox shows a face only from its front. Cycles would show it from both sides."""
    for made in bpy.data.materials:
        if not made.use_backface_culling or not made.node_tree:
            continue
        nodes, links = made.node_tree.nodes, made.node_tree.links
        out = next((n for n in nodes if n.type == "OUTPUT_MATERIAL"), None)
        if not out or not out.inputs["Surface"].links or nodes.get("One sided"):
            continue
        front = out.inputs["Surface"].links[0].from_socket
        blend, clear, which = (nodes.new(kind) for kind in (
            "ShaderNodeMixShader", "ShaderNodeBsdfTransparent", "ShaderNodeNewGeometry"))
        blend.name = "One sided"
        links.new(which.outputs["Backfacing"], blend.inputs["Fac"])
        links.new(front, blend.inputs[1])
        links.new(clear.outputs["BSDF"], blend.inputs[2])
        links.new(blend.outputs["Shader"], out.inputs["Surface"])


views, folder = sys.argv[sys.argv.index("--") + 1 :]
with open(views, encoding="utf-8") as file:
    views = json.load(file)
for view in views:
    shared.empty_scene()
    stage, parts = Stage(folder), Parts()
    test_car.SHADES["paint"] = (view.get("paint", "#B4BAC2"), 0.45)
    test_car.shell()
    if view.get("later"):
        test_car.later()
    if view.get("engine"):
        test_car.engine()
    if view.get("blocks"):
        test_car.blocks()
    for number, one in enumerate(view.get("boxes", [])):
        test_car.thing(f"Own {number}", [box("own", one["low"], one["high"], "x")], one.get("colour", "#D040D0"))
    for slot, one in parts.wanted["slots"].items():
        if slot not in view.get("missing", []):
            parts.add(one["model"], fitted(one, view.get("open", 0.0)))
    camera = stage.camera.data
    camera.sensor_fit = "VERTICAL"
    camera.angle_y = math.radians(view.get("fov", 70))
    camera.clip_start = 0.05
    on_the_processor(stage.scene, view.get("samples", 24))
    one_sided()
    start = time.time()
    stage.shoot(view["name"], view.get("size", [1280, 576]), view["eye"], view["at"], clear=view.get("clear", False),
                sun=view.get("sun", 1))
    print("TOOK", os.path.join(folder, view["name"] + ".png"), round(time.time() - start, 1), "s", flush=True)
