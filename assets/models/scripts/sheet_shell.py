"""Puts the pictures of the body together, so the developer can decide by looking.

python sheet_shell.py <folder with the pictures of look_shell.py> [another folder than ../pictures] [painted]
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
WIDE = 1000


def main():
    single, *rest = sys.argv[1:]
    tiles, name_ = (PAINTED, "painted") if "painted" in rest else (TILES, "in grey")
    rest = [one for one in rest if one != "painted"]
    high = round(WIDE * 8 / 13)
    rows = (len(tiles) + 1) // 2
    sheet, pen = paper(2 * WIDE + 3 * EDGE, rows * (high + HEAD + EDGE) + EDGE)
    for number, (name, title) in enumerate(tiles):
        x, y = EDGE + number % 2 * (WIDE + EDGE), EDGE + number // 2 * (high + HEAD + EDGE)
        words(pen, (x + 2, y + 6), title)
        picture = Image.open(os.path.join(single, name + ".png")).convert("RGB")
        sheet.paste(picture.resize((WIDE, high), Image.LANCZOS), (x, y + HEAD))
    path = os.path.join(rest[0] if rest else os.path.join(MODELS, "pictures"), f"Set 2, the body {name_}.jpg")
    sheet.save(path, quality=88)
    print(path, sheet.size)


main()
