--!strict

local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")

-- Compares the finished parts in rbxm with the files from Blender (the points lists in upload), with the
-- looks (upload/packs.json), the numbers of the uploads (assets.json) and the list (scripts/wanted.json).
-- Run it from the top
-- of the repo: lune run assets/models/scripts/check_rbxm.luau
-- It can't read a mesh's collision shape. "studio.py part" says that one, in Studio.
-- Everything else that "For the coders" in Models done.md promises about a file is asked here.

local MODELS = "assets/models/"
-- Roblox rounds sizes and turns a little.
local CLOSE = 0.0006
-- The looks that studio.py gives the meshes. White leaves a plain picture as it is.
local WHITE, GLASS_COLOUR, GLASS_CLEAR = "FFFFFF", "9FB6C2", 0.65
local MESH = { Anchored = false, CanTouch = true, CastShadow = true }
local BELONGS =
	{ MeshPart = true, SurfaceAppearance = true, WeldConstraint = true, Attachment = true }

local LISTS = {
	"points",
	"farm_points",
	"land_points",
	"road_points",
	"shop_points",
	"village_points",
	"tools_points",
	"home_points",
}
-- These move in their joints, so nothing holds their meshes together.
local JOINTED = { mirja = true, moose = true }

local points: any = { models = {} }
for _, list in LISTS do
	local path = `{MODELS}upload/{list}.json`
	-- A set that is still on a branch of its own has no list here yet. Its saved files would say NO below.
	if not fs.isFile(path) then
		continue
	end
	local found = serde.decode("json", fs.readFile(path))
	for name, about in found.models do
		points.models[name] = about
	end
end
local packs = serde.decode("json", fs.readFile(MODELS .. "upload/packs.json"))
local assets = serde.decode("json", fs.readFile(MODELS .. "assets.json"))
local wanted = serde.decode("json", fs.readFile(MODELS .. "scripts/wanted.json"))

local failed, checked, furthest = 0, 0, 0

local function same(what: string, found: any, expected: any)
	checked += 1
	if found ~= expected then
		failed += 1
		print(`NO  {what}: {found}, but it should be {expected}`)
	end
end

local function near(what: string, found: any, expected: any)
	local off = (found - expected).Magnitude
	checked += 1
	furthest = math.max(furthest, off)
	-- Turned around, so that a number that isn't one counts as wrong too.
	if not (off <= CLOSE) then
		failed += 1
		print(`NO  {what}: {found}, but it should be {expected}`)
	end
end

local function vector(numbers: { number }): any
	return roblox.Vector3.new(numbers[1], numbers[2], numbers[3])
end

local function link(number: number?): string
	return if number then string.format("rbxassetid://%d", number) else "a number in assets.json"
end

local function checkMesh(name: string, about: any, part: any)
	local what, mesh = `{name}, {part.Name}`, about.meshes[part.Name]
	same(`{what} is in points.json`, mesh ~= nil, true)
	if not mesh then
		return
	end
	near(`{what}, middle`, part.CFrame.Position, vector(mesh.middle))
	near(`{what}, size`, part.Size, vector(mesh.size))
	-- Roblox turns a mesh half around when it comes in, and the part turns it back.
	near(`{what}, right`, part.CFrame.RightVector, vector({ -1, 0, 0 }))
	near(`{what}, up`, part.CFrame.UpVector, vector({ 0, 1, 0 }))
	same(`{what}, mesh`, part.MeshContent.Uri, link((assets.meshes[name] or {})[part.Name]))
	for property, value in MESH do
		same(`{what}, {property}`, part[property], value)
	end
	-- The body lets everything through, because its hull has no cabin. So does everything outside the
	-- list of the car, because the grey blocks stay there for bumping.
	local listed = wanted.models[name]
	local collides = listed ~= nil and listed.collides ~= false
	same(`{what}, CanCollide`, part.CanCollide, collides)
	same(`{what}, CanQuery`, part.CanQuery, collides)
	local look = packs.models[name].meshes[part.Name]
	-- Behind the material Glass everything see-through vanishes.
	local material = if look.look == "glow" then "Neon" else "SmoothPlastic"
	same(`{what}, material`, part.Material.Name, material)

	local surface = part:FindFirstChildOfClass("SurfaceAppearance")
	local picture = if look.sheet then link(assets.pictures[look.sheet]) else nil
	local isGlass, isPaint = look.look == "glass", look.look == "paint"
	local colour = if isGlass then GLASS_COLOUR else look.colour or WHITE
	same(`{what}, colour`, string.upper(part.Color:ToHex()), colour)
	same(
		`{what}, see-through`,
		string.format("%.2f", part.Transparency),
		string.format("%.2f", if isGlass then GLASS_CLEAR else 0)
	)
	if not picture then
		same(`{what}, has a picture`, surface ~= nil or part.TextureContent.Uri ~= nil, false)
	elseif isPaint then
		same(`{what}, picture under the paint`, surface and surface.ColorMapContent.Uri, picture)
		same(`{what}, paint shows`, surface and surface.AlphaMode.Name, "Overlay")
		same(`{what}, plain picture`, part.TextureContent.Uri, nil)
	else
		same(`{what}, picture`, part.TextureContent.Uri, picture)
		same(`{what}, picture under paint`, surface, nil)
	end
end

-- Never the tyre, the glass or what glows, unless a model has nothing else.
local function holds(mesh: string): boolean
	local start = string.sub(mesh, 1, 4)
	return mesh ~= "Tyre" and start ~= "Glas" and start ~= "Glow"
end

local function checkPoints(name: string, about: any, main: any)
	local count = 0
	for point, spot in about.points do
		count += 1
		local attachment = main:FindFirstChild(point)
		same(`{name}, has {point}`, attachment ~= nil, true)
		if attachment then
			local place = main.CFrame * attachment.CFrame
			near(`{name}, {point}`, place.Position, vector(spot.at))
			if spot.out then
				near(`{name}, {point} looks`, place.LookVector, vector(spot.out).Unit)
			else
				near(`{name}, {point} right`, place.RightVector, vector({ 1, 0, 0 }))
				near(`{name}, {point} up`, place.UpVector, vector({ 0, 1, 0 }))
			end
		end
	end
	local found = 0
	for _, thing in main.Parent:GetDescendants() do
		if thing.ClassName == "Attachment" then
			found += 1
		end
	end
	same(`{name}, number of points`, found, count)
end

-- In the hands: where the middle of the whole part is, and where its right and up look.
local function checkHold(name: string, about: any, model: any, main: any)
	local low, high =
		vector({ math.huge, math.huge, math.huge }), vector({ -math.huge, -math.huge, -math.huge })
	for _, mesh in about.meshes do
		low = low:Min(vector(mesh.middle) - vector(mesh.size) / 2)
		high = high:Max(vector(mesh.middle) + vector(mesh.size) / 2)
	end
	local listed = wanted.models[name]
	local held, hold = listed and listed.held, model:GetAttribute("Hold")
	-- Nobody carries the body.
	same(`{name}, has a Hold`, hold ~= nil, held ~= nil)
	if held and hold then
		local place = hold * main.CFrame:Inverse()
		near(`{name}, middle in the hands`, place * ((low + high) / 2), vector(held.middle))
		near(`{name}, right in the hands`, place.RightVector, vector(held.right))
		near(`{name}, up in the hands`, place.UpVector, vector(held.up))
	end
end

local known = {}
local function remember(numbers: any)
	for _, number in numbers do
		if type(number) == "table" then
			remember(number)
		else
			known[string.format("%d", number)] = true
		end
	end
end
remember(assets)

for name, about in points.models do
	local path = `{MODELS}rbxm/{name}.rbxm`
	same(`{name}, has a file`, fs.isFile(path), true)
	if not fs.isFile(path) then
		continue
	end
	local file = fs.readFile(path)
	-- Studio may add an asset of its own, such as the texture pack of a SurfaceAppearance.
	-- The file itself is packed, which can cut a number in two, so this looks at it as plain text.
	local text = roblox.serializeModel(roblox.deserializeModel(file), true)
	for number in string.gmatch(text, "rbxassetid://(%d+)") do
		same(`{name}, assets.json knows {number}`, known[number] == true, true)
	end

	local things = roblox.deserializeModel(file)
	local model = things[1] :: any
	same(`{name}, things in the file`, #things, 1)
	same(`{name}, name`, model.Name, name)

	local main = model.PrimaryPart
	same(`{name}, has a PrimaryPart`, main ~= nil, true)
	if not main then
		continue
	end
	local meshes, welded = 0, 0
	for _, thing in model:GetDescendants() do
		same(`{name}, a {thing.ClassName} belongs in it`, BELONGS[thing.ClassName] == true, true)
		if thing.ClassName == "MeshPart" then
			meshes += 1
			checkMesh(name, about, thing)
		elseif thing.ClassName == "WeldConstraint" then
			welded += 1
			same(`{name}, {thing.Name} holds the main mesh`, thing.Part0, main)
			same(`{name}, {thing.Name} holds`, `{thing.Part1.Name}Weld`, thing.Name)
			same(`{name}, {thing.Name} holds two meshes`, thing.Part1 ~= main, true)
		end
	end
	local count, others = 0, 0
	for mesh in about.meshes do
		count += 1
		others += if holds(mesh) then 1 else 0
	end
	same(`{name}, {main.Name} may hold the bolts`, holds(main.Name) or others == 0, true)
	-- What stands in the world has its pivot on its zero point.
	local pivot = main.CFrame * main.PivotOffset
	local stands = wanted.models[name] == nil
	near(
		`{name}, pivot`,
		pivot.Position,
		if stands then vector({ 0, 0, 0 }) else main.CFrame.Position
	)
	near(`{name}, pivot looks`, pivot.LookVector, vector({ 0, 0, if stands then -1 else 1 }))
	near(`{name}, pivot up`, pivot.UpVector, vector({ 0, 1, 0 }))
	same(`{name}, number of meshes`, meshes, count)
	same(`{name}, number of welds`, welded, if JOINTED[name] then 0 else count - 1)
	checkPoints(name, about, main)
	checkHold(name, about, model, main)
end

for _, file in fs.readDir(MODELS .. "rbxm") do
	same(`{file} is in points.json`, points.models[string.gsub(file, "%.rbxm$", "")] ~= nil, true)
end

if failed > 0 then
	print(`{failed} of {checked} say no`)
	process.exit(1)
end
print(`All {checked} say yes, and nothing is more than {string.format("%.4f", furthest)} studs off`)
