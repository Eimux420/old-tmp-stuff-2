"""Throwaway: whether the first views in Models done.md show all bolts, in the numbers of the Work camera.
-- <scripts> <upload folder>
Sideways and Up are the numbers of _WorkCamera.luau. Step also moves the camera along its own up by
lower * pixel. On a 1080p screen that is 0.04 of the distance, on a small phone 0.12, so a view counts only
if all bolts show with no shift, with 0.04 and with 0.12."""
import json, math, os, sys, time
sys.dont_write_bytecode = True
here, folder = sys.argv[sys.argv.index("--") + 1:]
sys.path.insert(0, here)
from mathutils import Matrix, Vector
import check_models as c

T0 = time.time()
wanted = json.load(open(os.path.join(here, "wanted.json"))); points = json.load(open(os.path.join(folder, "points.json")))
parts = {name: c.Part(os.path.join(folder, name + ".glb")) for name in wanted["models"]}
car, _ = c.grey_kettu(); slots = wanted["slots"]
SHIFTS = (0.0, 0.04, 0.12)

def views(slot, opened, front):
    things = [*car.values(), *(parts[s["model"]].skin(c.fitted(s, opened.get(n, 0.0))) for n, s in slots.items())]
    m = c.fitted(slots[slot], opened.get(slot, 0.0))
    bolts = [(m @ Vector(p["at"]), (m.to_3x3() @ Vector(p["out"])).normalized())
             for n, p in points["models"][slots[slot]["model"]]["points"].items() if n.startswith("Bolt")]
    target = sum((at for at, _ in bolts), Vector()) / len(bolts)
    out = sum((o for _, o in bolts), Vector())
    ahead = 0.0 if front else math.atan2(-out.x, -out.z)
    start = min(9, max(2, 2.6 + 4 * max((at - target).length for at, _ in bolts)))
    def seen(sideways, up, far, shift):
        """How many bolts nothing hides."""
        turned = Matrix.Rotation(ahead + math.radians(sideways), 3, "Y") @ Matrix.Rotation(math.radians(up), 3, "X")
        look = turned @ Vector((0, 0, -far))
        place = target + look + (turned @ Vector((0, 1, 0))) * (shift * far)
        n = 0
        for at, o in bolts:
            s = at + o * 0.02; ray = place - s; unit = ray.normalized()
            n += o.dot(place - at) > 0 and all(t.ray_cast(s, unit, ray.length)[0] is None for t in things)
        return n
    return seen, start, len(bolts), out.normalized(), math.degrees(ahead)


# slot, what stands open, counted from the front, first view, sideways from to, up from to
ROWS = [
    ("wheel_fl", {}, False, (-16, 12), None), ("wheel_fr", {}, False, (-16, 12), None),
    ("wheel_rl", {}, False, (-16, 12), None), ("wheel_rr", {}, False, (-16, 12), None),
    ("bonnet", {"bonnet": 20 / 55}, False, (-16, 12), None), ("bonnet", {"bonnet": 1.0}, False, (-16, 12), None),
    ("door_l", {"door_l": 1.0}, False, (-50, 15), (-75, -45, 5, 20)), ("door_r", {"door_r": 1.0}, False, (50, 15), (45, 75, 5, 20)),
    ("battery", {"bonnet": 1.0}, True, (0, 65), (-60, 60, 60, 70)), ("battery", {"bonnet": 25 / 55}, True, (0, 65), (-60, 60, 60, 70)),
    ("carb", {"bonnet": 1.0}, False, (75, 65), (70, 85, 64, 67)), ("carb", {"bonnet": 1.0}, False, (75, 65), (75, 85, 57, 67)),
    ("carb", {"bonnet": 1.0}, False, (75, 68), None),
]
for slot, opened, front, (s0, u0), box in ROWS:
    seen, start, count, out, ahead = views(slot, opened, front)
    ok = lambda s, u, far=start: all(seen(s, u, far, k) == count for k in SHIFTS)
    dist = [d / 4 for d in range(8, 37) if ok(s0, u0, d / 4)]
    line = f"{slot} open {opened}: view {s0, u0} shows {[seen(s0, u0, start, k) for k in SHIFTS]} of {count} from {start:.2f} studs, all from {min(dist, default=None)} to {max(dist, default=None)} studs"
    room = [next((n - 1 for n in range(1, 60) if not ok(s0 + a * n, u0 + b * n)), 59) for a, b in ((-1, 0), (1, 0), (0, -1), (0, 1))]
    line += f" | room left {room[0]}, right {room[1]}, down {room[2]}, up {room[3]}"
    if box:
        a, b, u1, u2 = box; grid = [(s, u) for s in range(a, b + 1) for u in range(u1, u2 + 1)]; bad = [g for g in grid if not ok(*g)]
        line += f" | sideways {a} to {b}, up {u1} to {u2}: {len(grid) - len(bad)} of {len(grid)}" + (f" not {bad[:8]}" if bad else "")
    print("VIEW", line)
