"""Turns uploaded models into finished parts in Studio, and brings them home as .rbxm files.

python -X utf8 studio.py part <file> <file> ...           puts uploaded models together and checks them
python -X utf8 studio.py car                              puts every part into its slot and measures it
python -X utf8 studio.py pack <file> <file> ...           packs finished parts as text
python -X utf8 studio.py save <log> <file> <file> ...     writes these packed parts to ../rbxm

Give what the first three print to the Studio MCP's `execute_luau`, in Edit mode, in a new empty
Baseplate. A <file> is one of the uploaded files without its .glb, such as pack_engine_3, and stands for all
models in it. The name of a single model, such as oilpump, does too. Before "part", `insert_asset` has to put
the uploaded files into Workspace.Imports, each under its name. ../upload/packs.json says which model is in
which file, and ../assets.json has the numbers that Roblox gave the uploads. "save" reads
the answer of "pack", from any file that holds it: the chat's own log (.jsonl) will do.
`check_rbxm.luau` checks the saved files.

Run "part" once for each upload, and not to look at finished parts. When it paints a part in a new
window, Studio stores one more small file, a texture pack, in the account that is signed in.
"""

import base64
import json
import math
import os
import re
import struct
import sys

MODELS = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GLASS_COLOUR, GLASS_CLEAR = "9FB6C2", 0.65
LISTS = (
    "points", "farm_points", "land_points", "road_points", "shop_points", "village_points", "tools_points",
    "home_points",
)
# These move in their joints, so nothing may hold their parts together like one block.
JOINTED = ("mirja", "moose")

# Every number in the list counts from the model's zero point.
PART = r'''
local AssetService = game:GetService("AssetService")
local List = game:GetService("HttpService"):JSONDecode([==[%s]==])
local shelf = workspace:FindFirstChild("Parts") or Instance.new("Folder")
shelf.Name = "Parts"
shelf.Parent = workspace
local report = {}

local function vector(numbers)
	return Vector3.new(numbers[1], numbers[2], numbers[3])
end

local function addMesh(model, about, name, mesh)
	-- The importer gives a mesh its name from Blender, inside a model with "_Node" behind that name.
	local source = workspace.Imports[about.file]:FindFirstChild(mesh.source, true)
	-- What nobody bumps into gets the simplest shape. A copy that isn't in the world yet would silently keep its old collision shape.
	local shape = { CollisionFidelity = if about.collides then Enum.CollisionFidelity.Hull else Enum.CollisionFidelity.Box }
	local part = AssetService:CreateMeshPartAsync(source.MeshContent, shape)
	part.Name = name
	-- Roblox turns a .glb half around when it comes in, so this turns it back.
	part.CFrame = CFrame.fromMatrix(vector(mesh.middle), -Vector3.xAxis, Vector3.yAxis, -Vector3.zAxis)
	part.Material = Enum.Material.SmoothPlastic
	-- The hull of the car's body is one solid block without a cabin. So the body lets everything through,
	-- rays too, and the car needs simple blocks of its own to collide. Buildings, trees and what stands in
	-- the rooms do so too, because the grey blocks stay there for bumping.
	part.CanCollide, part.CanQuery = about.collides, about.collides
	part.Color = Color3.new(1, 1, 1)
	if mesh.look == "glass" then
		part.Color = Color3.fromHex(about.glass.colour)
		part.Transparency = about.glass.clear
	elseif mesh.look == "glow" then
		part.Color = Color3.fromHex(mesh.colour)
		part.Material = Enum.Material.Neon
	elseif mesh.look == "paint" then
		-- Studio stores a texture pack for a SurfaceAppearance, so only see-through paint gets one.
		part.Color = Color3.fromHex(mesh.colour)
		local surface = Instance.new("SurfaceAppearance")
		-- The picture comes last: each change after it would send one more texture pack, and Roblox refuses
		-- two of them within two seconds.
		surface.AlphaMode = Enum.AlphaMode.Overlay
		surface.ColorMap = mesh.picture
		surface.Parent = part
	else
		part.TextureID = mesh.picture
	end
	part.Parent = model

	local arrived, furthest = AssetService:CreateEditableMeshAsync(part.MeshContent), 0
	for _, corner in mesh.corners do
		local here = part.CFrame:PointToObjectSpace(vector(corner))
		local nearest = arrived:GetPosition(arrived:FindClosestVertex(here))
		furthest = math.max(furthest, (nearest - here).Magnitude)
	end
	local off = (part.Size - vector(mesh.size)).Magnitude
	local line = "%%s %%s: %%d triangles, size off by %%.4f studs, corners off by %%.4f at most, collides as %%s, mesh %%s"
	local collides, number = part.CollisionFidelity.Name, string.match(part.MeshId, "%%d+")
	table.insert(report, string.format(line, about.name, name, #arrived:GetFaces(), off, furthest, collides, number))
	arrived:Destroy()
	return part
end

for _, about in List do
	local model, parts = Instance.new("Model"), {}
	model.Name = about.name
	for name, mesh in about.meshes do
		parts[name] = addMesh(model, about, name, mesh)
	end
	local main = parts[about.main]
	model.PrimaryPart = main
	-- What stands in the world has its pivot where it stands, as Shared/Models.luau of the game wants it. A
	-- part of the Kettu or the van has its place in Mount, and its pivot stays that of its main mesh.
	if about.stands then
		main.PivotOffset = main.CFrame:Inverse()
	end
	for name, part in parts do
		if part ~= main and not about.jointed then
			local weld = Instance.new("WeldConstraint")
			weld.Name = name .. "Weld"
			weld.Part0, weld.Part1 = main, part
			weld.Parent = main
		end
	end
	for name, spot in about.points do
		local place = CFrame.new(vector(spot.at))
		if spot.out then
			-- The attachment looks out of the bolt's head, as the bolts of the game expect it.
			local out = vector(spot.out)
			local up = if math.abs(out.Y) > 0.9 then Vector3.zAxis else Vector3.yAxis
			place = CFrame.lookAlong(place.Position, out, up)
		end
		local point = Instance.new("Attachment")
		point.Name = name
		point.CFrame = main.CFrame:ToObjectSpace(place)
		point.Parent = main
	end
	-- Where the part sits in the hands: the place of its PrimaryPart, counted from the player's
	-- HumanoidRootPart. The game's part system reads it.
	-- Nobody carries the body.
	if about.held then
		local held = CFrame.fromMatrix(Vector3.zero, vector(about.held.right), vector(about.held.up))
		held = held - held:VectorToWorldSpace(vector(about.middle)) + vector(about.held.middle)
		model:SetAttribute("Hold", held * main.CFrame)
	end
	if shelf:FindFirstChild(about.name) then
		shelf[about.name]:Destroy()
	end
	model.Parent = shelf
end
table.sort(report)
return table.concat(report, "\n")
'''

CAR = r'''
local AssetService = game:GetService("AssetService")
local Slots = game:GetService("HttpService"):JSONDecode([==[%s]==])
if workspace:FindFirstChild("Car") then
	workspace.Car:Destroy()
end
local car = Instance.new("Folder")
car.Name = "Car"
car.Parent = workspace

-- How far a place is from the mesh itself. A ray would only find its rough collision shape.
local meshes = {}
local function distance(part, place)
	meshes[part.MeshId] = meshes[part.MeshId] or AssetService:CreateEditableMeshAsync(part.MeshContent)
	local _, near = meshes[part.MeshId]:FindClosestPointOnSurface(place)
	return (near - place).Magnitude
end

local report = {}
for name, slot in Slots do
	local source = workspace.Parts:FindFirstChild(slot.model)
	if not source then
		table.insert(report, string.format("%%s: EMPTY, because Workspace.Parts has no %%s", name, slot.model))
		continue
	end
	local model = source:Clone()
	local home = CFrame.new(slot.at[1], slot.at[2], slot.at[3]) * CFrame.Angles(0, math.rad(slot.turn), 0)
	model.Name = name
	local main, bolts = model.PrimaryPart, {}
	main.Anchored = true
	-- The game's part system puts a part on its slot in the same way.
	model:PivotTo(home * main.Mount.CFrame:Inverse())
	model.Parent = car
	for _, point in main:GetChildren() do
		if point:IsA("Attachment") and point.Name ~= "Mount" then
			-- A bolt can sit on another mesh than the main one, such as a clamp on the radiator's hose.
			local place, far = main.CFrame * point.CFrame.Position, math.huge
			for _, mesh in model:GetChildren() do
				if mesh:IsA("MeshPart") then
					far = math.min(far, distance(mesh, mesh.CFrame:PointToObjectSpace(place)))
				end
			end
			table.insert(bolts, string.format("%%s %%.3f", point.Name, far))
		end
	end
	table.sort(bolts)
	-- Where the corners of the file belong on the car. The Mount was just put on the slot, so its own
	-- place would prove nothing.
	local off = 0
	for mesh, corners in slot.corners do
		for _, corner in corners do
			local place = home * Vector3.new(corner[1], corner[2], corner[3])
			off = math.max(off, distance(model[mesh], model[mesh].CFrame:PointToObjectSpace(place)))
		end
	end
	local line = "%%s: at most %%.4f studs from its place on the car, bolts from the metal: %%s"
	table.insert(report, string.format(line, name, off, table.concat(bolts, ", ")))
end
table.sort(report)
return table.concat(report, "\n")
'''

PACK = r'''
local lines = {}
for _, name in string.split("%s", " ") do
	local file = game:GetService("SerializationService"):SerializeInstancesAsync({ workspace.Parts[name] })
	local sum = 0
	for at = 0, buffer.len(file) - 1 do
		sum += buffer.readu8(file, at)
	end
	local text = buffer.tostring(game:GetService("EncodingService"):Base64Encode(file))
	table.insert(lines, string.format("RBXM|%%s|%%d|%%d|%%s|END", name, buffer.len(file), sum, text))
end
return table.concat(lines, "\n")
'''


def read(*path):
    with open(os.path.join(MODELS, *path), encoding="utf-8") as file:
        return json.load(file)


def corners(name):
    """The places of all corners in a .glb, for each of its meshes."""
    with open(os.path.join(MODELS, "upload", name + ".glb"), "rb") as file:
        data = file.read()
    length = struct.unpack_from("<I", data, 12)[0]
    about, numbers = json.loads(data[20:20 + length]), data[28 + length:]
    found = {}
    for node in about["nodes"]:
        places = about["accessors"][about["meshes"][node["mesh"]]["primitives"][0]["attributes"]["POSITION"]]
        start = about["bufferViews"][places["bufferView"]].get("byteOffset", 0)
        flat = struct.unpack_from(f"<{places['count'] * 3}f", numbers, start)
        found[node["name"]] = sorted({tuple(round(v, 4) for v in flat[i:i + 3]) for i in range(0, len(flat), 3)})
    return found


def telling(places, middle, count=8):
    """A few corners far from each other. They have no twin on the other side of the mesh, or as few as
    there can be, because only such corners give away a mesh that arrived turned or mirrored."""
    def lonely(place):
        x, y, z = (a - b for a, b in zip(place, middle))
        twins = [[a + b for a, b in zip(twin, middle)] for twin in ((-x, y, -z), (-x, y, z), (x, y, -z))]
        return sum(min(math.dist(twin, other) for other in places) > 0.02 for twin in twins)

    score = {place: lonely(place) for place in places}
    left = [place for place in places if score[place] == max(score.values())]
    picked = [max(left, key=lambda place: math.dist(place, middle))]
    while len(picked) < min(count, len(left)):
        picked.append(max(left, key=lambda place: min(math.dist(place, other) for other in picked)))
    return picked


def points():
    """Every model of every set: its meshes and its named places."""
    found = {}
    for name in LISTS:
        # A set that is still on a branch of its own has no list here yet.
        if os.path.exists(os.path.join(MODELS, "upload", name + ".json")):
            found.update(read("upload", name + ".json")["models"])
    return found


def models_in(names):
    """The models in these files. The name of a model stands for itself."""
    packs, found = read("upload", "packs.json")["models"], []
    for name in names:
        inside = [name] if name in packs else [model for model, about in packs.items() if about["file"] == name]
        if not inside:
            sys.exit(f"No file and no model is called {name}")
        found += [model for model in inside if model not in found]
    return found


def part(*names):
    numbers, parts = read("assets.json"), []
    places, packs, listed = points(), read("upload", "packs.json")["models"], read("scripts", "wanted.json")["models"]
    for name in models_in(names):
        for look in packs[name]["meshes"].values():
            if look.get("sheet", "wheel") not in numbers["pictures"]:
                sys.exit(f"Upload {look['sheet']}.png first, and write its number into assets.json")
        about, wanted, packed = places[name], listed.get(name, {"collides": False}), packs[name]
        shape, meshes = corners(name), {}
        for mesh, box in about["meshes"].items():
            look = packed["meshes"][mesh]
            meshes[mesh] = {**box, "corners": telling(shape[mesh], box["middle"]), "look": look["look"], "colour": look.get("colour"),
                            "source": mesh if packed["file"] == name else f"{name}__{mesh}",
                            # Glass and what glows have no sheet.
                            "picture": f"rbxassetid://{numbers['pictures'][look['sheet']]}" if "sheet" in look else None}
        low, high = ([side(box["middle"][i] + end * box["size"][i] / 2 for box in meshes.values()) for i in range(3)]
                     for side, end in ((min, -1), (max, 1)))
        parts.append({
            "name": name,
            "file": packed["file"],
            "jointed": name in JOINTED,
            "stands": name not in listed,
            "middle": [round((a + b) / 2, 4) for a, b in zip(low, high)],
            **({"held": wanted["held"]} if "held" in wanted else {}),
            "collides": wanted.get("collides", True),
            # The bolts sit in the rim and in the door, never in the tyre or the glass. So the first other
            # mesh in the model's build() holds them, and only a model of bare glass has no other one.
            "main": min(meshes, key=lambda mesh: (mesh == "Tyre" or mesh.startswith(("Glass", "Glow")), name in JOINTED and mesh not in ("Body", "LowerTorso"))),
            "meshes": meshes,
            "points": about["points"],
            "glass": {"colour": GLASS_COLOUR, "clear": GLASS_CLEAR},
        })
    return PART % json.dumps(parts)


def car():
    wanted, slots = read("scripts", "wanted.json"), {}
    places = {**wanted["slots"], **wanted["stands"], "body": {"model": wanted["car"]["body"], "at": [0, 0, 0], "turn": 0}}
    for name, about in wanted["models"].items():
        # A second version of a part has no slot of its own, so it stands in the place of the first one.
        if "try_in" in about:
            places[name] = {**places[about["try_in"]], "model": name}
    for name, slot in places.items():
        meshes, shape = read("upload", "points.json")["models"][slot["model"]]["meshes"], corners(slot["model"])
        slots[name] = {**slot, "corners": {mesh: telling(shape[mesh], box["middle"]) for mesh, box in meshes.items()}}
    return CAR % json.dumps(slots)


def pack(*names):
    return PACK % " ".join(models_in(names))


def save(answers, *names):
    """A chat's log keeps every answer, so nobody has to type a file's text again. The newest one wins."""
    found, newest = {}, {}
    with open(answers, encoding="utf-8") as file:
        for line in file:
            for name, size, total, text, end in re.findall(r"RBXM\|(\w+)\|(\d+)\|(\d+)\|([\w+/=]*)(\|END)?", line):
                newest[name] = int(size), int(total)
                try:
                    data = base64.b64decode(text)
                except ValueError:
                    continue
                if end and (len(data), sum(data)) == newest[name]:
                    found[name] = data
    # A log may show a part of an answer again. That does no harm, unless it is a newer answer.
    names = models_in(names)
    missing = [name for name in names if name not in found or (len(found[name]), sum(found[name])) != newest[name]]
    if missing or not names:
        why = f"no whole newest answer of pack for {', '.join(missing)}" if names else "say which models"
        sys.exit(f"Nothing saved: {why}")
    os.makedirs(os.path.join(MODELS, "rbxm"), exist_ok=True)
    for name in names:
        with open(os.path.join(MODELS, "rbxm", name + ".rbxm"), "wb") as file:
            file.write(found[name])
        print(f"{name}.rbxm: {len(found[name]) / 1024:.0f} kB")


def main():
    what, *rest = sys.argv[1:] or [""]
    if what == "save" and rest:
        save(*rest)
    elif what == "car" or what in ("part", "pack") and rest:
        print({"part": part, "car": car, "pack": pack}[what](*rest))
    else:
        sys.exit(__doc__)


main()
