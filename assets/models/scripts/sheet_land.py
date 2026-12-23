"""Puts the pictures of `pictures_09_land.py` together, and the ten pictures of the ground.

python sheet_land.py <folder with the pictures> [folder for copies with the numbers of the developer]
"""

import os
import sys

sys.dont_write_bytecode = True

from PIL import Image, ImageDraw, ImageFont

from land_shape import STUDS

MODELS = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SHEETS = {"from above": (51, ("above",)), "the road and the far hills": (52, ("road",)), "the frozen stream": (53, ("stream",)),
          "the lake from the village": (54, ("village",)), "the rocks, with snow and without": (55, ("row", "row_bare")),
          "the same road in summer": (56, ("summer",)), "the ten kinds of ground": (57, ())}
NAMES = {"snow_fresh": "Fresh snow", "snow_trodden": "Trodden snow", "snow_packed": "Packed snow on a road", "ice": "Ice", "asphalt": "Asphalt",
         "gravel": "Gravel", "grass": "Grass", "forest_floor": "Forest floor", "peat": "Peat", "sand": "Sand"}


def grounds():
    """Each picture two times two, so that a seam would show."""
    wide, line = 380, 34
    sheet = Image.new("RGB", (5 * (wide + 10) - 10, 2 * (wide + line + 6)), "white")
    pen, font = ImageDraw.Draw(sheet), ImageFont.load_default(20)
    for k, name in enumerate(STUDS):
        one = Image.open(os.path.join(MODELS, "textures", "ground", name + ".png")).resize((wide // 2, wide // 2), Image.LANCZOS)
        x, y = k % 5 * (wide + 10), k // 5 * (wide + line + 6)
        pen.text((x + 2, y + 6), NAMES[name], "#1E2227", font)
        for a in (0, 1):
            for b in (0, 1):
                sheet.paste(one, (x + a * wide // 2, y + line + b * wide // 2))
    return sheet


for title, (number, names) in SHEETS.items():
    if names:
        parts = [Image.open(os.path.join(sys.argv[1], name + ".png")).convert("RGB") for name in names]
        sheet = Image.new("RGB", (parts[0].width, sum(p.height + 10 for p in parts) - 10), "white")
        for k, part in enumerate(parts):
            sheet.paste(part, (0, k * (part.height + 10)))
    else:
        sheet = grounds()
    sheet.save(os.path.join(MODELS, "pictures", f"Set 9, {title}.jpg"), quality=86)
    if len(sys.argv) > 2:
        sheet.save(os.path.join(sys.argv[2], f"{number} Land, {title}.jpg"), quality=88)
