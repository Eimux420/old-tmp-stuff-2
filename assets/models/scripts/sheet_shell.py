"""Puts the pictures of the body, or of the car on the first day, together, so the developer can decide by looking.

python sheet_shell.py <folder with the pictures of look_shell.py> [another folder than ../pictures] [painted] [day] [grey]
"""

import sys

sys.dont_write_bytecode = True

import os

from PIL import Image

from sheet import EDGE, HEAD, MODELS, paper, words

TILES = (
    ("arrival", "On the first day, on its wooden blocks"), ("later", "With simple lamps and bumpers, which come later"),
    ("back", "From the back"), ("side", "From the side"),
    ("bay", "Through the open bonnet"), ("cabin", "Inside, with the left door off"),
)
PAINTED = (
    ("arrival", "On the first day, on its wooden blocks"), ("later", "With simple lamps and bumpers, which come later"),
    ("back", "From the back"), ("side", "From the side"),
    ("bay", "Through the open bonnet"), ("cabin", "Inside, with the left door off"),
    ("seat", "From the back seat to the front"), ("rear_seat", "From the front to the back. The seats come later"),
)
DAY = (
    ("arrival", "On the first day, on its wooden blocks"), ("first_corner", "A front corner: disc brake, strut and spring"),
    ("first_rear", "A rear brake on the axle"), ("below", "From below: the rear axle on its springs"),
    ("first_bay", "The engine bay: tops of the struts and the steering rack"), ("gauges", "What the driver sees"),
    ("legs", "Under the dashboard: heater and steering column"), ("later", "With wheels, bonnet and doors on"),
)
WIDE = 1000


def main():
    single, *rest = sys.argv[1:]
    tiles, name_ = (PAINTED, "painted") if "painted" in rest else (TILES, "in grey")
    title_ = f"Set 2, the body {name_}"
    if "day" in rest:
        tiles, title_ = DAY, "Set 3, the first day" + (", parts in grey" if "grey" in rest else "")
    rest = [one for one in rest if one not in ("painted", "day", "grey")]
    high = round(WIDE * 8 / 13)
    rows = (len(tiles) + 1) // 2
    sheet, pen = paper(2 * WIDE + 3 * EDGE, rows * (high + HEAD + EDGE) + EDGE)
    for number, (name, title) in enumerate(tiles):
        x, y = EDGE + number % 2 * (WIDE + EDGE), EDGE + number // 2 * (high + HEAD + EDGE)
        words(pen, (x + 2, y + 6), title)
        picture = Image.open(os.path.join(single, name + ".png")).convert("RGB")
        sheet.paste(picture.resize((WIDE, high), Image.LANCZOS), (x, y + HEAD))
    path = os.path.join(rest[0] if rest else os.path.join(MODELS, "pictures"), title_ + ".jpg")
    sheet.save(path, quality=88)
    print(path, sheet.size)


main()
