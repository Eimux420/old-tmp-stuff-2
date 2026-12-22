--!strict

const Shapes = require("./_Shapes")
const TestParts = require("./_TestParts")

--[[
	A stand-in for the Kettu, on wooden blocks and without its front wheels.
	Its lines follow the shape the developer picked: car axes in studs, with
	-Z the front, +X the right side, and the ground at 0.
]]
local Module = {}

const PAINT: Shapes.Look =
	{ Color = Color3.fromRGB(222, 112, 38), Material = Enum.Material.SmoothPlastic }
const DARK: Shapes.Look = { Color = Color3.fromRGB(44, 46, 52), Material = Enum.Material.Metal }
const BLACK: Shapes.Look =
	{ Color = Color3.fromRGB(24, 24, 27), Material = Enum.Material.SmoothPlastic }
const STEEL: Shapes.Look = { Color = Color3.fromRGB(160, 164, 172), Material = Enum.Material.Metal }
const LAMP: Shapes.Look =
	{ Color = Color3.fromRGB(255, 240, 205), Material = Enum.Material.SmoothPlastic }
const RED: Shapes.Look =
	{ Color = Color3.fromRGB(170, 34, 32), Material = Enum.Material.SmoothPlastic }
const GLASS: Shapes.Look = {
	Color = Color3.fromRGB(176, 204, 216),
	Material = Enum.Material.Glass,
	Transparency = 0.45,
}
const WOOD: Shapes.Look = { Color = Color3.fromRGB(150, 112, 72), Material = Enum.Material.Wood }

const AXLE, TRACK, RADIUS = 4.286, 2.357, 1.036
-- How high the blocks hold the car.
const LIFT = 0.55

const TURNED = CFrame.Angles(0, math.pi, 0)
const SLOTS: { [string]: CFrame } = {
	wheel_fl = CFrame.new(-TRACK, RADIUS, -AXLE) * TURNED,
	wheel_fr = CFrame.new(TRACK, RADIUS, -AXLE),
	corner_fl = CFrame.new(-TRACK, RADIUS, -AXLE) * TURNED,
	corner_fr = CFrame.new(TRACK, RADIUS, -AXLE),
	carb = CFrame.new(0.34, 2.10, -4.0),
}

local function buildSide(model: Model, car: CFrame, side: number)
	local function panel(name: string, size: Vector3, y: number, z: number)
		Shapes.box(model, name, size, car * CFrame.new(side * 2.45, y, z), PAINT)
	end
	panel("Wing", Vector3.new(0.7, 2.2, 1.35), 1.95, -6.22)
	panel("Arch", Vector3.new(0.7, 0.75, 2.6), 2.68, -4.28)
	panel("Wing", Vector3.new(0.7, 2.2, 1.0), 1.95, -2.48)
	panel("Door", Vector3.new(0.7, 2.2, 4.1), 1.95, 0.1)
	panel("Quarter", Vector3.new(0.7, 2.2, 0.8), 1.95, 2.58)
	panel("Arch", Vector3.new(0.7, 0.75, 2.6), 2.68, 4.28)
	panel("Quarter", Vector3.new(0.7, 2.2, 1.9), 1.95, 6.5)
	for _, z in { -1.96, 2.17 } do
		local gap = Vector3.new(0.72, 2.1, 0.05)
		Shapes.box(model, "Gap", gap, car * CFrame.new(side * 2.45, 1.98, z), BLACK)
	end
	Shapes.box(
		model,
		"Handle",
		Vector3.new(0.08, 0.12, 0.5),
		car * CFrame.new(side * 2.83, 2.6, 1.6),
		STEEL
	)
	Shapes.box(
		model,
		"Lining",
		Vector3.new(0.12, 2.1, 2.7),
		car * CFrame.new(side * 1.62, 1.7, -4.28),
		DARK
	)
	Shapes.bar(
		model,
		"Pillar",
		Vector3.new(side * 2.5, 3.05, -2.05),
		Vector3.new(side * 2.25, 4.8, -1.02),
		0.18,
		car,
		PAINT
	)
	Shapes.bar(
		model,
		"Pillar",
		Vector3.new(side * 2.5, 3.05, 4.12),
		Vector3.new(side * 2.25, 4.8, 3.42),
		0.3,
		car,
		PAINT
	)
	Shapes.box(
		model,
		"Side window",
		Vector3.new(0.06, 1.7, 4.9),
		car * CFrame.new(side * 2.36, 3.92, 1.2) * CFrame.Angles(0, 0, side * 0.12),
		GLASS
	)
	Shapes.disc(
		model,
		"Headlight",
		0.12,
		0.8,
		car * CFrame.new(side * 1.9, 2.3, -6.93) * CFrame.Angles(0, math.pi / 2, 0),
		LAMP
	)
	Shapes.box(
		model,
		"Rear light",
		Vector3.new(0.8, 0.5, 0.08),
		car * CFrame.new(side * 1.75, 2.3, 7.5),
		RED
	)
	for _, z in { -2.6, 2.7 } do
		Shapes.box(
			model,
			"Block",
			Vector3.new(1.3, 0.68 + LIFT, 1.1),
			car * CFrame.new(side * 1.7, (0.68 - LIFT) / 2, z),
			WOOD
		)
	end

	-- The rear wheels are on for good: this test is about the front.
	local wheel = TestParts.wheel()
	wheel.Name = "Rear wheel"
	local turn = if side < 0 then TURNED else CFrame.identity
	wheel:PivotTo(car * CFrame.new(side * TRACK, RADIUS, AXLE) * turn)
	for _, part in wheel:GetChildren() do
		(part :: BasePart).Anchored = true
	end
	wheel.Parent = model
end

--[[
	Builds the car with its zero point at place, plus the height of the
	blocks. Its PrimaryPart holds the slots.
]]
function Module.build(place: CFrame): Model
	local model = Instance.new("Model")
	model.Name = "Kettu stand-in"
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	local car = place * CFrame.new(0, LIFT, 0)

	local root = Shapes.box(model, "Root", Vector3.one, car, BLACK)
	root.Transparency = 1
	root.CanCollide = false
	root.CanQuery = false
	model.PrimaryPart = root
	for slotId, point in SLOTS do
		Shapes.point(root, slotId, point)
	end

	local function box(name: string, size: Vector3, at: Vector3, look: Shapes.Look)
		Shapes.box(model, name, size, car * CFrame.new(at), look)
	end
	box("Floor", Vector3.new(4.5, 0.3, 14), Vector3.new(0, 0.83, 0.3), DARK)
	box("Front", Vector3.new(4.3, 1.1, 0.3), Vector3.new(0, 1.42, -6.75), PAINT)
	box("Grille", Vector3.new(3, 0.62, 0.2), Vector3.new(0, 2.3, -6.8), BLACK)
	box("Front edge", Vector3.new(4.3, 0.3, 0.3), Vector3.new(0, 2.88, -6.75), PAINT)
	box("Radiator", Vector3.new(3, 1.5, 0.3), Vector3.new(0, 1.85, -6.2), BLACK)
	box("Bulkhead", Vector3.new(4.2, 2.1, 0.2), Vector3.new(0, 2, -2.1), DARK)
	box("Scuttle", Vector3.new(4.3, 0.12, 0.5), Vector3.new(0, 3.08, -2.2), PAINT)
	box("Engine", Vector3.new(1.3, 1.2, 2.3), Vector3.new(0, 1.55, -4.2), STEEL)
	box("Head", Vector3.new(0.9, 0.4, 2.2), Vector3.new(0, 2.32, -4.2), DARK)
	box("Seat", Vector3.new(3.4, 0.5, 1.5), Vector3.new(0, 1.7, 0.4), BLACK)
	box("Seat back", Vector3.new(3.4, 1.6, 0.35), Vector3.new(0, 2.7, 1.25), BLACK)
	box("Boot lid", Vector3.new(4.3, 0.14, 3.3), Vector3.new(0, 3.02, 5.8), PAINT)
	box("Rear", Vector3.new(4.3, 2.1, 0.3), Vector3.new(0, 1.95, 7.3), PAINT)
	box("Roof", Vector3.new(4.7, 0.18, 4.6), Vector3.new(0, 4.87, 1.2), PAINT)
	Shapes.box(
		model,
		"Windscreen",
		Vector3.new(4.5, 1.95, 0.06),
		car * CFrame.new(0, 3.95, -1.55) * CFrame.Angles(math.rad(30), 0, 0),
		GLASS
	)
	Shapes.box(
		model,
		"Rear window",
		Vector3.new(4.5, 1.85, 0.06),
		car * CFrame.new(0, 3.95, 3.75) * CFrame.Angles(math.rad(-22), 0, 0),
		GLASS
	)
	buildSide(model, car, -1)
	buildSide(model, car, 1)
	return model
end

return Module
