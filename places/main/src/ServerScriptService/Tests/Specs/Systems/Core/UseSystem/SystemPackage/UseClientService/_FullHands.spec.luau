--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const FullHands = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseClientService/_FullHands"
)
const Uses = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseClientService/_Uses"
)

-- Up in the air, away from everything the open place holds.
const SEAT = Vector3.new(3000, 800, 3000)
const NORTH, EAST = -Vector3.zAxis, Vector3.xAxis

local seat: Part
local drive: Uses.Use
-- How often the seat's own button was pressed.
local drives = 0
local hands: FullHands.FullHands

beforeEach(function()
	seat = Instance.new("Part")
	seat.Anchored = true
	seat.Size = Vector3.one
	seat.Position = SEAT
	seat.Parent = workspace
	drives = 0
	drive = {
		Key = "use:seat1",
		Place = seat,
		Text = "Drive",
		Hold = 3,
		Press = function()
			drives += 1
		end,
	}
	hands = FullHands.new()
end)

afterEach(function()
	seat:Destroy()
end)

-- A player who stands this far south of the seat's middle, and who looks north.
local function south(distance: number): Vector3
	return SEAT - NORTH * distance
end

local function cameTo(from: Vector3, way: Vector3?): number
	local view = CFrame.lookAlong(from + Vector3.new(0, 2, 0), way or NORTH)
	return #hands:CameTo({ drive }, from, view)
end

describe("FullHands", function()
	it("tells somebody who has carried a thing to the seat", function()
		hands:Follow(true, south(20))
		hands:Follow(true, south(4))
		expect(cameTo(south(4))).toBe(1)
	end)

	it("tells nobody who has just picked it up here, until they have carried it off", function()
		hands:Follow(true, south(4))
		expect(cameTo(south(4))).toBe(0)
		hands:Follow(true, south(8))
		expect(cameTo(south(4))).toBe(0)

		hands:Follow(true, south(9.5))
		hands:Follow(true, south(4))
		expect(cameTo(south(4))).toBe(1)
	end)

	it("tells nobody with empty hands, and starts again with the next thing", function()
		expect(cameTo(south(4))).toBe(0)
		hands:Follow(true, south(20))
		hands:Follow(true, south(4))
		hands:Follow(false, south(4))
		expect(cameTo(south(4))).toBe(0)

		hands:Follow(true, south(4))
		expect(cameTo(south(4))).toBe(0)
	end)

	it("tells nobody on their way past", function()
		hands:Follow(true, south(20))
		hands:Follow(true, south(4))
		expect(cameTo(south(5.6))).toBe(0)
		expect(cameTo(south(4), EAST)).toBe(0)
	end)

	it("says what to put down, and does nothing when it is pressed", function()
		local refusal = FullHands.refusal(drive, "battery")
		refusal.Press()
		expect(drives).toBe(0)
		expect(refusal.Text).toBe("Put the battery down first")
		expect(refusal.Look).toBe("Blocked")
		expect(refusal.Key).toBe("use:seat1")
		expect(refusal.Place).toBe(seat)
		expect(refusal.Hold).toBeNil()
	end)

	it("has words also when nobody knows the thing's name", function()
		expect(FullHands.refusal(drive, nil).Text).toBe("Put that down first")
	end)
end)
