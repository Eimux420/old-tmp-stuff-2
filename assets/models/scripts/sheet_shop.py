"""Puts the pictures of `pictures_11_shop.py` and `look_mirja.py` together. python sheet_shop.py <folder with the pictures>"""

import os
import sys

from PIL import Image

WIDE, EDGE = 1300, 12
SHEETS = {
    "the shop from the street": ("street",), "the shop at dusk": ("dusk",), "Mirja behind her counter": ("mirja",), "the counter": ("counter",),
    "the shop inside": ("room", "corner"), "Mirja from all sides": ("mirja.jpg",), "the food": ("food",), "the shop in summer and from behind": ("summer", "back"),
}

for title, names in SHEETS.items():
    pictures = [Image.open(os.path.join(sys.argv[1], name if "." in name else name + ".png")).convert("RGB") for name in names]
    if len(pictures) > 1:
        pictures = [p.resize((WIDE, p.height * WIDE // p.width), Image.LANCZOS) for p in pictures]
    sheet = Image.new("RGB", (max(p.width for p in pictures), sum(p.height for p in pictures) + EDGE * (len(pictures) - 1)), "white")
    y = 0
    for p in pictures:
        sheet.paste(p, (0, y))
        y += p.height + EDGE
    sheet.save(os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "pictures", f"Set 11, {title}.jpg"), quality=88)
