--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const CanRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/Implementation/CanRules"
)
const ColdStart = require("@game/ServerScriptService/Modules/Shared/Sim/ColdStart")
const ColdStartTest = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/Implementation/ColdStartTest"
)
const PartValues = require("@game/ServerScriptService/Modules/Shared/Data/PartValues")

describe("ColdStartTest", function()
	it("does something for every button", function()
		for _, change in ColdStartTest.Changes do
			local state, setup =
				ColdStartTest.change(change, ColdStart.new(-10, 60), ColdStartTest.StartSetup)
			expect(state and state.Phase).toBe("Off")
			expect(setup).never.toBeNil()
		end
	end)

	it("makes a warm engine that catches at once with the choke in", function()
		local state, setup =
			ColdStartTest.change("Warm engine", ColdStart.new(-10, 60), ColdStartTest.StartSetup)
		assert(state and setup, "there is such a button")
		for _ = 1, 20 do
			state = ColdStart.step(
				state,
				{ IsStartHeld = true, Throttle = 0, Rpm = 0 },
				setup,
				0.1,
				function(chance: number): boolean
					return chance > 0.1
				end
			)
		end
		expect(state.Phase).toBe("Running")
	end)

	it("has a number of litres for every button of the tank", function()
		for _, change in ColdStartTest.TankChanges do
			expect(ColdStartTest.Tanks[change]).toBeGreaterThan(0)
		end
	end)

	it("has an amount that fits for every button of the jerrycan", function()
		for _, change in ColdStartTest.CanChanges do
			local litres = ColdStartTest.Cans[change]
			expect(PartValues.isValid(CanRules.Type, "fuel", litres or -1)).toBe(true)
		end
	end)

	it("changes nothing for a word that is no button", function()
		expect((ColdStartTest.change("Explode", ColdStart.new(-10, 60), ColdStartTest.StartSetup))).toBeNil()
	end)
end)
