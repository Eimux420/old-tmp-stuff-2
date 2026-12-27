--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const CanRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/Implementation/CanRules"
)
const Parts = require("@game/ServerScriptService/Modules/Shared/Data/Parts")
const PumpRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/Implementation/_PetrolPumpSetup/PumpRules"
)

describe("CanRules", function()
	it("takes a can that a save says nothing about for a full one", function()
		expect(CanRules.Size).toBe(10)
		expect(CanRules.read({ u = "a.1", t = "jerrycan", at = "lost", c = 100 })).toBe(10)
	end)

	it("reads what it wrote, down to an empty one", function()
		for _, litres in { 0, 3.25, 10 } do
			local values = CanRules.toValues(litres)
			local record = { u = "a.1", t = "jerrycan", at = "lost", c = 100, x = values }
			expect(CanRules.read(record)).toBe(litres)
		end
	end)

	it("says how much is in it, to a tenth of a litre", function()
		expect(CanRules.describe(10)).toBe("10 L")
		expect(CanRules.describe(6.52)).toBe("6.5 L")
		expect(CanRules.describe(0)).toBe("empty")
	end)

	it("weighs as much full as the list of parts says, and little without petrol", function()
		local can = Parts.Types.jerrycan
		expect(CanRules.weigh(CanRules.Size)).toBe(can and can.Mass)
		expect(CanRules.weigh(0)).toBe(2)
	end)
end)

describe("pouring a can into a tank", function()
	it("empties it where there is room", function()
		local pouring = CanRules.pour(10, 0)

		expect(pouring).toEqual({ Litres = 10, Left = 0 })
		expect(CanRules.tell(pouring)).toBe("Poured in 10 L. The jerrycan is empty")
	end)

	it("keeps what the tank doesn't take", function()
		local pouring = CanRules.pour(10, 46)

		expect(pouring).toEqual({ Litres = 4, Left = 6 })
		expect(CanRules.tell(pouring)).toBe("Poured in 4 L. 6 L are left in the jerrycan")
	end)

	it("has no button for an empty can", function()
		expect(CanRules.pour(0, 10).No).toBe("The jerrycan is empty")
		expect(CanRules.atVan(0, 10)).toBeNil()
	end)

	it("says before and after a press that the tank is full", function()
		expect(CanRules.pour(10, 49.8).No).toBe("The tank is full")
		expect(CanRules.atVan(10, 49.8)).toEqual({
			Text = "Pour in petrol",
			Note = "the tank is full",
			IsReady = false,
		})
	end)

	it("offers a van that still takes some what is in the can", function()
		expect(CanRules.atVan(6.5, 49)).toEqual({
			Text = "Pour in petrol",
			Note = "6.5 L",
			IsReady = true,
		})
	end)
end)

describe("a can at a petrol pump", function()
	it("costs what still goes into it", function()
		expect(CanRules.atPump(0, 2.5).Note).toBe("10 L for 25 D")
		expect(CanRules.atPump(6, 2.5)).toEqual({
			Text = "Fill the jerrycan",
			Note = "4 L for 10 D",
			IsReady = true,
		})
	end)

	it("says when it is full, just as the pump does", function()
		for _, litres in { 9.6, 10 } do
			expect(CanRules.atPump(litres, 2.5)).toEqual({
				Text = "Fill the jerrycan",
				Note = "it is full",
				IsReady = false,
			})
			expect(PumpRules.sell("jerrycan", CanRules.Size - litres, 2.5, 300).No).toBe(
				"The jerrycan is full."
			)
		end
	end)
end)
