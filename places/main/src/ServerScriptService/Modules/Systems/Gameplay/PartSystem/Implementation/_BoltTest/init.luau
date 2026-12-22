--!strict

const PartServerService = require("../SystemPackage/PartServerService")
const PartSharedService = require("../SystemPackage/PartSharedService")
const Shapes = require("@self/_Shapes")
const TestCar = require("@self/_TestCar")
const TestParts = require("@self/_TestParts")

--[[
	The Phase 0 bolt test (docs/specs/bolt-test.md): a car on blocks without
	its front wheels, a bench with loose parts, and signs that lead there. It
	is built when the game starts, west of the spawn.
]]
local Module = {}

const WOOD: Shapes.Look = { Color = Color3.fromRGB(134, 98, 64), Material = Enum.Material.Wood }
const PLANKS: Shapes.Look =
	{ Color = Color3.fromRGB(112, 86, 60), Material = Enum.Material.WoodPlanks }
const BOARD: Shapes.Look =
	{ Color = Color3.fromRGB(38, 52, 74), Material = Enum.Material.SmoothPlastic }
const WORDS = Color3.fromRGB(255, 244, 222)
const YELLOW = Color3.fromRGB(255, 208, 84)

const CAR_UID = "v1"
const FLOOR_TOP = 0.4
const BENCH_TOP = 3
-- The car's front points south, so its left side faces whoever comes from the
-- spawn.
const CAR_PLACE = CFrame.new(-62, FLOOR_TOP, 0) * CFrame.Angles(0, math.pi, 0)
const BENCH = Vector3.new(-50, 0, 11)

local function buildSign(parent: Instance, name: string, size: Vector3, place: CFrame): Part
	for _, side in { -1, 1 } do
		local post = CFrame.new(side * (size.X / 2 - 0.4), -place.Y / 2, 0.3)
		Shapes.box(parent, "Post", Vector3.new(0.4, place.Y, 0.3), place * post, WOOD)
	end
	return Shapes.box(parent, name, size, place, BOARD)
end

-- Signs look along their front face, so they turn to where players come from.
local function buildSigns(parent: Instance)
	local front = Enum.NormalId.Front
	local bold = Enum.Font.GothamBold
	local arrow = buildSign(
		parent,
		"Arrow sign",
		Vector3.new(9, 3, 0.3),
		CFrame.lookAlong(Vector3.new(-11, 5, -12), Vector3.new(0.6, 0, 1))
	)
	Shapes.words(arrow, front, "←  BOLT TEST", YELLOW, bold)

	local big = buildSign(
		parent,
		"Big sign",
		Vector3.new(20, 4.5, 0.4),
		CFrame.lookAlong(Vector3.new(-75, 10, 1), Vector3.xAxis)
	)
	Shapes.words(big, front, "BOLT TEST", YELLOW, bold)

	local steps = buildSign(
		parent,
		"Steps",
		Vector3.new(8, 4.6, 0.3),
		CFrame.lookAlong(Vector3.new(-49.5, 5.6, 17.5), Vector3.new(0.35, 0, -1))
	)
	local label = Shapes.words(
		steps,
		front,
		"1. Pick up the wheel.\n"
			.. "2. Carry it to the front of the car.\n"
			.. "3. Fit it on the green shape.\n"
			.. "4. Hold each ring until it is green.",
		WORDS,
		Enum.Font.Gotham
	)
	label.TextXAlignment = Enum.TextXAlignment.Left
end

local function buildBench(parent: Instance)
	local top = Vector3.new(9, 0.35, 3.2)
	local place = CFrame.new(BENCH + Vector3.new(0, BENCH_TOP - top.Y / 2, 0))
	Shapes.box(parent, "Bench", top, place, PLANKS)
	for _, x in { -4, 4 } do
		for _, z in { -1.2, 1.2 } do
			local height = BENCH_TOP - top.Y - FLOOR_TOP
			Shapes.box(
				parent,
				"Leg",
				Vector3.new(0.4, height, 0.4),
				CFrame.new(BENCH + Vector3.new(x, FLOOR_TOP + height / 2, z)),
				WOOD
			)
		end
	end
end

-- Lays a part down here with its outer side up.
local function layDown(model: Model, place: Vector3)
	model:PivotTo(CFrame.new(place) * CFrame.Angles(0, 0, math.pi / 2))
end

-- Adds a part that lies on the bench.
local function addLoose(uid: string, partType: string, model: Model, x: number, height: number)
	layDown(model, BENCH + Vector3.new(x, BENCH_TOP + height, 0))
	PartServerService:AddPart(
		{ u = uid, t = partType, at = PartSharedService.InWorld, c = 100 },
		model
	)
end

function Module:Start()
	local area = Instance.new("Folder")
	area.Name = "BoltTest"
	Shapes.box(
		area,
		"Floor",
		Vector3.new(38, FLOOR_TOP, 34),
		CFrame.new(-60, FLOOR_TOP / 2, 2),
		PLANKS
	)
	buildSigns(area)
	buildBench(area)
	local car = TestCar.build(CAR_PLACE)
	car.Parent = area
	area.Parent = workspace

	-- The head and the rear brakes stand for parts this test leaves out.
	PartServerService:AddCar(CAR_UID, car, { "head", "brakes_r" })
	local corner = TestParts.corner()
	-- On the floor beside the bench, for when it gets lost once it is off the car.
	layDown(corner, BENCH + Vector3.new(6.5, FLOOR_TOP + 1.5, 0))
	PartServerService:AddPart({
		u = "corner1",
		t = "corner_front",
		at = PartSharedService:AtSlot(CAR_UID, "corner_fl"),
		b = "88888",
		c = 100,
	}, corner)
	-- The first wheel goes on at once. The right side needs its corner first,
	-- which shows the orange shape and the red X.
	addLoose("wheel1", "wheel_steel", TestParts.wheel(), 0, 0.32)
	addLoose("wheel2", "wheel_steel", TestParts.wheel(), 2.8, 0.32)
	addLoose("corner2", "corner_front", TestParts.corner(), -2.8, 1.5)
end

return Module
