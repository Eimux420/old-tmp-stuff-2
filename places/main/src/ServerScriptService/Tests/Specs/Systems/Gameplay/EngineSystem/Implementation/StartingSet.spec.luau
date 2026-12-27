--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const StartingSet = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/Implementation/StartingSet"
)

const STEP = 0.1

-- Whether the driver has the controls to start with after so many seconds.
local function startsAfter(
	state: StartingSet.State,
	facts: StartingSet.Facts,
	seconds: number
): boolean
	for _ = 1, math.round(seconds / STEP) do
		state = StartingSet.step(state, facts, STEP)
	end
	return state.IsStarting
end

describe("StartingSet", function()
	it("gives a driver who sits down what the engine needs", function()
		expect(StartingSet.new(false).IsStarting).toBe(true)
		expect(StartingSet.new(true).IsStarting).toBe(false)
	end)

	it("lets them drive a second after the catch", function()
		local facts = { IsRunning = true, Speed = 0, IsTouched = false }
		expect(startsAfter(StartingSet.new(false), facts, 0.8)).toBe(true)
		expect(startsAfter(StartingSet.new(false), facts, 1.2)).toBe(false)
	end)

	it("waits for the thumb that is still on Start", function()
		local facts = { IsRunning = true, Speed = 0, IsTouched = true }
		expect(startsAfter(StartingSet.new(false), facts, 10)).toBe(true)
	end)

	it("keeps the brake and the steering while a van with a dead engine rolls", function()
		local facts = { IsRunning = false, Speed = 30, IsTouched = false }
		expect(startsAfter(StartingSet.new(true), facts, 10)).toBe(false)
	end)

	it("goes back to starting once that van stands", function()
		local facts = { IsRunning = false, Speed = 1, IsTouched = false }
		expect(startsAfter(StartingSet.new(true), facts, 0.3)).toBe(false)
		expect(startsAfter(StartingSet.new(true), facts, 0.7)).toBe(true)
	end)

	it("gives the brake at once when a van with a dead engine starts to roll", function()
		local facts = { IsRunning = false, Speed = 6, IsTouched = false }
		expect(startsAfter(StartingSet.new(false), facts, STEP)).toBe(false)
	end)
end)
