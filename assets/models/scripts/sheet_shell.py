"""Puts the pictures of the grey body together, so the developer can say something before it gets paint.

python sheet_shell.py <folder with the pictures of look_shell.py> [another folder than ../pictures]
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
WIDE = 1000


def main():
    single, *rest = sys.argv[1:]
    high = round(WIDE * 8 / 13)
    rows = (len(TILES) + 1) // 2
    sheet, pen = paper(2 * WIDE + 3 * EDGE, rows * (high + HEAD + EDGE) + EDGE)
    for number, (name, title) in enumerate(TILES):
        x, y = EDGE + number % 2 * (WIDE + EDGE), EDGE + number // 2 * (high + HEAD + EDGE)
        words(pen, (x + 2, y + 6), title)
        picture = Image.open(os.path.join(single, name + ".png")).convert("RGB")
        sheet.paste(picture.resize((WIDE, high), Image.LANCZOS), (x, y + HEAD))
    path = os.path.join(rest[0] if rest else os.path.join(MODELS, "pictures"), "Set 2, the body in grey.jpg")
    sheet.save(path, quality=88)
    print(path, sheet.size)


main()
