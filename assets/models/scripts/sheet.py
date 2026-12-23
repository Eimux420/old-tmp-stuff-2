"""Puts the pictures of a set together, so the developer can decide by looking.

python sheet.py <folder with the single pictures> [another folder than ../pictures]

Needs Pillow. `pictures_01_kettu.py` makes the single pictures.
"""

import sys

sys.dont_write_bytecode = True

import json
import os
import struct

from PIL import Image, ImageDraw, ImageFont

MODELS = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
INK, SOFT, PAPER, FIELD = "#1E2A35", "#5B6B79", "#FFFFFF", "#D7E3EC"
EDGE, HEAD = 14, 46
NAMES = {
    "wheel_steel": "Wheel", "battery_std": "Battery", "carb_single": "Carburettor",
    "door_l": "Door, left and right", "bonnet_steel": "Bonnet",
    "kettu_shell": "The bare body",
    "corner_front_r": "Front corner, left and right", "axle_rear": "Rear axle", "brakes_rear": "Rear brakes",
    "rack": "Steering rack with column", "heater": "Heater", "dash": "Dashboard", "windscreen": "Windscreen",
    "block_wood": "Wooden block, four of them",
    "block_1300": "Engine block", "pistons_1300": "Pistons", "cam_stock": "Camshaft, with chain and cover", "oilpump": "Oil pump",
    "oilpan": "Oil pan", "headgasket": "Head gasket", "head_1300": "Cylinder head", "seat_front": "Seat, for driver and passenger",
    "engine_stand": "Engine stand",
}
# The pictures get this name, so a new set needs a new one, or its pictures replace the old ones. The number
# is the one in wanted.json and pictures_01_kettu.py.
NUMBER = 5
SET = f"Set {NUMBER}"


def font(size, bold=True):
    return ImageFont.truetype("arialbd.ttf" if bold else "arial.ttf", size)


def words(pen, spot, text, size=26, colour=INK, bold=True, middle=False):
    face = font(size, bold)
    if middle:
        spot = spot[0] - pen.textlength(text, font=face) / 2, spot[1]
    pen.text(spot, text, colour, face)


def paper(wide, high):
    sheet = Image.new("RGB", (round(wide), round(high)), PAPER)
    return sheet, ImageDraw.Draw(sheet)


def all_parts(single):
    """The family picture with a name over each part."""
    picture = Image.open(os.path.join(single, "row.png")).convert("RGB")
    with open(os.path.join(single, "row.json"), encoding="utf-8") as file:
        spots = json.load(file)
    pen = ImageDraw.Draw(picture)
    for name, (x, y) in spots.items():
        label = "Player, 5 studs high" if name == "player" else NAMES[name].split(",")[0]
        words(pen, (x, y - 44), label, 27, middle=True)
    return picture


def on_the_car(single):
    """The parts on the grey test car: open, the engine bay, and four paints."""
    big = [Image.open(os.path.join(single, f"{n}.png")).convert("RGB") for n in ("car_open", "car_engine")]
    small = [Image.open(os.path.join(single, f"car_{k}.png")).convert("RGB") for k in range(4)]
    wide, high = big[0].size
    little = (wide - EDGE) // 2, round((wide - EDGE) // 2 * small[0].height / small[0].width)
    sheet, pen = paper(2 * wide + 3 * EDGE, high + little[1] + 2 * HEAD + 3 * EDGE)
    titles = "Bonnet and doors open. The lamps, the bumpers and other grey things are only for testing", "In the engine bay"
    for k, (title, picture) in enumerate(zip(titles, big)):
        x = EDGE + k * (wide + EDGE)
        words(pen, (x + 4, EDGE + 6), title)
        sheet.paste(picture, (x, EDGE + HEAD))
    top = EDGE + HEAD + high + EDGE
    words(pen, (EDGE + 4, top + 6), "Closed. The game can change the paint to any colour")
    for k, picture in enumerate(small):
        sheet.paste(picture.resize(little, Image.LANCZOS), (EDGE + k * (little[0] + EDGE), top + HEAD))
    return sheet


STEPS = ("1. The block on its stand", "2. Pistons, bolted from below", "3. Camshaft with its chain and cover", "4. Oil pump, from below",
         "5. Oil pan, from below", "6. Head gasket", "7. Cylinder head", "8. The carburettor from set 1 fits too")


def engine_grows(single):
    """The engine on its stand after each part that goes on."""
    first = Image.open(os.path.join(single, "engine_0.png"))
    side = round(first.width * 0.85)
    sheet, pen = paper(4 * (side + EDGE) + EDGE, 2 * (side + HEAD + EDGE) + EDGE)
    for k, title in enumerate(STEPS):
        x, y = EDGE + k % 4 * (side + EDGE), EDGE + k // 4 * (side + HEAD + EDGE)
        words(pen, (x + 4, y + 6), title)
        picture = Image.open(os.path.join(single, f"engine_{k}.png")).convert("RGB").resize((side, side), Image.LANCZOS)
        sheet.paste(picture, (x, y + HEAD))
    return sheet


def the_seats(single):
    """Both seats from the front, and in the car behind the open door."""
    both = [Image.open(os.path.join(single, f"{name}.png")).convert("RGB") for name in ("cabin_in", "cabin_door")]
    sheet, _ = paper(sum(p.width for p in both) + EDGE, both[0].height)
    sheet.paste(both[0], (0, 0))
    sheet.paste(both[1], (both[0].width + EDGE, 0))
    return sheet


def one_picture(name):
    """A picture that needs nothing around it."""
    return lambda single: Image.open(os.path.join(single, name + ".png")).convert("RGB")


def different():
    """The models of this set, without mirror images, like in the pictures."""
    with open(os.path.join(MODELS, "scripts", "wanted.json"), encoding="utf-8") as file:
        return {name: one for name, one in json.load(file)["models"].items()
                if one["set"] == NUMBER and "mirror_of" not in one}


def numbers(pen, left, top):
    """The empty place on the sheet tells how big each part is and how much of its budget it takes."""
    wanted = different()
    columns = (0, 420, 790, 1100)
    for x, title in zip(columns, ("Part", "Wide x high x long, cm", "Triangles", "Bolts")):
        words(pen, (left + x, top), title, 28)
    for k, model in enumerate(wanted):
        size, triangles = measured(model)
        name = NAMES[model].split(",")[0]
        cells = (name, " x ".join(f"{v * 28:.0f}" for v in size),
                 f"{triangles} of {wanted[model]['triangles_at_most']}", str(wanted[model]["bolts"]))
        for x, cell in zip(columns, cells):
            words(pen, (left + x, top + 58 + 46 * k), cell, 27, SOFT, False)


def measured(model):
    """Size and triangles of a finished file, from the text part of the .glb."""
    with open(os.path.join(MODELS, "upload", model + ".glb"), "rb") as file:
        length = struct.unpack("<4sIIII", file.read(20))[3]
        about = json.loads(file.read(length))
    parts = [p for mesh in about["meshes"] for p in mesh["primitives"]]
    places = [about["accessors"][p["attributes"]["POSITION"]] for p in parts]
    low = [min(p["min"][k] for p in places) for k in range(3)]
    high = [max(p["max"][k] for p in places) for k in range(3)]
    triangles = sum(about["accessors"][p["indices"]]["count"] for p in parts) // 3
    return [b - a for a, b in zip(low, high)], triangles


def each_part(single, side=470):
    """Every part from three sides."""
    rows = [(model, NAMES[model]) for model in different()]
    table = max(side, 130 + 46 * len(rows))
    above = len(rows) // 2 * (side + HEAD + EDGE) + EDGE
    sheet, pen = paper(2 * (3 * (side + 6) + EDGE * 2), above + HEAD + table + EDGE)
    for k, (model, title) in enumerate(rows):
        left = EDGE + k % 2 * (3 * (side + 6) + EDGE * 2)
        top = EDGE + k // 2 * (side + HEAD + EDGE)
        words(pen, (left + 4, top + 6), title)
        for view in range(3):
            picture = Image.open(os.path.join(single, f"{model}_{view}.png")).convert("RGBA")
            picture = picture.resize((side, side), Image.LANCZOS)
            field = Image.new("RGB", (side, side), FIELD)
            field.paste(picture, mask=picture.getchannel("A"))
            sheet.paste(field, (left + view * (side + 6), top + HEAD))
    numbers(pen, sheet.width // 2 + EDGE + 30, sheet.height - table + 60)
    return sheet


def main():
    single = sys.argv[1]
    out = sys.argv[2] if len(sys.argv) > 2 else os.path.join(MODELS, "pictures")
    os.makedirs(out, exist_ok=True)
    sheets = {f"{SET}, all parts": all_parts, f"{SET}, on the car": on_the_car, f"{SET}, each part": each_part}
    if NUMBER == 5:
        sheets |= {f"{SET}, the engine on its stand": one_picture("engine_whole"), f"{SET}, the engine grows": engine_grows,
                   f"{SET}, the seats": the_seats}
    for name, make in sheets.items():
        sheet = make(single)
        path = os.path.join(out, name + ".jpg")
        sheet.save(path, quality=90)
        print(path, sheet.size)


if __name__ == "__main__":
    main()
