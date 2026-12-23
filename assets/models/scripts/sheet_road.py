"""Puts the pictures of the road (set 8) into the folder for the developer, as .jpg with plain names.

python sheet_road.py <folder with the .png> <folder for the .jpg> [view,view]
"""

import os
import sys

from PIL import Image

NAMES = {
    "first": "40 Road, first look",
    "trees_near": "41 Trees, near", "trees_far": "42 Trees, far, in winter and in summer",
    "roadside": "43 Snow banks, marker pole and the mouth of a lane", "signs": "44 Road signs", "closed": "45 The closed road",
    "moose": "46 The moose", "road_day": "47 The road in the forest by day", "road_dusk": "48 The road at dusk, in the van's headlights",
}


def main():
    source, target, *rest = sys.argv[1:]
    os.makedirs(target, exist_ok=True)
    for view in rest[0].split(",") if rest else NAMES:
        path = os.path.join(target, NAMES[view] + ".jpg")
        Image.open(os.path.join(source, view + ".png")).convert("RGB").save(path, quality=90)
        print(path)


if __name__ == "__main__":
    main()
