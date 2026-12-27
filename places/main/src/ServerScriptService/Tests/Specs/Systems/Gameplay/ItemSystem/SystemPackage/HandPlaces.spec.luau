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
-- Where an arm hangs along its own Y, its fingers are at -Y.
const AHEAD, UP = Vector3.new(0, 0, -1), Vector3.yAxis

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

local function find(model: Model): (CFrame, CFrame)
	return HandPlaces.find(model, BODY, HAND, "Left"), HandPlaces.find(model, BODY, HAND, "Right")
end

-- The way the palms look: that of the right hand is on its -X, and of the left on its X.
local function palms(left: CFrame, right: CFrame): (Vector3, Vector3)
	return left.RightVector, -right.RightVector
end

describe("the places of the hands", function()
	it("are at both sides of a thing, with the palms against it", function()
		local left, right = find(thing(Vector3.new(1.6, 1, 0.8)))

		expect(left.X).toBeCloseTo(-0.8 - HAND.X / 2)
		expect(right.X).toBeCloseTo(0.8 + HAND.X / 2)
		expect(right.Y).toBeCloseTo(left.Y)
		expect(right.Z).toBeCloseTo(left.Z)
		expect((-left.UpVector):FuzzyEq(AHEAD, 0.001)).toBe(true)
		expect((-right.UpVector):FuzzyEq(AHEAD, 0.001)).toBe(true)
		local leftPalm, rightPalm = palms(left, right)
		expect(leftPalm.X).toBeGreaterThan(0.8)
		expect(rightPalm.X).toBeLessThan(-0.8)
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

		expect(right.Y).toBeCloseTo(HELD.Y - 0.2 - HAND.X / 2)
		expect(left.Y).toBeCloseTo(right.Y)
		expect(right.X).toBeCloseTo(-left.X)
		for _, palm in { palms(left, right) } do
			expect(palm:FuzzyEq(UP, 0.001)).toBe(true)
		end
	end)

	it("are flat on a door, whose lower edge is out of reach", function()
		local left, right = find(thing(Vector3.new(4.1, 3.7, 0.4)))

		-- On the side that looks to the body
		expect(right.Z).toBeCloseTo(HELD.Z + 0.2 + HAND.X / 2)
		expect(left.Z).toBeCloseTo(right.Z)
		expect(right.X).toBeCloseTo(-left.X)
		for _, palm in { palms(left, right) } do
			expect(palm:FuzzyEq(AHEAD, 0.001)).toBe(true)
		end
		for _, hand in { left, right } do
			expect((-hand.UpVector).Y).toBeGreaterThan(0.9)
		end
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

describe("how near a thing comes", function()
	-- The right hand on a wheel, and an arm as long as most bodies have
	local REACH =
		{ Place = Vector3.new(1.3, -0.4, -1.7), Shoulder = Vector3.new(1, 0.6, 0), Length = 1.6 }
	local ROOM = 0.8

	local function distance(way: Vector3): number
		return (REACH.Place + way - REACH.Shoulder).Magnitude
	end

	it("is just so much that the arm reaches it", function()
		local way = HandPlaces.comeCloser(REACH, 0, ROOM)

		expect(way.Z).toBeGreaterThan(0)
		expect(way.Z).toBeLessThan(ROOM)
		expect(way.Y).toBe(0)
		expect(distance(way)).toBeLessThan(REACH.Length)
		expect(distance(way)).toBeGreaterThan(REACH.Length * 0.9)
	end)

	it("is not at all for a thing that is near enough", function()
		local near = table.clone(REACH)
		near.Place = Vector3.new(0.9, 0, -0.9)

		expect(HandPlaces.comeCloser(near, 0, ROOM)).toBe(Vector3.zero)
	end)

	it("goes up as well when there is no room before the body", function()
		local way = HandPlaces.comeCloser(REACH, 0, 0.1)

		expect(way.Z).toBeCloseTo(0.1)
		expect(way.Y).toBeGreaterThan(0)
	end)

	it("keeps the thing in reach, however far down the player looks", function()
		for raised = -1, 1.5, 0.05 do
			local way = HandPlaces.comeCloser(REACH, raised, ROOM)
			-- A Vector3 keeps fewer digits than a number.
			expect(way.Y).toBeGreaterThan(raised - 0.001)
			expect(distance(way)).toBeLessThan(REACH.Length)
		end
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
