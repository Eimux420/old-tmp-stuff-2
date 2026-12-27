"""Puts the pictures of the tools together, so the developer can decide by looking.

python sheet_tools.py <folder with the pictures of pictures_12_tools.py> [another folder than ../pictures]
"""

import sys

sys.dont_write_bytecode = True

import os

from PIL import Image

from sheet import EDGE, HEAD, MODELS, paper, words

# Each sheet: how high its pictures are, and its rows of (file, title).
SHEETS = {
    "Set 12, the wrench, before and now": (582, ((("wheel_blocks", "In the game today: five blocks"), ("wheel", "The new wrench, in the same place")),)),
    "Set 12, the wrench": (640, (
        (("close_front", "From the front"), ("close_side", "From the side"), ("close_back", "From the back"), ("close_head", "The jaws, and the screw that moves one of them")),
        (("wheel_near", "On a wheel nut"), ("wheel_side", "The jaws go around the nut"),))),
}


def row(single, some, high):
    pictures = []
    for name, title in some:
        picture = Image.open(os.path.join(single, name + ".png")).convert("RGB")
        pictures.append((title, picture.resize((round(picture.width * high / picture.height), high), Image.LANCZOS)))
    return pictures


def main():
    single, *rest = sys.argv[1:]
    out = rest[0] if rest else os.path.join(MODELS, "pictures")
    for name, (high, rows) in SHEETS.items():
        rows = [row(single, some, high) for some in rows]
        wide = max(sum(p.width + EDGE for _, p in one) for one in rows) + EDGE
        sheet, pen = paper(wide, len(rows) * (high + HEAD + EDGE) + EDGE)
        for number, one in enumerate(rows):
            x, y = EDGE, EDGE + number * (high + HEAD + EDGE)
            for title, picture in one:
                words(pen, (x + 2, y + 6), title, 24)
                sheet.paste(picture, (x, y + HEAD))
                x += picture.width + EDGE
        path = os.path.join(out, name + ".jpg")
        sheet.save(path, quality=88)
        print(path, sheet.size)


if __name__ == "__main__":
    main()
