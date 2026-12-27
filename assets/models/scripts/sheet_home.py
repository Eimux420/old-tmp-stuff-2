"""Puts the pictures of `pictures_13_home.py` together. python sheet_home.py <folder with the pictures> [try or another folder than ../pictures]

`try` only joins the pictures of single pieces that lie there into one, to look at while modelling.
"""

import sys

sys.dont_write_bytecode = True

import glob
import os

from PIL import Image

from sheet import EDGE, MODELS, paper, words

WIDE = 1300
ROOMS = {
    "the house from above": ("above",), "the kitchen": ("kitchen", "table"), "the living room": ("living", "sofa"),
    "the bedrooms": ("owner", "friends", "wall"),
    "beside the front door": ("door",), "the house in the evening": ("evening_sofa", "evening"),
}
# Every piece with its words, in the order of the list. What hangs on a wall comes last.
PIECES = {
    "kitchen_bench": "Kitchen bench with a sink", "kitchen_table": "Table with four chairs", "sofa": "Sofa with a blanket", "fridge": "Fridge",
    "dresser": "Dresser", "wardrobe": "Wardrobe, two of them",
    "sideboard": "Sideboard", "house_radio": "Radio", "bedside": "Bedside table, three of them", "bookshelf": "Bookshelf with an empty shelf",
    "writing_desk": "Writing desk",
    "small_rug": "Small rug, two of them", "boots": "Boots, a pair for each bed", "kitchen_shelf": "Wall shelf with pans", "house_phone": "Phone",
}
WALL = {"photo_crew": "Halvor and his crew of 1979", "photo_kettu": "Halvor's Kettu", "ice_cup_pennant": "Pennant of the Ice Cup",
        "calendar_1995": "Calendar from Mirja's shop"}


def load(folder, name):
    return Image.open(os.path.join(folder, name + ".png")).convert("RGB")


def below(pictures):
    """Pictures of the same width under each other."""
    pictures = [p.resize((WIDE, p.height * WIDE // p.width), Image.LANCZOS) for p in pictures] if len(pictures) > 1 else pictures
    sheet, _ = paper(pictures[0].width, sum(p.height + EDGE for p in pictures) - EDGE)
    y = 0
    for p in pictures:
        sheet.paste(p, (0, y))
        y += p.height + EDGE
    return sheet


def joined(pictures, columns, names=()):
    """Pictures of one size in rows, each with its name below."""
    wide, high = pictures[0].size
    foot = 40 if names else 0
    rows = -(-len(pictures) // columns)
    sheet, pen = paper(columns * (wide + EDGE) - EDGE, rows * (high + foot + EDGE) - EDGE)
    for k, picture in enumerate(pictures):
        x, y = k % columns * (wide + EDGE), k // columns * (high + foot + EDGE)
        sheet.paste(picture, (x, y))
        if names:
            words(pen, (x + wide / 2, y + high + 7), names[k], 24, middle=True)
    return sheet


def main():
    folder, *rest = sys.argv[1:]
    if rest == ["try"]:
        paths = sorted(glob.glob(os.path.join(folder, "one_*.png")))
        joined([Image.open(p).convert("RGB") for p in paths], 2 if len(paths) < 5 else 4).save(os.path.join(folder, "try.jpg"), quality=88)
        return
    out = rest[0] if rest else os.path.join(MODELS, "pictures")
    sheets = {title: below([load(folder, name) for name in names]) for title, names in ROOMS.items()}
    small = lambda name, k: load(folder, f"one_{name}_{k}").resize((456, 372), Image.LANCZOS)
    sheets["each piece of furniture"] = joined([small(name, 0) for name in PIECES], 5, list(PIECES.values()))
    sheets["the photos, the pennant and the calendar"] = joined([load(folder, f"one_{name}_0") for name in WALL], 2, list(WALL.values()))
    for title, sheet in sheets.items():
        path = os.path.join(out, f"Set 13, {title}.jpg")
        sheet.save(path, quality=88)
        print(f"{os.path.basename(path)}: {sheet.width} x {sheet.height}, {os.path.getsize(path) // 1024} kB")


if __name__ == "__main__":
    main()
