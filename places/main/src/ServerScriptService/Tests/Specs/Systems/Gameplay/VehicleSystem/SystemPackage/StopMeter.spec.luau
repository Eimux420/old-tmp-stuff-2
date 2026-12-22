--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const StopMeter = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/StopMeter"
)

-- Brakes evenly from a speed in km/h, losing 5 m/s each second.
local function brake(state: StopMeter.State, speed: number, seconds: number): StopMeter.State
	for step = 0, math.round(seconds * 60) do
		local now = math.max(speed - 5 * 3.6 * step / 60, 0)
		state = StopMeter.step(state, now, true, 1 / 60)
	end
	return state
end

describe("StopMeter", function()
	it("measures a stop from the moment the car goes below 50 km/h", function()
		local state = brake(StopMeter.newState(), 70, 5)

		-- 13.89 m/s, slowed by 5 m/s²: 13.89² / (2 × 5) is 19.3 m
		expect(state.LastStop).toBeCloseTo(19.3, 0)
	end)

	it("measures nothing when the car brakes from below 50 km/h", function()
		local state = brake(StopMeter.newState(), 45, 4)

		expect(state.LastStop).toBe(nil)
	end)

	it("measures nothing when the driver lets go of the brake on the way", function()
		local state = brake(StopMeter.newState(), 70, 2)
		state = StopMeter.step(state, 30, false, 1 / 60)
		state = brake(state, 30, 3)

		expect(state.LastStop).toBe(nil)
	end)
end)
