--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const HandPlaces = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/HandPlaces"
)

-- Up in the air, away from everything the open place holds, and turned
const BODY = CFrame.new(4000, 900, -4000) * CFrame.Angles(0, math.rad(35), 0)
const HAND = Vector3.new(0.6, 0.3, 0.6)
const HELD = CFrame.new(0, -0.5, -1.8)

local made: { Instance } = {}

afterEach(function()
	for _, thing in made do
		thing:Destroy()
	end
	table.clear(made)
end)

local function thing(size: Vector3, shape: Enum.PartType?): Model
	local model = Instance.new("Model")
	local part = Instance.new("Part")
	part.Anchored = true
	part.Shape = shape or Enum.PartType.Block
	part.Size = size
	part.CFrame = BODY * HELD
	part.Parent = model
	model.PrimaryPart = part
	model.Parent = workspace
	table.insert(made, model)
	return model
end

-- Where the hands are, seen from the body
local function find(model: Model): (CFrame, CFrame)
	return BODY:ToObjectSpace(HandPlaces.find(model, BODY, HAND, "Left")),
		BODY:ToObjectSpace(HandPlaces.find(model, BODY, HAND, "Right"))
end

describe("the places of the hands", function()
	it("are at both sides of a thing, with the palms against it", function()
		local left, right = find(thing(Vector3.new(1.6, 1, 0.8)))

		expect(left.X).toBeCloseTo(-0.8 - HAND.X / 2)
		expect(right.X).toBeCloseTo(0.8 + HAND.X / 2)
		expect(right.Y).toBeCloseTo(left.Y)
		expect(right.Z).toBeCloseTo(left.Z)
	end)

	it("have the fingers forwards", function()
		local left, right = find(thing(Vector3.new(1.6, 1, 0.8)))

		-- An arm hangs along its own Y, so its fingers are at -Y.
		expect((-left.UpVector):FuzzyEq(Vector3.new(0, 0, -1), 0.001)).toBe(true)
		expect((-right.UpVector):FuzzyEq(Vector3.new(0, 0, -1), 0.001)).toBe(true)
	end)

	it("follow a round thing instead of the box around it", function()
		-- A cylinder is round around its X.
		local model = thing(Vector3.new(0.7, 2.2, 2.2), Enum.PartType.Cylinder)
		model:PivotTo(BODY * HELD * CFrame.Angles(0, math.pi / 2, 0))

		local _, right = find(model)

		expect(right.X - HAND.X / 2).toBeLessThan(1.08)
		expect(right.X - HAND.X / 2).toBeGreaterThan(0.95)
	end)

	it("are below a thing that is too wide for the arms", function()
		local left, right = find(thing(Vector3.new(3.6, 0.4, 1)))

		local under = HELD.Y - 0.2
		expect(right.Y).toBeCloseTo(under - HAND.X / 2)
		expect(left.Y).toBeCloseTo(right.Y)
		expect(right.X).toBeCloseTo(-left.X)
		-- The palm of the right hand is on its -X, and that of the left on its X.
		expect((-right.RightVector):FuzzyEq(Vector3.yAxis, 0.001)).toBe(true)
		expect(left.RightVector:FuzzyEq(Vector3.yAxis, 0.001)).toBe(true)
	end)

	it("don't care what else is beside the thing", function()
		local model = thing(Vector3.new(1.6, 1, 0.8))
		local before = select(2, find(model))
		local wall = Instance.new("Part")
		wall.Anchored = true
		wall.Size = Vector3.new(0.2, 6, 6)
		wall.CFrame = BODY * HELD * CFrame.new(1.4, 0, 0)
		wall.Parent = workspace
		table.insert(made, wall)

		expect(select(2, find(model)):FuzzyEq(before, 0.001)).toBe(true)
	end)
end)

describe("how high a thing is in first person", function()
	-- A wheel as it is held: its middle, half its size, and the eyes over the body
	local MIDDLE, HALF, EYE = Vector3.new(0, -0.8, -1.8), Vector3.new(1.1, 1.1, 0.35), 1.5

	-- How far under the middle of the picture the top of it is, in degrees
	local function topUnder(pitch: number): number
		local top = MIDDLE.Y + HALF.Y + HandPlaces.lift(MIDDLE, HALF, EYE, math.rad(pitch))
		return pitch - math.deg(math.atan2(top - EYE, -MIDDLE.Z))
	end

	it("keeps its top at the lower edge, ahead and a little up or down", function()
		for _, pitch in { -10, 0, 10, 20 } do
			expect(topUnder(pitch)).toBeCloseTo(20)
		end
	end)

	it("never goes further down than the arms reach", function()
		expect(HandPlaces.lift(MIDDLE, HALF, EYE, math.rad(-80))).toBe(-0.5)
	end)

	it("never jumps while the player looks from their feet to the sky", function()
		local before = HandPlaces.lift(MIDDLE, HALF, EYE, math.rad(-89))
		for pitch = -88, 89 do
			local now = HandPlaces.lift(MIDDLE, HALF, EYE, math.rad(pitch))
			expect(now).toBeGreaterThanOrEqual(before)
			expect(now - before).toBeLessThan(0.1)
			before = now
		end
	end)
end)
