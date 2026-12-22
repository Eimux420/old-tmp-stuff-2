--!strict

const Shapes = require("./_Shapes")

--[[
	Stand-ins for loose parts, built like the model maker's: the same sizes,
	the zero point in the same place, a "Mount" there, and a "BoltN" for each
	bolt. The side that faces out of the car is +X.
]]
local Module = {}

const RUBBER: Shapes.Look = { Color = Color3.fromRGB(32, 32, 35), Material = Enum.Material.Rubber }
const STEEL: Shapes.Look = { Color = Color3.fromRGB(176, 180, 188), Material = Enum.Material.Metal }
const DARK: Shapes.Look = { Color = Color3.fromRGB(58, 60, 66), Material = Enum.Material.Metal }
const BLACK: Shapes.Look =
	{ Color = Color3.fromRGB(20, 20, 22), Material = Enum.Material.SmoothPlastic }
const RUST: Shapes.Look =
	{ Color = Color3.fromRGB(122, 74, 48), Material = Enum.Material.CorrodedMetal }
const SPRING: Shapes.Look = { Color = Color3.fromRGB(150, 40, 36), Material = Enum.Material.Metal }

-- The wheel is this wide and this high, tyre included.
const WHEEL_WIDTH, WHEEL_HEIGHT = 0.58, 2.07
-- How far the wheel's bolts are from its middle.
const WHEEL_BOLTS = 0.2

-- Where a part sits in the hands: its outer side towards the player, and low,
-- so it does not hide the car from the player's own eyes.
local function heldLow(down: number): CFrame
	return CFrame.new(0, -down, -1.8) * CFrame.Angles(0, -math.pi / 2, 0)
end

function Module.wheel(): Model
	local model = Instance.new("Model")
	model.Name = "Wheel"
	local tyre = Shapes.disc(model, "Tyre", WHEEL_WIDTH, WHEEL_HEIGHT, CFrame.identity, RUBBER)
	Shapes.disc(model, "Sidewall", WHEEL_WIDTH + 0.02, 1.86, CFrame.identity, BLACK)
	Shapes.disc(model, "Rim", WHEEL_WIDTH + 0.04, 1.36, CFrame.identity, STEEL)
	Shapes.disc(model, "Dish", WHEEL_WIDTH + 0.05, 1.16, CFrame.identity, DARK)
	Shapes.disc(model, "Plate", WHEEL_WIDTH + 0.06, 1.0, CFrame.identity, STEEL)
	for hole = 1, 8 do
		local angle = math.rad(hole * 45)
		local at = Vector3.new(0, math.cos(angle), math.sin(angle)) * 0.4
		Shapes.disc(model, "Hole", WHEEL_WIDTH + 0.07, 0.13, CFrame.new(at), BLACK)
	end
	Shapes.disc(model, "Hub", WHEEL_WIDTH + 0.1, 0.2, CFrame.identity, DARK)
	for _, part in model:GetChildren() do
		(part :: BasePart).CanCollide = part == tyre
	end

	Shapes.point(tyre, "Mount", CFrame.identity)
	for bolt = 1, 4 do
		local angle = math.rad((bolt - 0.5) * 90)
		local at = Vector3.new(
			WHEEL_WIDTH / 2 + 0.04,
			WHEEL_BOLTS * math.cos(angle),
			WHEEL_BOLTS * math.sin(angle)
		)
		Shapes.bolt(tyre, bolt, at, Vector3.xAxis)
	end
	Shapes.join(model, tyre)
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
		Shapes.box(model, "Upright", Vector3.new(0.26, 1.7, 0.5), CFrame.new(-0.6, 0.1, 0), RUST)
	Shapes.disc(model, "Disc", 0.12, 1.2, CFrame.new(-0.36, 0, 0), STEEL)
	Shapes.disc(model, "Hub", 0.2, 0.56, CFrame.new(-0.36, 0, 0), DARK)
	for stud = 1, 4 do
		local angle = math.rad((stud - 0.5) * 90)
		local at = Vector3.new(-0.16, WHEEL_BOLTS * math.cos(angle), WHEEL_BOLTS * math.sin(angle))
		Shapes.disc(model, "Stud", 0.3, 0.07, CFrame.new(at), STEEL)
	end
	local clamp =
		Shapes.box(model, "Clamp", Vector3.new(0.14, 0.62, 0.62), CFrame.new(-0.5, 0.94, 0), DARK)
	Shapes.box(model, "Foot", Vector3.new(0.14, 0.34, 0.78), CFrame.new(-0.5, -0.8, 0), DARK)
	Shapes.bar(
		model,
		"Arm",
		Vector3.new(-0.6, -0.8, 0),
		Vector3.new(-1.45, -0.62, 0),
		0.24,
		CFrame.identity,
		RUST
	)
	local upwards = CFrame.Angles(0, 0, math.rad(97))
	Shapes.disc(model, "Strut", 1.9, 0.26, CFrame.new(-0.78, 1.1, 0) * upwards, DARK)
	Shapes.disc(model, "Spring", 0.72, 0.56, CFrame.new(-0.84, 1.5, 0) * upwards, SPRING)
	for _, part in model:GetChildren() do
		(part :: BasePart).CanCollide = part == upright or part == clamp or part.Name == "Disc"
	end

	Shapes.point(upright, "Mount", upright.CFrame:Inverse())
	const BOLTS = {
		Vector3.new(-0.42, 1.12, -0.19),
		Vector3.new(-0.42, 1.12, 0.19),
		Vector3.new(-0.42, 0.78, 0),
		Vector3.new(-0.42, -0.8, -0.25),
		Vector3.new(-0.42, -0.8, 0.25),
	}
	for bolt, at in BOLTS do
		Shapes.bolt(upright, bolt, upright.CFrame:PointToObjectSpace(at), Vector3.xAxis)
	end
	Shapes.join(model, upright)
	model:SetAttribute("Hold", heldLow(1.2))
	return model
end

return Module
