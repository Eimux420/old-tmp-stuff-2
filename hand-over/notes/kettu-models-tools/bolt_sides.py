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
NEEDS = {"battery": ["bonnet"], "carb": ["bonnet"], "door_l": ["door_l"], "door_r": ["door_r"], "bonnet": ["bonnet"], "wheel_fr": [], "wheel_fl": []}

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
        counts = {(a, u): seen(way(a, u)) for a in range(-180, 180, 5) for u in range(-10, 91, 5)}
        good = [g for g, n in counts.items() if n == len(bolts) and g[1] >= 0]
        bad = [g for g, n in counts.items() if n < len(bolts)]
        level = sum((out for _, out in bolts), Vector()); level.y = 0
        line = f"{name:9} {title}: "
        if good:
            near = np.array([way(*g) for g in good]) @ np.array([way(*b) for b in bad]).T
            room = dict(zip(good, np.degrees(np.arccos(np.clip(near.max(axis=1), -1, 1)))))
            best = max(room, key=room.get)
            line += f"{len(good)} sides, best {best[0]} aside {best[1]} up with {room[best]:.0f} degrees to spare"
        else:
            line += "NO side shows all bolts"
        if level.length > 0.2:
            ahead = math.degrees(math.atan2(level.x, -level.z))
            first = seen(way(ahead - 16, 12)), seen(way(ahead + 16, 12))
            aside = [abs((a - ahead + 180) % 360 - 180) for a, u in good if u <= 70]
            line += f" | {time.time() - START:.0f} s | bolts look to {ahead:.0f}, first view shows {first} of {len(bolts)}, least turn from there {min(aside, default=999):.0f}"
        print(line, flush=True)
        if title.startswith("only") and good:
            for u in range(80, -1, -10):
                row = [a for a, g in good if g == u]
                print(f"      {u:2d} up: {min(row)} to {max(row)}" + (" with gaps" if len(row) != (max(row) - min(row)) / 5 + 1 else "") if row else f"      {u:2d} up: none")
