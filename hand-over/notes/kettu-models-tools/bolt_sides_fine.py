"""Throwaway: from which sides a camera sees all bolts of a part, on the grey test Kettu.
-- <scripts> <upload folder>"""
import json, math, os, sys, time
import numpy as np
sys.dont_write_bytecode = True
here, folder = sys.argv[sys.argv.index("--") + 1:]
sys.path.insert(0, here)
from mathutils import Vector
import check_models as c

START = time.time()
wanted = json.load(open(os.path.join(here, "wanted.json"))); points = json.load(open(os.path.join(folder, "points.json")))
parts = {name: c.Part(os.path.join(folder, name + ".glb")) for name in wanted["models"]}
car, _ = c.grey_kettu()
slots = wanted["slots"]
NEEDS = {"battery": ["bonnet"], "carb": ["bonnet"], "door_l": ["door_l"], "door_r": ["door_r"]}

def way(aside, up):
    """0 looks from the front of the car, 90 from its right side."""
    a, u = math.radians(aside), math.radians(up)
    return Vector((math.sin(a) * math.cos(u), math.sin(u), -math.cos(a) * math.cos(u)))

for name, opened in NEEDS.items():
    for title, open_ones in (("only what is needed open", opened), ("both doors and the bonnet open", ["door_l", "door_r", "bonnet"])):
        things = [*car.values(), *(parts[s["model"]].skin(c.fitted(s, 1.0 if n in open_ones else 0.0)) for n, s in slots.items())]
        matrix = c.fitted(slots[name], 1.0 if name in open_ones else 0.0)
        bolts = [(matrix @ Vector(p["at"]), (matrix.to_3x3() @ Vector(p["out"])).normalized())
                 for n, p in points["models"][slots[name]["model"]]["points"].items() if n.startswith("Bolt")]
        middle = sum((at for at, _ in bolts), Vector()) / len(bolts)
        far = min(9, max(2, 2.6 + 4 * max((at - middle).length for at, _ in bolts)))
        def seen(look):
            place, count = middle + look * far, 0
            for at, out in bolts:
                start = at + out * 0.02
                ray = place - start
                count += out.dot(place - at) > 0 and all(t.ray_cast(start, ray.normalized(), ray.length)[0] is None for t in things)
            return count
        if title.startswith("both"): continue
        def ranges(ok):
            out, run = [], []
            for a in ok + [999]:
                if run and a != run[-1] + 1: out.append(f"{run[0]} to {run[-1]}"); run = []
                run.append(a)
            return ", ".join(out) or "none"
        for scale in (1.0, 0.7, 1.5):
            keep, far = far, far * scale
            print(f"{name}, {far:.1f} studs away")
            for u in ((0, 10, 12, 20, 30, 40, 50, 60, 65, 70) if scale == 1.0 else (20, 65)):
                n = {a: seen(way(a, u)) for a in range(-180, 180)}
                print(f"   {u:2d} up: all from {ranges([a for a in n if n[a] == len(bolts)])} | some from {ranges([a for a in n if 0 < n[a] < len(bolts)])}")
            far = keep
