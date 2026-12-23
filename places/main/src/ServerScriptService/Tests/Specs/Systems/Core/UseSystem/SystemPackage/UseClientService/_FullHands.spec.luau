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
local now = 0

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
	now = 100
end)

afterEach(function()
	seat:Destroy()
end)

-- A place this far south of the seat's middle.
local function south(distance: number): Vector3
	return SEAT - NORTH * distance
end

local function walkTo(place: Vector3, isCarrying: boolean)
	now += 1
	hands:Follow(isCarrying, place, 10, now)
end

local function stand(place: Vector3, isCarrying: boolean, seconds: number)
	now += seconds
	hands:Follow(isCarrying, place, 0, now)
end

-- How many uses the words come for, with the body and the camera turned this way.
local function cameTo(from: Vector3, body: Vector3?, view: Vector3?): number
	return #hands:CameTo(
		{ drive },
		CFrame.lookAlong(from, body or NORTH),
		CFrame.lookAlong(from + Vector3.new(0, 2, 0), view or body or NORTH),
		now
	)
end

describe("FullHands", function()
	it("tells somebody who has carried a thing to the seat", function()
		walkTo(south(20), true)
		walkTo(south(4), true)
		stand(south(4), true, 1)
		expect(cameTo(south(4))).toBe(1)
	end)

	it("tells nobody who has just picked it up here, until they have carried it off", function()
		stand(south(4), true, 1)
		expect(cameTo(south(4))).toBe(0)
		walkTo(south(8), true)
		stand(south(4), true, 1)
		expect(cameTo(south(4))).toBe(0)

		walkTo(south(9.5), true)
		stand(south(4), true, 1)
		expect(cameTo(south(4))).toBe(1)
	end)

	it("tells nobody with empty hands, and starts again with the next thing", function()
		stand(south(4), false, 1)
		expect(cameTo(south(4))).toBe(0)
		walkTo(south(20), true)
		stand(south(4), false, 1)
		expect(cameTo(south(4))).toBe(0)

		stand(south(4), true, 1)
		expect(cameTo(south(4))).toBe(0)
	end)

	it("waits until they stand there", function()
		walkTo(south(20), true)
		walkTo(south(4), true)
		expect(cameTo(south(4))).toBe(0)
		stand(south(4), true, 0.1)
		expect(cameTo(south(4))).toBe(0)
		stand(south(4), true, 0.3)
		expect(cameTo(south(4))).toBe(1)

		walkTo(south(3), true)
		expect(cameTo(south(3))).toBe(0)
	end)

	it("counts those who are close, with their body or their camera turned to it", function()
		walkTo(south(20), true)
		stand(south(4), true, 1)
		expect(cameTo(south(5.6))).toBe(0)
		expect(cameTo(south(4), EAST)).toBe(0)
		expect(cameTo(south(4), EAST, NORTH)).toBe(1)
		expect(cameTo(south(4), NORTH, EAST)).toBe(1)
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
