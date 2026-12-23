"""Writes what the tests know about the finished models: the sizes, places and points of the Kettu's
parts, its body, the van, the village and the shop. Run it from the repo root after the model maker changed one:

    python tools/stand-ins.py origin/all-models
"""

import json
import subprocess
import sys

MODELS = "assets/models/"
OUT = "places/main/src/ServerScriptService/Tests/Fixtures/FinishedModels/"
# What nobody carries, by the name of its list
WORLD = ["village", "shop"]


def read(branch, path):
    text = subprocess.run(["git", "show", f"{branch}:{MODELS}{path}"], capture_output=True, check=True).stdout
    return json.loads(text)


def main_mesh(meshes):
    # As studio.py picks the PrimaryPart
    return min(meshes, key=lambda mesh: mesh == "Tyre" or mesh.startswith("Glass"))


def write(name, data):
    # One line for each model, so a change shows which one it was
    lines = []
    for key, group in data.items():
        inside = ",\n".join(f"  {json.dumps(name)}: {json.dumps(about)}" for name, about in group.items())
        lines.append(f"{json.dumps(key)}: {{\n{inside}\n}}")
    with open(f"{OUT}{name}.json", "w", encoding="utf-8", newline="\n") as file:
        file.write("{\n" + ",\n".join(lines) + "\n}\n")


def world(branch):
    models = {}
    for list_name in WORLD:
        for name, about in read(branch, f"upload/{list_name}_points.json")["models"].items():
            models[name] = {
                "main": main_mesh(about["meshes"]),
                "collides": False,
                "painted": False,
                "meshes": about["meshes"],
                "points": about.get("points", {}),
            }
    return {"models": models}


def main():
    branch = sys.argv[1]
    points, wanted = read(branch, "upload/points.json"), read(branch, "scripts/wanted.json")
    models = {}
    for name, about in points["models"].items():
        meshes = about["meshes"]
        models[name] = {
            "main": main_mesh(meshes),
            "collides": wanted["models"][name].get("collides", True),
            "painted": (about["sheet"] or "").startswith("body"),
            "meshes": meshes,
            "points": about["points"],
        }
        if "held" in wanted["models"][name]:
            models[name]["held"] = wanted["models"][name]["held"]
    slots = {name: {**slot, "model": wanted["slots"][name]["model"]} for name, slot in points["slots"].items()}
    write("Data", {"models": models, "slots": slots, "van_slots": points["van_slots"]})
    write("World", world(branch))


main()
