--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const MooseCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MooseSystem/SystemPackage/MooseCatalog"
)
const MooseRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MooseSystem/SystemPackage/MooseRules"
)

const STEP = 0.1

local crossing: MooseRules.Crossing
local sight: MooseRules.Sight

-- Goes on for so many seconds, and answers after how many the moose was gone.
local function wait(seconds: number): number?
	for number = 1, math.round(seconds / STEP) do
		if MooseRules.step(crossing, sight, STEP) then
			return number * STEP
		end
	end
	return nil
end

describe("MooseRules", function()
	beforeEach(function()
		crossing = MooseRules.new()
		sight = { Arrival = math.huge, IsTouched = false, IsBlocked = false, CanTurn = true }
	end)

	it("comes out of the forest and looks at the road while the car is far", function()
		sight.Arrival = 15
		expect(wait(12)).toBeNil()
		expect(crossing.IsWalking).toBe(false)
		expect(crossing.Off).toBeCloseTo(-MooseCatalog.Edge, 0)
	end)

	it("is in the middle of the road when the car would be there", function()
		sight.Arrival = 15
		wait(12)
		sight.Arrival = MooseCatalog.GoSeconds
		wait(MooseCatalog.GoSeconds)
		expect(math.abs(crossing.Off)).toBeLessThan(5)
	end)

	it("goes on across when the car brakes, and is gone at the other side", function()
		sight.Arrival = 3
		wait(8)
		sight.Arrival = math.huge
		expect(wait(30)).never.toBeNil()
		expect(crossing.Off).toBeGreaterThanOrEqual(MooseCatalog.Start)
	end)

	it("doesn't wait for ever for a car that turned round", function()
		expect(wait(60)).never.toBeNil()
	end)

	it("shakes its head when a car drives into it, and walks on", function()
		sight.Arrival = 0
		wait(10)
		local off = crossing.Off
		sight.IsTouched = true
		wait(MooseCatalog.ShakeSeconds - STEP)
		expect(crossing.ShakeSeconds).toBeGreaterThan(0)
		expect(crossing.Off).toBe(off)
		-- The car still leans on its side.
		wait(2)
		expect(crossing.ShakeSeconds).toBe(0)
		expect(crossing.Off).toBeGreaterThan(off)
	end)

	it("shakes its head again for a second hit", function()
		sight.Arrival = 0
		wait(10)
		sight.IsTouched = true
		wait(4)
		sight.IsTouched = false
		wait(STEP)
		sight.IsTouched = true
		wait(STEP)
		expect(crossing.ShakeSeconds).toBeGreaterThan(0)
	end)

	it("waits for whatever stands before it, and goes on when that is gone", function()
		sight.Arrival = 0
		wait(8)
		local off = crossing.Off
		sight.IsBlocked = true
		wait(5)
		expect(crossing.Off).toBe(off)
		sight.IsBlocked = false
		wait(1)
		expect(crossing.Off).toBeGreaterThan(off)
	end)

	it("turns round before a car that stays, and goes back into the forest", function()
		sight.Arrival = 0
		wait(8)
		sight.IsBlocked = true
		wait(10.5)
		expect(crossing.Facing).toBe(-1)
		sight.IsBlocked = false
		expect(wait(30)).never.toBeNil()
		expect(crossing.Off).toBeLessThanOrEqual(-MooseCatalog.Start)
	end)

	it("doesn't turn against a car at its side, and is gone after a minute", function()
		sight.Arrival = 0
		wait(8)
		sight.IsBlocked, sight.CanTurn = true, false
		wait(30)
		expect(crossing.Facing).toBe(1)
		expect(wait(40)).never.toBeNil()
	end)
end)
