--!strict

--[[
	The engine's parts out of plain pieces, for the engine on its stand. They have
	the measures, the zero points and the bolts of the finished models (branch
	engine-models). All numbers count from the middle of the crankshaft: right, up
	and back.
]]
local Module = {}

type Look = { Color: Color3, Material: Enum.Material }

const Metal = Enum.Material.Metal
const CAST: Look = { Color = Color3.fromRGB(164, 168, 176), Material = Metal }
const DARK: Look = { Color = Color3.fromRGB(48, 50, 56), Material = Metal }
const TIN: Look = { Color = Color3.fromRGB(30, 31, 34), Material = Metal }
const BLUE: Look = { Color = Color3.fromRGB(52, 92, 150), Material = Metal }
const COPPER: Look = { Color = Color3.fromRGB(196, 112, 58), Material = Metal }
const BRASS: Look = { Color = Color3.fromRGB(214, 172, 74), Material = Metal }

-- Where each part's own zero point is on the engine. The stand has its slots
-- there.
Module.Slots = {
	pistons = Vector3.new(0, 0.3, 0),
	cam = Vector3.new(-0.225, 0.33, -0.8),
	oilpump = Vector3.new(0, -0.15, 0.36),
	oilpan = Vector3.new(0, -0.07, 0),
	gasket = Vector3.new(0, 0.64, 0),
	head = Vector3.new(0, 0.676, 0),
}
-- Where the four cylinders are along the engine
Module.Cylinders = { -0.54, -0.18, 0.18, 0.54 }

-- To which side of the crankshaft each piston's rod goes, how far, and where its
-- two bolts are from there
const SIDES = { 1, -1, -1, 1 }
const THROW, PIN, EAR = 0.13, 0.399, 0.088

const DOWN, UP, AHEAD = -Vector3.yAxis, Vector3.yAxis, -Vector3.zAxis

-- One part while it is built. Zero is its place on the engine.
type Build = { Model: Model, Zero: Vector3, Bolts: { CFrame } }

-- The pieces that a loose part lies on
const SOLID: { [string]: boolean? } = {
	Piston = true,
	Cap = true,
	Plate = true,
	Pump = true,
	Sieve = true,
	Rim = true,
	Shallow = true,
	Deep = true,
	Cover = true,
	Pulley = true,
	Shaft = true,
	Sheet = true,
	Head = true,
}

local function start(name: string, zero: Vector3): Build
	local model = Instance.new("Model")
	model.Name = name
	return { Model = model, Zero = zero, Bolts = {} }
end

local function box(build: Build, name: string, size: Vector3, at: Vector3, look: Look): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = CFrame.new(at - build.Zero)
	part.Color = look.Color
	part.Material = look.Material
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.CanCollide = SOLID[name] == true
	part.Parent = build.Model
	return part
end

-- A place that looks this way, for any way.
local function looking(at: Vector3, way: Vector3): CFrame
	local up = if math.abs(way.Y) > 0.9 then Vector3.zAxis else Vector3.yAxis
	return CFrame.lookAlong(at, way, up)
end

-- A round piece whose axis runs along way.
local function round(
	build: Build,
	name: string,
	length: number,
	width: number,
	at: Vector3,
	way: Vector3,
	look: Look
): Part
	local part = box(build, name, Vector3.new(length, width, width), at, look)
	part.Shape = Enum.PartType.Cylinder
	part.CFrame = looking(at - build.Zero, way) * CFrame.Angles(0, math.pi / 2, 0)
	return part
end

-- The next bolt: its head, and the point that looks out of it.
local function bolt(build: Build, width: number, at: Vector3, way: Vector3)
	round(build, "BoltHead", 0.05, width, at - way * 0.02, way, BRASS)
	table.insert(build.Bolts, looking(at - build.Zero, way))
end

-- Makes the pieces one part that can be carried and fitted.
local function finish(build: Build, root: Part, hold: CFrame): Model
	local model = build.Model
	model.PrimaryPart = root
	local function addPoint(name: string, place: CFrame)
		local point = Instance.new("Attachment")
		point.Name = name
		point.CFrame = root.CFrame:ToObjectSpace(place)
		point.Parent = root
	end
	addPoint("Mount", CFrame.identity)
	for number, place in build.Bolts do
		addPoint(`Bolt{number}`, place)
	end
	for _, piece in model:GetChildren() do
		if piece:IsA("BasePart") and piece ~= root then
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = root
			weld.Part1 = piece
			weld.Parent = piece
		end
	end
	model:SetAttribute("Hold", hold)
	return model
end

function Module.pistons(): Model
	local build = start("Pistons", Module.Slots.pistons)
	for number, z in Module.Cylinders do
		local pin = Vector3.new(SIDES[number] * THROW, 0, z)
		local wrist = Vector3.new(0, PIN, z)
		local along = (wrist - pin).Unit
		local across = along:Cross(Vector3.zAxis)
		-- Up to the top of the block, so it shows there too
		round(build, "Piston", 0.24, 0.244, wrist + UP * 0.128, UP, CAST)
		local rod = box(build, "Rod", Vector3.new(0.07, 0.3, 0.06), Vector3.zero, DARK)
		rod.CFrame =
			CFrame.fromMatrix((pin + wrist) / 2 - build.Zero, across, along, across:Cross(along))
		local cap = box(build, "Cap", Vector3.new(0.27, 0.06, 0.09), Vector3.zero, DARK)
		cap.CFrame = rod.CFrame.Rotation + (pin - along * 0.03 - build.Zero)
		for _, side in { -1, 1 } do
			bolt(build, 0.07, pin + across * (side * EAR) - along * 0.08, -along)
		end
	end
	-- One piece holds all four, inside the block where nobody sees it.
	local spine = box(build, "Spine", Vector3.new(0.05, 0.05, 1.1), Vector3.new(0, 0.3, 0), DARK)
	return finish(build, spine, CFrame.new(0, -0.85, -1.7))
end

function Module.oilPump(): Model
	local build = start("Oil pump", Module.Slots.oilpump)
	local plate =
		box(build, "Plate", Vector3.new(0.13, 0.037, 0.4), Vector3.new(0, -0.174, 0.12), CAST)
	box(build, "Plate", Vector3.new(0.3, 0.037, 0.3), Vector3.new(0, -0.174, 0.44), CAST)
	round(build, "Pump", 0.175, 0.2, Vector3.new(0, -0.275, 0.49), DOWN, CAST)
	round(build, "Tube", 0.1, 0.07, Vector3.new(0, -0.405, 0.49), DOWN, DARK)
	round(build, "Sieve", 0.06, 0.24, Vector3.new(0, -0.477, 0.49), DOWN, DARK)
	for _, at in
		{
			Vector3.new(0, -0.232, 0),
			Vector3.new(-0.095, -0.232, 0.35),
			Vector3.new(0.095, -0.232, 0.35),
		}
	do
		bolt(build, 0.09, at, DOWN)
	end
	return finish(build, plate, CFrame.new(0, -0.7, -1.4))
end

function Module.oilPan(): Model
	local build = start("Oil pan", Module.Slots.oilpan)
	local rim = box(build, "Rim", Vector3.new(0.84, 0.03, 1.57), Vector3.new(0, -0.09, 0), TIN)
	box(build, "Shallow", Vector3.new(0.59, 0.165, 0.95), Vector3.new(0, -0.187, -0.26), TIN)
	box(build, "Deep", Vector3.new(0.59, 0.475, 0.53), Vector3.new(0, -0.342, 0.475), TIN)
	for _, x in { -0.36, 0.36 } do
		for _, z in { -0.62, 0, 0.62 } do
			bolt(build, 0.075, Vector3.new(x, -0.14, z), DOWN)
		end
	end
	-- The drain plug
	bolt(build, 0.12, Vector3.new(0.37, -0.47, 0.47), Vector3.xAxis)
	return finish(build, rim, CFrame.new(0, -0.7, -1.9))
end

function Module.camshaft(): Model
	local build = start("Camshaft", Module.Slots.cam)
	-- The tin cover over the chain, in front of the block
	local cover = round(build, "Cover", 0.14, 0.5, Vector3.new(0, 0, -0.875), AHEAD, BLUE)
	round(build, "Cover", 0.14, 0.45, Vector3.new(-0.225, 0.33, -0.875), AHEAD, BLUE)
	local middle = box(build, "Cover", Vector3.new(0.46, 0.4, 0.138), Vector3.zero, BLUE)
	middle.CFrame = CFrame.new(Vector3.new(-0.1125, 0.165, -0.875) - build.Zero)
		* CFrame.Angles(0, 0, math.atan2(0.225, 0.33))
	round(build, "Pulley", 0.1, 0.3, Vector3.new(0, 0, -1.01), AHEAD, DARK)
	round(build, "Shaft", 1.5, 0.06, Vector3.new(-0.225, 0.33, -0.08), AHEAD, CAST)
	for _, z in Module.Cylinders do
		round(build, "Lobe", 0.05, 0.13, Vector3.new(-0.225, 0.33, z), AHEAD, CAST)
	end
	for _, at in
		{
			Vector3.new(0.141, -0.141, -0.985),
			Vector3.new(-0.39, 0.295, -0.985),
			Vector3.new(-0.14, 0.475, -0.985),
		}
	do
		bolt(build, 0.075, at, AHEAD)
	end
	bolt(build, 0.12, Vector3.new(0, 0, -1.105), AHEAD)
	return finish(build, cover, CFrame.new(0, -0.8, -1.5) * CFrame.Angles(0, math.pi, 0))
end

function Module.gasket(): Model
	local build = start("Head gasket", Module.Slots.gasket)
	-- Thicker than the finished one, or it would sink into the ground
	local sheet =
		box(build, "Sheet", Vector3.new(0.68, 0.06, 1.62), Vector3.new(0, 0.655, 0), COPPER)
	for _, z in Module.Cylinders do
		round(build, "Hole", 0.064, 0.28, Vector3.new(0, 0.655, z), UP, DARK)
	end
	return finish(build, sheet, CFrame.new(0, -0.7, -1.7))
end

function Module.cylinderHead(): Model
	local build = start("Cylinder head", Module.Slots.head)
	local zero = build.Zero
	local cast =
		box(build, "Head", Vector3.new(0.66, 0.4, 1.58), zero + Vector3.new(0, 0.2, 0), CAST)
	round(build, "Shaft", 1.36, 0.056, zero + Vector3.new(-0.02, 0.535, 0), AHEAD, DARK)
	for _, z in { -0.36, 0, 0.36 } do
		local at = zero + Vector3.new(-0.02, 0.47, z)
		box(build, "Post", Vector3.new(0.08, 0.16, 0.07), at, CAST)
	end
	for _, z in Module.Cylinders do
		for _, side in { -0.07, 0.07 } do
			local at = zero + Vector3.new(0.105, 0.45, z + side)
			round(build, "Spring", 0.1, 0.08, at, UP, DARK)
			box(
				build,
				"Rocker",
				Vector3.new(0.26, 0.03, 0.05),
				at + Vector3.new(-0.11, 0.08, 0),
				CAST
			)
		end
	end
	for _, x in { -0.252, 0.252 } do
		for _, z in { -0.69, -0.23, 0.23, 0.69 } do
			bolt(build, 0.125, zero + Vector3.new(x, 0.465, z), UP)
		end
	end
	return finish(build, cast, CFrame.new(0, -1.1, -1.9))
end

return Module
