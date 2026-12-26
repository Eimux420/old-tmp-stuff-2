"""Puts the pictures of the cab's housings beside each other, before and now, so the developer can decide by looking.

python sheet_cab.py <folder with the old pictures of pictures_04_cab.py> <folder with the new ones> [another folder than ../pictures]
"""

import sys

sys.dont_write_bytecode = True

import os

from PIL import Image

from sheet import EDGE, HEAD, MODELS, paper, words

NAME, WIDE = "Set 4, the van, the block in the cab, before and now", 940
# The piece of the larger picture that the developer's own one showed (pictures_04_cab.py says why).
PIECE = (65, 269, 1376, 1270)
ROWS = (("feet", "The driver looks down, from the same place as your picture"), ("pedals", "From the middle seat to the pedals"),
        ("friend_feet", "At the friend's feet, on the other side"))


def main():
    before, now, *rest = sys.argv[1:]
    rows = []
    for name, title in ROWS:
        pair = [Image.open(os.path.join(folder, name + ".png")).convert("RGB") for folder in (before, now)]
        if name == "feet":
            pair = [one.crop(PIECE) for one in pair]
        high = round(WIDE * pair[0].height / pair[0].width)
        rows.append((title, [one.resize((WIDE, high), Image.LANCZOS) for one in pair]))
    sheet, pen = paper(2 * WIDE + 3 * EDGE, sum(pair[0].height + HEAD + EDGE for _, pair in rows) + EDGE)
    y = EDGE
    for title, pair in rows:
        for number, (when, one) in enumerate(zip(("Before", "Now"), pair)):
            x = EDGE + number * (WIDE + EDGE)
            words(pen, (x + 2, y + 6), f"{when}. {title}" if number == 0 else when)
            sheet.paste(one, (x, y + HEAD))
        y += pair[0].height + HEAD + EDGE
    path = os.path.join(rest[0] if rest else os.path.join(MODELS, "pictures"), NAME + ".jpg")
    sheet.save(path, quality=88)
    print(path, sheet.size)


if __name__ == "__main__":
    main()
