"""Pictures of the village (set 10).

bash blender.sh -b --factory-startup -P pictures_10_village.py -- <folder> [view,view] [folder with the files]
"""

import sys

sys.dont_write_bytecode = True

import math
import os

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy
from mathutils import Matrix

import part_village_houses
from check_models import fitted
from pictures import Stage, dress, place, plain
from pictures_01_kettu import UPLOAD, Parts
from pictures_06_farm import PHONE, WIDE, Files
from shared import box, empty_scene, linear, make_mesh, surface_of

VAN = "#7FA3AD"
# View: picture size, eye, target, angle, sun, whether it is dusk
VIEWS = {
    "first": (PHONE, (7, 7.0, -66), (2, 7.8, 0), 60, -1, False),
    "first_dusk": (PHONE, (7, 7.0, -66), (2, 7.8, 0), 60, -1, True),
    "street": (PHONE, (-46, 9.0, 3), (-200, 22.0, -8), 66, 1, False),
    "street_dusk": (PHONE, (-46, 9.0, 3), (-200, 22.0, -8), 66, 1, True),
    "east": (PHONE, (60, 9.0, 0), (200, 12.0, 0), 62, -1, False),
    "church": (WIDE, (-146, 8.0, 26), (-216, 41.0, -66), 62, 1, False),
    "church_side": (WIDE, (-330, 26.0, -150), (-214, 34.0, -76), 52, 1, False),
    "kinds": (WIDE, (0, 12, -88), (0, 9.5, 0), 62, -1, False),
    "summer": (WIDE, (0, 26, -92), (0, 9.5, 0), 62, -1, False),
    "backs": (WIDE, (0, 14, 88), (0, 9.5, 0), 62, 1, False),
    "small": (WIDE, (-1.5, 6.2, -26), (-2.0, 5.0, 0), 62, -1, False),
    "room": (WIDE, (12, 5.6, 8.0), (-6, 4.4, -8), 74, 1, False),
}


class Village(Files):
    """The models of the village, with warm windows."""

    def __init__(self, folder, is_dusk):
        super().__init__(folder)
        self.is_dusk = is_dusk

    def add(self, model, matrix=None, colour="#FFFFFF"):
        made = super().add(model, matrix, colour)
        for thing in made:
            if thing.name.startswith("Glow"):
                dress(thing, warm(3.0 if self.is_dusk else 1.0))
        return made

    def house(self, number, where, snow=True):
        name = f"house_{number}"
        size, _, _, colour, has_room = part_village_houses.HOUSES[name]
        self.add(name, where, colour)
        if has_room:
            self.add("home_door", where @ place(0, 4.4, 0.5 - size[2] / 2))
        if snow:
            self.add(name + "_snow", where)

    def mailbox(self, number, where, snow=True):
        for name in ("mailbox", f"mailbox_number_{number}", *(("mailbox_snow",) if snow else ())):
            self.add(name, where)

    def lamp(self, where, snow=True):
        self.add("street_lamp", where)
        if snow:
            self.add("street_lamp_snow", where)
        if self.is_dusk:
            spot = where @ Matrix.Translation((0, 13.6, -4.6))
            shine(spot.translation, 9000, "SPOT")


def warm(strength):
    made = plain("#FFD08A", 0.5)
    made = made.copy()
    surface = surface_of(made)
    surface.inputs["Base Color"].default_value = linear("#000000")
    surface.inputs["Emission Color"].default_value, surface.inputs["Emission Strength"].default_value = linear("#FFC477"), min(strength, 1.6)
    return made


def shine(at, strength, kind="POINT", size=0.4):
    light = bpy.data.lights.new("Lamp", kind)
    light.energy, light.color, light.shadow_soft_size = strength, (1.0, 0.72, 0.42), size
    if kind == "SPOT":
        light.spot_size, light.spot_blend = math.radians(120), 0.6
    thing = bpy.data.objects.new("Lamp", light)
    bpy.context.scene.collection.objects.link(thing)
    # A spot in Blender looks down by itself, and so it does here.
    thing.matrix_world = Matrix.Translation((at[0], -at[2], at[1]))
    return thing


def van(where):
    parts = Parts()
    for name in ("van_body", "van_inside"):
        for thing in parts.add(name, where, VAN):
            thing.hide_render = False
    for slot in parts.wanted["van"]["slots"].values():
        parts.add(slot["model"], where @ fitted(slot), VAN)


def dusk(stage):
    """The blue hour: little light, and all of it from the sky."""
    nodes = stage.scene.world.node_tree.nodes
    plain_sky = [n for n in nodes if n.type == "BACKGROUND" and not n.inputs["Color"].is_linked][0]
    light = [n for n in nodes if n.type == "BACKGROUND" and n.inputs["Color"].is_linked][0]
    plain_sky.inputs["Color"].default_value = linear("#3C5270")
    tint = nodes.new("ShaderNodeMix")
    links = stage.scene.world.node_tree.links
    tint.data_type, tint.blend_type = "RGBA", "MULTIPLY"
    tint.inputs["Factor"].default_value = 1.0
    source = light.inputs["Color"].links[0].from_socket
    links.new(source, tint.inputs["A"])
    tint.inputs["B"].default_value = linear("#8FA9DC")
    links.new(tint.outputs["Result"], light.inputs["Color"])
    light.inputs["Strength"].default_value = 0.32
    stage.sun.data.energy = 0.0


def first(files, stage):
    where = place(-14, 0, 6, 14)
    files.house(3, where)
    files.lamp(place(14, 0, -5, 50))
    files.mailbox(3, place(3, 0, -20, 12))
    van(place(26, 0, -17, 105))
    stage.player(-1, -23, 25)


# Where things stand beside the street, as in `_Village.luau`: studs to the west, the side (1 is the right one for somebody who
# drives west), and studs from the middle of the street. In the picture the street is straight and runs along x.
STAND = {1: (-262, -1, 50), 2: (-168, 1, 52), 3: (-120, -1, 48), 4: (112, -1, 50), 5: (236, -1, 52), 6: (318, 1, 50)}
CHURCH, BOARD = (214, 1, 84), (28, 1, 34)
# The garden fence stands so far from the middle of the street, and leaves the way to the door open.
FENCE_OFF, WAY = 26, 7


def beside(west, side, off, y=0.0):
    return place(-west, y, -side * off, 180 if side > 0 else 0)


def fence(files, where, snow=True, steps=3):
    """Some steps of fence on each side of the way to a door."""
    for start in (WAY, -WAY - 10 * steps):
        for k in range(steps):
            for name in ("fence_garden", "fence_garden_snow") if snow else ("fence_garden",):
                files.add(name, where @ place(start + 10 * k, 0, 0))
        for name in ("fence_garden_post", "fence_garden_post_snow") if snow else ("fence_garden_post",):
            files.add(name, where @ place(start + 10 * steps, 0, 0))


def slab(name, low, high, code):
    dress(make_mesh(name, [box(name, low, high, "road")], None, "road"), plain(code, 0.95))


def street(files, stage):
    slab("Road", (-420, -1, -11), (420, 0.04, 11), "#C6D1DB")
    for k, z in enumerate((-7.6, -3.4, 3.4, 7.6)):
        slab(f"Track{k}", (-420, -1, z - 0.8), (420, 0.06, z + 0.8), "#B4C1CD")
    for number, spot in STAND.items():
        files.house(number, beside(*spot))
        west, side, _ = spot
        # Seven studs to the west of the way to the door
        files.mailbox(number, beside(west + 7, side, 21))
        fence(files, beside(west, side, FENCE_OFF))
    for name in ("church", "church_snow"):
        files.add(name, beside(*CHURCH), "#EEECE4")
    for name in ("job_board", "job_board_snow"):
        files.add(name, beside(*BOARD))
    side = -1
    for west in range(-330, 331, 60):
        side = -side
        files.lamp(beside(west, side, 18))
    van(place(-88, 0, -5.5, 90))
    stage.player(-104, 13, -70)


def kinds(files, stage, snow=True):
    for number, x, turn in ((1, 40, -10), (2, 0, 0), (3, -40, 10)):
        files.house(number, place(x, 0, 0, turn), snow)
        fence(files, place(x, 0, -26), snow, 1)
    files.mailbox(2, place(7, 0, -31), snow)
    stage.player(-3, -30, 20)


def small(files, stage):
    files.add("job_board", place(6.5, 0, 0, -6))
    files.add("job_board_snow", place(6.5, 0, 0, -6))
    for n in range(1, 7):
        files.mailbox(n, place(-3.0 - 2.3 * (n - 1), 0, -1.0, 8))
    stage.player(0.6, 1.5)


def room(files, stage):
    files.house(3, place())
    files.add("house_lamp", place(0, 10.6, 0))
    shine((0, 8.2, 0), 1500)


SCENES = {"first": first, "first_dusk": first, "street": street, "street_dusk": street, "east": street, "church": street, "church_side": street,
          "kinds": kinds, "summer": lambda files, stage: kinds(files, stage, False), "backs": kinds, "small": small, "room": room}


def main():
    folder, *rest = sys.argv[sys.argv.index("--") + 1 :]
    upload = rest[1] if len(rest) > 1 else UPLOAD
    for name in rest[0].split(",") if rest and rest[0] != "all" else VIEWS:
        size, eye, at, angle, sun, is_dusk = VIEWS[name]
        empty_scene()
        stage, files = Stage(folder), Village(upload, is_dusk)
        SCENES[name](files, stage)
        if is_dusk:
            dusk(stage)
        stage.camera.data.angle = math.radians(angle)
        stage.shoot(name, size, eye, at, sun=sun)
    print("DONE")


if __name__ == "__main__":
    main()
