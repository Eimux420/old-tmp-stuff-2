"""Checks the land (set 9): the file with its shape, the rocks, the far hills and the pictures of the ground.

python check_land.py [folder with the MapSystem of the game]

It needs no Blender. The numbers in `wanted_land.json` are typed in, never taken from the scripts that build the models.
"""

import sys

sys.dont_write_bytecode = True

import json
import os
import struct
import subprocess
import tempfile

import numpy as np
from PIL import Image

import land_file
import land_shape as land
import land_today as t

HERE = os.path.dirname(os.path.abspath(__file__))
MODELS = os.path.dirname(HERE)
UPLOAD = os.path.join(MODELS, "upload")
GAME = os.path.join(HERE, *[".."] * 4, "cold-start-order-1", "places", "main", "src", "ServerScriptService", "Modules", "Systems", "Gameplay", "MapSystem")
# A driver's eyes, or the camera behind the car, over the road
EYE = 9
bad = []


def say(fine, words):
    print("ok " if fine else "NO ", words)
    if not fine:
        bad.append(words)


# ---------- the shape ----------


def shape(game):
    with open(os.path.join(UPLOAD, "land.json"), encoding="utf-8") as file:
        raw = file.read()
    say(raw == land_file.text(land_file.pack()), f"land.json is what the scripts make, {len(raw) / 1024:.0f} kB")
    made = json.loads(raw)
    with tempfile.TemporaryDirectory() as folder:
        # The game's own code, once as it is and once with the new land
        for number, more in enumerate(([], [os.path.join(UPLOAD, "land.json")])):
            path = os.path.join(folder, f"{number}.txt")
            subprocess.run(["lune", "run", "land_truth.luau", game, path, *more], cwd=HERE, check=True, capture_output=True)
        old = np.loadtxt(os.path.join(folder, "0.txt"), usecols=range(6))
        new = np.loadtxt(os.path.join(folder, "1.txt"), usecols=range(6))
        ground = np.loadtxt(os.path.join(folder, "1.txt"), usecols=[6], dtype=str)
    x, z, d, inland = new[:, 0], new[:, 1], new[:, 2], new[:, 3]
    keys = set(t.tiles())
    built = np.array([(int(a // 256), int(b // 256)) in keys for a, b in zip(x, z)])
    say(np.abs(t.base_height(x, z, True) - old[:, 4]).max() < 0.001, f"my numbers of today's land are the game's, at {len(x)} places")
    say(np.abs(land.height(x, z) - new[:, 4])[built].max() < 0.001, f"land_reader.luau in the game's code makes the same new land, at {built.sum()} places")
    plain = t.base_height(x, z)
    near = built & (d < land.KEEP)
    say(near.sum() > 150 and np.abs(new[:, 4] - plain)[near].max() < 0.0001, f"up to {land.KEEP} studs from a road, a farm or the village nothing moves, at {near.sum()} places")
    grey = np.abs(old[:, 4] - plain)[near].max()
    say(grey < 0.0001, "and today's hills don't reach there either, so it is the height of today")
    lake = inland < 0
    say(np.abs(new[:, 4] - old[:, 4])[lake].max() < 0.0001, f"the bottom of the lake stays, at {lake.sum()} places")
    say(set(ground) <= {"ForestFloor", "Field", "Bog", "Shore"}, f"every kind of ground is known: {sorted(set(ground))}")
    # Each metre of every road, lane, plot and of the village, closer than any random place gets
    lines = [step[0] + side * np.array((-step[1][1], step[1][0])) for _, steps in t.road_steps().values() for step in steps for side in (-30, -15, 0, 15, 30)]
    boxes = [(m[0] + a * s[0] / 2, m[1] + b * s[1] / 2) for m, s in (t.VILLAGE, *((p[0], p[1]) for p in t.PLOTS)) for a in np.linspace(-1, 1, 25) for b in np.linspace(-1, 1, 25)]
    px, pz = np.array([*lines, *boxes]).T
    say(np.abs(land.height(px, pz) - t.base_height(px, pz)).max() == 0, f"all roads, plots and the village: {len(px)} places without any change")
    say(max(r for _, r in keys) * 256 + 256 <= -2300, "the test grounds around 0, 0 are no part of this land")


def grid():
    """The height every 8 studs, and where land is built."""
    xs, zs = np.arange(-17 * 256, 5 * 256, 8) + 4.0, np.arange(-28 * 256, -8 * 256, 8) + 4.0
    x, z = np.meshgrid(xs, zs, indexing="ij")
    built = np.zeros(x.shape, bool)
    for column, row in t.tiles():
        i, j = (column + 17) * 32, (row + 28) * 32
        built[i : i + 32, j : j + 32] = True
    return x, z, land.height(x, z), built, t.get_inland(x, z)


def look():
    x, z, high, built, inland = grid()
    dry = built & (inland > 0)
    gx, gz = np.gradient(high, 8.0)
    slope = np.degrees(np.arctan(np.hypot(gx, gz)))
    say(high[dry].min() > t.ICE and high[dry].max() < 125, f"the land lies between {high[dry].min():.1f} and {high[dry].max():.1f} studs, over the ice and far under the walls")
    say(np.percentile(slope[dry], 99) < 35 and slope[dry].max() < 60, f"half of it is flatter than {np.median(slope[dry]):.0f} degrees, 99 of 100 places flatter than {np.percentile(slope[dry], 99):.0f}, the steepest {slope[dry].max():.0f}")
    for name, rows in land.streams().items():
        down = np.diff(rows[:, 2])
        far = t.get_distance(rows[:, 0], rows[:, 1]).min()
        say(down.max() <= 0 and rows[-1, 2] <= land.MOUTH + 0.01 and far > 70, f"{name} only runs down, from {rows[0, 2]} to {rows[-1, 2]}, and stays {far:.0f} studs from every road and farm")
    # From the road, can somebody look over the edge of the land?
    steps = [s for s in t.road_steps()["Loop"][1][::12]]
    eyes = np.array([s[0] for s in steps])
    turn = np.radians(np.arange(0, 360, 3))
    far = np.arange(12, 2400, 12)
    best = np.full((len(eyes), len(turn)), -1.0)
    state = np.zeros(best.shape, int)  # 0 on land, 1 over its edge, 2 out on the lake
    eye = t.base_height(eyes[:, 0], eyes[:, 1]) + EYE
    for distance in far:
        i = ((eyes[:, :1] + distance * np.sin(turn) + 17 * 256) // 8).astype(int)
        j = ((eyes[:, 1:] + distance * np.cos(turn) + 28 * 256) // 8).astype(int)
        inside = (i >= 0) & (j >= 0) & (i < high.shape[0]) & (j < high.shape[1])
        i, j = np.clip(i, 0, high.shape[0] - 1), np.clip(j, 0, high.shape[1] - 1)
        on = inside & built[i, j]
        state = np.where((state == 0) & (inland[i, j] < 0) & inside, 2, state)
        state = np.where((state == 0) & ~on, 1, state)
        angle = (high[i, j] - eye[:, None]) / distance
        best = np.where(on, np.maximum(best, angle), best)
    over = (state == 1) & (best < 0)
    # Straight ahead at the two ends of the road stands a wall of snow with a sign.
    say(over.mean() < 0.02, f"from the road the land hides its own edge in {100 * (1 - over.sum() / max((state == 1).sum(), 1)):.1f} of 100 looks")
    if over.any():
        rows, ways = np.nonzero(over)
        print("    open at", sorted({(round(steps[r][2]), int(np.degrees(turn[w]))) for r, w in zip(rows, ways)})[:14])


# ---------- the models ----------


def read_glb(path):
    """The meshes of a .glb: places, normals, places on the picture, corners and the name of the material."""
    with open(path, "rb") as file:
        data = file.read()
    length = struct.unpack("<I", data[12:16])[0]
    words, body = json.loads(data[20 : 20 + length]), data[28 + length :]
    kinds = {5126: np.float32, 5123: np.uint16, 5125: np.uint32, 5121: np.uint8}

    def numbers(k):
        about = words["accessors"][k]
        view = words["bufferViews"][about["bufferView"]]
        wide = {"SCALAR": 1, "VEC2": 2, "VEC3": 3}[about["type"]]
        start = view.get("byteOffset", 0) + about.get("byteOffset", 0)
        return np.frombuffer(body, kinds[about["componentType"]], about["count"] * wide, start).reshape(-1, wide)

    made = {}
    for node in words["nodes"]:
        assert not {"translation", "rotation", "scale"} & set(node), f"{path}: {node['name']} is moved"
        (part,) = words["meshes"][node["mesh"]]["primitives"]
        at = part["attributes"]
        made[node["name"]] = (numbers(at["POSITION"]), numbers(at["NORMAL"]), numbers(at["TEXCOORD_0"]), numbers(part["indices"]).reshape(-1, 3).astype(int),
                              words["materials"][part["material"]]["name"], words["materials"][part["material"]].get("doubleSided", False))
    return made


def stones(place, corners):
    """The closed bodies of a mesh, in the order of the file, each as its triangles."""
    _, number = np.unique(np.round(place, 3), axis=0, return_inverse=True)
    label = np.arange(number.max() + 1)
    faces = number.ravel()[corners]
    while True:
        least = label[faces].min(1)
        new = label.copy()
        for k in range(3):
            np.minimum.at(new, faces[:, k], least)
        if (new == label).all():
            break
        label = new
    names = label[faces[:, 0]]
    _, first = np.unique(names, return_index=True)
    return [corners[names == names[k]] for k in sorted(first)]


def covered(rock, snow):
    """The snow on a stone is a bigger copy of it. So no corner of the stone may lie outside of a side of its own snow."""
    one, two = stones(rock[0], rock[3]), stones(snow[0], snow[3])
    if len(one) != len(two):
        return False
    for body, cap in zip(one, two):
        corners = rock[0][np.unique(body)].astype(float)
        a, b, c = (snow[0][cap[:, k]].astype(float) for k in range(3))
        way = np.cross(b - a, c - a)
        way /= np.linalg.norm(way, axis=1)[:, None]
        if ((corners @ way.T - (a * way).sum(1)).max(0) > -0.03).any():
            return False
    return True


def models():
    with open(os.path.join(HERE, "wanted_land.json"), encoding="utf-8") as file:
        wanted = json.load(file)
    with open(os.path.join(UPLOAD, "land_points.json"), encoding="utf-8") as file:
        points = json.load(file)["models"]
    say(set(points) == set(wanted["models"]), f"land_points.json has the {len(points)} models of the list")
    weight = {}
    for name, about in wanted["models"].items():
        made, wrong = read_glb(os.path.join(UPLOAD, name + ".glb")), []
        if sorted(made) != sorted(about["meshes"]):
            wrong.append(f"meshes {sorted(made)}")
        weight[name] = sum(len(m[3]) for m in made.values())
        if weight[name] > about["triangles_at_most"]:
            wrong.append(f"{weight[name]} triangles")
        every = np.vstack([m[0] for m in made.values()])
        low, high = every.min(0), every.max(0)
        for k, axis in enumerate("xyz"):
            if low[k] < about["low"][k] - 0.01 or high[k] > about["high"][k] + 0.01 or np.ptp(every[:, k]) < 0.8 * (about["high"][k] - about["low"][k]):
                wrong.append(f"{axis} from {low[k]:.1f} to {high[k]:.1f}")
        for mesh, (place, normal, uv, corners, sheet, both) in made.items():
            if sheet not in about["sheets"] or both:
                wrong.append(f"{mesh} has the sheet {sheet}, both sides {both}")
            if uv.min() < 0 or uv.max() > 1:
                wrong.append(f"{mesh} leaves its sheet")
            a, b, c = (place[corners[:, k]] for k in range(3))
            way = np.cross(b - a, c - a)
            if (np.linalg.norm(way, axis=1) < 1e-5).any():
                wrong.append(f"{mesh} has an empty triangle")
            if ((way * normal[corners].mean(1)).sum(1) <= 0).any():
                wrong.append(f"{mesh} has a face the wrong way round")
            if about.get("open") != "back":
                # Every edge has two faces, but for the rims at the foot, which have to lie in the ground.
                key = np.round(place, 3)
                _, number = np.unique(key, axis=0, return_inverse=True)
                edges = np.sort(np.vstack([number.ravel()[corners[:, [k, (k + 1) % 3]]] for k in range(3)]), 1)
                pairs, count = np.unique(edges, axis=0, return_counts=True)
                _, first = np.unique(number.ravel(), return_index=True)
                rim = place[first][pairs[count == 1]]
                if mesh == "Rock" and len(rim) and rim[..., 1].max() > 0.1:
                    wrong.append(f"{mesh} is open at {rim[..., 1].max():.1f} studs")
            if mesh == "Snow" and not covered(made["Rock"], made["Snow"]):
                wrong.append("a corner of the rock looks out of the snow")
            middle = (place.min(0) + place.max(0)) / 2
            if np.abs(middle - points[name]["meshes"][mesh]["middle"]).max() > 0.001:
                wrong.append(f"{mesh} is not where land_points.json says")
        say(not wrong, f"{name}: {weight[name]} triangles, {np.ptp(every, 0).round(1).tolist()} studs" + ("" if not wrong else ". " + ", ".join(wrong)))
    with open(os.path.join(UPLOAD, "land.json"), encoding="utf-8") as file:
        there = json.load(file)
    for kind in ("rocks", "hills"):
        rows = there[kind]
        say(all(r[0] in weight for r in rows), f"the {len(rows)} {kind} on the map have together {sum(weight.get(r[0], 0) for r in rows)} triangles")
    x, y, z = (np.array([r[k] for r in there["rocks"]]) for k in (1, 2, 3))
    size = np.array([r[5] * wanted["models"][r[0]]["high"][0] for r in there["rocks"]])
    d = t.get_distance(x, z) - size
    say(d.min() > 30, f"no rock comes closer than {d.min():.0f} studs to the middle of a road, a plot or the village")
    say(np.abs(y - land.height(x, z)).max() < 4 and (t.get_inland(x, z) > 0).all(), "every rock stands on the new land")
    for sheet, wide in wanted["sheets"].items():
        with Image.open(os.path.join(UPLOAD, sheet + ".png")) as image:
            say(list(image.size) == wide, f"{sheet}.png has {image.size[0]} x {image.size[1]} pixels")


# ---------- the pictures of the ground ----------


def pictures():
    for name in land.STUDS:
        with Image.open(os.path.join(MODELS, "textures", "ground", name + ".png")) as image:
            a = np.asarray(image.convert("RGB"), float)
        # The step over the edge has to be like the steps inside.
        rows, columns = np.abs(np.diff(a, axis=0)).mean((1, 2)), np.abs(np.diff(a, axis=1)).mean((0, 2))
        over = max(np.abs(a[0] - a[-1]).mean() / rows.max(), np.abs(a[:, 0] - a[:, -1]).mean() / columns.max())
        # One corner must not be much lighter than another, or the repeat shows from far away.
        big = a.mean(2).reshape(4, 128, 4, 128).mean((1, 3))
        say(a.shape == (512, 512, 3) and over < 1.1 and np.ptp(big) < 34, f"{name}: 512 x 512, no seam ({over:.2f} of the largest step inside), its parts differ by {np.ptp(big):.0f} of 255")


if __name__ == "__main__":
    parts = [a for a in sys.argv[1:] if a in ("shape", "look", "models", "pictures")]
    game = next((a for a in sys.argv[1:] if a not in parts), GAME)
    for part, run in (("shape", lambda: shape(game)), ("look", look), ("models", models), ("pictures", pictures)):
        if not parts or part in parts:
            run()
    print("ALL FINE" if not bad else f"{len(bad)} THINGS ARE WRONG")
    sys.exit(bool(bad))
