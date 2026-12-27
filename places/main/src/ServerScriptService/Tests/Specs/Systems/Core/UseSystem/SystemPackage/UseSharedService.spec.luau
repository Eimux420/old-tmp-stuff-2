--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const UseSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseSharedService"
)

const PLACE = CFrame.new(40, 5, -60) * CFrame.Angles(0, 0.7, 0)
const REACH = UseSharedService.Reach

-- As seen from the middle of the part, and with its size
local function isInReach(size: Vector3, from: Vector3): boolean
	local part = Instance.new("Part")
	part.Size = size
	part.CFrame = PLACE
	return UseSharedService.isInReach(part, PLACE * from, REACH)
end

describe("UseSharedService.positionOf", function()
	local function buttonOf(size: Vector3, turn: CFrame): Vector3
		local part = Instance.new("Part")
		part.Size = size
		part.CFrame = CFrame.new(40, 5, -60) * turn
		return UseSharedService.positionOf(part) - part.Position
	end

	it("is the middle of a part", function()
		expect(buttonOf(Vector3.new(4.8, 7.4, 0.2), CFrame.identity)).toEqual(Vector3.zero)
		expect(buttonOf(Vector3.new(14, 2, 14), CFrame.Angles(0, 1, 0))).toEqual(Vector3.zero)
	end)

	it("is 4 studs over the foot of something tall, whichever way it is turned", function()
		local leaf = Vector3.new(11, 12, 0.4)
		expect(buttonOf(leaf, CFrame.identity).Y).toBeCloseTo(-2)
		expect(buttonOf(leaf, CFrame.Angles(0, 2, 0)).Y).toBeCloseTo(-2)
		-- Now it is 11 studs high.
		expect(buttonOf(leaf, CFrame.Angles(0, 0, math.pi / 2)).Y).toBeCloseTo(-1.5)
		-- And now it lies on the ground.
		expect(buttonOf(leaf, CFrame.Angles(math.pi / 2, 0, 0)).Y).toBeCloseTo(0)
	end)

	it("is the point of an attachment", function()
		local part = Instance.new("Part")
		part.CFrame = CFrame.new(40, 5, -60)
		local attachment = Instance.new("Attachment")
		attachment.Position = Vector3.new(1, 9, 0)
		attachment.Parent = part
		expect(UseSharedService.positionOf(attachment)).toEqual(Vector3.new(41, 14, -60))
	end)
end)

describe("UseSharedService.isInWorld", function()
	local part: Part
	local attachment: Attachment

	beforeEach(function()
		part = Instance.new("Part")
		part.Anchored = true
		part.CFrame = PLACE
		attachment = Instance.new("Attachment")
		attachment.Position = Vector3.new(1, 9, 0)
		attachment.Parent = part
		part.Parent = workspace
	end)

	afterEach(function()
		part:Destroy()
	end)

	it("is true for what stands in the world", function()
		expect(UseSharedService.isInWorld(part)).toBe(true)
		expect(UseSharedService.isInWorld(attachment)).toBe(true)
	end)

	it("is false for a point that was taken off its part", function()
		attachment.Parent = nil

		expect(UseSharedService.isInWorld(attachment)).toBe(false)
		-- This is why it matters: the point is near the middle of the map now.
		expect(UseSharedService.positionOf(attachment)).toEqual(Vector3.new(1, 9, 0))
	end)

	it("is false for a point whose part left the world with it", function()
		part.Parent = nil

		expect(UseSharedService.isInWorld(attachment)).toBe(false)
	end)
end)

describe("UseSharedService.isInReach", function()
	it.each({
		{ Thing = "a small thing", Size = Vector3.new(0.2, 0.2, 0.2) },
		{ Thing = "a door", Size = Vector3.new(4.8, 7.4, 0.2) },
		{ Thing = "a leaf of a barn door", Size = Vector3.new(12, 20, 0.2) },
	})("reaches 7 studs before $Thing, up to its edges", function(row)
		-- A player's middle is 3 studs above the ground.
		local side, up = row.Size.X / 2, 3 - row.Size.Y / 2
		up = math.min(up, row.Size.Y / 2)
		for _, across in { -side, 0, side } do
			expect(isInReach(row.Size, Vector3.new(across, up, -7))).toBe(true)
			expect(isInReach(row.Size, Vector3.new(across, up, 7))).toBe(true)
			expect(isInReach(row.Size, Vector3.new(across, up, 7.2))).toBe(false)
		end
		expect(isInReach(row.Size, Vector3.new(side + 7.1, up, 0))).toBe(false)
	end)

	it("reaches what a player stands in", function()
		expect(isInReach(Vector3.new(30, 30, 30), Vector3.new(2, 0, 3))).toBe(true)
	end)

	it("counts from the point of an attachment", function()
		local part = Instance.new("Part")
		part.Size = Vector3.new(16, 3, 3)
		part.CFrame = PLACE
		local attachment = Instance.new("Attachment")
		attachment.Position = Vector3.new(8, 0, 0)
		attachment.Parent = part
		local function reaches(from: Vector3): boolean
			return UseSharedService.isInReach(attachment, PLACE * from, REACH)
		end

		expect(reaches(Vector3.new(14.9, 0, 0))).toBe(true)
		expect(reaches(Vector3.new(0.9, 0, 0))).toBe(false)
	end)

	it("reaches nothing for a player at no real place", function()
		expect(isInReach(Vector3.one, Vector3.new(0 / 0, 0, 0))).toBe(false)
	end)
end)

describe("UseSharedService.reachedAt", function()
	-- A pie in a folder on a counter, as the shop builds it
	local function newPie(): (Part, Part)
		local counter, folder, pie =
			Instance.new("Part"), Instance.new("Folder"), Instance.new("Part")
		counter.Name = "Counter"
		folder.Parent = counter
		pie.Parent = folder
		return pie, counter
	end

	it("is the thing itself, also when that lies in something else", function()
		local pie = newPie()
		expect(UseSharedService.reachedAt(pie)).toBe(pie)
	end)

	it("is the block that the thing stands on", function()
		local pie, counter = newPie()
		pie:SetAttribute("UseStandsOn", "Counter")
		expect(UseSharedService.reachedAt(pie)).toBe(counter)
	end)
end)
