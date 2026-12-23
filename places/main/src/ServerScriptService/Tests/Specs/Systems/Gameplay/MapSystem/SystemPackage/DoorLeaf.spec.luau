--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const DoorLeaf =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/DoorLeaf")

-- Up in the air, away from everything the open place holds.
const PLACE = CFrame.new(-4000, 900, 4000) * CFrame.Angles(0, 0.7, 0)
const SIZE = Vector3.new(4.8, 7.4, 0.3)
const FRONT, BACK = Vector3.new(0.5, 0, -4), Vector3.new(0.5, 0, 4)

local made: { Instance } = {}

afterEach(function()
	for _, instance in made do
		instance:Destroy()
	end
	table.clear(made)
end)

local function newPart(place: CFrame, size: Vector3, isAnchored: boolean): Part
	local part = Instance.new("Part")
	part.Anchored = isAnchored
	part.Size = size
	part.CFrame = place
	part.Parent = workspace
	table.insert(made, part)
	return part
end

-- side is 1 for a hinge at the leaf's own right edge, and -1 for the left one.
local function newLeaf(side: number): (Part, Attachment)
	local leaf = newPart(PLACE, SIZE, true)
	local hinge = Instance.new("Attachment")
	hinge.Name = "Hinge"
	hinge.Position = Vector3.new(side * SIZE.X / 2, 0, 0)
	hinge.Parent = leaf
	DoorLeaf.hang(leaf)
	return leaf, hinge
end

describe("DoorLeaf", function()
	it.each({
		{ From = "front", Person = FRONT, Side = 1 },
		{ From = "front", Person = FRONT, Side = -1 },
		{ From = "back", Person = BACK, Side = 1 },
		{ From = "back", Person = BACK, Side = -1 },
	})("opens away from somebody at the $From, with its hinge at $Side", function(row)
		local leaf = newLeaf(row.Side)

		DoorLeaf.turn(leaf, DoorLeaf.awayFrom(leaf, PLACE * row.Person))

		-- The leaf stands out on the other side, and leaves the way free.
		local middle = PLACE:PointToObjectSpace(leaf.Position)
		expect(middle.Z * row.Person.Z).toBeLessThan(0)
		expect(math.abs(middle.Z)).toBeCloseTo(SIZE.X / 2, 1)
		expect(math.abs(middle.X)).toBeGreaterThan(SIZE.X / 2)
	end)

	it("turns on its hinge and stays upright", function()
		local leaf, hinge = newLeaf(1)
		local before = hinge.WorldPosition
		for _, angle in { 20, 95, -95, 0 } do
			DoorLeaf.turn(leaf, angle)
			expect((hinge.WorldPosition - before).Magnitude).toBeCloseTo(0)
			expect(leaf.CFrame.UpVector.Y).toBeCloseTo(1)
		end
		expect((leaf.Position - PLACE.Position).Magnitude).toBeCloseTo(0)
	end)

	it("swings quickly at first and softly at the end, and never too far", function()
		local last = 0
		for part = 0.1, 1, 0.1 do
			local angle = DoorLeaf.angleAfter(0, 95, part * DoorLeaf.SwingTime)
			expect(angle).toBeGreaterThan(last)
			last = angle
		end
		expect(DoorLeaf.angleAfter(0, 95, 0)).toBe(0)
		expect(DoorLeaf.angleAfter(0, 95, DoorLeaf.SwingTime / 2)).toBeGreaterThan(95 / 2)
		expect(DoorLeaf.angleAfter(0, 95, DoorLeaf.SwingTime)).toBe(95)
		expect(DoorLeaf.angleAfter(95, 0, 60)).toBe(0)
	end)

	it("is blocked by a body in the doorway, and not by one beside it", function()
		local leaf = newLeaf(1)
		expect(DoorLeaf.isBlocked(leaf)).toBe(false)

		local body = newPart(PLACE * CFrame.new(0, 0, 1), Vector3.new(2, 5, 1), false)
		expect(DoorLeaf.isBlocked(leaf)).toBe(true)
		-- Also while the leaf itself stands open.
		DoorLeaf.turn(leaf, 95)
		expect(DoorLeaf.isBlocked(leaf)).toBe(true)

		body.CFrame = PLACE * CFrame.new(0, 0, 3)
		expect(DoorLeaf.isBlocked(leaf)).toBe(false)
	end)

	it("is not blocked by the house around it", function()
		local leaf = newLeaf(1)
		newPart(PLACE * CFrame.new(SIZE.X / 2, 0, 0), Vector3.new(1, 8, 1), true)
		expect(DoorLeaf.isBlocked(leaf)).toBe(false)
	end)

	it("needs a hinge", function()
		local part = newPart(PLACE, SIZE, true)
		expect(function()
			DoorLeaf.hang(part)
		end).toThrow("no attachment called Hinge")
	end)
end)
