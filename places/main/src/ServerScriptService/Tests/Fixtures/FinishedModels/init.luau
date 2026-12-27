--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const Data = require("@self/Data")
const Road = require("@self/Road")
const World = require("@self/World")

--[[
	Stand-ins for the finished models, out of plain boxes. They have the names,
	the sizes, the places and the points of the real files, so the whole swap can
	be tried before those are in Roblox. They are for tests only.

	They are put together as assets/models/scripts/studio.py puts the real ones
	together, with what is easy to get wrong: every mesh is turned half around,
	so the PrimaryPart looks the wrong way, and the zero point is Mount and not
	the pivot.
]]
local Module = {}

type Numbers = { number }
type Mesh = { middle: Numbers, size: Numbers }
type Point = { at: Numbers, out: Numbers? }
type Held = { middle: Numbers, right: Numbers, up: Numbers }
type About = {
	main: string,
	collides: boolean,
	painted: boolean,
	meshes: { [string]: Mesh },
	points: { [string]: Point },
	held: Held?,
}
export type Slot = { at: Numbers, turn: number, model: string? }

const Models: { [string]: any } = table.clone(Data.models :: any)
for _, more in { World.models, Road.models } :: { any } do
	for name, about in more do
		Models[name] = about
	end
end
const FOLDER = "Models"
const PICTURE = "rbxassetid://93458529212632"
const PAINT = Color3.fromHex("D9641E")
const GLASS_COLOUR, GLASS_CLEAR = Color3.fromHex("9FB6C2"), 0.65

local function vector(numbers: Numbers): Vector3
	return Vector3.new(numbers[1], numbers[2], numbers[3])
end

local function addMesh(model: Model, about: About, name: string, mesh: Mesh): MeshPart
	-- Without a mesh it is a box that can have a picture, as the real one has.
	local part = Instance.new("MeshPart")
	part.Name = name
	part.Size = vector(mesh.size)
	part.CFrame =
		CFrame.fromMatrix(vector(mesh.middle), -Vector3.xAxis, Vector3.yAxis, -Vector3.zAxis)
	part.Material = Enum.Material.SmoothPlastic
	part.CanCollide = about.collides
	part.CanQuery = about.collides
	part.Color = Color3.new(1, 1, 1)
	if string.sub(name, 1, 5) == "Glass" then
		part.Color = GLASS_COLOUR
		part.Transparency = GLASS_CLEAR
	elseif about.painted then
		part.Color = PAINT
	else
		part.TextureID = PICTURE
	end
	part.Parent = model
	return part
end

local function addPoint(main: BasePart, name: string, point: Point)
	local place = CFrame.new(vector(point.at))
	if point.out then
		local out = vector(point.out)
		local up = if math.abs(out.Y) > 0.9 then Vector3.zAxis else Vector3.yAxis
		place = CFrame.lookAlong(place.Position, out, up)
	end
	local attachment = Instance.new("Attachment")
	attachment.Name = name
	attachment.CFrame = main.CFrame:ToObjectSpace(place)
	attachment.Parent = main
end

-- The middle of all meshes together
local function middleOf(meshes: { [string]: Mesh }): Vector3
	local low, high = Vector3.one * math.huge, Vector3.one * -math.huge
	for _, mesh in meshes do
		low = low:Min(vector(mesh.middle) - vector(mesh.size) / 2)
		high = high:Max(vector(mesh.middle) + vector(mesh.size) / 2)
	end
	return (low + high) / 2
end

--[[
	The names of all finished models.
]]
function Module.names(): { string }
	local names = {}
	for name in Models do
		table.insert(names, name)
	end
	table.sort(names)
	return names
end

--[[
	Where the finished parts go on the Kettu, from the ground under its middle,
	and the model that goes there.
]]
function Module.slots(): { [string]: Slot }
	return Data.slots :: any
end

--[[
	A new stand-in for a finished model.
]]
function Module.build(name: string): Model
	local about: About = Models[name] or error(`there is no finished model {name}`, 2)
	local model = Instance.new("Model")
	model.Name = name
	local parts: { [string]: MeshPart } = {}
	for mesh, box in about.meshes do
		parts[mesh] = addMesh(model, about, mesh, box)
	end
	local main = parts[about.main]
	model.PrimaryPart = main
	for mesh, part in parts do
		if part ~= main then
			local weld = Instance.new("WeldConstraint")
			weld.Name = `{mesh}Weld`
			weld.Part0 = main
			weld.Part1 = part
			weld.Parent = main
		end
	end
	for point, place in about.points do
		addPoint(main, point, place)
	end
	local held = about.held
	if held then
		local turn = CFrame.fromMatrix(Vector3.zero, vector(held.right), vector(held.up))
		local offset = vector(held.middle) - turn:VectorToWorldSpace(middleOf(about.meshes))
		model:SetAttribute("Hold", (turn + offset) * main.CFrame)
	end
	return model
end

--[[
	Puts these stand-ins, or all, where the game looks for the finished models.
	The answer takes them away again.
]]
function Module.put(names: { string }?): () -> ()
	assert(ReplicatedStorage:FindFirstChild(FOLDER) == nil, "the finished models are there already")
	local folder = Instance.new("Folder")
	folder.Name = FOLDER
	for _, name in names or Module.names() do
		Module.build(name).Parent = folder
	end
	folder.Parent = ReplicatedStorage
	return function()
		folder:Destroy()
	end
end

return Module
