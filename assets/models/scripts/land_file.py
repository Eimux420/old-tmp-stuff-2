"""Writes the land into one small file, `upload/land.json`. `docs/specs/land-models.md` says what is in it.

python land_file.py [another file]
"""

import sys

sys.dont_write_bytecode = True

import json
import os

import numpy as np

import land_places
import land_shape as land
import land_today as t

HERE = os.path.dirname(os.path.abspath(__file__))
UPLOAD = os.path.join(os.path.dirname(HERE), "upload")
DIGITS = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz+/"
# The lift is counted in twentieths of a stud.
PARTS = 20


def needed():
    """The points of the sheet that some built piece of land feels."""
    keep = np.zeros((land.COLUMNS, land.ROWS), bool)
    for column, row in t.tiles():
        i, j = (column * t.TILE - land.X0) // land.STEP, (row * t.TILE - land.Z0) // land.STEP
        keep[max(i - 1, 0) : i + 10, max(j - 1, 0) : j + 10] = True
    return keep


def pack():
    keep = needed()
    lift = np.where(keep, np.round(land.lift() * PARTS), 0).astype(int)
    letters = np.where(keep, land.kinds(), "F")
    rows = range(land.ROWS)
    return {
        "about": "The land of Frostvik, made by land_file.py. Do not change it by hand.",
        "x": land.X0, "z": land.Z0, "step": land.STEP, "columns": land.COLUMNS, "rows": land.ROWS, "parts": PARTS,
        "lift": ["".join(DIGITS[v // 64] + DIGITS[v % 64] for v in lift[:, j]) for j in rows],
        "ground": ["".join(letters[:, j]) for j in rows],
        "grounds": land.KINDS,
        "streams": [{"name": name, "half": land.HALF, "bank": land.BANK, "points": points.tolist()} for name, points in land.streams().items()],
        "rocks": [list(row) for row in land_places.rocks()],
        "hills": [list(row) for row in land_places.hills()] if hasattr(land_places, "hills") else [],
    }


def text(made):
    """One line for each row of the map, so that a change can be read in Git."""
    lines = []
    for key, value in made.items():
        if isinstance(value, list):
            lines.append(f'"{key}": [\n' + ",\n".join("\t" + json.dumps(row, separators=(",", ":")) for row in value) + "\n]")
        else:
            lines.append(f'"{key}": {json.dumps(value)}')
    return "{\n" + ",\n".join(lines) + "\n}\n"


if __name__ == "__main__":
    path = sys.argv[1] if len(sys.argv) > 1 else os.path.join(UPLOAD, "land.json")
    with open(path, "w", encoding="utf-8", newline="\n") as file:
        file.write(text(pack()))
    print(f"{os.path.basename(path)}: {os.path.getsize(path) / 1024:.0f} kB")
