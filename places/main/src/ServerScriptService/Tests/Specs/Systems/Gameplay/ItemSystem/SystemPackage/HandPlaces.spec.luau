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
const HELD = CFrame.new(0, -0.5, -1.8)
const AHEAD, UP = Vector3.new(0, 0, -1), Vector3.yAxis

local made: { Instance } = {}

afterEach(function()
	for _, thing in made do
		thing:Destroy()
	end
	table.clear(made)
end)

local function add(model: Model, size: Vector3, at: CFrame, shape: Enum.PartType?): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.Shape = shape or Enum.PartType.Block
	part.Size = size
	part.CFrame = BODY * at
	part.Parent = model
	return part
end

local function thing(size: Vector3, shape: Enum.PartType?): Model
	local model = Instance.new("Model")
	model.PrimaryPart = add(model, size, HELD, shape)
	model.Parent = workspace
	table.insert(made, model)
	return model
end

local function find(model: Model): (HandPlaces.Place, HandPlaces.Place)
	local left = HandPlaces.find(model, BODY, "Left", false)
	local right = HandPlaces.find(model, BODY, "Right", false)
	return left :: HandPlaces.Place, right :: HandPlaces.Place
end

describe("the places of the hands", function()
	it("are at both sides of a thing", function()
		local left, right = find(thing(Vector3.new(1.6, 1, 0.8)))

		expect(left.On).toBe("Side")
		expect(right.On).toBe("Side")
		expect(left.Point.X).toBeCloseTo(-0.8)
		expect(right.Point.X).toBeCloseTo(0.8)
		expect(right.Point.Y).toBeCloseTo(left.Point.Y)
		expect(right.Point.Z).toBeCloseTo(left.Point.Z)
		expect(left.Into:FuzzyEq(Vector3.xAxis, 0.001)).toBe(true)
		expect(right.Into:FuzzyEq(-Vector3.xAxis, 0.001)).toBe(true)
	end)

	it("follow a round thing instead of the box around it", function()
		-- A cylinder is round around its X.
		local model = thing(Vector3.new(0.7, 2.2, 2.2), Enum.PartType.Cylinder)
		model:PivotTo(BODY * HELD * CFrame.Angles(0, math.pi / 2, 0))

		local _, right = find(model)

		expect(right.Point.X).toBeLessThan(1.08)
		expect(right.Point.X).toBeGreaterThan(0.95)
		-- The hand leans with it.
		expect(right.Into.Y).toBeLessThan(-0.2)
	end)

	it("are where a thing is widest, not on a hose before it", function()
		local model = thing(Vector3.new(1.8, 1.4, 0.3))
		add(model, Vector3.new(0.3, 1.2, 0.8), HELD * CFrame.new(0, 0, 0.55))

		local left, right = find(model)

		expect(left.Point.X).toBeCloseTo(-0.9)
		expect(right.Point.X).toBeCloseTo(0.9)
	end)

	it("are on the near part of a deep thing that is hardly wider at its far end", function()
		local model = thing(Vector3.new(0.9, 1, 2.4))
		add(model, Vector3.new(1.4, 1, 0.5), HELD * CFrame.new(0, 0, -0.95))

		local _, right = find(model)

		expect(right.Point.X).toBeCloseTo(0.45)
		expect(right.Point.Z).toBeGreaterThan(HELD.Z)
	end)

	it("go around a bar that is too wide for the arms", function()
		local left, right = find(thing(Vector3.new(4.6, 0.2, 0.2)))

		for _, place in { left, right } do
			expect(place.On).toBe("Bar")
			-- In the middle of it
			expect(math.abs(place.Point.Y - HELD.Y)).toBeLessThan(0.1)
			expect(math.abs(place.Point.Z - HELD.Z)).toBeLessThan(0.1)
		end
		expect(right.Point.X).toBeCloseTo(-left.Point.X)
	end)

	it("are on the near side of a wide thing", function()
		local left, right = find(thing(Vector3.new(4.6, 1.2, 0.6)))

		for _, place in { left, right } do
			expect(place.On).toBe("Front")
			expect(place.Into:FuzzyEq(AHEAD, 0.001)).toBe(true)
			expect(place.Point.Z).toBeCloseTo(HELD.Z + 0.3)
		end
		expect(right.Point.X).toBeCloseTo(-left.Point.X)
	end)

	it("are one place for one hand on a door beside the body", function()
		local model = thing(Vector3.new(0.4, 3.7, 4.1))
		model:PivotTo(BODY * CFrame.new(2.4, -0.7, -0.4))

		local _, right = find(model)

		expect(HandPlaces.find(model, BODY, "Left", false)).toBeNil()
		expect(right.On).toBe("Beside")
		expect(right.Point.X).toBeCloseTo(2.2)
		expect(right.Into:FuzzyEq(Vector3.xAxis, 0.001)).toBe(true)
		-- Its own player sees the hand further ahead.
		local seen = HandPlaces.find(model, BODY, "Right", true) :: HandPlaces.Place
		expect(seen.Point.Z).toBeLessThan(right.Point.Z - 1)
	end)

	it("are where the thing itself says it", function()
		local model = thing(Vector3.new(4.8, 0.9, 0.9))
		model:SetAttribute("HandsAt", Vector3.new(1.6, 0.1, 0.2))

		local left, right = find(model)
		expect(right.Point:FuzzyEq(HELD.Position + Vector3.new(1.6, 0.1, 0.2), 0.001)).toBe(true)
		expect(left.Point:FuzzyEq(HELD.Position + Vector3.new(-1.6, 0.1, 0.2), 0.001)).toBe(true)
		expect(right.On).toBe("Front")

		model:SetAttribute("HandsOnBar", true)
		expect(find(model).On).toBe("Bar")
		-- It comes so near that the hands are before the belly.
		expect(HandPlaces.roomBefore(model, BODY)).toBeCloseTo(1.6 - 0.65)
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

		expect(select(2, find(model)).Point:FuzzyEq(before.Point, 0.001)).toBe(true)
	end)
end)

describe("how a hand is turned", function()
	local function placeWith(into: Vector3): HandPlaces.Place
		return { Point = Vector3.zero, Into = into, On = "Side" }
	end

	it("has its palm on the thing, and its fingers as they should point", function()
		local right = HandPlaces.lay(placeWith(-Vector3.xAxis), "Right", AHEAD)
		local left = HandPlaces.lay(placeWith(Vector3.xAxis), "Left", AHEAD)

		for _, hand in { left, right } do
			expect(hand.LookVector:FuzzyEq(AHEAD, 0.001)).toBe(true)
			expect(hand.UpVector:FuzzyEq(UP, 0.001)).toBe(true)
		end
		-- The palm of a right hand is on its -X, and that of a left one on its X.
		expect(right.RightVector:FuzzyEq(Vector3.xAxis, 0.001)).toBe(true)
		expect(left.RightVector:FuzzyEq(Vector3.xAxis, 0.001)).toBe(true)
	end)

	it("is a whole hand, however the thing and the fingers lie", function()
		for _, fingers in { AHEAD, UP, Vector3.new(-1, 0.4, -0.3), Vector3.xAxis } do
			local hand = HandPlaces.lay(placeWith(-Vector3.xAxis), "Right", fingers)
			local across = hand.RightVector:Cross(hand.UpVector)
			expect(across:FuzzyEq(-hand.LookVector, 0.001)).toBe(true)
		end
	end)
end)

describe("how near a thing comes", function()
	-- The right hand on a wheel, and an arm as long as most bodies have
	local REACH =
		{ Hand = Vector3.new(1.3, -0.4, -1.7), Shoulder = Vector3.new(1, 0.6, 0), Length = 1.6 }
	local ROOM = 0.8

	local function distance(way: Vector3): number
		return (REACH.Hand + way - REACH.Shoulder).Magnitude
	end

	it("is just so much that the arm reaches it", function()
		local way = HandPlaces.comeCloser(REACH, ROOM)

		expect(way.Z).toBeGreaterThan(0)
		expect(way.Z).toBeLessThan(ROOM)
		expect(way.Y).toBe(0)
		expect(distance(way)).toBeLessThan(REACH.Length)
		expect(distance(way)).toBeGreaterThan(REACH.Length * 0.9)
	end)

	it("is not at all for a thing that is near enough", function()
		local near = table.clone(REACH)
		near.Hand = Vector3.new(0.9, 0, -0.9)

		expect(HandPlaces.comeCloser(near, ROOM)).toBe(Vector3.zero)
	end)

	it("goes the short way to the shoulder when there is no more room", function()
		local way = HandPlaces.comeCloser(REACH, 0.1)

		expect(way.X).toBe(0)
		expect(way.Y).toBeGreaterThan(0)
		expect(way.Z).toBeGreaterThan(0.1)
		expect(distance(way)).toBeLessThan(REACH.Length)
		-- Straight up it would be more.
		expect(way.Magnitude).toBeLessThan(0.6)
	end)

	it("never jumps, however much room there is and however low the thing hangs", function()
		local before: { [number]: Vector3 } = {}
		for low = 0, 2.4, 0.05 do
			local hanging = table.clone(REACH)
			hanging.Hand = Vector3.new(1.3, -low, -1.7)
			for room = 0, 1.2, 0.05 do
				local way = HandPlaces.comeCloser(hanging, room)
				local column = math.round(room / 0.05)
				if before[column] then
					expect((way - before[column]).Magnitude).toBeLessThan(0.2)
				end
				before[column] = way
			end
		end
	end)

	it("ends before the belly, whatever reaches past the sides of the body", function()
		-- One stud deep, with its middle 1.8 studs away
		local model = thing(Vector3.new(4, 0.4, 1))
		local room = HandPlaces.roomBefore(model, BODY)
		expect(room).toBeGreaterThan(0.5)
		expect(room).toBeLessThan(0.7)

		add(model, Vector3.new(0.3, 0.4, 2), HELD * CFrame.new(1.8, 0, 1))
		expect(HandPlaces.roomBefore(model, BODY)).toBeCloseTo(room)
		add(model, Vector3.new(0.3, 0.4, 2), HELD * CFrame.new(0, 0, 1))
		expect(HandPlaces.roomBefore(model, BODY)).toBe(0)
	end)
end)

describe("how high a thing is in first person", function()
	-- The far edge of a wheel as it is held, and the eyes over the body
	local WHEEL, EYE = { Vector2.new(2.15, 0.3) }, 1.5

	-- How far under the middle of the picture one of these tops is, in degrees
	local function under(tops: { Vector2 }, top: Vector2, pitch: number): number
		local high = top.Y + HandPlaces.lift(tops, 0, EYE, math.rad(pitch))
		return pitch - math.deg(math.atan2(high - EYE, top.X))
	end

	it("keeps its top at the lower edge, ahead and a little up or down", function()
		for _, pitch in { -10, 0, 10, 20 } do
			expect(under(WHEEL, WHEEL[1], pitch)).toBeCloseTo(20)
		end
	end)

	it("goes by the tall back of a seat, not by the air over its low front", function()
		local model = thing(Vector3.new(1.2, 0.3, 1.6))
		add(model, Vector3.new(1.2, 1.4, 0.3), HELD * CFrame.new(0, 0.8, 0.65))

		local tops = HandPlaces.topOf(model, BODY)
		local near, far = tops[1], tops[#tops]
		expect(near.X).toBeLessThan(far.X)
		expect(near.Y).toBeCloseTo(1, 1)
		expect(far.Y).toBeCloseTo(-0.35, 1)

		local least = math.huge
		for _, top in tops do
			least = math.min(least, under(tops, top, 0))
		end
		expect(least).toBeCloseTo(20)
		expect(under(tops, far, 0)).toBeGreaterThan(30)
	end)

	it("leaves a door beside the body where it is", function()
		local model = thing(Vector3.new(0.4, 3.7, 4.1))
		model:PivotTo(BODY * CFrame.new(2.4, -0.7, -0.4))

		local tops = HandPlaces.topOf(model, BODY)
		for _, pitch in { -60, 0, 60 } do
			expect(HandPlaces.lift(tops, 0, EYE, math.rad(pitch))).toBe(0)
		end
	end)

	it("never jumps while the player looks from their feet to the sky", function()
		local before = HandPlaces.lift(WHEEL, 0, EYE, math.rad(-89))
		for pitch = -88, 89 do
			local now = HandPlaces.lift(WHEEL, 0, EYE, math.rad(pitch))
			expect(now).toBeGreaterThanOrEqual(before)
			expect(now - before).toBeLessThan(0.1)
			before = now
		end
	end)
end)
