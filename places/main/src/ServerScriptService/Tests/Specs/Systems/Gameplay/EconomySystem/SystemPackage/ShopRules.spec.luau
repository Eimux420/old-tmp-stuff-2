--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const ShopRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/SystemPackage/ShopRules"
)

describe("ShopRules", function()
	it("sells to a player who has enough, on the first free place", function()
		expect(ShopRules.sell(120, 300, { false, false, false })).toEqual({ Spot = 1 })
		expect(ShopRules.sell(140, 180, { true, false, false })).toEqual({ Spot = 2 })
	end)

	it("says what is missing to a player who has too little", function()
		expect(ShopRules.sell(45, 40, { false })).toEqual({
			No = "Not enough money. It costs 45 D, and you have 40 D.",
		})
	end)

	it("sells nothing while the counter is full", function()
		expect(ShopRules.sell(45, 300, { true, true })).toEqual({
			No = "The counter is full. Carry something out first.",
		})
	end)

	it("speaks of the money first when both are wrong", function()
		expect(ShopRules.sell(45, 40, { true }).No).toContain("Not enough money")
	end)

	it("sells nothing to a player whose save isn't open yet", function()
		expect(ShopRules.sell(45, nil, { false })).toEqual({ No = "One moment, please." })
	end)
end)
