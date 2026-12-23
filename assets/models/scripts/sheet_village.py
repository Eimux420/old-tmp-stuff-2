"""Saves the pictures of `pictures_10_village.py` for the developer and for the repository.

python sheet_village.py <folder with the pictures> [folder for the developer]
"""

import os
import sys

from PIL import Image

NAMES = {
    "first": "60 Village, first look", "street": "61 Village, the street by day", "street_dusk": "62 Village, the street at dusk",
    "kinds": "63 Village, three kinds of houses", "church": "64 Village, the church", "small": "65 Village, the board JOBS and the mailboxes",
    "east": "66 Village, the street to the other side", "summer": "67 Village, the same houses without snow", "room": "68 Village, inside house 3", "first_dusk": "69 Village, first look at dusk",
}
HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

for name, title in NAMES.items():
    path = os.path.join(sys.argv[1], name + ".png")
    if os.path.exists(path):
        picture = Image.open(path).convert("RGB")
        picture.save(os.path.join(HERE, "pictures", f"Set 10, {title.split(', ', 1)[1]}.jpg"), quality=88)
        if len(sys.argv) > 2:
            picture.save(os.path.join(sys.argv[2], title + ".jpg"), quality=90)
