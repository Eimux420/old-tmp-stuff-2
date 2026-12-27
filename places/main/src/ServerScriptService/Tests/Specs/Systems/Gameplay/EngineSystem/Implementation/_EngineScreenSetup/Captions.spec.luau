--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Captions = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/Implementation/_EngineScreenSetup/Captions"
)
const ColdStart = require("@game/ServerScriptService/Modules/Shared/Sim/ColdStart")

type State = ColdStart.State

const SETUP: ColdStart.Setup = {
	Air = -20,
	Oil = "Winter",
	Weather = 1,
	HasChokeHelper = true,
	SoonestCatch = 0,
}
const HOLD: ColdStart.Input = { IsStartHeld = true, Throttle = 0, Rpm = 0 }
const OUT_OF_PETROL = "Out of petrol. A jerrycan or your VAN post can help"

-- At -20 °C the engine needs the choke 80 % out.
local function engineAt(choke: number): State
	return ColdStart.new(-20, 100, { Choke = choke })
end

local function runningEngine(): State
	return ColdStart.step(engineAt(80), HOLD, SETUP, 0.5, function()
		return true
	end)
end

local function subject(state: State, fuel: number?): Captions.Subject
	return {
		State = state,
		Setup = SETUP,
		Readings = ColdStart.read(state, SETUP.Oil, SETUP.Weather),
		Fuel = fuel or 25,
	}
end

local function onSitting(state: State, isTouch: boolean?): string
	return Captions.onSitting(subject(state), isTouch == true)
end

describe("Captions", function()
	it("tells a driver who sits down what to do with the choke", function()
		expect(onSitting(engineAt(0))).toBe("Pull the choke out, then hold Start")
		expect(onSitting(engineAt(80))).toBe("Hold Start to start the engine")
		expect(onSitting(engineAt(100))).toBe("Push the choke in a bit, then hold Start")
	end)

	it("tells a driver who sits down again that the engine still runs", function()
		local engine = runningEngine()
		expect(onSitting(engine)).toBe(
			"The engine runs! The choke goes in by itself as it warms up"
		)

		engine.Choke = 0
		expect(onSitting(engine)).toBe("The engine runs!")
	end)

	it("changes the words with the choke, but not over a running engine", function()
		local function onChange(state: State): string?
			return Captions.onChange(subject(state), false)
		end

		expect(onChange(engineAt(100))).toBe("Push the choke in a bit, then hold Start")
		expect(onChange(engineAt(80))).toBe("Hold Start to start the engine")
		expect(onChange(runningEngine())).toBeNil()
	end)

	it("tells a driver who sits down at a flooded engine how to dry it", function()
		local engine = engineAt(0)
		engine.IsFlooded = true

		expect(onSitting(engine)).toBe("Flooded! Push the choke in, give full gas and hold Start")
		expect(onSitting(engine, true)).toBe(
			"Flooded! Choke in, hold Start and slide up onto the gas"
		)
	end)

	it("tells a driver with an empty tank who can help, whatever the choke is", function()
		for _, choke in { 0, 80, 100 } do
			local empty = subject(engineAt(choke), 0)
			expect(Captions.onSitting(empty, false)).toBe(OUT_OF_PETROL)
			expect(Captions.onChange(empty, false)).toBe(OUT_OF_PETROL)
		end
	end)

	it("says why the engine stalls and won't catch without petrol", function()
		local empty = subject(engineAt(80), 0)
		expect(Captions.of("Stall", "Catch", empty, false)).toBe(OUT_OF_PETROL)
		expect(Captions.of("Crank", nil, empty, false)).toBe(
			"The engine turns over, but the tank is empty"
		)
		expect(Captions.of("LetGo", "Crank", empty, false)).toBe(OUT_OF_PETROL)
	end)

	it("still says that the battery is weak, and leaves that line standing", function()
		local empty = subject(engineAt(80), 0)
		expect(Captions.of("Click", nil, empty, false)).toBe(
			"Click. The battery is too weak to turn the engine"
		)
		expect(Captions.of("LetGo", "Click", empty, false)).toBeNil()
	end)
end)
