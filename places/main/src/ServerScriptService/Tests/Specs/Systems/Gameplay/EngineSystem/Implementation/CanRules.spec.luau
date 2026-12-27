--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const CanRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/Implementation/CanRules"
)
const Parts = require("@game/ServerScriptService/Modules/Shared/Data/Parts")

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
