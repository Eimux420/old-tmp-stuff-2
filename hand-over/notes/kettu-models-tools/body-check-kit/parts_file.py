"""Writes the triangles of every finished part in its slot, closed, in the car's axes."""
import sys
sys.dont_write_bytecode = True
import json, os
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "frozen", "assets", "models", "scripts"))
import numpy as np
import shared
from check_models import Part, fitted, MODELS
wanted = json.load(open(os.path.join(HERE, "frozen", "assets", "models", "scripts", "wanted.json"), encoding="utf-8"))
shared.empty_scene()
table = {}
for slot, one in wanted["slots"].items():
    part = Part(os.path.join(MODELS, "upload", one["model"] + ".glb"))
    matrix = fitted(one)
    for name, mesh in part.meshes.items():
        points = [matrix @ p for p in mesh["points"]]
        table[f"{slot}.{name}"] = np.array([[tuple(points[i]) for i in t] for t in mesh["triangles"]])
    print(slot, one)
np.savez(os.path.join(HERE, "parts_closed.npz"), **table)
print({k: v.shape for k, v in table.items()})
