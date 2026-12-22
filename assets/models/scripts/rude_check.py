"""Makes the pictures for the rude check, which comes before anything goes to Roblox.

python rude_check.py <folder with the single pictures> <empty folder>

Each part gives two pictures with its front, side, back and top: as black shapes and in colour. The
files only have numbers, because a name would tell the helper what to see. The list on the screen
says what is what. Give the black ones and the coloured ones to two different helpers, or the
colour tells them what the black shape is. Ask each only this: "What is the worst thing a stranger
could see in this picture?"

Change whatever looks like a rude sign, a part of a body, a weapon, a drug, blood, a real brand or
a code that a phone can scan.

Needs Pillow. `pictures_01_kettu.py` makes the single pictures (its part "rude").
"""

import sys

sys.dont_write_bytecode = True

import glob
import os

from PIL import Image

VIEWS = ("front", "side", "back", "above")
SIDE, GAP = 480, 20


def black(picture):
    shape = Image.new("RGBA", picture.size, "#000000")
    shape.putalpha(picture.getchannel("A"))
    return shape


def row(pictures):
    sheet = Image.new("RGB", (len(pictures) * (SIDE + GAP) + GAP, SIDE + 2 * GAP), "#FFFFFF")
    for k, picture in enumerate(pictures):
        small = picture.resize((SIDE, SIDE), Image.LANCZOS)
        sheet.paste(small, (GAP + k * (SIDE + GAP), GAP), small.getchannel("A"))
    return sheet


def main():
    single, out = sys.argv[1:3]
    os.makedirs(out, exist_ok=True)
    assert not os.listdir(out), "the folder for the check has to be empty"
    names = sorted(os.path.basename(p)[5:-10] for p in glob.glob(os.path.join(single, "rude_*_front.png")))
    number = 0
    for words, change in (("black shape", black), ("in colour", lambda picture: picture)):
        for name in names:
            views = [Image.open(os.path.join(single, f"rude_{name}_{v}.png")).convert("RGBA") for v in VIEWS]
            number += 1
            row([change(view) for view in views]).save(os.path.join(out, f"{number}.png"))
            print(f"{number}.png is {name}, {words}")


main()
