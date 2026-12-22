"""Puts photos from Studio on one sheet: roblox_sheet2.py <folder> <out.jpg>"""
import sys
from PIL import Image, ImageDraw, ImageFont
folder, out = sys.argv[1:]
WIDE, HIGH, GAP, HEAD = 1100, 660, 14, 46
FULL, LOW = 2 * WIDE + GAP, 470
font = ImageFont.truetype("C:/Windows/Fonts/arialbd.ttf", 27)
photos = [("open", (330, 120, 1530, 840), 0, 0, WIDE, HIGH, "In Roblox Studio, open. The grey blocks are only for the photo"),
          ("bay", (100, 0, 1780, 1008), 1, 0, WIDE, HIGH, "The battery and the carburettor in the engine bay"),
          ("orange", (350, 220, 1450, 880), 0, 1, WIDE, HIGH, "Closed"),
          ("blue", (350, 220, 1450, 880), 1, 1, WIDE, HIGH, "The same parts with another colour, set in Studio"),
          ("hands", (20, 340, 1630, 682), 0, 2, FULL, LOW, "Held by test figures, the way the game will hold them")]
sheet = Image.new("RGB", (FULL + 2 * GAP, 2 * (HIGH + HEAD) + LOW + HEAD + GAP), "white")
draw = ImageDraw.Draw(sheet)
for name, area, column, row, wide, high, words in photos:
    x, y = GAP + column * (WIDE + GAP), row * (HIGH + HEAD)
    photo = Image.open(f"{folder}/{name}.jpg").convert("RGB").crop(area)
    assert abs(photo.width / photo.height / (wide / high) - 1) < 0.01, (name, photo.size, photo.width / photo.height, wide / high)
    sheet.paste(photo.resize((wide, high), Image.LANCZOS), (x, y + HEAD))
    draw.text((x + 4, y + 9), words, "#1F2933", font)
sheet.save(out, quality=88)
print(sheet.size)
