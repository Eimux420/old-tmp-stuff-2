"""Pictures of the models: a snowy yard, a low winter sun and a grey player 5 studs high."""

import sys

sys.dont_write_bytecode = True

import math
import os

import bpy
import numpy as np
from mathutils import Matrix, Vector

from shared import AXES, MODELS, Face, box, linear, make_mesh, surface_of

SKY = "#C9D8E4"
GREY = "#A7AFBC"
VIEW = math.radians(24)

# With a few Studio windows open the graphics card has no room left, and Blender stands still before
# its first picture. DRAW_ON=cpu in front of the command draws on the processor, about 5 seconds each.
ON_CPU = os.environ.get("DRAW_ON") == "cpu"


def painted(sheet, pixels, paint):
    """A material with a texture sheet, coloured the way Roblox does it.

    Where the sheet is see-through, `paint` shows, mixed with screen colours like in Roblox.
    """
    name = f"{sheet} {paint}"
    made = bpy.data.materials.get(name)
    if made:
        return made
    cover = pixels[..., 3:]
    under = np.array([int(paint[i : i + 2], 16) / 255 for i in (1, 3, 5)])
    seen = np.ones(pixels.shape, np.float32)
    seen[..., :3] = pixels[..., :3] * cover + under * (1 - cover)
    high, wide = pixels.shape[:2]
    image = bpy.data.images.new(name, wide, high)
    image.pixels.foreach_set(seen[::-1].ravel())
    image.update()
    made = bpy.data.materials.new(name)
    made.use_nodes = True
    # Roblox doesn't show a face from behind. A face that looks the wrong way is a hole here too.
    made.use_backface_culling = True
    node = made.node_tree.nodes.new("ShaderNodeTexImage")
    node.image = image
    surface = surface_of(made)
    made.node_tree.links.new(node.outputs["Color"], surface.inputs["Base Color"])
    surface.inputs["Roughness"].default_value = 0.55
    surface.inputs["Specular IOR Level"].default_value = 0.3
    return made


def plain(code, rough=0.8, clear=1.0):
    name = f"plain {code} {rough} {clear}"
    made = bpy.data.materials.get(name)
    if made:
        return made
    made = bpy.data.materials.new(name)
    made.use_nodes = True
    surface = surface_of(made)
    surface.inputs["Base Color"].default_value = linear(code)
    surface.inputs["Roughness"].default_value = rough
    surface.inputs["Alpha"].default_value = clear
    if clear < 1:
        made.surface_render_method = "BLENDED"
    return made


def one_sided():
    """Roblox shows a face only from its front. On the processor Blender shows it from behind too."""
    for made in bpy.data.materials:
        if not made.use_backface_culling or not made.node_tree or made.node_tree.nodes.get("One sided"):
            continue
        nodes, links = made.node_tree.nodes, made.node_tree.links
        out = next(n for n in nodes if n.type == "OUTPUT_MATERIAL")
        front = out.inputs["Surface"].links[0].from_socket
        blend, clear, side = (nodes.new(kind) for kind in (
            "ShaderNodeMixShader", "ShaderNodeBsdfTransparent", "ShaderNodeNewGeometry"))
        blend.name = "One sided"
        links.new(side.outputs["Backfacing"], blend.inputs["Fac"])
        links.new(front, blend.inputs[1])
        links.new(clear.outputs["BSDF"], blend.inputs[2])
        links.new(blend.outputs["Shader"], out.inputs["Surface"])


def dress(thing, made):
    thing.data.materials.clear()
    thing.data.materials.append(made)
    return thing


def copy(thing):
    """The same mesh once more."""
    twin = bpy.data.objects.new(thing.name + " copy", thing.data)
    bpy.context.scene.collection.objects.link(twin)
    for change in thing.modifiers:
        new = twin.modifiers.new(change.name, change.type)
        if change.type == "WEIGHTED_NORMAL":
            new.mode, new.weight, new.keep_sharp = change.mode, change.weight, change.keep_sharp
    return twin


def put(thing, matrix):
    """Moves a thing with a matrix that counts in the car's axes."""
    axes = AXES.to_4x4()
    thing.matrix_world = axes @ matrix @ axes.inverted()
    return thing


def place(x=0.0, y=0.0, z=0.0, turn=0.0, tilt=0.0):
    """Turned around up and tilted around right, in degrees, then moved."""
    return (
        Matrix.Translation((x, y, z))
        @ Matrix.Rotation(math.radians(turn), 4, "Y")
        @ Matrix.Rotation(math.radians(tilt), 4, "X")
    )


class Stage:
    def __init__(self, folder, ground=True):
        # Blender's pictures would take a folder without a drive letter as one on C:.
        self.folder = folder = os.path.abspath(folder)
        os.makedirs(folder, exist_ok=True)
        scene = self.scene = bpy.context.scene
        scene.render.engine = "BLENDER_EEVEE"
        scene.eevee.taa_render_samples = 16
        if ON_CPU:
            scene.render.engine = "CYCLES"
            scene.cycles.device, scene.cycles.samples, scene.cycles.use_denoising = "CPU", 32, True
            scene.cycles.max_bounces, scene.cycles.transparent_max_bounces = 4, 16
            # The other half of the processor stays free for the other programs.
            scene.render.threads_mode, scene.render.threads = "FIXED", 8
        scene.view_settings.view_transform = "Standard"
        scene.view_settings.look = "None"
        scene.render.image_settings.file_format = "PNG"
        scene.render.image_settings.color_mode = "RGBA"

        # The light comes from the photo of a winter lake, the sky in the picture is plain.
        world = bpy.data.worlds.new("Sky")
        scene.world = world
        world.use_nodes = True
        nodes, links = world.node_tree.nodes, world.node_tree.links
        nodes.clear()
        photo = nodes.new("ShaderNodeTexEnvironment")
        photo.image = bpy.data.images.load(
            os.path.join(MODELS, "textures", "photos", "winter_lake_01_1k.hdr"), check_existing=True
        )
        light, seen = nodes.new("ShaderNodeBackground"), nodes.new("ShaderNodeBackground")
        links.new(photo.outputs["Color"], light.inputs["Color"])
        light.inputs["Strength"].default_value = 0.85
        seen.inputs["Color"].default_value = linear(SKY)
        path, blend = nodes.new("ShaderNodeLightPath"), nodes.new("ShaderNodeMixShader")
        out = nodes.new("ShaderNodeOutputWorld")
        links.new(path.outputs["Is Camera Ray"], blend.inputs["Fac"])
        links.new(light.outputs["Background"], blend.inputs[1])
        links.new(seen.outputs["Background"], blend.inputs[2])
        links.new(blend.outputs["Shader"], out.inputs["Surface"])

        lamp = bpy.data.lights.new("Sun", "SUN")
        lamp.energy, lamp.angle, lamp.color = 2.6, math.radians(5), (1.0, 0.95, 0.87)
        self.sun = bpy.data.objects.new("Sun", lamp)
        self.camera = bpy.data.objects.new("Camera", bpy.data.cameras.new("Camera"))
        self.camera.data.angle = VIEW
        self.camera.data.clip_end = 3000
        for thing in (self.sun, self.camera):
            scene.collection.objects.link(thing)
        scene.camera = self.camera
        self.ground = None
        if ground:
            floor = [Face([(-900, 0, -900), (-900, 0, 900), (900, 0, 900), (900, 0, -900)],
                          [(0, 0)] * 4, "ground", "ground")]
            self.ground = dress(make_mesh("Ground", [floor], None, "ground"), plain("#DCE4EA", 0.95))

    def player(self, x=0.0, z=0.0, turn=0.0):
        """A grey player, 5 studs high."""
        shapes = [
            box("p", (-1, 2, -0.5), (1, 4, 0.5), "p"), box("p", (-0.6, 4, -0.55), (0.6, 5, 0.55), "p"),
            box("p", (-0.98, 0, -0.48), (-0.02, 2, 0.48), "p"), box("p", (0.02, 0, -0.48), (0.98, 2, 0.48), "p"),
            box("p", (-2, 2, -0.48), (-1.03, 4, 0.48), "p"), box("p", (1.03, 2, -0.48), (2, 4, 0.48), "p"),
        ]
        name = f"Player {len(bpy.data.objects)}"
        return put(dress(make_mesh(name, shapes, None, "player"), plain(GREY)), place(x, 0, z, turn))

    def shoot(self, name, size, eye, at, clear=False, sun=-1):
        """One picture. `eye` and `at` are places in the car's axes. `clear` leaves out the ground."""
        if ON_CPU:
            one_sided()
        bpy.context.view_layer.update()
        eye, at = AXES @ Vector(eye), AXES @ Vector(at)
        look = (at - eye).normalized()
        right = look.cross(Vector((0, 0, 1))).normalized()
        turn = Matrix((right, right.cross(look), -look)).transposed()
        self.camera.matrix_world = Matrix.Translation(eye) @ turn.to_4x4()
        ahead = Vector((look.x, look.y, 0)).normalized()
        to_sun = (right * 0.55 * sun + Vector((0, 0, 1)) * 0.62 - ahead * 0.62).normalized()
        self.sun.rotation_mode = "QUATERNION"
        self.sun.rotation_quaternion = (-to_sun).to_track_quat("-Z", "Y")
        if self.ground:
            self.ground.hide_render = clear
        self.scene.render.film_transparent = clear
        self.scene.render.resolution_x, self.scene.render.resolution_y = size
        self.scene.render.resolution_percentage = 100
        self.scene.render.filepath = os.path.join(self.folder, name + ".png")
        bpy.ops.render.render(write_still=True)

    def fit(self, things, heading, above, size=(1, 1), room=1.12):
        """Where the camera stands so that `things` fill the picture.

        `heading` 0 stands in front of the car, 90 on its left side. `above` is how far the camera
        looks down. Both are degrees.
        """
        bpy.context.view_layer.update()
        back_to = AXES.inverted()
        points = [
            back_to @ (thing.matrix_world @ Vector(corner))
            for thing in things for corner in thing.bound_box
        ]
        a, b = math.radians(heading), math.radians(above)
        back = Vector((-math.sin(a) * math.cos(b), math.sin(b), -math.cos(a) * math.cos(b)))
        right = Vector((-math.cos(a), 0, math.sin(a)))
        up = back.cross(right)
        wide, high = (math.tan(VIEW / 2) * side / max(size) for side in size)
        at = sum(points, Vector()) / len(points)
        far = 10.0
        for _ in range(12):
            spots = [
                (right.dot(p - at) / (far - back.dot(p - at)), up.dot(p - at) / (far - back.dot(p - at)))
                for p in points
            ]
            xs, ys = [s[0] for s in spots], [s[1] for s in spots]
            at += right * (max(xs) + min(xs)) / 2 * far + up * (max(ys) + min(ys)) / 2 * far
            far *= max((max(xs) - min(xs)) / 2 / wide, (max(ys) - min(ys)) / 2 / high) * room
        return at + back * far, at
