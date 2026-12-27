--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const ColdStart = require("@game/ServerScriptService/Modules/Shared/Sim/ColdStart")
const FuelRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/SystemPackage/FuelRules"
)

type State = ColdStart.State

const SETUP: ColdStart.Setup = {
	Air = -20,
	Oil = "Winter",
	Weather = 1,
	HasChokeHelper = false,
	SoonestCatch = 0,
}
const HOLD: ColdStart.Input = { IsStartHeld = true, Throttle = 0, Rpm = 0 }
const LET_GO: ColdStart.Input = { IsStartHeld = false, Throttle = 0, Rpm = 850 }
const FRAME = 1 / 60

local function lucky(chance: number): boolean
	return chance > 0
end

local function runningEngine(): State
	return ColdStart.step(ColdStart.new(-20, 100, { Choke = 80 }), HOLD, SETUP, 0.5, lucky)
end

-- Holds Start for 10 seconds.
local function crank(fuel: number, state: State, roll: ColdStart.Roll): State
	for _ = 1, 20 do
		state = FuelRules.step(fuel, state, HOLD, SETUP, 0.5, roll)
	end
	return state
end

describe("burn", function()
	it.each({
		{ Metres = 0, Seconds = 60, Litres = 0.12 },
		{ Metres = 1000, Seconds = 0, Litres = 1.1 },
		{ Metres = 1000, Seconds = 60, Litres = 1.22 },
	})("takes $Litres litres for $Metres metres in $Seconds seconds", function(row)
		expect(25 - FuelRules.burn(25, row.Metres, row.Seconds)).toBeCloseTo(row.Litres)
	end)

	it("leaves an empty tank and no less", function()
		expect(FuelRules.burn(0.01, 1000, 60)).toBe(0)
	end)
end)

describe("step", function()
	it("leaves an engine with petrol to the rules of the cold start", function()
		local state = ColdStart.new(-20, 100, { Choke = 80 })

		expect(FuelRules.step(0.1, state, HOLD, SETUP, 0.5, lucky)).toEqual(
			ColdStart.step(state, HOLD, SETUP, 0.5, lucky)
		)
	end)

	it("stalls a running engine as soon as the tank is empty", function()
		local state = FuelRules.step(0, runningEngine(), LET_GO, SETUP, FRAME, lucky)

		expect(state.Phase).toBe("Stalled")
	end)

	it("turns without petrol, but never coughs or catches", function()
		local state = crank(0, ColdStart.new(-20, 100, { Choke = 80 }), lucky)

		expect(state.Phase).toBe("Cranking")
		expect(state.Coughs).toBe(0)
	end)

	it("doesn't catch without petrol on a player's first start, or after a lucky roll", function()
		local first = ColdStart.new(-20, 100, { Choke = 80, IsFirstColdStart = true })
		local caught = ColdStart.new(-20, 100, { Choke = 80 })
		caught.Phase = "Cranking"
		caught.IsCatching = true

		expect(crank(0, first, lucky).Phase).toBe("Cranking")
		expect(crank(0, caught, lucky).Phase).toBe("Cranking")
	end)

	it("doesn't flood without petrol, however far the choke is out", function()
		local state = crank(0, ColdStart.new(20, 100, { Choke = 100 }), lucky)

		expect(state.Wetness).toBe(0)
		expect(state.IsFlooded).toBe(false)
	end)

	it("rolls as often as with petrol, so the driver's dice stay the server's", function()
		local function countRolls(fuel: number): number
			local rolls = 0
			crank(fuel, ColdStart.new(-20, 100, { Choke = 80 }), function()
				rolls += 1
				return false
			end)
			return rolls
		end

		expect(countRolls(0)).toBe(countRolls(25))
	end)

	it("costs whole dalers, and one at least", function()
		expect(FuelRules.cost(10, 2.5)).toBe(25)
		expect(FuelRules.cost(9.9, 2.5)).toBe(25)
		expect(FuelRules.cost(0.1, 2.5)).toBe(1)
	end)

	it("writes an amount of petrol to a tenth of a litre", function()
		expect(FuelRules.words(10)).toBe("10 L")
		expect(FuelRules.words(16.549)).toBe("16.5 L")
	end)
end)
