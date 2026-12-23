--!strict

local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")

-- Tries the whole way through Studio without Studio: it "uploads" the packed files, runs the pieces of
-- Luau that studio.py prints, saves the parts, and lets check_rbxm.luau look at them. Nothing leaves this
-- PC. From the top of the repo:
--   lune run assets/models/scripts/try_studio.luau <folder of pack_upload.py> <empty folder> <python>
-- What it can't try: Roblox's own import, the pictures, the collision shapes and the texture packs.

local packed, room, python = process.args[1], process.args[2], process.args[3]
assert(packed and room and python, "Say the packed folder, an empty folder and which python")
local MODELS = "assets/models/"
local HOME = room .. "/" .. MODELS
local Vector3 = roblox.Vector3

local function run(program: string, arguments: { string }, cwd: string?): string
	local result = process.exec(program, arguments, { cwd = cwd })
	assert(result.ok, `{program} {table.concat(arguments, " ")}: {result.stderr}{result.stdout}`)
	return result.stdout
end

-- A small copy of the repo's folder, so that the real numbers and parts stay as they are.
fs.writeDir(room .. "/assets")
fs.writeDir(room .. "/assets/models")
for _, folder in { "upload", "scripts", "rbxm" } do
	fs.copy(MODELS .. folder, HOME .. folder)
end

-- One mesh as Studio has it: its corners and triangles around its middle, turned half around.
local function readMeshes(path: string): { [string]: any }
	local file = buffer.fromstring(fs.readFile(path))
	local long = buffer.readu32(file, 12)
	local about = serde.decode("json", buffer.readstring(file, 20, long))
	local base, found = 28 + long, {}
	for _, node in about.nodes do
		local shape = about.meshes[node.mesh + 1].primitives[1]
		local places = about.accessors[shape.attributes.POSITION + 1]
		local rows = about.accessors[shape.indices + 1]
		local start = base + (about.bufferViews[places.bufferView + 1].byteOffset or 0)
		local corners, low, high =
			{},
			Vector3.new(math.huge, math.huge, math.huge),
			-Vector3.new(math.huge, math.huge, math.huge)
		for at = 0, places.count - 1 do
			local corner = Vector3.new(
				buffer.readf32(file, start + at * 12),
				buffer.readf32(file, start + at * 12 + 4),
				buffer.readf32(file, start + at * 12 + 8)
			)
			low, high = low:Min(corner), high:Max(corner)
			table.insert(corners, corner)
		end
		local middle = (low + high) / 2
		for at, corner in corners do
			local place = corner - middle
			corners[at] = Vector3.new(-place.X, place.Y, -place.Z)
		end
		local from = base + (about.bufferViews[rows.bufferView + 1].byteOffset or 0)
		local triangles, isShort = {}, rows.componentType == 5123
		for at = 0, rows.count - 1 do
			local number = if isShort
				then buffer.readu16(file, from + at * 2)
				else buffer.readu32(file, from + at * 4)
			table.insert(triangles, number + 1)
		end
		found[node.name] = { corners = corners, triangles = triangles, size = high - low }
	end
	return found
end

-- The place on a triangle that is nearest to a point.
local function nearest(point: any, a: any, b: any, c: any): any
	local ab, ac, ap = b - a, c - a, point - a
	local d1, d2 = ab:Dot(ap), ac:Dot(ap)
	if d1 <= 0 and d2 <= 0 then
		return a
	end
	local bp = point - b
	local d3, d4 = ab:Dot(bp), ac:Dot(bp)
	if d3 >= 0 and d4 <= d3 then
		return b
	end
	local vc = d1 * d4 - d3 * d2
	if vc <= 0 and d1 >= 0 and d3 <= 0 then
		return a + ab * (d1 / (d1 - d3))
	end
	local cp = point - c
	local d5, d6 = ab:Dot(cp), ac:Dot(cp)
	if d6 >= 0 and d5 <= d6 then
		return c
	end
	local vb = d5 * d2 - d1 * d6
	if vb <= 0 and d2 >= 0 and d6 <= 0 then
		return a + ac * (d2 / (d2 - d6))
	end
	local va = d3 * d6 - d5 * d4
	if va <= 0 and d4 - d3 >= 0 and d5 - d6 >= 0 then
		return b + (c - b) * ((d4 - d3) / ((d4 - d3) + (d5 - d6)))
	end
	local whole = va + vb + vc
	return a + ab * (vb / whole) + ac * (vc / whole)
end

-- What came up, by the number that Roblox would give it.
local meshes: { [string]: any } = {}
local numbers = serde.decode("json", fs.readFile(MODELS .. "assets.json"))
local workspace = roblox.Instance.new("Folder")
workspace.Name = "Workspace"
local imports = roblox.Instance.new("Folder")
imports.Name = "Imports"
imports.Parent = workspace
local packs = serde.decode("json", fs.readFile(MODELS .. "upload/packs.json")).models
local nextNumber, files = 1000, {}

local function import(path: string, name: string)
	local model = roblox.Instance.new("Model")
	model.Name = name
	model.Parent = imports
	for mesh, shape in readMeshes(path) do
		local owner, own = string.match(mesh, "^(.-)__(.+)$")
		owner, own = owner or name, own or mesh
		numbers.meshes[owner] = numbers.meshes[owner] or {}
		if packs[owner].file ~= owner then
			nextNumber += 1
			numbers.meshes[owner][own] = nextNumber
		end
		local uri = string.format("rbxassetid://%d", numbers.meshes[owner][own])
		meshes[uri] = shape
		local node = roblox.Instance.new("Model")
		node.Name = mesh .. "_Node"
		node.Parent = model
		local part = roblox.Instance.new("MeshPart")
		part.Name = mesh
		part.MeshContent = roblox.Content.fromUri(uri)
		part.Parent = node
	end
	files[name] = true
end

for _, file in fs.readDir(packed) do
	local name, kind = string.match(file, "^(.+)%.(%w+)$")
	if kind == "glb" then
		nextNumber += 1
		numbers.models[name] = nextNumber
		import(packed .. "/" .. file, name)
	elseif kind == "png" then
		nextNumber += 1
		numbers.pictures[name] = nextNumber
	end
end
for name, about in packs do
	if about.file == name then
		import(`{MODELS}upload/{name}.glb`, name)
	end
end
fs.writeFile(HOME .. "assets.json", serde.encode("json", numbers, true))

roblox.implementMethod("Model", "PivotTo", function(self: any, place: any)
	local move = place * self.PrimaryPart.CFrame:Inverse()
	for _, thing in self:GetDescendants() do
		if thing:IsA("BasePart") then
			thing.CFrame = move * thing.CFrame
		end
	end
end)

local AssetService = {}
function AssetService:CreateMeshPartAsync(content: any, options: any): any
	local part = roblox.Instance.new("MeshPart")
	part.MeshContent, part.MeshId = content, content.Uri
	part.Size, part.CollisionFidelity = meshes[content.Uri].size, options.CollisionFidelity
	part.TextureID, part.PivotOffset = "", roblox.CFrame.new()
	part.Anchored, part.CanTouch, part.CastShadow, part.Transparency = false, true, true, 0
	return part
end
function AssetService:CreateEditableMeshAsync(content: any): any
	local shape = meshes[content.Uri]
	local mesh = {}
	function mesh:FindClosestVertex(place: any): number
		local best, least = 0, math.huge
		for at, corner in shape.corners do
			local far = (corner - place).Magnitude
			if far < least then
				best, least = at, far
			end
		end
		return best
	end
	function mesh:GetPosition(at: number): any
		return shape.corners[at]
	end
	function mesh:GetFaces(): { number }
		return table.create(#shape.triangles // 3, 0)
	end
	function mesh:FindClosestPointOnSurface(place: any): (number, any)
		local best, least = shape.corners[1], math.huge
		for at = 1, #shape.triangles, 3 do
			local a, b, c = shape.triangles[at], shape.triangles[at + 1], shape.triangles[at + 2]
			local near = nearest(place, shape.corners[a], shape.corners[b], shape.corners[c])
			if near == near and (near - place).Magnitude < least then
				best, least = near, (near - place).Magnitude
			end
		end
		return 1, best
	end
	function mesh:Destroy() end
	return mesh
end

local surfaces: { [string]: boolean } = {}
local Services: { [string]: any } = {
	AssetService = AssetService,
	HttpService = {
		JSONDecode = function(_, text: string)
			return serde.decode("json", text)
		end,
	},
	SerializationService = {
		SerializeInstancesAsync = function(_, things: { any })
			-- Studio keeps both names of a picture in step. Here somebody has to do it.
			for _, thing in things[1]:GetDescendants() do
				if thing.ClassName == "MeshPart" and thing.TextureID ~= "" then
					thing.TextureContent = roblox.Content.fromUri(thing.TextureID)
				elseif thing.ClassName == "SurfaceAppearance" then
					thing.ColorMapContent = roblox.Content.fromUri(thing.ColorMap)
					surfaces[thing.ColorMap] = true
				end
			end
			return buffer.fromstring(roblox.serializeModel(things))
		end,
	},
	EncodingService = {},
}
local BASE64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
function Services.EncodingService:Base64Encode(file: buffer): buffer
	local text = {}
	for at = 0, buffer.len(file) - 1, 3 do
		local left = buffer.len(file) - at
		local bits = buffer.readu8(file, at) * 65536
			+ (if left > 1 then buffer.readu8(file, at + 1) * 256 else 0)
			+ (if left > 2 then buffer.readu8(file, at + 2) else 0)
		for place = 3, 0, -1 do
			local six = bits // 64 ^ place % 64 + 1
			table.insert(text, if 3 - place > left then "=" else string.sub(BASE64, six, six))
		end
	end
	return buffer.fromstring(table.concat(text))
end

-- Lune's own lookAlong looks the wrong way.
local CFrame = {
	new = roblox.CFrame.new,
	Angles = roblox.CFrame.Angles,
	fromMatrix = roblox.CFrame.fromMatrix,
	lookAlong = function(place: any, ahead: any, up: any): any
		local right = ahead:Cross(up).Unit
		return roblox.CFrame.fromMatrix(place, right, right:Cross(ahead).Unit, -ahead.Unit)
	end,
}

local function inStudio(...: string): string
	local source = run(python, { "-X", "utf8", "studio.py", ... }, HOME .. "scripts")
	local piece = luau.load(source, {
		debugName = (...),
		environment = {
			game = {
				GetService = function(_, name: string)
					return Services[name]
				end,
			},
			workspace = workspace,
			Instance = roblox.Instance,
			Vector3 = Vector3,
			CFrame = CFrame,
			Color3 = roblox.Color3,
			Enum = roblox.Enum,
		},
	})
	return piece()
end

local names: { string } = {}
for name in files do
	table.insert(names, name)
end
table.sort(names)

local worst, lines, answers = 0, 0, {}
for _, name in names do
	local report = inStudio("part", name)
	for size, corners in
		string.gmatch(report, "size off by ([%d.]+) studs, corners off by ([%d.]+)")
	do
		worst, lines =
			math.max(worst, tonumber(size) :: number, tonumber(corners) :: number), lines + 1
	end
	table.insert(answers, inStudio("pack", name))
end
print(`part: {#names} files, {lines} meshes, at most {worst} studs off`)

local onCar, slots, empty, bolts = 0, 0, 0, 0
for _, line in string.split(inStudio("car"), "\n") do
	local off = string.match(line, "at most ([%d.]+) studs")
	slots += 1
	empty += if off then 0 else 1
	onCar = math.max(onCar, tonumber(off or 0) :: number)
	for far in string.gmatch(line, "Bolt%d+ ([%d.]+)") do
		bolts = math.max(bolts, tonumber(far) :: number)
		if tonumber(far) :: number > 0.02 then
			print("NO  a bolt hangs in the air: " .. line)
			empty += 1
			break
		end
	end
end
print(
	`car: {slots} places, {empty} empty, at most {onCar} studs off, bolts at most {bolts} from the metal`
)

fs.writeFile(room .. "/answers.txt", table.concat(answers, "\n"))
local saved = run(
	python,
	{ "-X", "utf8", "studio.py", "save", room .. "/answers.txt", table.unpack(names) },
	HOME .. "scripts"
)
print(`save: {select(2, string.gsub(saved, "%.rbxm", ""))} parts`)
local count = 0
for _ in surfaces do
	count += 1
end
print(`pictures on a SurfaceAppearance, so texture packs: {count}`)

local check = process.exec("lune", { "run", MODELS .. "scripts/check_rbxm.luau" }, { cwd = room })
print(string.sub(check.stdout, 1, 3000) .. check.stderr)
if not check.ok or empty > 0 or worst > 0.001 or onCar > 0.001 then
	process.exit(1)
end
