"""Packs the models for the upload to Roblox: one .glb for each texture sheet, with all models of that sheet in it.

python pack_upload.py <folder>          fills the folder with everything that goes up, and nothing else
python pack_upload.py <folder> check    only compares a folder that is there already

It writes <folder>/pack_<sheet>.glb, <folder>/<sheet>.png and <folder>/ground/*.png. Each mesh is called
<model>__<mesh> in there. Then it reads the packed files again and compares every corner, normal, picture place and
triangle with the single files. ../upload/packs.json says which model is in which file and how each mesh looks.
`studio.py` and `check_rbxm.luau` read it.

What is in Roblox already (../assets.json) stays out.
"""

import glob
import json
import os
import shutil
import struct
import sys

sys.dont_write_bytecode = True

import numpy as np
from PIL import Image

MODELS = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
UPLOAD = os.path.join(MODELS, "upload")
LISTS = ("points", "farm_points", "land_points", "road_points", "shop_points", "village_points")
# The first set went up file by file, before there were packs.
FIRST = ("battery_std", "bonnet_steel", "carb_single", "door_l", "door_r", "wheel_steel")
FIRST_SHEETS = ("body", "engine", "wheel")
# The van's wheel is painted from the sheet of the Kettu's. That one is in Roblox already, so it goes up with the van.
WITH = {"van_wheel": "van_inside"}
MOST = 20_000_000
# The colour under see-through paint. The game gives each house, van and bed its own.
FOX, VAN, BLANKET, WHITE = "D9641E", "7FA3AD", "8E342C", "FFFFFF"
HOUSES = {"house_1": "8A3C32", "house_2": "C4BCA6", "house_3": "708490", "house_4": "C6A660", "house_5": "6A7A62", "house_6": "A05C42"}
# What glows, for the material Neon.
FIRE, WARM = "FF7A2A", "FFE9C4"
GLOWS = {"stove": FIRE, "marker_pole": "FAF6DC"}
TYPES = {5123: "<u2", 5125: "<u4", 5126: "<f4"}
WIDE = {"SCALAR": 1, "VEC2": 2, "VEC3": 3}


def read_glb(path):
    """What a .glb says about itself, and its numbers."""
    with open(path, "rb") as file:
        data = file.read()
    long = struct.unpack_from("<I", data, 12)[0]
    return json.loads(data[20 : 20 + long]), data[28 + long :]


def meshes_of(path):
    """Mesh by mesh: its sheet, and its places, normals, picture places and triangles."""
    about, numbers = read_glb(path)
    found = {}
    for node in about["nodes"]:
        assert set(node) == {"name", "mesh"}, f"{path}: {node['name']} is turned or moved"
        (shape,) = about["meshes"][node["mesh"]]["primitives"]
        what = {}
        for name, number in (*shape["attributes"].items(), ("indices", shape["indices"])):
            one = about["accessors"][number]
            start = about["bufferViews"][one["bufferView"]].get("byteOffset", 0) + one.get("byteOffset", 0)
            wide = WIDE[one["type"]]
            what[name] = np.frombuffer(numbers, TYPES[one["componentType"]], one["count"] * wide, start).reshape(-1, wide)
        assert node["name"] not in found, f"{path}: {node['name']} is there twice"
        found[node["name"]] = about["materials"][shape["material"]]["name"], what
    return found


def write_glb(path, meshes):
    about = {"asset": {"version": "2.0", "generator": "pack_upload.py"}, "scene": 0, "scenes": [{"nodes": list(range(len(meshes)))}],
             "nodes": [], "meshes": [], "materials": [], "accessors": [], "bufferViews": [], "buffers": []}
    numbers, kinds = bytearray(), {}

    def put(values, target):
        about["bufferViews"].append({"buffer": 0, "byteOffset": len(numbers), "byteLength": values.nbytes, "target": target})
        numbers.extend(values.tobytes())
        numbers.extend(b"\0" * (-len(numbers) % 4))
        kind = next(k for k, v in TYPES.items() if np.dtype(v) == values.dtype)
        shape = next(k for k, v in WIDE.items() if v == values.shape[1])
        about["accessors"].append({"bufferView": len(about["bufferViews"]) - 1, "componentType": kind, "count": len(values), "type": shape})
        return len(about["accessors"]) - 1

    for name, (sheet, what) in meshes.items():
        if sheet not in kinds:
            kinds[sheet] = len(kinds)
            about["materials"].append({"name": sheet, "pbrMetallicRoughness": {"metallicFactor": 0}})
        spots = {}
        for key in ("POSITION", "NORMAL", "TEXCOORD_0"):
            spots[key] = put(what[key], 34962)
        places = what["POSITION"]
        about["accessors"][spots["POSITION"]].update(min=[float(v) for v in places.min(0)], max=[float(v) for v in places.max(0)])
        about["meshes"].append({"name": name, "primitives": [{"attributes": spots, "indices": put(what["indices"], 34963), "material": kinds[sheet]}]})
        about["nodes"].append({"name": name, "mesh": len(about["meshes"]) - 1})
    about["buffers"].append({"byteLength": len(numbers)})
    words = json.dumps(about, separators=(",", ":")).encode()
    words += b" " * (-len(words) % 4)
    with open(path, "wb") as file:
        file.write(struct.pack("<4sII", b"glTF", 2, 28 + len(words) + len(numbers)))
        file.write(struct.pack("<I4s", len(words), b"JSON") + words + struct.pack("<I4s", len(numbers), b"BIN\0") + numbers)


def clear_share(pixels, what):
    """How much of a mesh lies on see-through pixels, measured at 24 spots of each triangle."""
    if pixels.shape[2] < 4:
        return 0
    corners = what["TEXCOORD_0"][what["indices"].ravel()].reshape(-1, 3, 2)
    spots = np.einsum("kc,tcd->tkd", np.random.default_rng(1).dirichlet((1, 1, 1), 24), corners).reshape(-1, 2)
    high, wide = pixels.shape[:2]
    rows, columns = (np.floor(spots[:, 1] * high) % high).astype(int), (np.floor(spots[:, 0] * wide) % wide).astype(int)
    return float((pixels[rows, columns, 3] < 250).mean())


def looks():
    """Every model: its file in the upload, and what each of its meshes wears."""
    models, sheets = {}, {}
    names = sorted(os.path.basename(path)[:-4] for path in glob.glob(os.path.join(UPLOAD, "*.glb")))
    for name in names:
        wears, own = {}, []
        for mesh, (sheet, what) in meshes_of(os.path.join(UPLOAD, name + ".glb")).items():
            if mesh.startswith("Glass"):
                wears[mesh] = {"look": "glass"}
            elif mesh.startswith("Glow"):
                wears[mesh] = {"look": "glow", "colour": GLOWS.get(name, WARM)}
            else:
                if sheet not in sheets:
                    sheets[sheet] = np.array(Image.open(os.path.join(UPLOAD, sheet + ".png")))
                own.append(sheet)
                wears[mesh] = {"look": "plain", "sheet": sheet}
                if clear_share(sheets[sheet], what) > 0.002:
                    colour = {"body_van": VAN, "farm_things": BLANKET, "village": HOUSES.get(name, WHITE)}.get(sheet, FOX)
                    wears[mesh] = {"look": "paint", "sheet": sheet, "colour": colour}
        models[name] = {"file": name if name in FIRST else "pack_" + WITH.get(name, own[0]), "meshes": wears}
    return models


def pack(folder, models):
    if os.path.isdir(folder) and os.listdir(folder):
        sys.exit(f"{folder} is not empty. Look at what is in it, and empty it first.")
    os.makedirs(os.path.join(folder, "ground"))
    for file in sorted({about["file"] for name, about in models.items() if name not in FIRST}):
        inside = {}
        for name, about in models.items():
            if about["file"] == file:
                for mesh, one in meshes_of(os.path.join(UPLOAD, name + ".glb")).items():
                    inside[f"{name}__{mesh}"] = one
        write_glb(os.path.join(folder, file + ".glb"), inside)
    for path in glob.glob(os.path.join(UPLOAD, "*.png")):
        if os.path.basename(path)[:-4] not in FIRST_SHEETS:
            shutil.copyfile(path, os.path.join(folder, os.path.basename(path)))
    for path in glob.glob(os.path.join(MODELS, "textures", "ground", "*.png")):
        shutil.copyfile(path, os.path.join(folder, "ground", os.path.basename(path)))


def check(folder, models):
    """Reads the packed files again, and compares them with the single ones."""
    wrong, corners, triangles, packed = [], 0, 0, {}
    for path in sorted(glob.glob(os.path.join(folder, "*.glb"))):
        file = os.path.basename(path)[:-4]
        size = os.path.getsize(path)
        if size > MOST:
            wrong.append(f"{file} has {size} bytes")
        for name, one in meshes_of(path).items():
            packed[file, name] = one
    for name, about in models.items():
        if name in FIRST:
            continue
        for mesh, (sheet, what) in meshes_of(os.path.join(UPLOAD, name + ".glb")).items():
            other = packed.pop((about["file"], f"{name}__{mesh}"), None)
            if other is None or other[0] != sheet or set(other[1]) != set(what) or any(not np.array_equal(what[key], other[1][key]) for key in what):
                wrong.append(f"{name}, {mesh} is not the same in {about['file']}")
            corners += len(what["POSITION"])
            triangles += len(what["indices"]) // 3
    wrong += [f"{key} belongs to no model" for key in packed]
    pictures = {**{os.path.basename(p): p for p in glob.glob(os.path.join(UPLOAD, "*.png")) if os.path.basename(p)[:-4] not in FIRST_SHEETS},
                **{os.path.join("ground", os.path.basename(p)): p for p in glob.glob(os.path.join(MODELS, "textures", "ground", "*.png"))}}
    for name, path in pictures.items():
        there = os.path.join(folder, name)
        if not os.path.exists(there) or open(there, "rb").read() != open(path, "rb").read():
            wrong.append(f"{name} is not the same picture")
    files = {os.path.relpath(os.path.join(root, name), folder) for root, _, names in os.walk(folder) for name in names}
    wanted = {*pictures, *(about["file"] + ".glb" for name, about in models.items() if name not in FIRST)}
    wrong += [f"{name} is too much or missing" for name in files ^ wanted]
    new = {name: about for name, about in models.items() if name not in FIRST}
    meshes = [one for about in new.values() for one in about["meshes"].values()]
    count = lambda look: sum(one["look"] == look for one in meshes)
    print(f"{len(files)} files, {sum(os.path.getsize(os.path.join(folder, n)) for n in files) / 1e6:.1f} MB: {len(wanted) - len(pictures)} packs, {len(pictures)} pictures")
    print(f"{len(new)} models, {len(meshes)} meshes, {triangles} triangles, {corners} corners compared")
    print(f"looks: {count('plain')} plain, {count('paint')} paint, {count('glass')} glass, {count('glow')} glow")
    print("texture packs:", ", ".join(sorted({one["sheet"] for one in meshes if one["look"] == "paint"})))
    for line in wrong:
        print("NO ", line)
    if wrong:
        sys.exit(1)
    print("Everything is the same")


def main():
    if len(sys.argv) not in (2, 3) or sys.argv[2:] not in ([], ["check"]):
        sys.exit(__doc__)
    models = looks()
    if len(sys.argv) == 2:
        pack(sys.argv[1], models)
        with open(os.path.join(UPLOAD, "packs.json"), "w", encoding="utf-8", newline="\n") as file:
            rows = ",\n".join(f"  {json.dumps(name)}: {json.dumps(about)}" for name, about in models.items())
            file.write('{\n "models": {\n' + rows + "\n }\n}\n")
    check(sys.argv[1], models)


main()
