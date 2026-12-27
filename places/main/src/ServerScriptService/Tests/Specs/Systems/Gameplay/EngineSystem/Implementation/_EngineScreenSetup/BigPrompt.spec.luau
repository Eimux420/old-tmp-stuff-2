--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const BigPrompt = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/Implementation/_EngineScreenSetup/BigPrompt"
)
const ColdStart = require("@game/ServerScriptService/Modules/Shared/Sim/ColdStart")

type Change = (state: ColdStart.State) -> ()

const SETUP: ColdStart.Setup = {
	Air = -20,
	Oil = "Winter",
	Weather = 1,
	HasChokeHelper = true,
	SoonestCatch = 0,
}
const KEYS: BigPrompt.Keys = { Choke = "C", Start = "F" }
const TOUCH: BigPrompt.Keys = { Choke = "", Start = "" }

-- At -20 °C the engine needs the choke 80 % out.
local function write(choke: number, keys: BigPrompt.Keys, change: Change?): string?
	local state = ColdStart.new(-20, 100, { Choke = choke })
	state.FirstTry = 1
	if change then
		change(state)
	end
	return BigPrompt.write({
		State = state,
		Setup = SETUP,
		Readings = ColdStart.read(state, SETUP.Oil, SETUP.Weather),
		Fuel = 25,
	}, keys)
end

describe("BigPrompt", function()
	it("asks for the choke first, and then for Start", function()
		expect(write(0, KEYS)).toBe("PULL CHOKE  [C]")
		expect(write(80, KEYS)).toBe("HOLD TO START  [F]")
		expect(write(100, KEYS)).toBe("PUSH CHOKE IN A BIT  [Shift C]")
	end)

	it("names no keys on a touch screen", function()
		expect(write(0, TOUCH)).toBe("PULL CHOKE")
		expect(write(80, TOUCH)).toBe("HOLD TO START")
	end)

	it("is quiet for a driver who started an engine before", function()
		expect(write(0, KEYS, function(state)
			state.FirstTry = 0
		end)).toBeNil()
	end)

	it("is quiet while the engine turns, and once it runs", function()
		expect(write(80, KEYS, function(state)
			state.Phase = "Cranking"
		end)).toBeNil()
		expect(write(80, KEYS, function(state)
			state.Phase = "Running"
		end)).toBeNil()
	end)
end)
