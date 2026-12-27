--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const StateRules =
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/StateRules")

-- What the button may do with empty and with full hands
const BUTTON: { { State: StateRules.State, Empty: boolean, Full: boolean } } = {
	{ State = "Walking", Empty = true, Full = true },
	{ State = "Carrying", Empty = false, Full = true },
	{ State = "Sitting", Empty = false, Full = false },
	{ State = "Bolting", Empty = false, Full = false },
	{ State = "Reading", Empty = false, Full = false },
	{ State = "Down", Empty = false, Full = false },
}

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
		expect(StateRules.stronger("Reading", "Down")).toBe("Down")
		expect(StateRules.stronger("Reading", "Walking")).toBe("Reading")

		states.Seat = nil
		states.Notes = nil
		expect(StateRules.strongest(states)).toBe("Carrying")
	end)

	it.each(BUTTON)("lets the button do the right things while $State", function(row)
		expect(StateRules.allows(row.State, false)).toBe(row.Empty)
		expect(StateRules.allows(row.State, true)).toBe(row.Full)
	end)

	it("lets only a player on their feet run", function()
		for state, rule in StateRules.Rules do
			expect(rule.CanRun).toBe(state == "Walking" or state == "Carrying")
		end
	end)

	-- The seats take a sitting player's keys by themselves.
	it("keeps a player still who bolts, reads or is down", function()
		for state, rule in StateRules.Rules do
			local isStill = state == "Bolting" or state == "Reading" or state == "Down"
			expect(rule.StandsStill).toBe(isStill)
			expect(table.find(rule.Borrows, "Jump") ~= nil).toBe(isStill)
			expect(table.find(rule.Borrows, "Thumbstick") ~= nil).toBe(isStill)
		end
	end)
end)
