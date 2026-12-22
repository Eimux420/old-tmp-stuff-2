--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const StateRules =
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/StateRules")

describe("StateRules", function()
	it("has a rule for every state, and every state in the order", function()
		local ruled = 0
		for state in StateRules.Rules do
			expect(StateRules.Order).toContain(state)
			ruled += 1
		end
		expect(ruled).toBe(#StateRules.Order)
	end)

	it("says that a player walks when nobody says anything else", function()
		expect(StateRules.strongest({})).toBe("Walking")
	end)

	it("goes by the strongest state that a system has said", function()
		local states: { [string]: StateRules.State? } = { Parts = "Carrying", Seat = "Sitting" }
		expect(StateRules.strongest(states)).toBe("Sitting")

		states.Notes = "Reading"
		expect(StateRules.strongest(states)).toBe("Reading")

		states.Seat = nil
		states.Notes = nil
		expect(StateRules.strongest(states)).toBe("Carrying")
	end)

	it.each({
		{ State = "Walking", Empty = true, Full = true },
		{ State = "Carrying", Empty = false, Full = true },
		{ State = "Sitting", Empty = false, Full = false },
		{ State = "Bolting", Empty = false, Full = false },
		{ State = "Reading", Empty = false, Full = false },
	})("lets the button do the right things while $State", function(row)
		local state = row.State :: StateRules.State

		expect(StateRules.allows(state, false)).toBe(row.Empty)
		expect(StateRules.allows(state, true)).toBe(row.Full)
	end)

	it("lets only a player on their feet run", function()
		for state, rule in StateRules.Rules do
			expect(rule.CanRun).toBe(state == "Walking" or state == "Carrying")
		end
	end)
end)
