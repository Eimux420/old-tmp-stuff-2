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
end)
