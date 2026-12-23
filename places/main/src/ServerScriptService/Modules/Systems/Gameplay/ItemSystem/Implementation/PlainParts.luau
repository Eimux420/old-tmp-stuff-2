--!strict

--[[
	The parts that a plain block can't stand for, because players work on them
	from close by. They are built like the finished models: the same sizes, the
	zero point in the same place, a "Mount" there, and a "BoltN" for each bolt.
	The side that faces out of the car is +X.
]]
local Module = {}

type Look = { Color: Color3, Material: Enum.Material }

const RUBBER: Look = { Color = Color3.fromRGB(32, 32, 35), Material = Enum.Material.Rubber }
const STEEL: Look = { Color = Color3.fromRGB(176, 180, 188), Material = Enum.Material.Metal }
const DARK: Look = { Color = Color3.fromRGB(58, 60, 66), Material = Enum.Material.Metal }
const BLACK: Look = { Color = Color3.fromRGB(20, 20, 22), Material = Enum.Material.SmoothPlastic }
const RUST: Look = { Color = Color3.fromRGB(122, 74, 48), Material = Enum.Material.CorrodedMetal }
const SPRING: Look = { Color = Color3.fromRGB(150, 40, 36), Material = Enum.Material.Metal }

-- The wheel is this wide and this high, tyre included.
const WHEEL_WIDTH, WHEEL_HEIGHT = 0.58, 2.07
-- How far the wheel's bolts are from its middle.
const WHEEL_BOLTS = 0.2

local function make(model: Model, name: string, size: Vector3, place: CFrame, look: Look): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = place
	part.Color = look.Color
	part.Material = look.Material
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = model
	return part
end

-- A round plate or tube, along the place's X axis.
local function disc(
	model: Model,
	name: string,
	length: number,
	width: number,
	place: CFrame,
	look: Look
): Part
	local part = make(model, name, Vector3.new(length, width, width), place, look)
	part.Shape = Enum.PartType.Cylinder
	return part
end

-- A square bar between two points.
local function bar(
	model: Model,
	name: string,
	from: Vector3,
	to: Vector3,
	thickness: number,
	look: Look
)
	local size = Vector3.new(thickness, thickness, (to - from).Magnitude)
	make(model, name, size, CFrame.lookAt((from + to) / 2, to), look)
end

local function addPoint(root: BasePart, name: string, place: CFrame)
	local point = Instance.new("Attachment")
	point.Name = name
	point.CFrame = place
	point.Parent = root
end

-- A bolt's point, which looks out of the bolt's head.
local function addBolt(root: BasePart, number: number, at: Vector3)
	addPoint(root, `Bolt{number}`, CFrame.lookAlong(at, Vector3.xAxis))
end

-- Makes the pieces one thing that can be carried: all of them follow root.
local function join(model: Model, root: BasePart)
	model.PrimaryPart = root
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") and part ~= root then
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = root
			weld.Part1 = part
			weld.Parent = part
		end
	end
end

-- Where a part sits in the hands: its outer side towards the player, and low,
-- so it does not hide the car from the player's own eyes.
local function heldLow(down: number): CFrame
	return CFrame.new(0, -down, -1.8) * CFrame.Angles(0, -math.pi / 2, 0)
end

function Module.wheel(): Model
	local model = Instance.new("Model")
	model.Name = "Wheel"
	local tyre = disc(model, "Tyre", WHEEL_WIDTH, WHEEL_HEIGHT, CFrame.identity, RUBBER)
	disc(model, "Sidewall", WHEEL_WIDTH + 0.02, 1.86, CFrame.identity, BLACK)
	disc(model, "Rim", WHEEL_WIDTH + 0.04, 1.36, CFrame.identity, STEEL)
	disc(model, "Dish", WHEEL_WIDTH + 0.05, 1.16, CFrame.identity, DARK)
	disc(model, "Plate", WHEEL_WIDTH + 0.06, 1.0, CFrame.identity, STEEL)
	for hole = 1, 8 do
		local angle = math.rad(hole * 45)
		local at = Vector3.new(0, math.cos(angle), math.sin(angle)) * 0.4
		disc(model, "Hole", WHEEL_WIDTH + 0.07, 0.13, CFrame.new(at), BLACK)
	end
	disc(model, "Hub", WHEEL_WIDTH + 0.1, 0.2, CFrame.identity, DARK)
	for _, part in model:GetChildren() do
		(part :: BasePart).CanCollide = part == tyre
	end

	addPoint(tyre, "Mount", CFrame.identity)
	for bolt = 1, 4 do
		local angle = math.rad((bolt - 0.5) * 90)
		local at = Vector3.new(
			WHEEL_WIDTH / 2 + 0.04,
			WHEEL_BOLTS * math.cos(angle),
			WHEEL_BOLTS * math.sin(angle)
		)
		addBolt(tyre, bolt, at)
	end
	join(model, tyre)
	model:SetAttribute("Hold", heldLow(0.8))
	return model
end

--[[
	A front corner: hub, brake disc, strut and arm. Its zero point is the
	middle of the wheel that goes on it.
]]
function Module.corner(): Model
	local model = Instance.new("Model")
	model.Name = "Front corner"
	local upright =
		make(model, "Upright", Vector3.new(0.26, 1.7, 0.5), CFrame.new(-0.6, 0.1, 0), RUST)
	disc(model, "Disc", 0.12, 1.2, CFrame.new(-0.36, 0, 0), STEEL)
	disc(model, "Hub", 0.2, 0.56, CFrame.new(-0.36, 0, 0), DARK)
	for stud = 1, 4 do
		local angle = math.rad((stud - 0.5) * 90)
		local at = Vector3.new(-0.16, WHEEL_BOLTS * math.cos(angle), WHEEL_BOLTS * math.sin(angle))
		disc(model, "Stud", 0.3, 0.07, CFrame.new(at), STEEL)
	end
	local clamp =
		make(model, "Clamp", Vector3.new(0.14, 0.62, 0.62), CFrame.new(-0.5, 0.94, 0), DARK)
	make(model, "Foot", Vector3.new(0.14, 0.34, 0.78), CFrame.new(-0.5, -0.8, 0), DARK)
	bar(model, "Arm", Vector3.new(-0.6, -0.8, 0), Vector3.new(-1.45, -0.62, 0), 0.24, RUST)
	local upwards = CFrame.Angles(0, 0, math.rad(97))
	disc(model, "Strut", 1.9, 0.26, CFrame.new(-0.78, 1.1, 0) * upwards, DARK)
	disc(model, "Spring", 0.72, 0.56, CFrame.new(-0.84, 1.5, 0) * upwards, SPRING)
	for _, part in model:GetChildren() do
		(part :: BasePart).CanCollide = part == upright or part == clamp or part.Name == "Disc"
	end

	addPoint(upright, "Mount", upright.CFrame:Inverse())
	const BOLTS = {
		Vector3.new(-0.42, 1.12, -0.19),
		Vector3.new(-0.42, 1.12, 0.19),
		Vector3.new(-0.42, 0.78, 0),
		Vector3.new(-0.42, -0.8, -0.25),
		Vector3.new(-0.42, -0.8, 0.25),
	}
	for bolt, at in BOLTS do
		addBolt(upright, bolt, upright.CFrame:PointToObjectSpace(at))
	end
	join(model, upright)
	model:SetAttribute("Hold", heldLow(1.2))
	return model
end

return Module
