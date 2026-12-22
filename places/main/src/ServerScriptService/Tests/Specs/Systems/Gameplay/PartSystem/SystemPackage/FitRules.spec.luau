--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const FitRules =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/FitRules")

-- A car that has parts in these slots and in no other.
local function carWith(filled: { string }): FitRules.IsFilled
	return function(slotId: string): boolean
		return table.find(filled, slotId) ~= nil
	end
end

describe("FitRules", function()
	it.each({
		{
			Case = "a wheel on its corner",
			Slot = "wheel_fl",
			Filled = { "corner_fl" },
			Answer = "Fits",
		},
		{
			Case = "a second wheel",
			Slot = "wheel_fl",
			Filled = { "corner_fl", "wheel_fl" },
			Answer = "Taken",
		},
		{ Case = "a wheel on the engine", Slot = "carb", Filled = { "head" }, Answer = "Wrong" },
		{ Case = "a wheel where no slot is", Slot = "sunroof", Filled = {}, Answer = "Wrong" },
	})("answers $Case with $Answer", function(row)
		local answer = FitRules.check("wheel_steel", row.Slot, carWith(row.Filled))

		expect(answer).toBe(row.Answer)
	end)

	it("names the slot that has to be filled first", function()
		local answer, first = FitRules.check("wheel_steel", "wheel_fl", carWith({}))

		expect(answer).toBe("Blocked")
		expect(first).toBe("corner_fl")
	end)

	it("lists the parts on top of another, as long as they are on", function()
		local withWheel = FitRules.sitsOn("corner_fl", carWith({ "corner_fl", "wheel_fl" }))
		local withoutWheel = FitRules.sitsOn("corner_fl", carWith({ "corner_fl" }))

		expect(withWheel).toEqual({ "wheel_fl" })
		expect(withoutWheel).toEqual({})
	end)

	it("gives the bolt sizes in the order of the bolt points", function()
		-- File 01's catalog: a front corner has 3 bolts of 12 mm and 2 of 14 mm.
		expect(FitRules.boltSizes("corner_front")).toEqual({ 12, 12, 12, 14, 14 })
	end)
end)
