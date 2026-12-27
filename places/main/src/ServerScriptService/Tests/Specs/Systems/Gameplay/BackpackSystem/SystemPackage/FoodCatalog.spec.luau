--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const FoodCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/BackpackSystem/SystemPackage/FoodCatalog"
)

describe("FoodCatalog", function()
	it("has the prices of the plan", function()
		local prices = {}
		for _, food in FoodCatalog.List do
			prices[food.Id] = food.Price
		end
		expect(prices).toEqual({ rye_bread = 12, meat_pie = 18, cinnamon_bun = 6, coffee_cup = 5 })
	end)

	it("knows a drink from food, and what nobody can eat", function()
		local coffee, pie = FoodCatalog.getById("coffee_cup"), FoodCatalog.getById("meat_pie")
		assert(coffee and pie, "both are on the counter")
		expect(coffee.IsDrink).toBe(true)
		expect(pie.IsDrink).toBe(false)
		expect(FoodCatalog.getById("battery_std")).toBeNil()
	end)

	it("has short words for a button", function()
		local bread, pie = FoodCatalog.getById("rye_bread"), FoodCatalog.getById("meat_pie")
		assert(bread and pie, "both are on the counter")
		expect(FoodCatalog.shortOf(bread)).toBe("bread")
		expect(FoodCatalog.shortOf(pie)).toBe("pie")
		expect(FoodCatalog.leftOf(bread, 3)).toBe("3 slices")
		expect(FoodCatalog.leftOf(bread, 1)).toBe("1 slice")
		expect(FoodCatalog.leftOf(pie, 1)).toBe("1 left")
	end)
end)
