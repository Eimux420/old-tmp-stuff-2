"""Puts the pictures of the van together, so the developer can decide by looking.

python sheet_van.py <folder with the pictures of pictures_04_van.py> [another folder than ../pictures] [grey]
"""

import sys

sys.dont_write_bytecode = True

import os

from PIL import Image

from sheet import EDGE, HEAD, MODELS, paper, words

OUTSIDE = (
    ("front", "From the front, with a player 5 studs high"), ("back", "From the back"),
    ("side", "From the side"), ("nose", "The nose with its two lamps"),
    ("open", "All four doors can open later"), ("lamp", "Lamp, grille and bumper"),
)
INSIDE = (
    ("down", "The driver looks down: gauges, key and choke"), ("dash", "The dashboard from the middle seat"),
    ("door", "In at the driver's door"), ("bay", "From the front seats into the cargo bay"),
    ("box", "From the back doors to the front, with the wooden box"), ("tail", "The back doors"),
)
WIDE = 1000


def tiles(single, some, path):
    high = round(WIDE * 8 / 13)
    sheet, pen = paper(2 * WIDE + 3 * EDGE, (len(some) + 1) // 2 * (high + HEAD + EDGE) + EDGE)
    for number, (name, title) in enumerate(some):
        x, y = EDGE + number % 2 * (WIDE + EDGE), EDGE + number // 2 * (high + HEAD + EDGE)
        words(pen, (x + 2, y + 6), title)
        picture = Image.open(os.path.join(single, name + ".png")).convert("RGB")
        sheet.paste(picture.resize((WIDE, high), Image.LANCZOS), (x, y + HEAD))
    sheet.save(path, quality=88)
    print(path, sheet.size)


def main():
    single, *rest = sys.argv[1:]
    look = " in grey" if "grey" in rest else ""
    rest = [one for one in rest if one != "grey"]
    out = rest[0] if rest else os.path.join(MODELS, "pictures")
    tiles(single, OUTSIDE, os.path.join(out, f"Set 4, the van{look}, outside.jpg"))
    tiles(single, INSIDE, os.path.join(out, f"Set 4, the van{look}, inside.jpg"))
    for name, title in (("seat", "what the driver sees"), ("chase", "from behind, as the game shows it")):
        path = os.path.join(out, f"Set 4, the van{look}, {title}.jpg")
        Image.open(os.path.join(single, name + ".png")).convert("RGB").save(path, quality=90)
        print(path)


if __name__ == "__main__":
    main()
