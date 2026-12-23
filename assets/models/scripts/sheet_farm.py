"""Puts the pictures of `pictures_06_farm.py` together. python sheet_farm.py <folder with the pictures>"""

import os
import sys

from PIL import Image

WIDE, EDGE = 1300, 12
SHEETS = {
    "the farm from the gate": ("farm",), "the barn from outside": ("barn_front", "barn_side", "barn_open", "barn_snow"),
    "the barn from inside": ("barn_in", "barn_back", "barn_boxes", "barn_bench"),
    "the house from outside": ("house_front", "house_back", "house_snow", "house_free"),
    "the house from inside": ("house_in", "house_beds", "house_stove"), "the gate and the free farm": ("gate",),
}

for title, names in SHEETS.items():
    pictures = [Image.open(os.path.join(sys.argv[1], name + ".png")).convert("RGB") for name in names]
    wide = WIDE if len(pictures) > 1 else pictures[0].width
    pictures = [p.resize((wide, p.height * wide // p.width), Image.LANCZOS) for p in pictures]
    rows = [pictures[k : k + 2] for k in range(0, len(pictures), 2)]
    sheet = Image.new("RGB", (wide * len(rows[0]) + EDGE * (len(rows[0]) - 1), sum(max(p.height for p in r) for r in rows) + EDGE * (len(rows) - 1)), "white")
    y = 0
    for row in rows:
        for k, p in enumerate(row):
            sheet.paste(p, (k * (wide + EDGE), y))
        y += max(p.height for p in row) + EDGE
    path = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "pictures", f"Set 6, {title}.jpg")
    sheet.save(path, quality=88)
